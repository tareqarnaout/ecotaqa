// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'إيكو طاقة';

  @override
  String get appTagline => 'شريك الطاقة الخاص بي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAnalysis => 'التحليل';

  @override
  String get navOptimize => 'تحسين';

  @override
  String get navSolar => 'الطاقة الشمسية';

  @override
  String get navAppliances => 'الأجهزة';

  @override
  String get addBill => 'إضافة فاتورة';

  @override
  String get billDeleted => 'تم حذف الفاتورة';

  @override
  String get bills => 'الفواتير';

  @override
  String billsCount(int count) {
    return '$count إجمالي';
  }

  @override
  String billsCountLabel(int count) {
    return '$count فواتير';
  }

  @override
  String get noBillsYet => 'لا توجد فواتير بعد';

  @override
  String get noBillsYetLong => 'لا توجد فواتير بعد';

  @override
  String get addFirstBillHint =>
      'أضف أول فاتورة كهرباء (NEPCO) لبدء رحلة الطاقة';

  @override
  String get goodMorning => 'صباح الخير ☀️';

  @override
  String get goodAfternoon => 'مساء الخير 🌤️';

  @override
  String get goodEvening => 'مساء الخير 🌙';

  @override
  String get welcomeDashboard => 'مرحبًا بك في لوحة التحكم بالطاقة';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get quickActionsSubtitle => 'انتقل إلى ما تريد فعله.';

  @override
  String get addBillAction => 'إضافة فاتورة';

  @override
  String get analysisAction => 'التحليل';

  @override
  String get optimizeAction => 'تحسين';

  @override
  String get solarAction => 'شمسي';

  @override
  String get avgUsage => 'متوسط الاستهلاك';

  @override
  String get avgCost => 'متوسط التكلفة';

  @override
  String get perMonth => 'شهريًا';

  @override
  String get smartTip => 'نصيحة ذكية';

  @override
  String get loadingSmartTip => 'جاري تحميل النصيحة الذكية...';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get aboutApp => 'عن إيكو طاقة';

  @override
  String get appliances => 'الأجهزة';

  @override
  String get welcomeTitle => 'مرحبًا بك في إيكو طاقة';

  @override
  String get welcomeSubtitle =>
      'شريكك الشخصي للطاقة من أجل أردن أكثر اخضرارًا وكفاءة';

  @override
  String get featureAddBills => 'أضف وحلّل فواتيرك';

  @override
  String get featureSavingsTips => 'احصل على نصائح توفير مخصصة';

  @override
  String get featureSolarPlan => 'خطّط للتحول إلى الطاقة الشمسية';

  @override
  String get back => 'رجوع';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get tellUsAboutHome => 'أخبرنا عن منزلك';

  @override
  String get homeProfileSubtitle =>
      'يساعدنا هذا في تقديم تحليل دقيق للطاقة ومقارنات مع الجيران.';

  @override
  String get homeName => 'اسم المنزل';

  @override
  String get location => 'الموقع';

  @override
  String get numberOfResidents => 'عدد السكان';

  @override
  String get appliancesLabel => 'الأجهزة الكهربائية';

  @override
  String get airConditioning => 'مكيف الهواء';

  @override
  String get electricHeater => 'سخان كهربائي';

  @override
  String get solarWaterHeater => 'سخان مياه شمسي';

  @override
  String get youreAllSet => 'أنت جاهز!';

  @override
  String get startGreenJourney => 'ابدأ رحلتك الخضراء بإضافة أول فاتورة كهرباء';

  @override
  String get audit => 'تدقيق';

  @override
  String get optimize => 'تحسين';

  @override
  String get transition => 'انتقال';

  @override
  String get energyAnalysis => 'تحليل الطاقة';

  @override
  String get noDataYet => 'لا توجد بيانات بعد';

  @override
  String get addOneBillToSeeAnalysis =>
      'أضف فاتورة واحدة على الأقل لرؤية تحليل الطاقة';

  @override
  String get efficiencyScore => 'درجة الكفاءة';

  @override
  String percentEfficient(String percent) {
    return 'كفاءة $percent%';
  }

  @override
  String betterThanArea(String area) {
    return 'أفضل من منازل $area!';
  }

  @override
  String get roomForImprovement => 'هناك مجال للتحسين في منطقتك';

  @override
  String get consumptionTrend => 'اتجاه الاستهلاك';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get peerComparison => 'مقارنة مع الجيران';

  @override
  String get yourHome => 'منزلك';

  @override
  String neighborhoodAvg(String neighborhood) {
    return 'متوسط $neighborhood';
  }

  @override
  String get efficientHome => 'منزل كفؤ';

  @override
  String belowAverage(String amount) {
    return 'ممتاز! أنت أقل بـ $amount دينار من المتوسط.';
  }

  @override
  String couldSave(String amount) {
    return 'يمكنك توفير $amount دينار بمطابقة المنازل الكفوءة.';
  }

  @override
  String get aiAnalyzing => 'الذكاء الاصطناعي يحلل أنماط استخدامك...';

  @override
  String get aiInsights => 'رؤى الذكاء الاصطناعي';

  @override
  String get recommendations => 'التوصيات';

  @override
  String get couldNotLoadAnalysis => 'تعذر تحميل تحليل الذكاء الاصطناعي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get applianceInsights => 'رؤى الأجهزة';

  @override
  String get addAppliancesHint =>
      'أضف أجهزتك المنزلية (مع تاريخ التركيب) لمعرفة ما يسبب زيادة الفواتير.';

  @override
  String estimatesNote(String tariff) {
    return 'تستخدم التقديرات أحدث تكلفة/كيلوواط ساعة من فاتورتك (وإلا $tariff دينار/كيلوواط ساعة).';
  }

  @override
  String installed(String date) {
    return 'مُركّب $date';
  }

  @override
  String get addBillTitle => 'إضافة فاتورة';

  @override
  String get billHelperText =>
      'أدخل مبلغ الفاتورة وقراءات العداد يدويًا. إذا لم تكن لديك القراءات، أدخل الاستهلاك الشهري مباشرة.';

  @override
  String get checkInputs => 'يرجى التحقق من المدخلات';

  @override
  String get monthDetails => 'تفاصيل الشهر';

  @override
  String get billAmountJod => 'مبلغ الفاتورة (دينار)';

  @override
  String get previousMeterReading => 'قراءة العداد السابقة';

  @override
  String get currentMeterReading => 'قراءة العداد الحالية';

  @override
  String get consumptionKwh => 'الاستهلاك (كيلوواط ساعة)';

  @override
  String get periodStart => 'بداية الفترة';

  @override
  String get periodEnd => 'نهاية الفترة';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get saveMonth => 'حفظ الشهر';

  @override
  String get savedSuccessfully => 'تم الحفظ بنجاح!';

  @override
  String get enterBillAmount => 'يرجى إدخال مبلغ الفاتورة (دينار)';

  @override
  String get enterConsumption => 'يرجى إدخال الاستهلاك (كيلوواط ساعة)';

  @override
  String get selectBillingPeriod => 'يرجى اختيار تواريخ فترة الفاتورة';

  @override
  String get meterReadingError =>
      'قراءة العداد الحالية أقل من القراءة السابقة.';

  @override
  String get solarYield => 'إنتاج الطاقة الشمسية';

  @override
  String get solarIntroTitle => 'مكاسب كيلوواط ساعة بناءً على شمس العام الماضي';

  @override
  String get solarIntroDesc =>
      'يُقدّر هذا مقدار الكهرباء التي يمكنك توليدها لكل م² (وللمساحة المحددة) باستخدام بيانات ساعات أشعة الشمس من أرشيف Open-Meteo.';

  @override
  String get noCostsShown => 'لا تُعرض تكاليف أو تقديرات العائد.';

  @override
  String locationLabel(String coords) {
    return 'الموقع: $coords';
  }

  @override
  String locationDefault(String coords) {
    return 'الموقع: افتراضي ($coords)';
  }

  @override
  String archiveYear(String year) {
    return 'سنة الأرشيف: $year';
  }

  @override
  String get archiveYearLoading => 'سنة الأرشيف: (جاري التحميل)';

  @override
  String get installedArea => 'المساحة المُركّبة';

  @override
  String get loadingSunshineData =>
      'جاري تحميل بيانات أشعة الشمس للعام الماضي...';

  @override
  String get couldNotLoadSolarYield => 'تعذر تحميل إنتاج الطاقة الشمسية';

  @override
  String get estimatedElectricityGain => 'مكاسب الكهرباء المُقدّرة';

  @override
  String get perSqmYear => 'لكل م² / سنة';

  @override
  String get totalYear => 'الإجمالي / سنة';

  @override
  String get basedOnSunshine =>
      'بناءً على مدة سطوع الشمس للعام الماضي (أرشيف Open-Meteo).';

  @override
  String get monthlyGainTotal => 'المكاسب الشهرية (إجمالي)';

  @override
  String get solarTip => 'نصيحة: اختر 1 م² لرؤية الملف الشهري لكل م².';

  @override
  String get personalizedTips => 'نصائح مخصصة';

  @override
  String get refresh => 'تحديث';

  @override
  String get basedOnBillsAppliances => 'بناءً على ملف منزلك وأجهزتك والطقس';

  @override
  String get generatingTips => 'جاري إنشاء النصائح...';

  @override
  String get noTipsYet =>
      'جاري تحميل النصائح المخصصة... إذا استمر ذلك، جرّب زر التحديث.';

  @override
  String saveApprox(String amount) {
    return 'وفّر ~$amount دينار/شهر';
  }

  @override
  String related(String appliance) {
    return 'متعلق بـ: $appliance';
  }

  @override
  String get smartAlerts => 'تنبيهات ذكية';

  @override
  String get highUvAlert => 'تنبيه أشعة فوق بنفسجية عالية';

  @override
  String highUvMessage(String uv) {
    return 'مؤشر الأشعة فوق البنفسجية $uv متوقع. يوم رائع لتسخين المياه بالطاقة الشمسية!';
  }

  @override
  String get coldWeatherAlert => 'تنبيه طقس بارد';

  @override
  String coldWeatherMessage(String temp) {
    return 'درجة الحرارة تنخفض إلى $temp درجة مئوية. فكّر في التدفئة المسبقة خلال الساعات الأدفأ.';
  }

  @override
  String get weatherOptimal => 'طقس مثالي';

  @override
  String get weatherOptimalMessage =>
      'لا يُتوقع طقس متطرف. وقت رائع لتقليل استخدام التدفئة والتبريد!';

  @override
  String get addAppliance => 'إضافة جهاز';

  @override
  String get applianceName => 'الاسم';

  @override
  String get applianceNameHint => 'مثال: مكيف هواء';

  @override
  String get wattageOptional => 'القدرة بالواط (اختياري)';

  @override
  String get wattageHint => 'مثال: 1200';

  @override
  String get hoursDayOptional => 'ساعات/يوم (اختياري)';

  @override
  String get hoursDayHint => 'مثال: 5';

  @override
  String get quantity => 'الكمية';

  @override
  String get installedDateOptional => 'تاريخ التركيب (اختياري)';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get createProfileFirst => 'أنشئ ملف منزل أولاً.';

  @override
  String get noAppliancesYet =>
      'لا توجد أجهزة بعد. أضف الأجهزة الرئيسية (مكيف، سخان، ثلاجة، فرن، إلخ) للمساعدة في تفسير زيادات الفواتير.';

  @override
  String get deleteBillTitle => 'حذف الفاتورة؟';

  @override
  String deleteBillContent(String start, String end) {
    return 'سيؤدي هذا إلى إزالة الفاتورة من $start إلى $end.';
  }

  @override
  String get delete => 'حذف';

  @override
  String get costLow => 'منخفض';

  @override
  String get costModerate => 'متوسط';

  @override
  String get costHigh => 'مرتفع';

  @override
  String get trustedMarketplace => 'السوق الموثوق';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterSolar => 'شمسي';

  @override
  String get filterHVAC => 'تكييف';

  @override
  String get filterInsulation => 'عزل';

  @override
  String get filterSmartHome => 'منزل ذكي';

  @override
  String get verified => 'موثّق';

  @override
  String get call => 'اتصال';

  @override
  String get getQuote => 'طلب عرض سعر';

  @override
  String contactVendor(String name) {
    return 'التواصل مع $name';
  }

  @override
  String get close => 'إغلاق';

  @override
  String requestQuoteFrom(String name) {
    return 'طلب عرض سعر من $name';
  }

  @override
  String get yourName => 'اسمك';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get briefDescription => 'وصف مختصر';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get quoteRequestSent => 'تم إرسال طلب العرض! سيتواصلون معك قريبًا.';

  @override
  String get yourGreenJourney => 'رحلتك الخضراء';

  @override
  String get stageAudit => 'المرحلة 1: فهم استهلاكك';

  @override
  String get stageOptimize => 'المرحلة 2: تقليل الهدر';

  @override
  String get stageTransition => 'المرحلة 3: التحول للطاقة المتجددة';

  @override
  String get stageAuditShort => '1. تدقيق';

  @override
  String get stageOptimizeShort => '2. تحسين';

  @override
  String get stageTransitionShort => '3. انتقال';

  @override
  String get tipsUnavailable => 'النصائح المخصصة غير متاحة مؤقتًا.';

  @override
  String get optimizeUsageToday => 'حسّن استهلاكك للطاقة اليوم!';

  @override
  String get connectForTips => 'اتصل للحصول على نصائح طاقة مخصصة!';

  @override
  String get saveEnergyToday => 'وفّر الطاقة اليوم!';

  @override
  String get optimizeBasedOnWeather =>
      'حسّن استهلاكك للطاقة بناءً على حالة الطقس!';

  @override
  String get vendorName1 => 'حلول الطاقة الشمسية الأردنية';

  @override
  String get vendorDesc1 =>
      'أفضل شركة تركيب ألواح شمسية في الأردن بخبرة تزيد عن 10 سنوات';

  @override
  String get vendorName2 => 'الطاقة الخضراء الأردنية';

  @override
  String get vendorDesc2 => 'حلول طاقة متجددة شاملة للمنازل والشركات';

  @override
  String get vendorName3 => 'إيكو سمارت للمنازل';

  @override
  String get vendorDesc3 => 'متخصصون في أتمتة المنازل الذكية وكفاءة الطاقة';

  @override
  String get vendorName4 => 'عمّان للتكييف المحترف';

  @override
  String get vendorDesc4 => 'تركيب وصيانة أنظمة التكييف بكفاءة عالية';

  @override
  String get vendorName5 => 'ثيرموجارد للعزل';

  @override
  String get vendorDesc5 => 'خدمات عزل منزلي احترافية لأقصى كفاءة في الطاقة';

  @override
  String get locationAmman => 'عمّان';

  @override
  String get locationIrbid => 'إربد';

  @override
  String get locationZarqa => 'الزرقاء';

  @override
  String get serviceSolarPanels => 'ألواح شمسية';

  @override
  String get serviceBatteryStorage => 'تخزين البطاريات';

  @override
  String get serviceMaintenance => 'صيانة';

  @override
  String get serviceWindTurbines => 'توربينات رياح';

  @override
  String get serviceHybridSystems => 'أنظمة هجينة';

  @override
  String get serviceSmartThermostats => 'ثرموستات ذكية';

  @override
  String get serviceLedLighting => 'إضاءة LED';

  @override
  String get serviceHomeAutomation => 'أتمتة المنزل';

  @override
  String get serviceAcInstallation => 'تركيب مكيفات';

  @override
  String get serviceAcMaintenance => 'صيانة مكيفات';

  @override
  String get serviceHeatPumps => 'مضخات حرارية';

  @override
  String get serviceWallInsulation => 'عزل الجدران';

  @override
  String get serviceRoofInsulation => 'عزل السقف';

  @override
  String get serviceWindowSealing => 'عزل النوافذ';

  @override
  String get fallbackTip1Title => 'أطفئ الأجهزة في وضع الاستعداد';

  @override
  String get fallbackTip1Desc =>
      'يمكن أن تمثل الأجهزة في وضع الاستعداد ما يصل إلى 10% من فاتورة الكهرباء. افصل الشواحن والتلفزيونات عند عدم الاستخدام.';

  @override
  String get fallbackTip2Title => 'استخدم التهوية الطبيعية في الطقس المعتدل';

  @override
  String get fallbackTip2Desc =>
      'افتح النوافذ صباحًا ومساءً عندما تكون الحرارة أقل من 28 درجة بدلاً من تشغيل المكيف. النسيم العابر مجاني!';

  @override
  String get fallbackTip3Title => 'اضبط المكيف على 24 درجة بدلاً من أقل';

  @override
  String get fallbackTip3Desc =>
      'كل درجة أقل من 24 تزيد استهلاك المكيف بنسبة 6-8%. استخدم مروحة مساعدة لتحسين دوران الهواء.';

  @override
  String get fallbackTip4Title => 'شغّل الغسالة بحمولة كاملة فقط';

  @override
  String get fallbackTip4Desc =>
      'الأحمال النصفية تهدر الماء والطاقة. انتظر حتى يكون لديك حمولة كاملة.';

  @override
  String get fallbackTip5Title => 'استبدل المصابيح القديمة بـ LED';

  @override
  String get fallbackTip5Desc =>
      'مصابيح LED تستهلك كهرباء أقل بنسبة 80% وتدوم 25 مرة أكثر. ابدأ بالغرف الأكثر إضاءة خلال اليوم.';
}
