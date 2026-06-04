import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:ecotaqa/models/bill.dart';

class GeminiService {
  // Rate limiting settings - limits daily API usage to control costs
  static const int maxDailyApiCalls = 10;
  int _apiCallsToday = 0;
  DateTime _lastApiCallDate = DateTime.now();

  // Prevent bursty calls that can trigger 429s.
  static const Duration _minApiCallInterval = Duration(seconds: 2);
  DateTime? _lastApiCallAt;

  // Response cache - stores API responses to avoid duplicate calls
  final Map<String, dynamic> _responseCache = {};
  final Map<String, DateTime> _cacheExpiry = {};
  static const Duration _cacheDuration = Duration(hours: 24);

  // In-flight request deduping to avoid concurrent duplicate calls
  final Map<String, Future<dynamic>> _inFlightRequests = {};

  GenerativeModel? _model;
  GenerativeModel? _visionModel;

  bool get isInitialized => _model != null;

  // Check if we can make an API call (rate limiting)
  bool get canMakeApiCall {
    _resetDailyCounterIfNeeded();
    return _apiCallsToday < maxDailyApiCalls;
  }

  int get remainingApiCalls {
    _resetDailyCounterIfNeeded();
    return maxDailyApiCalls - _apiCallsToday;
  }

  void _resetDailyCounterIfNeeded() {
    final now = DateTime.now();
    if (now.day != _lastApiCallDate.day ||
        now.month != _lastApiCallDate.month ||
        now.year != _lastApiCallDate.year) {
      _apiCallsToday = 0;
      _lastApiCallDate = now;
    }
  }

  void _trackApiCall() {
    _resetDailyCounterIfNeeded();
    _apiCallsToday++;
  }

  bool _canStartApiCall() {
    final now = DateTime.now();
    final last = _lastApiCallAt;
    if (last != null && now.difference(last) < _minApiCallInterval) {
      return false;
    }
    _lastApiCallAt = now;
    return true;
  }

  void _ensureMinInterval() {
    if (!_canStartApiCall()) {
      throw Exception('Too many requests in a short time. Please wait a moment and try again.');
    }
  }

  // Check cache for a response
  dynamic _getCachedResponse(String key) {
    if (!_responseCache.containsKey(key)) return null;
    final expiry = _cacheExpiry[key];
    if (expiry == null || DateTime.now().isAfter(expiry)) {
      _responseCache.remove(key);
      _cacheExpiry.remove(key);
      return null;
    }
    return _responseCache[key];
  }

  // Store response in cache
  void _cacheResponse(String key, dynamic value, {Duration? duration}) {
    _responseCache[key] = value;
    _cacheExpiry[key] = DateTime.now().add(duration ?? _cacheDuration);
  }

  Future<T> _runWithCacheAndDedupe<T>({
    required String cacheKey,
    Duration? cacheDuration,
    required Future<T> Function() request,
  }) async {
    final cached = _getCachedResponse(cacheKey);
    if (cached != null) {
      return cached as T;
    }

    final inFlight = _inFlightRequests[cacheKey];
    if (inFlight != null) {
      return await inFlight as T;
    }

    final future = request();
    _inFlightRequests[cacheKey] = future;
    try {
      final result = await future;
      _cacheResponse(cacheKey, result, duration: cacheDuration);
      return result;
    } finally {
      _inFlightRequests.remove(cacheKey);
    }
  }

  String _imageCacheKey(Uint8List bytes) {
    if (bytes.isEmpty) {
      return 'bill_ocr_empty';
    }

    // Lightweight in-memory hash of the first/last bytes to avoid extra dependencies.
    final head = bytes.length > 16 ? bytes.sublist(0, 16) : bytes;
    final tail = bytes.length > 32 ? bytes.sublist(bytes.length - 16) : bytes;
    int hash = 17;
    for (final b in head) {
      hash = 31 * hash + b;
    }
    for (final b in tail) {
      hash = 31 * hash + b;
    }
    return 'bill_ocr_${bytes.length}_$hash';
  }

