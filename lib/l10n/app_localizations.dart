import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'EcoTaqa'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'My Energy Partner'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get navAnalysis;

  /// No description provided for @navOptimize.
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get navOptimize;

  /// No description provided for @navSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get navSolar;

  /// No description provided for @navAppliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get navAppliances;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add Bill'**
  String get addBill;

  /// No description provided for @billDeleted.
  ///
  /// In en, this message translates to:
  /// **'Bill deleted'**
  String get billDeleted;

  /// No description provided for @bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// No description provided for @billsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String billsCount(int count);

  /// No description provided for @billsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} bills'**
  String billsCountLabel(int count);

  /// No description provided for @noBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get noBillsYet;

  /// No description provided for @noBillsYetLong.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get noBillsYetLong;

  /// No description provided for @addFirstBillHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first NEPCO bill to start your energy journey'**
  String get addFirstBillHint;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning ☀️'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon 🌤️'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening 🌙'**
  String get goodEvening;

  /// No description provided for @welcomeDashboard.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your energy dashboard'**
  String get welcomeDashboard;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @quickActionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to what you want to do next.'**
  String get quickActionsSubtitle;

  /// No description provided for @addBillAction.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get addBillAction;

  /// No description provided for @analysisAction.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysisAction;

  /// No description provided for @optimizeAction.
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get optimizeAction;

  /// No description provided for @solarAction.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get solarAction;

  /// No description provided for @avgUsage.
  ///
  /// In en, this message translates to:
  /// **'Avg. Usage'**
  String get avgUsage;

  /// No description provided for @avgCost.
  ///
  /// In en, this message translates to:
  /// **'Avg. Cost'**
  String get avgCost;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @smartTip.
  ///
  /// In en, this message translates to:
  /// **'Smart Tip'**
  String get smartTip;

  /// No description provided for @loadingSmartTip.
  ///
  /// In en, this message translates to:
  /// **'Loading smart tip...'**
  String get loadingSmartTip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About EcoTaqa'**
  String get aboutApp;

  /// No description provided for @appliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get appliances;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to EcoTaqa'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal energy partner for a greener, more efficient Jordan'**
  String get welcomeSubtitle;

  /// No description provided for @featureAddBills.
  ///
  /// In en, this message translates to:
  /// **'Add & analyze your bills'**
  String get featureAddBills;

  /// No description provided for @featureSavingsTips.
  ///
  /// In en, this message translates to:
  /// **'Get personalized savings tips'**
  String get featureSavingsTips;

  /// No description provided for @featureSolarPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan your solar transition'**
  String get featureSolarPlan;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @tellUsAboutHome.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your home'**
  String get tellUsAboutHome;

  /// No description provided for @homeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This helps us provide accurate energy analysis and peer comparisons.'**
  String get homeProfileSubtitle;

  /// No description provided for @homeName.
  ///
  /// In en, this message translates to:
  /// **'Home Name'**
  String get homeName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @numberOfResidents.
  ///
  /// In en, this message translates to:
  /// **'Number of residents'**
  String get numberOfResidents;

  /// No description provided for @appliancesLabel.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get appliancesLabel;

  /// No description provided for @airConditioning.
  ///
  /// In en, this message translates to:
  /// **'Air Conditioning'**
  String get airConditioning;

  /// No description provided for @electricHeater.
  ///
  /// In en, this message translates to:
  /// **'Electric Heater'**
  String get electricHeater;

  /// No description provided for @solarWaterHeater.
  ///
  /// In en, this message translates to:
  /// **'Solar Water Heater'**
  String get solarWaterHeater;

  /// No description provided for @youreAllSet.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get youreAllSet;

  /// No description provided for @startGreenJourney.
  ///
  /// In en, this message translates to:
  /// **'Start your green journey by adding your first electricity bill'**
  String get startGreenJourney;

  /// No description provided for @audit.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get audit;

  /// No description provided for @optimize.
  ///
  /// In en, this message translates to:
  /// **'Optimize'**
  String get optimize;

  /// No description provided for @transition.
  ///
  /// In en, this message translates to:
  /// **'Transition'**
  String get transition;

  /// No description provided for @energyAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Energy Analysis'**
  String get energyAnalysis;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No Data Yet'**
  String get noDataYet;

  /// No description provided for @addOneBillToSeeAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Add at least one bill to see your energy analysis'**
  String get addOneBillToSeeAnalysis;

  /// No description provided for @efficiencyScore.
  ///
  /// In en, this message translates to:
  /// **'Efficiency Score'**
  String get efficiencyScore;

  /// No description provided for @percentEfficient.
  ///
  /// In en, this message translates to:
  /// **'{percent}% efficient'**
  String percentEfficient(String percent);

  /// No description provided for @betterThanArea.
  ///
  /// In en, this message translates to:
  /// **'Better than {area} homes!'**
  String betterThanArea(String area);

  /// No description provided for @roomForImprovement.
  ///
  /// In en, this message translates to:
  /// **'Room for improvement in your area'**
  String get roomForImprovement;

  /// No description provided for @consumptionTrend.
  ///
  /// In en, this message translates to:
  /// **'Consumption Trend'**
  String get consumptionTrend;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @peerComparison.
  ///
  /// In en, this message translates to:
  /// **'Peer Comparison'**
  String get peerComparison;

  /// No description provided for @yourHome.
  ///
  /// In en, this message translates to:
  /// **'Your Home'**
  String get yourHome;

  /// No description provided for @neighborhoodAvg.
  ///
  /// In en, this message translates to:
  /// **'{neighborhood} Avg'**
  String neighborhoodAvg(String neighborhood);

  /// No description provided for @efficientHome.
  ///
  /// In en, this message translates to:
  /// **'Efficient Home'**
  String get efficientHome;

  /// No description provided for @belowAverage.
  ///
  /// In en, this message translates to:
  /// **'Great! You\'re {amount} JOD below average.'**
  String belowAverage(String amount);

  /// No description provided for @couldSave.
  ///
  /// In en, this message translates to:
  /// **'You could save {amount} JOD by matching efficient homes.'**
  String couldSave(String amount);

  /// No description provided for @aiAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'AI is analyzing your usage patterns...'**
  String get aiAnalyzing;

  /// No description provided for @aiInsights.
  ///
  /// In en, this message translates to:
  /// **'AI Insights'**
  String get aiInsights;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @couldNotLoadAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Could not load AI analysis'**
  String get couldNotLoadAnalysis;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @applianceInsights.
  ///
  /// In en, this message translates to:
  /// **'Appliance Insights'**
  String get applianceInsights;

  /// No description provided for @addAppliancesHint.
  ///
  /// In en, this message translates to:
  /// **'Add your home appliances (with install date) to see what might be driving bill increases.'**
  String get addAppliancesHint;

  /// No description provided for @estimatesNote.
  ///
  /// In en, this message translates to:
  /// **'Estimates use your latest bill cost/kWh when available (otherwise {tariff} JOD/kWh).'**
  String estimatesNote(String tariff);

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed {date}'**
  String installed(String date);

  /// No description provided for @addBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Bill'**
  String get addBillTitle;

  /// No description provided for @billHelperText.
  ///
  /// In en, this message translates to:
  /// **'Enter your bill amount and meter readings manually. If you do not have readings, fill in the monthly consumption directly.'**
  String get billHelperText;

  /// No description provided for @checkInputs.
  ///
  /// In en, this message translates to:
  /// **'Please check your inputs'**
  String get checkInputs;

  /// No description provided for @monthDetails.
  ///
  /// In en, this message translates to:
  /// **'Month Details'**
  String get monthDetails;

  /// No description provided for @billAmountJod.
  ///
  /// In en, this message translates to:
  /// **'Bill Amount (JOD)'**
  String get billAmountJod;

  /// No description provided for @previousMeterReading.
  ///
  /// In en, this message translates to:
  /// **'Previous meter reading'**
  String get previousMeterReading;

  /// No description provided for @currentMeterReading.
  ///
  /// In en, this message translates to:
  /// **'Current meter reading'**
  String get currentMeterReading;

  /// No description provided for @consumptionKwh.
  ///
  /// In en, this message translates to:
  /// **'Consumption (kWh)'**
  String get consumptionKwh;

  /// No description provided for @periodStart.
  ///
  /// In en, this message translates to:
  /// **'Period Start'**
  String get periodStart;

  /// No description provided for @periodEnd.
  ///
  /// In en, this message translates to:
  /// **'Period End'**
  String get periodEnd;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @saveMonth.
  ///
  /// In en, this message translates to:
  /// **'Save Month'**
  String get saveMonth;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully!'**
  String get savedSuccessfully;

  /// No description provided for @enterBillAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter the bill amount (JOD)'**
  String get enterBillAmount;

  /// No description provided for @enterConsumption.
  ///
  /// In en, this message translates to:
  /// **'Please enter consumption (kWh)'**
  String get enterConsumption;

  /// No description provided for @selectBillingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Please select billing period dates'**
  String get selectBillingPeriod;

  /// No description provided for @meterReadingError.
  ///
  /// In en, this message translates to:
  /// **'Current meter reading is lower than previous reading.'**
  String get meterReadingError;

  /// No description provided for @solarYield.
  ///
  /// In en, this message translates to:
  /// **'Solar Yield'**
  String get solarYield;

  /// No description provided for @solarIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'kWh gain based on last year\'s sun'**
  String get solarIntroTitle;

  /// No description provided for @solarIntroDesc.
  ///
  /// In en, this message translates to:
  /// **'This estimates how much electricity you can generate per m² (and for your selected area) using the previous calendar year\'s sunshine duration from Open‑Meteo archive.'**
  String get solarIntroDesc;

  /// No description provided for @noCostsShown.
  ///
  /// In en, this message translates to:
  /// **'No costs or payback estimates are shown.'**
  String get noCostsShown;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location: {coords}'**
  String locationLabel(String coords);

  /// No description provided for @locationDefault.
  ///
  /// In en, this message translates to:
  /// **'Location: default ({coords})'**
  String locationDefault(String coords);

  /// No description provided for @archiveYear.
  ///
  /// In en, this message translates to:
  /// **'Archive year: {year}'**
  String archiveYear(String year);

  /// No description provided for @archiveYearLoading.
  ///
  /// In en, this message translates to:
  /// **'Archive year: (loading)'**
  String get archiveYearLoading;

  /// No description provided for @installedArea.
  ///
  /// In en, this message translates to:
  /// **'Installed Area'**
  String get installedArea;

  /// No description provided for @loadingSunshineData.
  ///
  /// In en, this message translates to:
  /// **'Loading last year\'s sunshine data...'**
  String get loadingSunshineData;

  /// No description provided for @couldNotLoadSolarYield.
  ///
  /// In en, this message translates to:
  /// **'Could not load solar yield'**
  String get couldNotLoadSolarYield;

  /// No description provided for @estimatedElectricityGain.
  ///
  /// In en, this message translates to:
  /// **'Estimated Electricity Gain'**
  String get estimatedElectricityGain;

  /// No description provided for @perSqmYear.
  ///
  /// In en, this message translates to:
  /// **'Per m² / year'**
  String get perSqmYear;

  /// No description provided for @totalYear.
  ///
  /// In en, this message translates to:
  /// **'Total / year'**
  String get totalYear;

  /// No description provided for @basedOnSunshine.
  ///
  /// In en, this message translates to:
  /// **'Based on previous year sunshine duration (Open‑Meteo archive).'**
  String get basedOnSunshine;

  /// No description provided for @monthlyGainTotal.
  ///
  /// In en, this message translates to:
  /// **'Monthly gain (total)'**
  String get monthlyGainTotal;

  /// No description provided for @solarTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: switch to 1 m² to see the per‑m² monthly profile.'**
  String get solarTip;

  /// No description provided for @personalizedTips.
  ///
  /// In en, this message translates to:
  /// **'Personalized Tips'**
  String get personalizedTips;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @basedOnBillsAppliances.
  ///
  /// In en, this message translates to:
  /// **'Based on your home profile, appliances & weather'**
  String get basedOnBillsAppliances;

  /// No description provided for @generatingTips.
  ///
  /// In en, this message translates to:
  /// **'Generating tips...'**
  String get generatingTips;

  /// No description provided for @noTipsYet.
  ///
  /// In en, this message translates to:
  /// **'Loading personalized tips... If this persists, try the refresh button.'**
  String get noTipsYet;

  /// No description provided for @saveApprox.
  ///
  /// In en, this message translates to:
  /// **'Save ~{amount} JOD/mo'**
  String saveApprox(String amount);

  /// No description provided for @related.
  ///
  /// In en, this message translates to:
  /// **'Related: {appliance}'**
  String related(String appliance);

  /// No description provided for @smartAlerts.
  ///
  /// In en, this message translates to:
  /// **'Smart Alerts'**
  String get smartAlerts;

  /// No description provided for @highUvAlert.
  ///
  /// In en, this message translates to:
  /// **'High UV Alert'**
  String get highUvAlert;

  /// No description provided for @highUvMessage.
  ///
  /// In en, this message translates to:
  /// **'UV index of {uv} expected. Great day for solar water heating!'**
  String highUvMessage(String uv);

  /// No description provided for @coldWeatherAlert.
  ///
  /// In en, this message translates to:
  /// **'Cold Weather Alert'**
  String get coldWeatherAlert;

  /// No description provided for @coldWeatherMessage.
  ///
  /// In en, this message translates to:
  /// **'Temperature dropping to {temp}°C. Consider pre-heating during warmer hours.'**
  String coldWeatherMessage(String temp);

  /// No description provided for @weatherOptimal.
  ///
  /// In en, this message translates to:
  /// **'Weather Optimal'**
  String get weatherOptimal;

  /// No description provided for @weatherOptimalMessage.
  ///
  /// In en, this message translates to:
  /// **'No extreme weather expected. Great time to minimize HVAC usage!'**
  String get weatherOptimalMessage;

  /// No description provided for @addAppliance.
  ///
  /// In en, this message translates to:
  /// **'Add appliance'**
  String get addAppliance;

  /// No description provided for @applianceName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get applianceName;

  /// No description provided for @applianceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Air Conditioner'**
  String get applianceNameHint;

  /// No description provided for @wattageOptional.
  ///
  /// In en, this message translates to:
  /// **'Wattage (optional)'**
  String get wattageOptional;

  /// No description provided for @wattageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1200'**
  String get wattageHint;

  /// No description provided for @hoursDayOptional.
  ///
  /// In en, this message translates to:
  /// **'Hours/day (optional)'**
  String get hoursDayOptional;

  /// No description provided for @hoursDayHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5'**
  String get hoursDayHint;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @installedDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Installed date (optional)'**
  String get installedDateOptional;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @createProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a home profile first.'**
  String get createProfileFirst;

  /// No description provided for @noAppliancesYet.
  ///
  /// In en, this message translates to:
  /// **'No appliances yet. Add the major ones (AC, heater, fridge, oven, etc.) to help explain bill increases.'**
  String get noAppliancesYet;

  /// No description provided for @deleteBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete bill?'**
  String get deleteBillTitle;

  /// No description provided for @deleteBillContent.
  ///
  /// In en, this message translates to:
  /// **'This will remove the bill for {start} to {end}.'**
  String deleteBillContent(String start, String end);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @costLow.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get costLow;

  /// No description provided for @costModerate.
  ///
  /// In en, this message translates to:
  /// **'MODERATE'**
  String get costModerate;

  /// No description provided for @costHigh.
  ///
  /// In en, this message translates to:
  /// **'HIGH'**
  String get costHigh;

  /// No description provided for @trustedMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Trusted Marketplace'**
  String get trustedMarketplace;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get filterSolar;

  /// No description provided for @filterHVAC.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get filterHVAC;

  /// No description provided for @filterInsulation.
  ///
  /// In en, this message translates to:
  /// **'Insulation'**
  String get filterInsulation;

  /// No description provided for @filterSmartHome.
  ///
  /// In en, this message translates to:
  /// **'Smart Home'**
  String get filterSmartHome;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @getQuote.
  ///
  /// In en, this message translates to:
  /// **'Get Quote'**
  String get getQuote;

  /// No description provided for @contactVendor.
  ///
  /// In en, this message translates to:
  /// **'Contact {name}'**
  String contactVendor(String name);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @requestQuoteFrom.
  ///
  /// In en, this message translates to:
  /// **'Request Quote from {name}'**
  String requestQuoteFrom(String name);

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @briefDescription.
  ///
  /// In en, this message translates to:
  /// **'Brief Description'**
  String get briefDescription;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @quoteRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Quote request sent! They\'ll contact you soon.'**
  String get quoteRequestSent;

  /// No description provided for @yourGreenJourney.
  ///
  /// In en, this message translates to:
  /// **'Your Green Journey'**
  String get yourGreenJourney;

  /// No description provided for @stageAudit.
  ///
  /// In en, this message translates to:
  /// **'Stage 1: Understanding Your Usage'**
  String get stageAudit;

  /// No description provided for @stageOptimize.
  ///
  /// In en, this message translates to:
  /// **'Stage 2: Reducing Waste'**
  String get stageOptimize;

  /// No description provided for @stageTransition.
  ///
  /// In en, this message translates to:
  /// **'Stage 3: Going Renewable'**
  String get stageTransition;

  /// No description provided for @stageAuditShort.
  ///
  /// In en, this message translates to:
  /// **'1. Audit'**
  String get stageAuditShort;

  /// No description provided for @stageOptimizeShort.
  ///
  /// In en, this message translates to:
  /// **'2. Optimize'**
  String get stageOptimizeShort;

  /// No description provided for @stageTransitionShort.
  ///
  /// In en, this message translates to:
  /// **'3. Transition'**
  String get stageTransitionShort;

  /// No description provided for @tipsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Personalized tips are temporarily unavailable.'**
  String get tipsUnavailable;

  /// No description provided for @optimizeUsageToday.
  ///
  /// In en, this message translates to:
  /// **'Optimize your energy usage today!'**
  String get optimizeUsageToday;

  /// No description provided for @connectForTips.
  ///
  /// In en, this message translates to:
  /// **'Connect to get personalized energy tips!'**
  String get connectForTips;

  /// No description provided for @saveEnergyToday.
  ///
  /// In en, this message translates to:
  /// **'Save energy today!'**
  String get saveEnergyToday;

  /// No description provided for @optimizeBasedOnWeather.
  ///
  /// In en, this message translates to:
  /// **'Optimize your energy usage based on the weather!'**
  String get optimizeBasedOnWeather;

  /// No description provided for @vendorName1.
  ///
  /// In en, this message translates to:
  /// **'Jordan Solar Solutions'**
  String get vendorName1;

  /// No description provided for @vendorDesc1.
  ///
  /// In en, this message translates to:
  /// **'Leading solar panel installer in Jordan with 10+ years experience'**
  String get vendorDesc1;

  /// No description provided for @vendorName2.
  ///
  /// In en, this message translates to:
  /// **'Green Energy JO'**
  String get vendorName2;

  /// No description provided for @vendorDesc2.
  ///
  /// In en, this message translates to:
  /// **'Complete renewable energy solutions for residential and commercial'**
  String get vendorDesc2;

  /// No description provided for @vendorName3.
  ///
  /// In en, this message translates to:
  /// **'EcoSmart Homes'**
  String get vendorName3;

  /// No description provided for @vendorDesc3.
  ///
  /// In en, this message translates to:
  /// **'Smart home automation and energy efficiency specialists'**
  String get vendorDesc3;

  /// No description provided for @vendorName4.
  ///
  /// In en, this message translates to:
  /// **'Amman HVAC Pro'**
  String get vendorName4;

  /// No description provided for @vendorDesc4.
  ///
  /// In en, this message translates to:
  /// **'Efficient air conditioning installation and maintenance'**
  String get vendorDesc4;

  /// No description provided for @vendorName5.
  ///
  /// In en, this message translates to:
  /// **'ThermoGuard Insulation'**
  String get vendorName5;

  /// No description provided for @vendorDesc5.
  ///
  /// In en, this message translates to:
  /// **'Professional home insulation services for maximum efficiency'**
  String get vendorDesc5;

  /// No description provided for @locationAmman.
  ///
  /// In en, this message translates to:
  /// **'Amman'**
  String get locationAmman;

  /// No description provided for @locationIrbid.
  ///
  /// In en, this message translates to:
  /// **'Irbid'**
  String get locationIrbid;

  /// No description provided for @locationZarqa.
  ///
  /// In en, this message translates to:
  /// **'Zarqa'**
  String get locationZarqa;

  /// No description provided for @serviceSolarPanels.
  ///
  /// In en, this message translates to:
  /// **'Solar Panels'**
  String get serviceSolarPanels;

  /// No description provided for @serviceBatteryStorage.
  ///
  /// In en, this message translates to:
  /// **'Battery Storage'**
  String get serviceBatteryStorage;

  /// No description provided for @serviceMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get serviceMaintenance;

  /// No description provided for @serviceWindTurbines.
  ///
  /// In en, this message translates to:
  /// **'Wind Turbines'**
  String get serviceWindTurbines;

  /// No description provided for @serviceHybridSystems.
  ///
  /// In en, this message translates to:
  /// **'Hybrid Systems'**
  String get serviceHybridSystems;

  /// No description provided for @serviceSmartThermostats.
  ///
  /// In en, this message translates to:
  /// **'Smart Thermostats'**
  String get serviceSmartThermostats;

  /// No description provided for @serviceLedLighting.
  ///
  /// In en, this message translates to:
  /// **'LED Lighting'**
  String get serviceLedLighting;

  /// No description provided for @serviceHomeAutomation.
  ///
  /// In en, this message translates to:
  /// **'Home Automation'**
  String get serviceHomeAutomation;

  /// No description provided for @serviceAcInstallation.
  ///
  /// In en, this message translates to:
  /// **'AC Installation'**
  String get serviceAcInstallation;

  /// No description provided for @serviceAcMaintenance.
  ///
  /// In en, this message translates to:
  /// **'AC Maintenance'**
  String get serviceAcMaintenance;

  /// No description provided for @serviceHeatPumps.
  ///
  /// In en, this message translates to:
  /// **'Heat Pumps'**
  String get serviceHeatPumps;

  /// No description provided for @serviceWallInsulation.
  ///
  /// In en, this message translates to:
  /// **'Wall Insulation'**
  String get serviceWallInsulation;

  /// No description provided for @serviceRoofInsulation.
  ///
  /// In en, this message translates to:
  /// **'Roof Insulation'**
  String get serviceRoofInsulation;

  /// No description provided for @serviceWindowSealing.
  ///
  /// In en, this message translates to:
  /// **'Window Sealing'**
  String get serviceWindowSealing;

  /// No description provided for @fallbackTip1Title.
  ///
  /// In en, this message translates to:
  /// **'Switch off standby appliances'**
  String get fallbackTip1Title;

  /// No description provided for @fallbackTip1Desc.
  ///
  /// In en, this message translates to:
  /// **'Devices in standby mode can account for up to 10% of your electricity bill. Unplug chargers, TVs, and set-top boxes when not in use.'**
  String get fallbackTip1Desc;

  /// No description provided for @fallbackTip2Title.
  ///
  /// In en, this message translates to:
  /// **'Use natural ventilation in mild weather'**
  String get fallbackTip2Title;

  /// No description provided for @fallbackTip2Desc.
  ///
  /// In en, this message translates to:
  /// **'Open windows in the morning and evening when temperatures are below 28 °C instead of running the AC. A cross-breeze is free!'**
  String get fallbackTip2Desc;

  /// No description provided for @fallbackTip3Title.
  ///
  /// In en, this message translates to:
  /// **'Set AC to 24 °C instead of lower'**
  String get fallbackTip3Title;

  /// No description provided for @fallbackTip3Desc.
  ///
  /// In en, this message translates to:
  /// **'Every degree below 24 °C increases AC energy consumption by ~6-8%. Use a fan alongside for better air circulation.'**
  String get fallbackTip3Desc;

  /// No description provided for @fallbackTip4Title.
  ///
  /// In en, this message translates to:
  /// **'Run washing machine with full loads only'**
  String get fallbackTip4Title;

  /// No description provided for @fallbackTip4Desc.
  ///
  /// In en, this message translates to:
  /// **'Half-loads waste water and energy. Wait until you have a full load.'**
  String get fallbackTip4Desc;

  /// No description provided for @fallbackTip5Title.
  ///
  /// In en, this message translates to:
  /// **'Replace old incandescent bulbs with LED'**
  String get fallbackTip5Title;

  /// No description provided for @fallbackTip5Desc.
  ///
  /// In en, this message translates to:
  /// **'LEDs use ~80% less electricity and last 25× longer. Prioritise rooms that are lit the most hours per day.'**
  String get fallbackTip5Desc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
