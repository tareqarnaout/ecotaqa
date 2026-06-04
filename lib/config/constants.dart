class AppConstants {
  // Gemini API key is provided at build time via --dart-define=GEMINI_API_KEY=...
  static const String geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  // Weather API (OpenMeteo - free, no key needed)
  static const String weatherApiBaseUrl = 'https://api.open-meteo.com/v1';
  
  // Jordan-specific constants
  static const double jordanLatitude = 31.9454;
  static const double jordanLongitude = 35.9284;
  
  // Energy constants for Jordan
  static const double electricityTariffJOD = 0.072; // Average JOD per kWh
  static const double avgMonthlyConsumptionKWh = 350.0; // Average household
  static const double efficientHomeConsumptionKWh = 200.0; // Efficient home
  
  // Solar constants for Jordan
  static const double avgSunHoursPerDay = 5.5; // Average peak sun hours
  static const double solarPanelEfficiency = 0.20; // 20% efficiency
  static const double systemLosses = 0.15; // 15% system losses
  static const double costPerWattInstalled = 0.65; // JOD per watt
  
  // REEF Grant constants
  static const double reefMaxSubsidy = 3000.0; // Maximum JOD subsidy
  static const double lowIncomeThresholdJOD = 40.0; // Monthly bill threshold
  
  // Phantom load thresholds
  static const double phantomLoadThresholdKWh = 50.0; // kWh when temp is ideal
  static const double idealTempMin = 18.0;
  static const double idealTempMax = 25.0;
  
  // Neighborhoods for peer comparison (sample data)
  static const Map<String, double> neighborhoodAverages = {
    'Abdoun': 55.0,
    'Dabouq': 48.0,
    'Sweifieh': 42.0,
    'Jabal Amman': 38.0,
    'Jubeiha': 35.0,
    'Marj Al Hamam': 32.0,
    'Tabarbour': 30.0,
    'Zarqa': 28.0,
    'Irbid': 26.0,
    'Default': 35.0,
  };
  
  // App Routes
  static const String routeOnboarding = '/onboarding';
  static const String routeHome = '/home';
  static const String routeScanner = '/scanner';
  static const String routeAnalysis = '/analysis';
  static const String routeOptimization = '/optimization';
  static const String routeSolar = '/solar';
  static const String routeMarketplace = '/marketplace';
  static const String routeSettings = '/settings';
  static const String routeProfile = '/profile';
}

// Enums
enum BillType { electricity, water }
enum JourneyStage { audit, optimization, transition }
enum GrantStatus { notApplied, pending, approved, rejected }