  void initialize(String apiKey) {
    if (apiKey.trim().isEmpty) {
      throw ArgumentError('Gemini API key is missing');
    }

    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
    );
    _visionModel = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
    );
  }

  /// Extract bill data from image using Gemini Vision
  Future<BillOcrResult> extractBillData(Uint8List imageBytes) async {
    print('🔍 [DEBUG] extractBillData called');
    print('🔍 [DEBUG] Image bytes size: ${imageBytes.length}');

    if (_visionModel == null) {
      print('❌ [DEBUG] Vision model is null - API not initialized');
      return BillOcrResult(error: 'Gemini API not initialized');
    }

    print('✅ [DEBUG] Vision model is ready');
    print('🔍 [DEBUG] Remaining API calls today: $remainingApiCalls');

    // Check rate limit
    if (!canMakeApiCall) {
      print('❌ [DEBUG] Rate limit reached');
      return BillOcrResult(error: 'Daily API limit reached. Try again tomorrow.');
    }

    if (!_canStartApiCall()) {
      print('❌ [DEBUG] Requests too frequent');
      return BillOcrResult(error: 'Too many requests. Please wait a moment and try again.');
    }

    final cacheKey = _imageCacheKey(imageBytes);

    try {
      return await _runWithCacheAndDedupe<BillOcrResult>(
        cacheKey: cacheKey,
        request: () async {
          print('📤 [DEBUG] Sending image to Gemini API...');

          final prompt = '''
Analyze this Jordanian electricity bill (NEPCO/EDCO) and extract the following information.
Return the data in JSON format with these exact keys:
{
  "consumptionKWh": <number - total kWh consumed>,
  "amountJOD": <number - total amount in Jordanian Dinars>,
  "billingPeriodStart": "<date in YYYY-MM-DD format>",
  "billingPeriodEnd": "<date in YYYY-MM-DD format>",
  "customerId": "<customer/account number if visible>",
  "meterNumber": "<meter number if visible>"
}

Important:
- Look for "kWh" or "كيلووات" for consumption
- Look for "JOD", "JD", "دينار" for amount
- Look for billing period dates
- If a value cannot be found, use null
- Return ONLY the JSON object, no other text
''';

          final content = Content.multi([
            TextPart(prompt),
            DataPart('image/jpeg', imageBytes),
          ]);

          final response = await _visionModel!.generateContent([content]);
          _trackApiCall(); // Track successful API call
          final responseText = response.text ?? '';

          print('📥 [DEBUG] Received response from Gemini:');
          print('📥 [DEBUG] Response length: ${responseText.length} chars');
          print('📥 [DEBUG] Raw response: $responseText');

          // Parse JSON from response
          final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
          if (jsonMatch == null) {
            print('❌ [DEBUG] No JSON found in response!');
            return BillOcrResult(error: 'Could not parse bill data');
          }

          final jsonStr = jsonMatch.group(0)!;
          print('✅ [DEBUG] Extracted JSON: $jsonStr');

          final json = jsonDecode(jsonStr);

          print('✅ [DEBUG] Parsed values:');
          print('   - consumptionKWh: ${json['consumptionKWh']}');
          print('   - amountJOD: ${json['amountJOD']}');
          print('   - billingPeriodStart: ${json['billingPeriodStart']}');
          print('   - billingPeriodEnd: ${json['billingPeriodEnd']}');
          print('   - customerId: ${json['customerId']}');
          print('   - meterNumber: ${json['meterNumber']}');

          return BillOcrResult(
            consumptionKWh: (json['consumptionKWh'] as num?)?.toDouble(),
            amountJOD: (json['amountJOD'] as num?)?.toDouble(),
            billingPeriodStart: json['billingPeriodStart'] != null
                ? DateTime.tryParse(json['billingPeriodStart'])
                : null,
            billingPeriodEnd: json['billingPeriodEnd'] != null
                ? DateTime.tryParse(json['billingPeriodEnd'])
                : null,
            customerId: json['customerId'],
            meterNumber: json['meterNumber'],
          );
        },
      );
    } catch (e) {
      print('❌ [DEBUG] Error during bill analysis: $e');
      return BillOcrResult(error: 'Error analyzing bill: $e');
    }
  }

  /// Analyze energy patterns with weather correlation
  Future<Map<String, dynamic>> analyzeEnergyPatterns({
    required List<Bill> bills,
    required List<Map<String, dynamic>> weatherData,
    required Map<String, dynamic> homeProfile,
  }) async {
    if (_model == null) {
      throw Exception('Gemini API not initialized');
    }

    // Check cache first
    final cacheKey = 'energy_analysis_${bills.length}_${bills.isNotEmpty ? bills.first.id : ''}';

    if (!canMakeApiCall) {
      throw Exception('Daily API limit reached ($maxDailyApiCalls calls/day). Try again tomorrow.');
    }

    _ensureMinInterval();

    final billsSummary = bills.map((b) => {
      'period': '${b.billingPeriodStart.toIso8601String()} to ${b.billingPeriodEnd.toIso8601String()}',
      'consumptionKWh': b.consumptionKWh,
      'amountJOD': b.amountJOD,
      'dailyAverage': b.dailyAverage,
    }).toList();

    final prompt = '''
You are an energy efficiency expert analyzing a Jordanian household's electricity consumption.

BILLING DATA:
${jsonEncode(billsSummary)}

WEATHER DATA (during billing periods):
${jsonEncode(weatherData)}

HOME PROFILE:
${jsonEncode(homeProfile)}

IMPORTANT:
- The home profile may include a list of appliances with "installedAt" dates.
- If an appliance was installed recently, correlate any increase in kWh/cost after that date.
- Estimate which appliances are most likely responsible for increased consumption.

Analyze this data and provide insights in the following JSON format:
{
  "weatherInsights": [
    {
      "finding": "<specific observation about weather impact on usage>",
      "dateRange": "<affected date range>",
      "estimatedImpactKWh": <number>,
      "recommendation": "<specific action to take>"
    }
  ],
  "phantomLoadWarnings": [
    "<warning about potential always-on devices if usage is high during mild weather>"
  ],
  "heatingCoolingAnalysis": {
    "hasInsulationIssues": <boolean>,
    "estimatedWastePercent": <number 0-100>,
    "details": "<explanation>"
  },
  "recommendations": [
    {
      "title": "<short action title>",
      "description": "<detailed explanation>",
      "estimatedMonthlySaving": <number in JOD>,
      "priority": "<high/medium/low>",
      "category": "<behavioral/equipment/infrastructure>"
    }
  ],
  "overallEfficiencyScore": <number 0-100>,
  "summary": "<2-3 sentence summary of key findings>"
}

Focus on:
1. Temperature correlation: High usage during cold (<15°C) or hot (>30°C) days suggests heating/cooling issues
2. Phantom loads: Usage above 50 kWh/month during ideal temperature periods (18-25°C) suggests always-on devices
3. Water heater patterns: Electric water heaters (Geizers) are common energy wasters in Jordan
4. Practical, actionable recommendations for Jordanian households
''';

    try {
      return await _runWithCacheAndDedupe<Map<String, dynamic>>(
        cacheKey: cacheKey,
        request: () async {
          final response = await _model!.generateContent([Content.text(prompt)]);
          _trackApiCall(); // Track successful API call
          final responseText = response.text ?? '';

          final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
          if (jsonMatch == null) {
            throw Exception('Could not parse analysis');
          }

          return jsonDecode(jsonMatch.group(0)!);
        },
      );
    } catch (e) {
      throw Exception('Error analyzing energy patterns: $e');
    }
  }

  /// Get personalized solar recommendation
  Future<Map<String, dynamic>> getSolarRecommendation({
    required double avgMonthlyConsumption,
    required double avgMonthlyBill,
    required double roofArea,
    required String location,
  }) async {
    if (_model == null) {
      throw Exception('Gemini API not initialized');
    }

    final cacheKey = 'solar_${avgMonthlyConsumption.toStringAsFixed(1)}_'
        '${avgMonthlyBill.toStringAsFixed(1)}_${roofArea.toStringAsFixed(1)}_'
        '${location.trim().toLowerCase()}';

    final cached = _getCachedResponse(cacheKey);
    if (cached != null) {
      return Map<String, dynamic>.from(cached as Map);
    }

    if (!canMakeApiCall) {
      throw Exception('Daily API limit reached ($maxDailyApiCalls calls/day). Try again tomorrow.');
    }

    _ensureMinInterval();

    final prompt = '''
You are a solar energy consultant for Jordan. Based on the following household data, provide a personalized solar installation recommendation.

HOUSEHOLD DATA:
- Average monthly consumption: $avgMonthlyConsumption kWh
- Average monthly bill: $avgMonthlyBill JOD
- Available roof area: $roofArea sqm
- Location: $location, Jordan

JORDAN CONTEXT:
- Average 5.5 peak sun hours per day
- Net metering available from NEPCO
- REEF (Renewable Energy Encouragement Fund) subsidies available for eligible households
- Average installation cost: 0.65 JOD/Watt

Provide recommendation in this JSON format:
{
  "recommendedSystemKW": <number>,
  "estimatedCost": <number in JOD>,
  "estimatedMonthlySavings": <number in JOD>,
  "paybackYears": <number>,
  "co2ReductionKgPerYear": <number>,
  "panelsNeeded": <number - assuming 400W panels>,
  "coveragePercent": <number - how much of consumption this covers>,
  "tips": [
    "<specific tip for this household>"
  ],
  "warnings": [
    "<any concerns or considerations>"
  ],
  "eligibleGrants": [
    {
      "name": "<grant name>",
      "description": "<brief description>",
      "potentialAmount": "<estimated amount>"
    }
  ]
}
''';

    try {
      return await _runWithCacheAndDedupe<Map<String, dynamic>>(
        cacheKey: cacheKey,
        request: () async {
          final response = await _model!.generateContent([Content.text(prompt)]);
          _trackApiCall();
          final responseText = response.text ?? '';

          final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
          if (jsonMatch == null) {
            throw Exception('Could not parse recommendation');
          }

          return jsonDecode(jsonMatch.group(0)!);
        },
      );
    } catch (e) {
      throw Exception('Error getting solar recommendation: $e');
    }
  }

  /// Get smart daily tip based on weather and usage
  Future<String> getDailyTip({
    required double todayTemp,
    required double tomorrowTemp,
    required String weatherCondition,
    required bool hasSolarWaterHeater,
    String locale = 'en',
  }) async {
    if (_model == null) {
      return locale == 'ar'
          ? 'اتصل للحصول على نصائح طاقة مخصصة!'
          : 'Connect to get personalized energy tips!';
    }

    final today = DateTime.now();
    final cacheKey = 'daily_tip_${today.year}-${today.month}-${today.day}_'
        '${todayTemp.toStringAsFixed(0)}_${tomorrowTemp.toStringAsFixed(0)}_'
        '${weatherCondition.trim().toLowerCase()}_${hasSolarWaterHeater ? '1' : '0'}_$locale';

    final cached = _getCachedResponse(cacheKey);
    if (cached != null) {
      return cached as String;
    }

    if (!canMakeApiCall) {
      return locale == 'ar'
          ? 'حسّن استهلاكك للطاقة بناءً على حالة الطقس!'
          : 'Optimize your energy usage based on the weather!';
    }

    final langInstruction = locale == 'ar'
        ? 'Respond entirely in Arabic.'
        : 'Respond in English.';

    final prompt = '''
Generate a brief, actionable energy-saving tip for a Jordanian household based on:
- Today's temperature: $todayTemp°C
- Tomorrow's temperature: $tomorrowTemp°C
- Weather: $weatherCondition
- Has solar water heater: $hasSolarWaterHeater

Keep the tip under 100 characters. Be specific and practical.
$langInstruction
Examples:
- "High UV tomorrow! Use your solar heater and skip the electric backup."
- "Cold snap coming. Pre-heat your home during sunny afternoon hours."
''';

    try {
      _ensureMinInterval();
      return await _runWithCacheAndDedupe<String>(
        cacheKey: cacheKey,
        cacheDuration: const Duration(hours: 24),
        request: () async {
          final response = await _model!.generateContent([Content.text(prompt)]);
          _trackApiCall();
          return response.text?.trim() ?? 'Save energy today!';
        },
      );
    } catch (e) {
      return 'Optimize your energy usage based on the weather!';
    }
  }

  /// Generate and parse a JSON response from a text-only prompt.
  ///
  /// Returns the decoded JSON object. Throws if the model isn't initialized,
  /// rate limit exceeded, or JSON can't be parsed.
  Future<Map<String, dynamic>> geminiTextJson(String prompt, {String? cacheKey}) async {
    if (_model == null) {
      throw Exception('Gemini API not initialized');
    }

    if (cacheKey != null) {
      final cached = _getCachedResponse(cacheKey);
      if (cached != null) {
        return Map<String, dynamic>.from(cached as Map);
      }
    }

    if (!canMakeApiCall) {
      throw Exception('Daily API limit reached ($maxDailyApiCalls calls/day). Try again tomorrow.');
    }

    _ensureMinInterval();

    try {
      if (cacheKey == null) {
        final response = await _model!
            .generateContent([Content.text(prompt)])
            .timeout(const Duration(seconds: 25));
        _trackApiCall();

        final responseText = response.text ?? '';
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
        if (jsonMatch == null) {
          throw Exception('Could not parse JSON response');
        }

        final decoded = jsonDecode(jsonMatch.group(0)!);
        return Map<String, dynamic>.from(decoded as Map);
      }

      return await _runWithCacheAndDedupe<Map<String, dynamic>>(
        cacheKey: cacheKey,
        request: () async {
          final response = await _model!
              .generateContent([Content.text(prompt)])
              .timeout(const Duration(seconds: 25));
          _trackApiCall();

          final responseText = response.text ?? '';
          final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
          if (jsonMatch == null) {
            throw Exception('Could not parse JSON response');
          }

          final decoded = jsonDecode(jsonMatch.group(0)!);
          return Map<String, dynamic>.from(decoded as Map);
        },
      );
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('API key not valid') || msg.contains('invalid') || msg.contains('API_KEY_INVALID')) {
        throw Exception('API key not valid. Please pass a valid API key.');
      }
      rethrow;
    }
  }
}
