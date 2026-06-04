import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecotaqa/models/bill.dart';
import 'package:ecotaqa/models/home_profile.dart';
import 'package:ecotaqa/models/appliance.dart';
import 'package:ecotaqa/models/energy_analysis.dart';
import 'package:ecotaqa/services/gemini_service.dart';
import 'package:ecotaqa/services/weather_service.dart';
import 'package:ecotaqa/services/storage_service.dart';
import 'package:ecotaqa/services/ai_optimization_service.dart';
import 'package:ecotaqa/config/constants.dart';

class AppProvider extends ChangeNotifier {
  final GeminiService _geminiService = GeminiService();
  final WeatherService _weatherService = WeatherService();
  final StorageService _storageService = StorageService();

  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;

  // Locale
  static const String _localeKey = 'app_locale';
  Locale _locale = const Locale('en');

  // Data
  List<Bill> _bills = [];
  HomeProfile? _homeProfile;
  EnergyAnalysis? _latestAnalysis;
  Map<String, dynamic>? _currentWeather;
  JourneyStage _journeyStage = JourneyStage.audit;

  // AI Optimization
  List<Map<String, dynamic>> _aiOptimizationTips = const [];
  String? _aiOptimizationError;
  bool _isOptimizationLoading = false;
  bool _tipsArePersonalized = false; // true when tips came from Gemini, not fallback

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasApiKey => _geminiService.isInitialized;
  bool get hasCompletedOnboarding => _storageService.hasCompletedOnboarding() || _homeProfile != null;
  
  List<Bill> get bills => _bills;
  HomeProfile? get homeProfile => _homeProfile;
  EnergyAnalysis? get latestAnalysis => _latestAnalysis;
  Map<String, dynamic>? get currentWeather => _currentWeather;
  JourneyStage get journeyStage => _journeyStage;
  
