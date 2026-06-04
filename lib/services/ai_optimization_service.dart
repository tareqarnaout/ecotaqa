import 'dart:convert';

import 'package:ecotaqa/models/bill.dart';
import 'package:ecotaqa/models/home_profile.dart';
import 'package:ecotaqa/services/gemini_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiOptimizationService {
  AiOptimizationService(this._gemini);

  final GeminiService _gemini;

  // ---------------------------------------------------------------------------
  // Persistent disk cache keys
  // ---------------------------------------------------------------------------
  static const String _prefsTipsKey = 'ai_optimization_tips';
  static const String _prefsTipsTimestampKey = 'ai_optimization_tips_ts';
  static const String _prefsTipsDataHashKey = 'ai_optimization_tips_hash';

  /// How long cached tips stay valid before a new API call is allowed.
  /// Bills & appliances rarely change faster than once a day.
  static const Duration _tipsCacheTtl = Duration(hours: 24);

  /// Minimum cooldown between ANY two API calls from this service, even when
  /// the user taps "refresh". Prevents rapid-fire 429 errors.
  static const Duration _minRefreshInterval = Duration(minutes: 5);

  static DateTime? _lastApiCallTime;

  // ---------------------------------------------------------------------------
  // Fallback tips shown when the API is unavailable / rate-limited.
  // ---------------------------------------------------------------------------
  static const List<Map<String, dynamic>> _fallbackTipsEn = [
    {
      'title': 'Switch off standby appliances',
      'description':
          'Devices in standby mode can account for up to 10% of your electricity bill. '
              'Unplug chargers, TVs, and set-top boxes when not in use.',
      'estimatedMonthlySaving': 1.5,
      'priority': 'high',
      'category': 'behavioral',
    },
    {
      'title': 'Use natural ventilation in mild weather',
      'description':
          'Open windows in the morning and evening when temperatures are below 28 °C '
              'instead of running the AC. A cross-breeze is free!',
      'estimatedMonthlySaving': 3.0,
      'priority': 'high',
      'category': 'behavioral',
    },
    {
      'title': 'Set AC to 24 °C instead of lower',
      'description':
          'Every degree below 24 °C increases AC energy consumption by ~6-8%. '
              'Use a fan alongside for better air circulation.',
      'estimatedMonthlySaving': 2.0,
      'priority': 'medium',
      'category': 'behavioral',
    },
    {
      'title': 'Run washing machine with full loads only',
      'description':
          'Half-loads waste water and energy. Wait until you have a full load.',
      'estimatedMonthlySaving': 0.8,
      'priority': 'medium',
      'category': 'behavioral',
    },
    {
      'title': 'Replace old incandescent bulbs with LED',
      'description':
          'LEDs use ~80% less electricity and last 25× longer. '
              'Prioritise rooms that are lit the most hours per day.',
      'estimatedMonthlySaving': 1.0,
      'priority': 'medium',
      'category': 'equipment',
    },
  ];

  static const List<Map<String, dynamic>> _fallbackTipsAr = [
    {
      'title': 'أطفئ الأجهزة في وضع الاستعداد',
      'description':
          'يمكن أن تمثل الأجهزة في وضع الاستعداد ما يصل إلى 10% من فاتورة الكهرباء. '
              'افصل الشواحن والتلفزيونات عند عدم الاستخدام.',
      'estimatedMonthlySaving': 1.5,
      'priority': 'high',
      'category': 'behavioral',
    },
    {
      'title': 'استخدم التهوية الطبيعية في الطقس المعتدل',
      'description':
          'افتح النوافذ صباحًا ومساءً عندما تكون الحرارة أقل من 28 درجة '
              'بدلاً من تشغيل المكيف. النسيم العابر مجاني!',
      'estimatedMonthlySaving': 3.0,
      'priority': 'high',
      'category': 'behavioral',
    },
    {
      'title': 'اضبط المكيف على 24 درجة بدلاً من أقل',
      'description':
          'كل درجة أقل من 24 تزيد استهلاك المكيف بنسبة 6-8%. '
              'استخدم مروحة مساعدة لتحسين دوران الهواء.',
      'estimatedMonthlySaving': 2.0,
      'priority': 'medium',
      'category': 'behavioral',
    },
    {
      'title': 'شغّل الغسالة بحمولة كاملة فقط',
      'description':
          'الأحمال النصفية تهدر الماء والطاقة. انتظر حتى يكون لديك حمولة كاملة.',
      'estimatedMonthlySaving': 0.8,
      'priority': 'medium',
      'category': 'behavioral',
    },
    {
      'title': 'استبدل المصابيح القديمة بـ LED',
      'description':
          'مصابيح LED تستهلك كهرباء أقل بنسبة 80% وتدوم 25 مرة أكثر. '
              'ابدأ بالغرف الأكثر إضاءة خلال اليوم.',
      'estimatedMonthlySaving': 1.0,
      'priority': 'medium',
      'category': 'equipment',
    },
  ];

  static List<Map<String, dynamic>> fallbackTips(String locale) =>
      locale == 'ar' ? _fallbackTipsAr : _fallbackTipsEn;

  // ---------------------------------------------------------------------------
  // Build a stable data fingerprint that ignores volatile weather changes.
  // ---------------------------------------------------------------------------
  String _dataFingerprint(
    List<Map<String, dynamic>> billsSummary,
    Map<String, dynamic> homeData,
  ) {
    // We intentionally exclude weather from the fingerprint because weather
    // fluctuates constantly and the tips are primarily bill/appliance-driven.
    final billsJson = jsonEncode(billsSummary);
    final homeJson = jsonEncode(homeData);
    return '${billsJson.hashCode}_${homeJson.hashCode}';
  }

  // ---------------------------------------------------------------------------
  // Persistent cache helpers (SharedPreferences)
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>?> _loadFromDisk(String fingerprint) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedHash = prefs.getString(_prefsTipsDataHashKey);
      final storedTs = prefs.getInt(_prefsTipsTimestampKey);
      final storedJson = prefs.getString(_prefsTipsKey);

      if (storedJson == null || storedTs == null || storedHash == null) {
        return null;
      }

      // Expired?
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(storedTs);
      if (DateTime.now().difference(cachedAt) > _tipsCacheTtl) return null;

      // Data changed? (new bill added, appliance list edited)
      if (storedHash != fingerprint) return null;

      final decoded = jsonDecode(storedJson) as List;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveToDisk(
    List<Map<String, dynamic>> tips,
    String fingerprint,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsTipsKey, jsonEncode(tips));
      await prefs.setInt(
          _prefsTipsTimestampKey, DateTime.now().millisecondsSinceEpoch);
      await prefs.setString(_prefsTipsDataHashKey, fingerprint);
    } catch (_) {
      // Non-critical – in-memory cache still works.
    }
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns a list of recommendation maps:
  /// { title, description, estimatedMonthlySaving, priority, category }
  Future<List<Map<String, dynamic>>> getOptimizationTips({
    required List<Bill> bills,
    required HomeProfile? homeProfile,
    required Map<String, dynamic>? currentWeather,
    bool forceRefresh = false,
    String locale = 'en',
  }) async {
    // Only fall back to generic tips when we have NO data at all to personalise.
    if (bills.isEmpty && homeProfile == null) {
      return fallbackTips(locale);
    }

    final billsSummary = bills.take(6).map((b) => {
          'period':
              '${b.billingPeriodStart.toIso8601String()} to ${b.billingPeriodEnd.toIso8601String()}',
          'consumptionKWh': b.consumptionKWh,
          'amountJOD': b.amountJOD,
          'dailyAverage': b.dailyAverage,
          'costPerKWh': b.costPerKWh,
        }).toList();

    final homeData = homeProfile?.toJson() ?? {};
    final fingerprint = '${_dataFingerprint(billsSummary, homeData)}_$locale';

    // ------------------------------------------------------------------
    // 1. Try persistent (disk) cache first – survives app restarts.
    // ------------------------------------------------------------------
    if (!forceRefresh) {
      final diskCached = await _loadFromDisk(fingerprint);
      if (diskCached != null && diskCached.isNotEmpty) return diskCached;
    }

    // ------------------------------------------------------------------
    // 2. Guard: ensure Gemini is available & respect cooldown.
    // ------------------------------------------------------------------
    if (!_gemini.isInitialized) {
      // Return fallback tips so the UI is never empty.
      return fallbackTips(locale);
    }

    if (!_gemini.canMakeApiCall) {
      final diskCached = await _loadFromDisk(fingerprint);
      return diskCached ?? fallbackTips(locale);
    }

    // Cooldown – even manual refresh can't bypass this.
    if (_lastApiCallTime != null &&
        DateTime.now().difference(_lastApiCallTime!) < _minRefreshInterval) {
      final diskCached = await _loadFromDisk(fingerprint);
      if (diskCached != null && diskCached.isNotEmpty) return diskCached;
      return fallbackTips(locale);
    }

    // ------------------------------------------------------------------
    // 3. Build prompt (weather is included for context but NOT in cache key).
    // ------------------------------------------------------------------
    final langInstruction = locale == 'ar'
        ? 'IMPORTANT: All text values in the JSON (title, description, relatedAppliance) MUST be in Arabic.'
        : 'All text values in the JSON should be in English.';

    final billsSection = bills.isNotEmpty
        ? '- Bills (recent): ${jsonEncode(billsSummary)}'
        : '- Bills: No bills scanned yet. Base tips on the home profile and weather.';

    final prompt = '''
You are an energy efficiency coach for Jordan.

Create personalized optimization tips based on the user's data. Output ONLY JSON.
$langInstruction

USER DATA:
$billsSection
- Home profile (includes appliances with installedAt): ${jsonEncode(homeData)}
- Current weather/forecast (if present): ${jsonEncode(currentWeather ?? {})}

Return JSON in this exact structure:
{
  "tips": [
    {
      "title": "<short, specific action>",
      "description": "<why it matters + exactly what to do>",
      "estimatedMonthlySaving": <number in JOD>,
      "priority": "high|medium|low",
      "category": "behavioral|equipment|infrastructure",
      "relatedAppliance": "<optional appliance name>"
    }
  ]
}

Rules:
- Use the appliance list to tailor tips (e.g., AC age, wattage, daily usage hours).
- Use the weather data to give seasonal/time-relevant advice.
- If bills are provided and increased after an appliance installedAt, mention that correlation.
- If no bills are provided, estimate savings based on typical Jordanian tariffs (0.072 JOD/kWh base).
- Tips must be realistic for Jordanian homes and electricity pricing.
- Provide 5-8 tips.
''';

    // Always supply a cacheKey so GeminiService's in-memory + dedup layer works.
    final cacheKey = 'optimization_tips_$fingerprint';

    // ------------------------------------------------------------------
    // 4. Call Gemini with retry on 429.
    // ------------------------------------------------------------------
    try {
      final response = await _callWithRetry(prompt, cacheKey);
      _lastApiCallTime = DateTime.now();

      final tips = (response['tips'] as List?)?.cast<Map>() ?? const [];
      final result = tips.map((e) => Map<String, dynamic>.from(e)).toList();

      if (result.isNotEmpty) {
        await _saveToDisk(result, fingerprint);
      }
      return result.isNotEmpty ? result : fallbackTips(locale);
    } catch (e) {
      // On ANY failure, return cached data or fallback – never leave the user
      // staring at an error if we can help it.
      final diskCached = await _loadFromDisk(fingerprint);
      if (diskCached != null && diskCached.isNotEmpty) return diskCached;
      return fallbackTips(locale);
    }
  }

  // ---------------------------------------------------------------------------
  // Retry with exponential back-off specifically for 429 / quota errors.
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> _callWithRetry(
    String prompt,
    String cacheKey, {
    int maxRetries = 2,
  }) async {
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await _gemini.geminiTextJson(prompt, cacheKey: cacheKey);
      } catch (e) {
        final msg = e.toString().toLowerCase();
        final isRateLimit =
            msg.contains('429') || msg.contains('exhausted') || msg.contains('quota') || msg.contains('rate');

        if (!isRateLimit || attempt == maxRetries) rethrow;

        // Exponential back-off: 4 s, 12 s
        await Future.delayed(Duration(seconds: 4 * (attempt + 1)));
      }
    }
    // Unreachable, but satisfies the analyser.
    throw Exception('Retry exhausted');
  }
}
