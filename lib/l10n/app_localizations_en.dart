// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EcoTaqa';

  @override
  String get appTagline => 'My Energy Partner';

  @override
  String get navHome => 'Home';

  @override
  String get navAnalysis => 'Analysis';

  @override
  String get navOptimize => 'Optimize';

  @override
  String get navSolar => 'Solar';

  @override
  String get navAppliances => 'Appliances';

  @override
  String get addBill => 'Add Bill';

  @override
  String get billDeleted => 'Bill deleted';

  @override
  String get bills => 'Bills';

  @override
  String billsCount(int count) {
    return '$count total';
  }

  @override
  String billsCountLabel(int count) {
    return '$count bills';
  }

  @override
  String get noBillsYet => 'No bills yet';

  @override
  String get noBillsYetLong => 'No bills yet';

  @override
  String get addFirstBillHint =>
      'Add your first NEPCO bill to start your energy journey';

  @override
  String get goodMorning => 'Good morning ☀️';

  @override
  String get goodAfternoon => 'Good afternoon 🌤️';

  @override
  String get goodEvening => 'Good evening 🌙';

  @override
  String get welcomeDashboard => 'Welcome to your energy dashboard';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get quickActionsSubtitle => 'Jump to what you want to do next.';

  @override
  String get addBillAction => 'Add bill';

  @override
  String get analysisAction => 'Analysis';

  @override
  String get optimizeAction => 'Optimize';

  @override
  String get solarAction => 'Solar';

  @override
  String get avgUsage => 'Avg. Usage';

  @override
  String get avgCost => 'Avg. Cost';

  @override
  String get perMonth => 'per month';

  @override
  String get smartTip => 'Smart Tip';

  @override
  String get loadingSmartTip => 'Loading smart tip...';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get aboutApp => 'About EcoTaqa';

  @override
  String get appliances => 'Appliances';

  @override
  String get welcomeTitle => 'Welcome to EcoTaqa';

  @override
  String get welcomeSubtitle =>
      'Your personal energy partner for a greener, more efficient Jordan';

  @override
  String get featureAddBills => 'Add & analyze your bills';

  @override
  String get featureSavingsTips => 'Get personalized savings tips';

  @override
  String get featureSolarPlan => 'Plan your solar transition';

  @override
  String get back => 'Back';

  @override
  String get continueBtn => 'Continue';

  @override
  String get getStarted => 'Get Started';

  @override
  String get tellUsAboutHome => 'Tell us about your home';

  @override
  String get homeProfileSubtitle =>
      'This helps us provide accurate energy analysis and peer comparisons.';

  @override
  String get homeName => 'Home Name';

  @override
  String get location => 'Location';

  @override
  String get numberOfResidents => 'Number of residents';

  @override
  String get appliancesLabel => 'Appliances';

  @override
  String get airConditioning => 'Air Conditioning';

  @override
  String get electricHeater => 'Electric Heater';

  @override
  String get solarWaterHeater => 'Solar Water Heater';

  @override
  String get youreAllSet => 'You\'re all set!';

  @override
  String get startGreenJourney =>
      'Start your green journey by adding your first electricity bill';

  @override
  String get audit => 'Audit';

  @override
  String get optimize => 'Optimize';

  @override
  String get transition => 'Transition';

  @override
  String get energyAnalysis => 'Energy Analysis';

  @override
  String get noDataYet => 'No Data Yet';

  @override
  String get addOneBillToSeeAnalysis =>
      'Add at least one bill to see your energy analysis';

  @override
  String get efficiencyScore => 'Efficiency Score';

  @override
  String percentEfficient(String percent) {
    return '$percent% efficient';
  }

  @override
  String betterThanArea(String area) {
    return 'Better than $area homes!';
  }

  @override
  String get roomForImprovement => 'Room for improvement in your area';

  @override
  String get consumptionTrend => 'Consumption Trend';

  @override
  String get noData => 'No data';

  @override
  String get peerComparison => 'Peer Comparison';

  @override
  String get yourHome => 'Your Home';

  @override
  String neighborhoodAvg(String neighborhood) {
    return '$neighborhood Avg';
  }

  @override
  String get efficientHome => 'Efficient Home';

  @override
  String belowAverage(String amount) {
    return 'Great! You\'re $amount JOD below average.';
  }

  @override
  String couldSave(String amount) {
    return 'You could save $amount JOD by matching efficient homes.';
  }

  @override
  String get aiAnalyzing => 'AI is analyzing your usage patterns...';

  @override
  String get aiInsights => 'AI Insights';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get couldNotLoadAnalysis => 'Could not load AI analysis';

  @override
  String get retry => 'Retry';

  @override
  String get applianceInsights => 'Appliance Insights';

  @override
  String get addAppliancesHint =>
      'Add your home appliances (with install date) to see what might be driving bill increases.';

  @override
  String estimatesNote(String tariff) {
    return 'Estimates use your latest bill cost/kWh when available (otherwise $tariff JOD/kWh).';
  }

  @override
  String installed(String date) {
    return 'Installed $date';
  }

  @override
  String get addBillTitle => 'Add Bill';

  @override
  String get billHelperText =>
      'Enter your bill amount and meter readings manually. If you do not have readings, fill in the monthly consumption directly.';

  @override
  String get checkInputs => 'Please check your inputs';

  @override
  String get monthDetails => 'Month Details';

  @override
  String get billAmountJod => 'Bill Amount (JOD)';

  @override
  String get previousMeterReading => 'Previous meter reading';

  @override
  String get currentMeterReading => 'Current meter reading';

  @override
  String get consumptionKwh => 'Consumption (kWh)';

  @override
  String get periodStart => 'Period Start';

  @override
  String get periodEnd => 'Period End';

  @override
  String get selectDate => 'Select date';

  @override
  String get saveMonth => 'Save Month';

  @override
  String get savedSuccessfully => 'Saved successfully!';

  @override
  String get enterBillAmount => 'Please enter the bill amount (JOD)';

  @override
  String get enterConsumption => 'Please enter consumption (kWh)';

  @override
  String get selectBillingPeriod => 'Please select billing period dates';

  @override
  String get meterReadingError =>
      'Current meter reading is lower than previous reading.';

  @override
  String get solarYield => 'Solar Yield';

  @override
  String get solarIntroTitle => 'kWh gain based on last year\'s sun';

  @override
  String get solarIntroDesc =>
      'This estimates how much electricity you can generate per m² (and for your selected area) using the previous calendar year\'s sunshine duration from Open‑Meteo archive.';

  @override
  String get noCostsShown => 'No costs or payback estimates are shown.';

  @override
  String locationLabel(String coords) {
    return 'Location: $coords';
  }

  @override
  String locationDefault(String coords) {
    return 'Location: default ($coords)';
  }

  @override
  String archiveYear(String year) {
    return 'Archive year: $year';
  }

  @override
  String get archiveYearLoading => 'Archive year: (loading)';

  @override
  String get installedArea => 'Installed Area';

  @override
  String get loadingSunshineData => 'Loading last year\'s sunshine data...';

  @override
  String get couldNotLoadSolarYield => 'Could not load solar yield';

  @override
  String get estimatedElectricityGain => 'Estimated Electricity Gain';

  @override
  String get perSqmYear => 'Per m² / year';

  @override
  String get totalYear => 'Total / year';

  @override
  String get basedOnSunshine =>
      'Based on previous year sunshine duration (Open‑Meteo archive).';

  @override
  String get monthlyGainTotal => 'Monthly gain (total)';

  @override
  String get solarTip =>
      'Tip: switch to 1 m² to see the per‑m² monthly profile.';

  @override
  String get personalizedTips => 'Personalized Tips';

  @override
  String get refresh => 'Refresh';

  @override
  String get basedOnBillsAppliances =>
      'Based on your home profile, appliances & weather';

  @override
  String get generatingTips => 'Generating tips...';

  @override
  String get noTipsYet =>
      'Loading personalized tips... If this persists, try the refresh button.';

  @override
  String saveApprox(String amount) {
    return 'Save ~$amount JOD/mo';
  }

  @override
  String related(String appliance) {
    return 'Related: $appliance';
  }

  @override
  String get smartAlerts => 'Smart Alerts';

  @override
  String get highUvAlert => 'High UV Alert';

  @override
  String highUvMessage(String uv) {
    return 'UV index of $uv expected. Great day for solar water heating!';
  }

  @override
  String get coldWeatherAlert => 'Cold Weather Alert';

  @override
  String coldWeatherMessage(String temp) {
    return 'Temperature dropping to $temp°C. Consider pre-heating during warmer hours.';
  }

  @override
  String get weatherOptimal => 'Weather Optimal';

  @override
  String get weatherOptimalMessage =>
      'No extreme weather expected. Great time to minimize HVAC usage!';

  @override
  String get addAppliance => 'Add appliance';

  @override
  String get applianceName => 'Name';

  @override
  String get applianceNameHint => 'e.g. Air Conditioner';

  @override
  String get wattageOptional => 'Wattage (optional)';

  @override
  String get wattageHint => 'e.g. 1200';

  @override
  String get hoursDayOptional => 'Hours/day (optional)';

  @override
  String get hoursDayHint => 'e.g. 5';

  @override
  String get quantity => 'Quantity';

  @override
  String get installedDateOptional => 'Installed date (optional)';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get createProfileFirst => 'Create a home profile first.';

  @override
  String get noAppliancesYet =>
      'No appliances yet. Add the major ones (AC, heater, fridge, oven, etc.) to help explain bill increases.';

  @override
  String get deleteBillTitle => 'Delete bill?';

  @override
  String deleteBillContent(String start, String end) {
    return 'This will remove the bill for $start to $end.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get costLow => 'LOW';

  @override
  String get costModerate => 'MODERATE';

  @override
  String get costHigh => 'HIGH';

  @override
  String get trustedMarketplace => 'Trusted Marketplace';

  @override
  String get filterAll => 'All';

  @override
  String get filterSolar => 'Solar';

  @override
  String get filterHVAC => 'HVAC';

  @override
  String get filterInsulation => 'Insulation';

  @override
  String get filterSmartHome => 'Smart Home';

  @override
  String get verified => 'Verified';

  @override
  String get call => 'Call';

  @override
  String get getQuote => 'Get Quote';

  @override
  String contactVendor(String name) {
    return 'Contact $name';
  }

  @override
  String get close => 'Close';

  @override
  String requestQuoteFrom(String name) {
    return 'Request Quote from $name';
  }

  @override
  String get yourName => 'Your Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get briefDescription => 'Brief Description';

  @override
  String get sendRequest => 'Send Request';

  @override
  String get quoteRequestSent =>
      'Quote request sent! They\'ll contact you soon.';

  @override
  String get yourGreenJourney => 'Your Green Journey';

  @override
  String get stageAudit => 'Stage 1: Understanding Your Usage';

  @override
  String get stageOptimize => 'Stage 2: Reducing Waste';

  @override
  String get stageTransition => 'Stage 3: Going Renewable';

  @override
  String get stageAuditShort => '1. Audit';

  @override
  String get stageOptimizeShort => '2. Optimize';

  @override
  String get stageTransitionShort => '3. Transition';

  @override
  String get tipsUnavailable =>
      'Personalized tips are temporarily unavailable.';

  @override
  String get optimizeUsageToday => 'Optimize your energy usage today!';

  @override
  String get connectForTips => 'Connect to get personalized energy tips!';

  @override
  String get saveEnergyToday => 'Save energy today!';

  @override
  String get optimizeBasedOnWeather =>
      'Optimize your energy usage based on the weather!';

  @override
  String get vendorName1 => 'Jordan Solar Solutions';

  @override
  String get vendorDesc1 =>
      'Leading solar panel installer in Jordan with 10+ years experience';

  @override
  String get vendorName2 => 'Green Energy JO';

  @override
  String get vendorDesc2 =>
      'Complete renewable energy solutions for residential and commercial';

  @override
  String get vendorName3 => 'EcoSmart Homes';

  @override
  String get vendorDesc3 =>
      'Smart home automation and energy efficiency specialists';

  @override
  String get vendorName4 => 'Amman HVAC Pro';

  @override
  String get vendorDesc4 =>
      'Efficient air conditioning installation and maintenance';

  @override
  String get vendorName5 => 'ThermoGuard Insulation';

  @override
  String get vendorDesc5 =>
      'Professional home insulation services for maximum efficiency';

  @override
  String get locationAmman => 'Amman';

  @override
  String get locationIrbid => 'Irbid';

  @override
  String get locationZarqa => 'Zarqa';

  @override
  String get serviceSolarPanels => 'Solar Panels';

  @override
  String get serviceBatteryStorage => 'Battery Storage';

  @override
  String get serviceMaintenance => 'Maintenance';

  @override
  String get serviceWindTurbines => 'Wind Turbines';

  @override
  String get serviceHybridSystems => 'Hybrid Systems';

  @override
  String get serviceSmartThermostats => 'Smart Thermostats';

  @override
  String get serviceLedLighting => 'LED Lighting';

  @override
  String get serviceHomeAutomation => 'Home Automation';

  @override
  String get serviceAcInstallation => 'AC Installation';

  @override
  String get serviceAcMaintenance => 'AC Maintenance';

  @override
  String get serviceHeatPumps => 'Heat Pumps';

  @override
  String get serviceWallInsulation => 'Wall Insulation';

  @override
  String get serviceRoofInsulation => 'Roof Insulation';

  @override
  String get serviceWindowSealing => 'Window Sealing';

  @override
  String get fallbackTip1Title => 'Switch off standby appliances';

  @override
  String get fallbackTip1Desc =>
      'Devices in standby mode can account for up to 10% of your electricity bill. Unplug chargers, TVs, and set-top boxes when not in use.';

  @override
  String get fallbackTip2Title => 'Use natural ventilation in mild weather';

  @override
  String get fallbackTip2Desc =>
      'Open windows in the morning and evening when temperatures are below 28 °C instead of running the AC. A cross-breeze is free!';

  @override
  String get fallbackTip3Title => 'Set AC to 24 °C instead of lower';

  @override
  String get fallbackTip3Desc =>
      'Every degree below 24 °C increases AC energy consumption by ~6-8%. Use a fan alongside for better air circulation.';

  @override
  String get fallbackTip4Title => 'Run washing machine with full loads only';

  @override
  String get fallbackTip4Desc =>
      'Half-loads waste water and energy. Wait until you have a full load.';

  @override
  String get fallbackTip5Title => 'Replace old incandescent bulbs with LED';

  @override
  String get fallbackTip5Desc =>
      'LEDs use ~80% less electricity and last 25× longer. Prioritise rooms that are lit the most hours per day.';
}