  GeminiService get geminiService => _geminiService;
  WeatherService get weatherService => _weatherService;
  StorageService get storageService => _storageService;

  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  String get localeCode => _locale.languageCode;

  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
    // Persist in the background — UI is already updated.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, newLocale.languageCode);
  }

  void toggleLocale() {
    setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }

  double get avgMonthlyConsumption {
    if (_bills.isEmpty) return 0;
    return _bills.map((b) => b.consumptionKWh).reduce((a, b) => a + b) / _bills.length;
  }

  double get avgMonthlyCost {
    if (_bills.isEmpty) return 0;
    return _bills.map((b) => b.amountJOD).reduce((a, b) => a + b) / _bills.length;
  }

  List<Map<String, dynamic>> get aiOptimizationTips => _aiOptimizationTips;
  String? get aiOptimizationError => _aiOptimizationError;
  bool get isOptimizationLoading => _isOptimizationLoading;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _setLoading(true);
    try {
      await _storageService.initialize();

      // Load persisted locale
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey);
      if (savedLocale != null) {
        _locale = Locale(savedLocale);
      }

      // Initialize Gemini using the bundled key (if present).
      if (!_geminiService.isInitialized && AppConstants.geminiApiKey.isNotEmpty) {
        _geminiService.initialize(AppConstants.geminiApiKey);
      }

      // Load data
      _bills = _storageService.getBills();
      _homeProfile = _storageService.getHomeProfile();

      // Create default home profile if no profile exists yet
      if (_homeProfile == null) {
        final now = DateTime.now();
        _homeProfile = HomeProfile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'My Home',
          neighborhood: 'Amman',
          hasAC: true,
          hasElectricHeater: true,
          hasSolarWaterHeater: false,
          numberOfResidents: 4,
          appliances: _buildDemoAppliances(now),
        );
        await _storageService.saveHomeProfile(_homeProfile!);
      } else if (_homeProfile!.appliances.isEmpty) {
        final updatedProfile = _homeProfile!.copyWith(
          appliances: _buildDemoAppliances(DateTime.now()),
        );
        await _storageService.saveHomeProfile(updatedProfile);
        _homeProfile = updatedProfile;
      }

      // Fetch current weather
      await _fetchWeather();

      _isInitialized = true;
    } catch (e) {
      _error = 'Error initializing app: $e';
    }
    _setLoading(false);

    // Eagerly start loading AI tips now that Gemini + data are ready.
    // This runs after _isInitialized = true, so the retry logic works.
    if (_isInitialized && _geminiService.isInitialized) {
      loadAiOptimizationTips();
    }
  }

  Future<void> completeOnboarding() async {
    await _storageService.setOnboardingComplete(true);
    notifyListeners();
  }

  List<Appliance> _buildDemoAppliances(DateTime now) {
    return [
      Appliance(
        id: 'demo-ac',
        name: 'Split AC',
        installedAt: now.subtract(const Duration(days: 420)),
        wattage: 1200,
        hoursPerDay: 6,
        quantity: 2,
      ),
      Appliance(
        id: 'demo-fridge',
        name: 'Refrigerator',
        installedAt: now.subtract(const Duration(days: 900)),
        wattage: 200,
        hoursPerDay: 24,
      ),
      Appliance(
        id: 'demo-heater',
        name: 'Electric Heater',
        installedAt: now.subtract(const Duration(days: 250)),
        wattage: 1800,
        hoursPerDay: 3,
      ),
    ];
  }

  Future<void> _fetchWeather() async {
    try {
      _currentWeather = await _weatherService.getCurrentAndForecast(
        latitude: _homeProfile?.latitude,
        longitude: _homeProfile?.longitude,
      );
    } catch (e) {
      print('Error fetching weather: $e');
    }
  }

  Future<void> refreshWeather() async {
    await _fetchWeather();
    notifyListeners();
  }

  Future<void> addBill(Bill bill) async {
    await _storageService.saveBill(bill);
    _bills = _storageService.getBills();
    
    // Advance journey stage if this is first bill
    if (_bills.length == 1 && _journeyStage == JourneyStage.audit) {
      await _advanceJourneyStage();
    }
    
    notifyListeners();
  }

  Future<void> deleteBill(String billId) async {
    await _storageService.deleteBill(billId);
    _bills = _storageService.getBills();
    notifyListeners();
  }

  Future<void> saveHomeProfile(HomeProfile profile) async {
    await _storageService.saveHomeProfile(profile);
    _homeProfile = profile;
    notifyListeners();
  }

  Future<void> _advanceJourneyStage() async {
    switch (_journeyStage) {
      case JourneyStage.audit:
        _journeyStage = JourneyStage.optimization;
        break;
      case JourneyStage.optimization:
        _journeyStage = JourneyStage.transition;
        break;
      case JourneyStage.transition:
        break;
    }
  }

  Future<Map<String, dynamic>?> analyzeEnergyPatterns() async {
    if (_bills.isEmpty) return null;
    if (!_geminiService.isInitialized) return null;

    _setLoading(true);
    try {
      // Get weather data for billing periods
      final oldestBill = _bills.last;
      final newestBill = _bills.first;
      
      final weatherData = await _weatherService.getHistoricalWeather(
        startDate: oldestBill.billingPeriodStart,
        endDate: newestBill.billingPeriodEnd,
      );

      final homeData = _homeProfile?.toJson() ?? {};
      
      final analysis = await _geminiService.analyzeEnergyPatterns(
        bills: _bills,
        weatherData: weatherData,
        homeProfile: homeData,
      );
      
      _setLoading(false);
      return analysis;
    } catch (e) {
      _error = 'Error analyzing patterns: $e';
      _setLoading(false);
      return null;
    }
  }

  Future<String> getDailyTip() async {
    if (!_geminiService.isInitialized || _currentWeather == null) {
      return 'Personalized tips are temporarily unavailable.';
    }

    final current = _currentWeather!['current'];
    final forecast = _currentWeather!['forecast'] as List?;
    
    if (current == null) return 'Optimize your energy usage today!';
    
    final todayTemp = (current['temperature'] as num?)?.toDouble() ?? 20.0;
    final tomorrowTemp = forecast?.isNotEmpty == true
        ? ((forecast![0]['tempMax'] as num?)?.toDouble() ?? 25.0)
        : 25.0;
    final condition = current['condition'] ?? 'Clear';
    
    return await _geminiService.getDailyTip(
      todayTemp: todayTemp,
      tomorrowTemp: tomorrowTemp,
      weatherCondition: condition,
      hasSolarWaterHeater: _homeProfile?.hasSolarWaterHeater ?? false,
      locale: localeCode,
    );
  }

  Future<void> loadAiOptimizationTips({bool force = false}) async {
    if (_isOptimizationLoading) return;

    // Skip if we already have personalized (Gemini) tips and not forcing.
    // Note: if _tipsArePersonalized is false, we allow a retry even if
    // fallback tips are present — this is the key fix for the race condition
    // where initState fires before Gemini is ready.
    if (!force && _tipsArePersonalized && _aiOptimizationTips.isNotEmpty) return;

    _isOptimizationLoading = true;
    _aiOptimizationError = null;
    notifyListeners();

    debugPrint('🔍 [TIPS] Loading AI optimization tips...');
    debugPrint('🔍 [TIPS] Bills count: ${_bills.length}');
    debugPrint('🔍 [TIPS] Home profile: ${_homeProfile != null ? "yes (${_homeProfile!.appliances.length} appliances)" : "null"}');
    debugPrint('🔍 [TIPS] Weather data: ${_currentWeather != null ? "available" : "null"}');
    debugPrint('🔍 [TIPS] Gemini initialized: ${_geminiService.isInitialized}');
    debugPrint('🔍 [TIPS] Can make API call: ${_geminiService.isInitialized ? _geminiService.canMakeApiCall : "N/A"}');
    debugPrint('🔍 [TIPS] Force refresh: $force');
    debugPrint('🔍 [TIPS] Tips personalized: $_tipsArePersonalized');

    try {
      final service = AiOptimizationService(_geminiService);
      final tips = await service
          .getOptimizationTips(
            bills: _bills,
            homeProfile: _homeProfile,
            currentWeather: _currentWeather,
            forceRefresh: force,
            locale: localeCode,
          )
          .timeout(const Duration(seconds: 45));

      debugPrint('✅ [TIPS] Received ${tips.length} tips');
      if (tips.isNotEmpty) {
        final firstTitle = tips.first['title'] ?? 'unknown';
        debugPrint('✅ [TIPS] First tip: "$firstTitle"');
        _aiOptimizationTips = tips;
        // Mark as personalized if Gemini was actually initialized when we got them.
        // If Gemini wasn't ready, the service returns fallback tips which we don't
        // want to cache as "personalized".
        _tipsArePersonalized = _geminiService.isInitialized;
      }
    } catch (e) {
      debugPrint('❌ [TIPS] loadAiOptimizationTips error: $e');
    } finally {
      // SAFETY NET: if tips are still empty after everything, use hardcoded fallback.
      if (_aiOptimizationTips.isEmpty) {
        debugPrint('⚠️ [TIPS] Using hardcoded fallback tips');
        _aiOptimizationTips = AiOptimizationService.fallbackTips(localeCode);
        _tipsArePersonalized = false;
      }
      _isOptimizationLoading = false;
      notifyListeners();
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> testApiConnection() async {
    // Lightweight connectivity test: ask the model to return a simple JSON object
    if (!_geminiService.isInitialized) {
      throw Exception('Gemini API not initialized');
    }

    if (!_geminiService.canMakeApiCall) {
      throw Exception('Daily API limit reached');
    }

    _setLoading(true);
    try {
      final prompt = 'Please respond with a single JSON object: {"pong": true, "time": "<ISO8601>"}';
      final decoded = await _geminiService.geminiTextJson(prompt, cacheKey: 'api_test_connection');

      // Augment response with some client-side status info
      final result = Map<String, dynamic>.from(decoded);
      result['remainingApiCalls'] = _geminiService.remainingApiCalls;
      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      rethrow;
    }
  }
}
