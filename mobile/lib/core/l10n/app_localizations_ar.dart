// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'NutriGuide';

  @override
  String get serverCheckLoading => 'جارٍ التحقق من الخادم';

  @override
  String get serverCheckConnected => 'الخادم متصل';

  @override
  String get serverCheckNeedsUpdate => 'التطبيق يحتاج تحديثًا';

  @override
  String get serverCheckRetry => 'إعادة المحاولة';

  @override
  String get serverCheckApiVersionLabel => 'إصدار الواجهة';

  @override
  String get serverCheckDatasetVersionLabel => 'إصدار الكتالوج';

  @override
  String get serverCheckPlannerLabel => 'المخطّط';

  @override
  String get serverCheckUnknownValue => 'غير معروف';

  @override
  String get failureRateLimited => 'طلبات كثيرة. حاول بعد قليل.';

  @override
  String get failurePlannerBusy => 'المخطّط مشغول الآن. حاول بعد قليل.';

  @override
  String get failurePlannerTimeout =>
      'تعذر بناء الخطة الآن، حاول مرة أخرى بعد قليل.';

  @override
  String get failureNotEligible => 'الخطة الشخصية غير متاحة لهذا الحساب.';

  @override
  String get failureNoTarget => 'لا يوجد هدف سعرات بعد.';

  @override
  String get failureConditionConflict =>
      'الحالات الصحية تتعارض مع بناء خطة شخصية.';

  @override
  String get failureNoFeasiblePlan => 'لا توجد خطة تناسب حدود هذا اليوم.';

  @override
  String get failureSwapRejected =>
      'لا يمكن هذا الاستبدال لأنه يتجاوز حدود يومك.';

  @override
  String get failurePlanItemNotFound => 'لم تعد هذه الوجبة في الخطة.';

  @override
  String get failurePlanItemAlreadyLogged =>
      'سجلت هذه الوجبة، لا يمكن استبدالها.';

  @override
  String get failureUnauthorized => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get failureTokenReused =>
      'انتهت الجلسة لأسباب أمنية. سجّل الدخول من جديد.';

  @override
  String get failureValidation => 'بعض البيانات غير صالحة.';

  @override
  String get failureServiceUnavailable => 'الخدمة غير متاحة الآن. حاول لاحقًا.';

  @override
  String get failureInternal => 'حدث خطأ في الخادم. حاول لاحقًا.';

  @override
  String get failureNetwork => 'لا يوجد اتصال بالخادم.';

  @override
  String get failureTimeout => 'انتهت مهلة الاتصال بالخادم.';

  @override
  String get failureUnexpectedResponse => 'تعذر قراءة رد الخادم.';

  @override
  String get failureGeneric => 'حدث خطأ غير متوقع.';

  @override
  String failureRateLimitedSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'محاولات كثيرة. حاول بعد $seconds ثانية.',
      many: 'محاولات كثيرة. حاول بعد $seconds ثانية.',
      few: 'محاولات كثيرة. حاول بعد $seconds ثوانٍ.',
      two: 'محاولات كثيرة. حاول بعد ثانيتين.',
      one: 'محاولات كثيرة. حاول بعد ثانية واحدة.',
      zero: 'محاولات كثيرة. حاول بعد $seconds ثانية.',
    );
    return '$_temp0';
  }

  @override
  String get failureEmailTaken =>
      'هذا البريد مسجل مسبقًا. سجّل الدخول بدلًا من ذلك.';

  @override
  String get failureInvalidCredentials => 'البريد أو كلمة المرور غير صحيحة.';

  @override
  String get failureTokenInvalid => 'انتهت الجلسة. سجّل الدخول من جديد.';

  @override
  String get splashLoading => 'جارٍ فتح التطبيق';

  @override
  String get welcomeSlide1Title => 'خطة تُبنى لك أنت';

  @override
  String get welcomeSlide1Body =>
      'محرك ذكي يختار وجباتك من مطبخنا المحلي حسب جسمك وهدفك وما تحب.';

  @override
  String get welcomeSlide2Title => 'تناسب يومك';

  @override
  String get welcomeSlide2Body =>
      'مواعيد الوجبات والماء تُرتب حسب وقت استيقاظك ونومك.';

  @override
  String get welcomeSlide3Title => 'ترى تقدمك';

  @override
  String get welcomeSlide3Body => 'رسوم واضحة وتقرير أسبوعي وإنجازات تحفزك.';

  @override
  String get welcomeStart => 'ابدأ رحلتك';

  @override
  String get welcomeHaveAccount => 'لدي حساب';

  @override
  String get authBack => 'رجوع';

  @override
  String get registerTitle => 'أنشئ حسابك';

  @override
  String get registerSubtitle => 'دقيقة واحدة، ثم نبني خطتك';

  @override
  String get registerSubmit => 'إنشاء الحساب';

  @override
  String get registerFooterPrompt => 'لديك حساب؟';

  @override
  String get registerFooterAction => 'سجّل دخولك';

  @override
  String get loginTitle => 'أهلًا بعودتك';

  @override
  String get loginSubtitle => 'سجل دخولك لتكمل خطتك';

  @override
  String get loginSubmit => 'دخول';

  @override
  String get loginFooterPrompt => 'ليس لديك حساب؟';

  @override
  String get loginFooterAction => 'أنشئ حسابًا';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authPasswordHint => '٨ أحرف على الأقل';

  @override
  String get authEmailRequired => 'أدخل البريد الإلكتروني.';

  @override
  String get authEmailInvalid => 'البريد الإلكتروني غير صالح.';

  @override
  String get authPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get authPasswordTooShort => '٨ أحرف على الأقل.';

  @override
  String get authPasswordTooLong => '١٢٨ حرفًا كحد أقصى.';

  @override
  String get authPasswordInvalid => 'كلمة المرور غير صالحة.';

  @override
  String get homeGreeting => 'أهلًا';

  @override
  String get logout => 'خروج';

  @override
  String get failureTargetValidation => 'الوزن المستهدف أو السرعة غير صالحة.';

  @override
  String get failureNoWeight => 'الوزن غير موجود. حاول مرة أخرى.';

  @override
  String get failureInvalidTimezone => 'المنطقة الزمنية غير مقبولة.';

  @override
  String get failureUnknownCode => 'أحد الاختيارات غير معروف.';

  @override
  String get failureProfileNotFound => 'الملف غير موجود.';

  @override
  String get failureMealNotFound => 'هذه الوجبة لم تعد في الكتالوج.';

  @override
  String get onbContinue => 'متابعة';

  @override
  String get onbBack => 'رجوع';

  @override
  String get onbRetry => 'إعادة المحاولة';

  @override
  String onbStepProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onbChecking => 'نتحقق من حسابك...';

  @override
  String get onbCalculating => 'نحسب احتياجاتك...';

  @override
  String get onbReferenceError => 'تعذر تحميل قوائم الإعداد.';

  @override
  String get onbJustForYou => 'سؤال خاص بك';

  @override
  String get onbBecauseWeight => 'لأن هدفك تغيير الوزن';

  @override
  String get onbBecauseHeart => 'لأن صحة القلب تحتاج متابعة الماء مع الطبيب';

  @override
  String get onbAboutTitle => 'عرّفنا بنفسك';

  @override
  String get onbAboutSubtitle => 'الجنس والعمر يغيران احتياجك اليومي من الطاقة';

  @override
  String get onbSexMale => 'ذكر';

  @override
  String get onbSexFemale => 'أنثى';

  @override
  String onbAge(String age) {
    return 'العمر: $age سنة';
  }

  @override
  String get onbMeasureTitle => 'الطول والوزن';

  @override
  String get onbMeasureSubtitle => 'نحسب بهما احتياجك ونتابع تقدمك';

  @override
  String get onbHeight => 'الطول';

  @override
  String get onbWeight => 'الوزن';

  @override
  String get onbCm => 'سم';

  @override
  String get onbKg => 'كغ';

  @override
  String get onbBmi => 'مؤشر كتلة الجسم';

  @override
  String get onbBmiUnder => 'أقل من الطبيعي';

  @override
  String get onbBmiNormal => 'طبيعي';

  @override
  String get onbBmiOver => 'فوق الطبيعي';

  @override
  String get onbBmiHigh => 'مرتفع';

  @override
  String get onbBmiExplainTitle => 'ما هو مؤشر كتلة الجسم؟';

  @override
  String get onbBmiExplainBody =>
      'رقم تقريبي من الوزن والطول (الوزن ÷ مربع الطول بالمتر). نستخدمه دليلًا عامًا فقط، فهو لا يقيس الدهون ولا العضلات.';

  @override
  String onbGoalTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'ما هدفكِ؟',
      'other': 'ما هدفك؟',
    });
    return '$_temp0';
  }

  @override
  String get onbGoalSubtitle => 'نبني سعراتك اليومية حول هدفك';

  @override
  String get onbGoalLose => 'إنقاص الوزن';

  @override
  String get onbGoalLoseBody => 'سعرات أقل قليلًا من احتياجك، بوتيرة معتدلة';

  @override
  String get onbGoalMaintain => 'المحافظة على وزني';

  @override
  String get onbGoalMaintainBody => 'سعرات على قدر احتياجك لتحافظ على وزنك';

  @override
  String get onbGoalGain => 'زيادة الوزن';

  @override
  String get onbGoalGainBody => 'سعرات أكثر قليلًا من احتياجك، بوتيرة هادئة';

  @override
  String get onbLoseUnavailable => 'لا نقترح هدفًا أقل من الوزن الطبيعي لطولك';

  @override
  String onbPaceLoseTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'إلى أين تريدين أن تصلي؟',
      'other': 'إلى أين تريد أن تصل؟',
    });
    return '$_temp0';
  }

  @override
  String onbPaceGainTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'كم تريدين أن تزيدي؟',
      'other': 'كم تريد أن تزيد؟',
    });
    return '$_temp0';
  }

  @override
  String onbPaceSubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'اختاري وزنكِ المستهدف وسرعة الوصول',
      'other': 'اختر وزنك المستهدف وسرعة الوصول',
    });
    return '$_temp0';
  }

  @override
  String get onbTargetWeight => 'الوزن المستهدف';

  @override
  String get onbPaceHeading => 'السرعة';

  @override
  String get onbRateGentle => 'هادئة · الأسهل للاستمرار';

  @override
  String get onbRateGentleBody => 'ربع كغ أسبوعيًا';

  @override
  String get onbRateBalanced => 'متوازنة · ننصح بها';

  @override
  String get onbRateBalancedBody => 'نصف كغ أسبوعيًا';

  @override
  String get onbRateFaster => 'أسرع';

  @override
  String get onbRateFasterBody => 'ثلاثة أرباع كغ أسبوعيًا';

  @override
  String get onbRateMax => 'الأقصى';

  @override
  String get onbRateMaxBody => 'كغ أسبوعيًا';

  @override
  String get onbRateUnavailable =>
      'غير متاحة لوزنك الآن: أسرع من 1% من وزنك في الأسبوع';

  @override
  String get onbGainCap => 'نجعل الزيادة نصف كغ في الأسبوع على الأكثر';

  @override
  String onbArrival(String sex, String weight, String weeks, String when) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'تصلين إلى $weight كغ بعد نحو $weeks أسبوعًا، تقريبًا في $when',
      'other': 'تصل إلى $weight كغ بعد نحو $weeks أسبوعًا، تقريبًا في $when',
    });
    return '$_temp0';
  }

  @override
  String onbActivityTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'كم تتحركين في يومكِ؟',
      'other': 'كم تتحرك في يومك؟',
    });
    return '$_temp0';
  }

  @override
  String onbActivitySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'اختاري ما يصف أسبوعكِ المعتاد',
      'other': 'اختر ما يصف أسبوعك المعتاد',
    });
    return '$_temp0';
  }

  @override
  String get onbActSedentary => 'قليل الحركة';

  @override
  String get onbActSedentaryBody => 'عمل مكتبي، مشي قليل';

  @override
  String get onbActLight => 'نشاط خفيف';

  @override
  String get onbActLightBody => 'مشي أو رياضة خفيفة 1 إلى 3 أيام';

  @override
  String get onbActModerate => 'نشاط معتدل';

  @override
  String get onbActModerateBody => 'رياضة متوسطة 3 إلى 5 أيام';

  @override
  String get onbActHigh => 'نشيط جدًا';

  @override
  String get onbActHighBody => 'رياضة قوية 6 إلى 7 أيام';

  @override
  String get onbActAthlete => 'رياضي';

  @override
  String get onbActAthleteBody => 'تدريب يومي مكثف أو عمل بدني شاق';

  @override
  String onbActivityTip(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'نشاطكِ يحدد كم تحرقين في يومكِ. إن احترتِ بين خيارين، فاختاري الأقل.',
      'other': 'نشاطك يحدد كم تحرق في يومك. إن احترت بين خيارين، فاختر الأقل.',
    });
    return '$_temp0';
  }

  @override
  String onbCareTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'هل نراعي شيئًا في أكلكِ؟',
      'other': 'هل نراعي شيئًا في أكلك؟',
    });
    return '$_temp0';
  }

  @override
  String onbCareSubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'اختاري ما ينطبق عليكِ، ونختار لكِ وجبات لا تتعارض معه',
      'other': 'اختر ما ينطبق عليك، ونختار لك وجبات لا تتعارض معه',
    });
    return '$_temp0';
  }

  @override
  String get onbCareNone => 'لا شيء';

  @override
  String get onbCareNoneBody => 'أريد أكلًا صحيًا ومتوازنًا فقط';

  @override
  String get onbCareDiabetesBody => 'سكريات أقل وكربوهيدرات موزعة على وجباتك';

  @override
  String get onbCarePressureBody => 'ملح أقل في وجباتك اليومية';

  @override
  String get onbCareHeartBody => 'دهون مشبعة أقل وملح أقل';

  @override
  String get onbCareExplainTitle => 'كيف نراعي ذلك؟';

  @override
  String get onbCareExplainBody =>
      'NutriGuide لا يعالج أي حالة ولا يغني عن طبيبك. كل ما يفعله أنه يُبعد عن خطتك ما قد لا يناسبك، مثل الملح الزائد أو السكر، وفق إرشادات منظمة الصحة العالمية والجمعيات الطبية.';

  @override
  String onbAllergyTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'هل تتجنبين أي مكون؟',
      'other': 'هل تتجنب أي مكون؟',
    });
    return '$_temp0';
  }

  @override
  String onbAllergySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'اضغطي مرة للتجنب، ومرتين إذا كانت حساسية شديدة',
      'other': 'اضغط مرة للتجنب، ومرتين إذا كانت حساسية شديدة',
    });
    return '$_temp0';
  }

  @override
  String get onbAvoid => 'تجنب';

  @override
  String get onbSevere => 'شديدة';

  @override
  String get onbAllergyTip =>
      '«تجنب» يعني أننا لا نضعه في خطتك. «شديدة» تعني أيضًا أننا نحذرك بوضوح إذا ظهر في أي وجبة تتصفحها.';

  @override
  String get onbSafetyTitle => 'سؤال أخير للاطمئنان';

  @override
  String onbSafetySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'حتى نتأكد أن الخطة الشخصية مناسبة لكِ',
      'other': 'حتى نتأكد أن الخطة الشخصية مناسبة لك',
    });
    return '$_temp0';
  }

  @override
  String onbInsulinQuestion(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'هل تستخدمين الإنسولين؟',
      'other': 'هل تستخدم الإنسولين؟',
    });
    return '$_temp0';
  }

  @override
  String get onbYes => 'نعم';

  @override
  String get onbNo => 'لا';

  @override
  String get onbWhyAsk => 'لماذا نسأل؟';

  @override
  String get onbWhyAskBody =>
      'مع الإنسولين يُطابَق نصيب كل وجبة من الكربوهيدرات مع الجرعة، وهذا لا يقدمه التطبيق، لذلك نستخدم الوضع العام.';

  @override
  String onbRhythmTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'كيف يبدو يومكِ؟',
      'other': 'كيف يبدو يومك؟',
    });
    return '$_temp0';
  }

  @override
  String get onbRhythmSubtitle =>
      'نرتب مواعيد وجباتك ومائك حول وقت استيقاظك ونومك';

  @override
  String get onbWake => 'أستيقظ';

  @override
  String get onbSleep => 'أنام';

  @override
  String get onbSuggestedDay => 'يومك المقترح';

  @override
  String get onbBreakfast => 'الفطور';

  @override
  String get onbLunch => 'الغداء';

  @override
  String get onbSnack => 'وجبة خفيفة';

  @override
  String get onbDinner => 'العشاء';

  @override
  String onbWindow(String start, String end) {
    return '$start – $end';
  }

  @override
  String get onbFluidTitle => 'متابعة الماء مع طبيبك';

  @override
  String get onbFluidSubtitle =>
      'بعض حالات القلب يحدد لها الطبيب كمية سوائل يومية';

  @override
  String get onbFluidNone => 'لم يحدد لي طبيبي كمية';

  @override
  String get onbFluidNoneBody =>
      'لا بأس. سنسجل ما تشربه ونعرضه لك دون أن نضع هدفًا أو نذكرك بالشرب.';

  @override
  String get onbFluidDoctor => 'حدد لي طبيبي كمية يومية';

  @override
  String get onbFluidRange => 'بين 500 و5000 مل';

  @override
  String get onbMl => 'مل';

  @override
  String get onbResultTitle => 'هذه احتياجاتك اليومية، محسوبة لك أنت';

  @override
  String get onbDailyCalories => 'سعراتك اليومية';

  @override
  String get onbLineLose => 'لإنقاص وزنك';

  @override
  String get onbLineMaintain => 'للمحافظة على وزنك';

  @override
  String get onbLineGain => 'لزيادة وزنك';

  @override
  String get onbProtein => 'بروتين';

  @override
  String get onbCarbs => 'كربوهيدرات';

  @override
  String get onbFat => 'دهون';

  @override
  String get onbFiber => 'ألياف';

  @override
  String get onbWater => 'الماء';

  @override
  String get onbGrams => 'غ';

  @override
  String onbMacroShare(String share) {
    return '$share من السعرات';
  }

  @override
  String get onbWaterClinician => 'بالتنسيق مع طبيبك';

  @override
  String get onbWaterNone => 'بدون هدف';

  @override
  String get onbHowTitle => 'كيف حسبناها؟';

  @override
  String onbHowRestTitle(Object formula) {
    return 'الطاقة وقت الراحة (معادلة $formula)';
  }

  @override
  String get onbHowRestBody =>
      'هذا ما يحتاجه جسمك للطاقة وأنت مرتاح تمامًا، بحسب معادلة ميفلين-سانت جيور.';

  @override
  String get onbHowActivityTitle => '× معامل نشاطك';

  @override
  String onbHowActivityBody(String factor) {
    return 'نضرب طاقة الراحة في معامل نشاطك ($factor) لنحصل على ما تحرقه في يومك المعتاد.';
  }

  @override
  String get onbHowDeficitTitle => '− عجز إنقاص الوزن';

  @override
  String get onbHowDeficitBody =>
      'هذا ما ننقصه من احتياجك لينزل وزنك بالوتيرة التي اخترتها.';

  @override
  String get onbHowSurplusTitle => '+ فائض الزيادة';

  @override
  String get onbHowSurplusBody =>
      'هذا ما نزيده على احتياجك ليرتفع وزنك بالوتيرة التي اخترتها.';

  @override
  String get onbHowFloorTitle => 'رفعنا السعرات إلى الحد الأدنى الآمن';

  @override
  String get onbHowFloorBody =>
      'لا تنزل خطتك عن حد أدنى من السعرات، لذلك رفعناها إليه.';

  @override
  String get onbHowDailyTitle => 'هدفك اليومي';

  @override
  String onbHowBasedOn(String weight) {
    return 'محسوبة على وزن $weight كغ';
  }

  @override
  String get onbBuildPlan => 'ابنِ خطتي الأولى';

  @override
  String get onbGeneralTitle => 'حسابك جاهز في الوضع العام';

  @override
  String get onbReasonUnder18 => 'الخطة الشخصية مخصصة للبالغين';

  @override
  String get onbReasonInsulin =>
      'استخدام الإنسولين يحتاج تخطيطًا مع طبيبك لا يغطيه التطبيق';

  @override
  String get onbReasonGeneric => 'وضعك يحتاج حسابًا لا تغطيه الخطة الشخصية.';

  @override
  String get onbCanDo => 'ماذا يمكنك أن تفعل؟';

  @override
  String get onbCanMeals => 'تصفح وجبات صحية مع قيمها الغذائية';

  @override
  String get onbCanLog => 'سجل أكلك ومائك يوميًا';

  @override
  String get onbCanProgress => 'تابع وزنك وتقدمك برسوم واضحة';

  @override
  String get onbCanShop => 'اصنع قائمة مشترياتك';

  @override
  String get onbEnterApp => 'ادخل التطبيق';

  @override
  String onbTimezoneNote(Object zone) {
    return 'لم تُقبل المنطقة الزمنية للجهاز، فحُفظ الملف بتوقيت $zone.';
  }

  @override
  String get browseMeals => 'تصفح الوجبات';

  @override
  String get mealSearchHint => 'ابحث عن وجبة';

  @override
  String get mealSlotAll => 'الكل';

  @override
  String get mealSlotBreakfast => 'فطور';

  @override
  String get mealSlotLunch => 'غداء';

  @override
  String get mealSlotDinner => 'عشاء';

  @override
  String get mealSlotSnack => 'خفيفة';

  @override
  String get mealHideAvoided => 'إخفاء ما يحتوي على ما أتجنبه';

  @override
  String mealFooter(int count, String updated) {
    return '$count وجبة · آخر تحديث $updated';
  }

  @override
  String get mealOfflineEmpty =>
      'نحتاج اتصالًا مرة واحدة لتحميل الوجبات، ثم تعمل دون إنترنت';

  @override
  String get mealNoResults => 'لا توجد وجبات بهذا الاسم';

  @override
  String get mealClearFilters => 'مسح التصفية';

  @override
  String get mealRetry => 'إعادة المحاولة';

  @override
  String mealKcal(String kcal) {
    return '$kcal سعرة';
  }

  @override
  String mealProtein(String grams) {
    return '$grams غ بروتين';
  }

  @override
  String mealServing(String grams) {
    return '$grams غ';
  }

  @override
  String get mealAllergenBadge => 'تحتوي على ما تتجنبه';

  @override
  String mealAllergenWarning(String names) {
    return 'تحتوي على $names مما سجلت أنك تتجنبه';
  }

  @override
  String get mealMacroKcal => 'سعرة';

  @override
  String get mealSodium => 'الملح';

  @override
  String get mealSaturatedFat => 'الدهون المشبعة';

  @override
  String get mealFacts => 'القيم الغذائية كاملة';

  @override
  String get mealIngredients => 'المكونات';

  @override
  String get mealOptional => 'اختياري';

  @override
  String get mealSteps => 'التحضير';

  @override
  String get mealStepsSoon => 'خطوات التحضير ستضاف قريبًا';

  @override
  String get mealDislike => 'لا أحب هذه الوجبة، لا تقترحها مجددًا';

  @override
  String get mealDislikeUndo => 'لن نقترحها مجددًا · تراجع';

  @override
  String get mealFavourite => 'مفضلة';

  @override
  String get mealPrefSaveFailed => 'تعذر الحفظ، تحقق من الاتصال';

  @override
  String get mealFavouritesTitle => 'وجباتي المفضلة';

  @override
  String get mealFavouritesHint => 'نقترحها لك أكثر في خطتك';

  @override
  String get mealDislikesTitle => 'لا أحبها';

  @override
  String get mealDislikesHint => 'لن تظهر في خطتك';

  @override
  String get mealFavouritesEmpty =>
      'لا مفضلات بعد. اضغط القلب على أي وجبة تعجبك.';

  @override
  String get mealDislikesEmpty => 'لا توجد.';

  @override
  String get mealRemove => 'إزالة';

  @override
  String get mealMg => 'ملغ';

  @override
  String get nutrientEnergy => 'الطاقة';

  @override
  String get nutrientProtein => 'بروتين';

  @override
  String get nutrientCarbs => 'كربوهيدرات';

  @override
  String get nutrientFat => 'دهون';

  @override
  String get nutrientFiber => 'ألياف';

  @override
  String get nutrientSugars => 'سكريات';

  @override
  String get nutrientSaturatedFat => 'دهون مشبعة';

  @override
  String get nutrientCholesterol => 'كوليسترول';

  @override
  String get nutrientSodium => 'الملح';

  @override
  String get nutrientPotassium => 'بوتاسيوم';

  @override
  String get allergenGluten => 'الغلوتين';

  @override
  String get allergenMilk => 'الحليب';

  @override
  String get allergenEgg => 'البيض';

  @override
  String get allergenFish => 'السمك';

  @override
  String get allergenPeanut => 'الفول السوداني';

  @override
  String get allergenTreeNuts => 'المكسرات';

  @override
  String get allergenSesame => 'السمسم';

  @override
  String get allergenSoy => 'الصويا';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabPlan => 'الخطة';

  @override
  String get tabWater => 'الماء';

  @override
  String get tabProgress => 'تقدمي';

  @override
  String get tabMe => 'حسابي';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get waterSoon => 'تسجيل الماء يأتي في الخطوة التالية.';

  @override
  String get progressSoon =>
      'الالتزام والتقرير الأسبوعي والإنجازات تأتي لاحقًا.';

  @override
  String get greetMorning => 'صباح الخير';

  @override
  String get greetEvening => 'مساء الخير';

  @override
  String get kcalModeEaten => 'المستهلك';

  @override
  String get kcalModeLeft => 'المتبقي';

  @override
  String get kcalEatenCaption => 'سعرة أكلتها اليوم';

  @override
  String get kcalLeftCaption => 'سعرة متبقية لك';

  @override
  String kcalOfTarget(String kcal) {
    return 'من هدف $kcal سعرة';
  }

  @override
  String get todayNoPlan => 'لم تُبنَ خطة اليوم بعد';

  @override
  String get todayBuildWeek => 'ابنِ خطة الأسبوع';

  @override
  String nowCard(String slot, String time) {
    return 'وقت $slot الآن · حتى $time';
  }

  @override
  String get todayDailySummary => 'ملخص اليوم';

  @override
  String todayNextMeal(String slot, String time) {
    return 'الوجبة القادمة: $slot · $time';
  }

  @override
  String get waterWithDoctor => 'بالتنسيق مع طبيبك';

  @override
  String get todayMeals => 'وجبات اليوم';

  @override
  String get fullPlan => 'الخطة كاملة';

  @override
  String get stateDone => 'تمت';

  @override
  String get stateNow => 'الآن';

  @override
  String get stateMissed => 'فات موعدها';

  @override
  String get generalTitle => 'الوضع العام';

  @override
  String get generalBody => 'تسجّل أكلك وماءك وترى تقدمك، دون خطة سعرات شخصية.';

  @override
  String get healthyTitle => 'وجبات صحية لتجربتها';

  @override
  String get offlineBar => 'دون اتصال · تعرض آخر نسخة محفوظة';

  @override
  String get serverWaking => 'الخادم يستيقظ، قد يستغرق دقيقة';

  @override
  String get planTitle => 'خطتك للأسبوع';

  @override
  String planRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planOptimizer => 'بُنيت بالمحسّن';

  @override
  String get planRebuild => 'إعادة البناء';

  @override
  String get planRebuildBody =>
      'سنبني أيام الأسبوع من جديد. الأيام التي سجلت فيها وجبة تبقى كما هي.';

  @override
  String get planRebuildConfirm => 'إعادة البناء';

  @override
  String get planCancel => 'إلغاء';

  @override
  String get planChartTitle => 'سعرات الأسبوع المخطط';

  @override
  String planTargetLabel(String kcal) {
    return 'الهدف $kcal';
  }

  @override
  String get withinBand => 'ضمن ‎±10%‎ من هدفك';

  @override
  String belowMinimum(String nutrient) {
    return 'أقل من الحد الأدنى: $nutrient';
  }

  @override
  String get planEmpty => 'لا توجد خطة لهذا اليوم';

  @override
  String get generalPlanTip =>
      'في الوضع العام لا نبني خطة شخصية، لكن يمكنك تصفح الوجبات وحفظ ما يعجبك في المفضلة.';

  @override
  String planDayKcal(String day, String kcal) {
    return '$day · $kcal سعرة';
  }

  @override
  String itemPortion(String multiplier, String grams) {
    return 'كميتك: $multiplier حصة · ≈ $grams غ';
  }

  @override
  String get whyChosen => 'لماذا اخترناها لك؟';

  @override
  String get perServingFacts => 'القيم الغذائية لحصة واحدة';

  @override
  String get perServingNote => 'لكل حصة';

  @override
  String get swapAction => 'استبدال';

  @override
  String get swapLoggedNote => 'سجلت هذه الوجبة، لا يمكن استبدالها.';

  @override
  String get swapTitle => 'بدائل تناسب خطتك';

  @override
  String get swapSubtitle => 'كلها تحافظ على سعرات يومك وحدودك';

  @override
  String get swapEmpty => 'لا توجد بدائل مناسبة الآن';

  @override
  String get swapOffline => 'الاستبدال يحتاج اتصالًا';

  @override
  String get swapDone => 'تم الاستبدال';

  @override
  String get genTitle => 'نبني خطتك الآن';

  @override
  String get genSkip => 'تخطي';

  @override
  String get genNeeds => 'نحسب احتياجك';

  @override
  String get genFilter => 'نستبعد ما لا يناسبك';

  @override
  String get genSearch => 'المحسّن يبحث عن أفضل تركيبة';

  @override
  String get genWeek => 'نبني أيام الأسبوع';

  @override
  String get genKcalPerDay => 'سعرة يوميًا';

  @override
  String get genMealsInKitchen => 'وجبة في المطبخ';

  @override
  String genAvoid(String name) {
    return 'تجنب $name';
  }

  @override
  String get genLessSalt => 'ملح أقل';

  @override
  String get genLessSugar => 'سكريات أقل';

  @override
  String get genNoDislike => 'بدون ما لا تحبه';

  @override
  String get genWithin => 'السعرات ضمن ‎±10%‎';

  @override
  String get genProtein => 'البروتين';

  @override
  String get genFiber => 'الألياف';

  @override
  String get genNoRepeat => 'بدون تكرار مع أمس';

  @override
  String genSolver(String status, String seconds) {
    return 'CP-SAT · $status · $seconds ث';
  }

  @override
  String get genReady => 'خطتك جاهزة';

  @override
  String get genStart => 'ابدأ يومك';

  @override
  String genPartial(int built) {
    return 'بنينا $built من 7 أيام';
  }

  @override
  String get genRetryLeft => 'حاول مرة أخرى للأيام الباقية';

  @override
  String get onbCuisineTitle => 'أي المطابخ تحب؟';

  @override
  String get onbCuisineSubtitle => 'اختر مطبخًا أو أكثر، أو اتركها بدون اختيار';

  @override
  String get onbCuisineTip =>
      'هذا تفضيل وليس شرطًا: نرجّح أطباق المطابخ التي تختارها في خطتك ولا نستبعد غيرها، لأن عدد الأطباق يختلف من مطبخ لآخر.';

  @override
  String get onbCuisineAny => 'بدون تفضيل';

  @override
  String get editStepCuisine => 'المطبخ المفضل';

  @override
  String get accountCuisine => 'مطبخي المفضل';

  @override
  String get cuisineLibyan => 'ليبي';

  @override
  String get cuisineLevantine => 'شامي';

  @override
  String get cuisineEgyptian => 'مصري';

  @override
  String get cuisineGeneral => 'عام';

  @override
  String get cuisineLibyanHint => 'كسكسي، بازين، مبكبكة';

  @override
  String get cuisineLevantineHint => 'مقلوبة، كبة، فتوش';

  @override
  String get cuisineEgyptianHint => 'كشري، فول، طعمية';

  @override
  String get cuisineGeneralHint => 'أطباق صحية متنوعة';

  @override
  String genElapsed(String time) {
    return 'مضى $time';
  }

  @override
  String genBuildingDay(int day, int total) {
    return 'نبني اليوم $day من $total';
  }

  @override
  String get genWaitOptimizer =>
      'المحسّن يجرب آلاف التركيبات حتى تتحقق كل حدودك';

  @override
  String get genWaitLong =>
      'قد يستغرق اليوم الأول حتى دقيقة على الخادم، وما زلنا نعمل';

  @override
  String get genContinuesInBackground =>
      'نكمل باقي الأيام في الخلفية، ويمكنك البدء الآن';

  @override
  String weekBuildingPill(int done, int total) {
    return 'نبني باقي الأسبوع $done/$total';
  }

  @override
  String weekBuildFailed(int count) {
    return 'لم نتمكن من بناء $count من أيام الأسبوع';
  }

  @override
  String get weekBuildRetry => 'إعادة المحاولة';

  @override
  String get genNetwork =>
      'انقطع الاتصال. الأيام التي بُنيت محفوظة. حاول مرة أخرى.';

  @override
  String get genGeneric => 'تعذر إكمال البناء.';

  @override
  String get genIneligible => 'حسابك في الوضع العام، ولن نبني خطة شخصية.';

  @override
  String get shopTitle => 'قائمة المشتريات';

  @override
  String get shopNote => 'محسوبة من وجبات أسبوعك، دون المكونات الاختيارية';

  @override
  String shopProgress(int done, int total) {
    return '$done من $total مشتريات';
  }

  @override
  String get shopFromPlan => 'من خطة الأسبوع';

  @override
  String get favouritesCard => 'مفضلاتي';

  @override
  String favouritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وجبة',
      few: '$count وجبات',
      two: 'وجبتان',
      one: 'وجبة واحدة',
      zero: 'لا وجبات',
    );
    return '$_temp0';
  }

  @override
  String shopInMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في $count وجبة',
      few: 'في $count وجبات',
      two: 'في وجبتين',
      one: 'في وجبة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get shopNeedsNet => 'نحتاج اتصالًا لحساب القائمة';

  @override
  String shopShareHeader(String from, String to) {
    return 'قائمة مشترياتي ($from – $to)';
  }

  @override
  String shopGrams(String grams) {
    return '≈ $grams غ';
  }

  @override
  String shopKg(String kg) {
    return '$kg كغ';
  }

  @override
  String get shopShare => 'مشاركة';

  @override
  String get shopSubtitle => 'محسوبة من وجبات خطتك';

  @override
  String get shopScopePlan => 'الخطة كاملة';

  @override
  String get shopScopeToday => 'اليوم';

  @override
  String get shopScopeMeal => 'الوجبة الحالية';

  @override
  String get shopMealNow => 'وجبتك الآن';

  @override
  String get shopMealNext => 'وجبتك القادمة';

  @override
  String get shopAllItems => 'المشتريات';

  @override
  String shopGroupCount(int count) {
    return '($count)';
  }

  @override
  String shopBought(int count) {
    return 'اشتريتها ($count)';
  }

  @override
  String get shopMarked => 'نقلناها إلى «اشتريتها»';

  @override
  String get shopUndo => 'تراجع';

  @override
  String get shopEmptyTitle => 'لا مشتريات هنا';

  @override
  String get shopEmptyPlan => 'حين تُبنى خطتك ستظهر مكوناتها هنا.';

  @override
  String get shopEmptyToday => 'لا وجبات في خطة اليوم بعد.';

  @override
  String get shopEmptyMeal => 'لا وجبة الآن ولا وجبة قادمة اليوم.';

  @override
  String get shopAllBought => 'اشتريت كل شيء هنا. أحسنت!';

  @override
  String shopItemSemantics(String name, String quantity) {
    return '$name، $quantity';
  }

  @override
  String get chartNoPlan => 'لا توجد خطة';

  @override
  String get accountLanguage => 'English';

  @override
  String get eatAction => 'أكلتها';

  @override
  String get eatLogged => 'سجلتها';

  @override
  String get eatUndo => 'تراجع';

  @override
  String get eatOtherAmount => 'كمية مختلفة';

  @override
  String get eatAmountTitle => 'كم أكلت من الكمية المخططة؟';

  @override
  String get eatAmountHalf => 'النصف';

  @override
  String get eatAmountFull => 'الكمية كاملة';

  @override
  String get eatAmountOneHalf => 'مرة ونصف';

  @override
  String get eatSaved => 'سُجّلت الوجبة';

  @override
  String get eatUndone => 'أُلغي التسجيل';

  @override
  String get eatFailed => 'تعذر تسجيل الوجبة';

  @override
  String missedTitle(Object slot) {
    return 'فاتك موعد $slot';
  }

  @override
  String get missedBody => 'هل أكلتها؟ سجّلها الآن ليبقى يومك صحيحًا';

  @override
  String get missedAction => 'سجّلها';

  @override
  String get provisionalNote => 'مؤقت حتى المزامنة';

  @override
  String get syncUploading => '⟳ جارٍ الرفع';

  @override
  String syncWaiting(Object count) {
    return '⇡ $count بانتظار الاتصال';
  }

  @override
  String get syncRejected => 'تعذر حفظ تسجيل';

  @override
  String get syncRejectedTitle => 'تسجيلات لم تُحفظ';

  @override
  String get syncDelete => 'حذف';

  @override
  String get syncClose => 'إغلاق';

  @override
  String get logoutPendingBody =>
      'لديك تسجيلات لم تُرفع بعد. الخروج سيحذفها من الهاتف.';

  @override
  String get logoutPendingConfirm => 'خروج وحذف';

  @override
  String get failureClientUuidConflict =>
      'هذا التسجيل محفوظ مسبقًا بمحتوى مختلف.';

  @override
  String get failureLogNotFound => 'لم يعد هذا التسجيل موجودًا.';

  @override
  String get failureClockSkew =>
      'وقت هاتفك متقدم على الوقت الصحيح. صحّحه ثم حاول مرة أخرى.';

  @override
  String get logRejectedGeneric => 'تعذر حفظ هذا التسجيل';

  @override
  String waterAmountMl(Object ml) {
    return '$ml مل';
  }

  @override
  String waterTotalOfGoal(Object goal, Object total) {
    return '$total / $goal مل';
  }

  @override
  String get waterTodayGoal => 'هدف اليوم';

  @override
  String get waterDoctorGoal => 'الهدف الذي حدده طبيبك';

  @override
  String get waterTotalOnly => 'مجموع اليوم';

  @override
  String get waterQuickSmall => 'كوب صغير';

  @override
  String get waterQuickCup => 'كوب';

  @override
  String get waterQuickBottle => 'زجاجة';

  @override
  String get waterCustom => 'مخصص';

  @override
  String get waterCustomTitle => 'كمية مخصصة';

  @override
  String get waterAdd => 'أضف';

  @override
  String get waterLargeTip =>
      'هذه كمية كبيرة دفعة واحدة. الأريح أن تقسمها على مرتين.';

  @override
  String get waterTodayList => 'شرب اليوم';

  @override
  String get waterEmpty => 'لم تسجل ماء اليوم بعد';

  @override
  String get waterSaved => 'سُجّل الماء';

  @override
  String get waterClinicianTitle => 'كمية الماء يحددها طبيبك';

  @override
  String get waterClinicianAction => 'أدخل الكمية التي حددها طبيبك';

  @override
  String get waterSetGoal => 'حدد هدفًا';

  @override
  String get waterGoalSheetTitle => 'الكمية اليومية';

  @override
  String get waterGoalSave => 'احفظ';

  @override
  String get waterGoalSaved => 'حُفظ الهدف';

  @override
  String get waterNeedsConnection => 'يحتاج اتصالًا';

  @override
  String get waterRangeError => 'الكمية بين 50 و1000 مل';

  @override
  String get weightTitle => 'سجّل وزنك';

  @override
  String weightKgValue(Object kg) {
    return '$kg كغ';
  }

  @override
  String get weightSave => 'احفظ';

  @override
  String get weightSaved => 'حُفظ وزنك';

  @override
  String get weightQueued => 'حُفظ وزنك وسيُرفع عند الاتصال';

  @override
  String get weightStale => 'يوجد وزن أحدث محفوظ لهذا اليوم';

  @override
  String weightGoalReached(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'وصلتِ إلى هدفكِ!',
      'other': 'وصلت إلى هدفك!',
    });
    return '$_temp0';
  }

  @override
  String weightGoalReachedBody(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'أحسنتِ، استمري على عاداتكِ الجيدة.',
      'other': 'أحسنت، استمر على عاداتك الجيدة.',
    });
    return '$_temp0';
  }

  @override
  String get weightRangeError => 'الوزن بين 20 و400 كغ';

  @override
  String weightLatest(Object kg) {
    return 'آخر وزن: $kg كغ';
  }

  @override
  String get weightNone => 'لم تسجل وزنًا بعد';

  @override
  String get targetNoticeBody => 'تم تحديث هدفك اليومي بناءً على وزنك الجديد';

  @override
  String get targetNoticeRebuild => 'أعد بناء خطة الأيام القادمة';

  @override
  String get targetNoticeLater => 'لاحقًا';

  @override
  String get otherMealTitle => 'أكلت وجبة أخرى';

  @override
  String get otherMealServings => 'كم حصة أكلت؟';

  @override
  String get otherMealSlot => 'أي وجبة؟';

  @override
  String servingsCount(Object count) {
    return '$count حصة';
  }

  @override
  String get extrasTitle => 'إضافات اليوم';

  @override
  String get extraPending => 'بانتظار المزامنة';

  @override
  String get quickTitle => 'ماذا تريد أن تضيف؟';

  @override
  String get quickWater => 'سجّل ماء';

  @override
  String get fabLabel => 'إضافة';

  @override
  String get progressSegReport => 'تقرير الأسبوع';

  @override
  String get progressSegWeight => 'الوزن';

  @override
  String get progressSegBadges => 'الإنجازات';

  @override
  String get progressBadgesSoon => 'قريبًا: الشارات والإنجازات.';

  @override
  String weekRange(Object from, Object to) {
    return '$from – $to';
  }

  @override
  String get weekPrev => 'الأسبوع السابق';

  @override
  String get weekNext => 'الأسبوع التالي';

  @override
  String get headlineExcellent => 'أسبوع ممتاز!';

  @override
  String get headlineGood => 'أسبوع جيد';

  @override
  String get headlineFresh => 'كل يوم فرصة جديدة';

  @override
  String weekAchievedOf(Object achieved, Object counted, String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'حققتِ هدفكِ في $achieved من $counted أيام',
      'other': 'حققت هدفك في $achieved من $counted أيام',
    });
    return '$_temp0';
  }

  @override
  String get bestDayTitle => 'أفضل يوم';

  @override
  String bestDayBody(Object day, Object percent) {
    return '$day · $percent% من الهدف';
  }

  @override
  String get mostMissedTitle => 'أكثر ما ينقصك';

  @override
  String mostMissedBody(
    Object days,
    Object minimum,
    Object nutrient,
    Object total,
  ) {
    return '$nutrient: $total من $minimum في المتوسط، في $days أيام';
  }

  @override
  String get mostMissedNone => 'لا شيء ناقص هذا الأسبوع. أحسنت!';

  @override
  String get bestDayPlaceholder => 'سجّل أول وجبة لنعرف أفضل أيامك';

  @override
  String get mostMissedPlaceholder => 'سنعرض هنا ما ينقص أكلك';

  @override
  String get mostMissedPartial =>
      'لم يظهر نقص بعد. سجّل يومًا كاملًا لتتضح الصورة';

  @override
  String get energyTitle => 'توزيع طاقتك';

  @override
  String get energyEaten => 'ما أكلته';

  @override
  String get energyTarget => 'هدفك';

  @override
  String energyShare(String name, String percent) {
    return '$name $percent%';
  }

  @override
  String get mealsWeekTitle => 'وجباتك هذا الأسبوع';

  @override
  String get mealsEaten => 'أكلتها';

  @override
  String get mealsSkipped => 'لم تأكلها';

  @override
  String get mealsNotLogged => 'لم تُسجَّل';

  @override
  String withinLimitsDays(String days, String total) {
    return 'أيام ضمن حدودك الصحية: $days من $total';
  }

  @override
  String get waterAvgTitle => 'متوسط الماء';

  @override
  String waterAvgBody(Object ml) {
    return '$ml مل في اليوم';
  }

  @override
  String get caloriesChartTitle => 'السعرات مقابل الهدف';

  @override
  String get legendAchieved => 'ضمن الهدف';

  @override
  String get legendPartial => 'قريب';

  @override
  String get legendNot => 'بعيد';

  @override
  String get legendNone => 'لا تسجيل';

  @override
  String get macrosTitle => 'متوسط العناصر';

  @override
  String macroValue(Object avg, Object target) {
    return '$avg / $target غ';
  }

  @override
  String exceededTitle(Object days) {
    return 'تجاوزت حدًا صحيًا في $days أيام';
  }

  @override
  String exceededLine(Object limit, Object nutrient, Object total) {
    return '$nutrient: $total مقابل حد $limit';
  }

  @override
  String get emptyWeek => 'سجّل وجباتك هذا الأسبوع لترى تقريرك هنا';

  @override
  String get emptyWeekAction => 'اذهب إلى اليوم';

  @override
  String calendarStreak(Object count) {
    return '🔥 $count أيام متتالية';
  }

  @override
  String get weightStart => 'البداية';

  @override
  String get weightNow => 'الآن';

  @override
  String get weightGoal => 'الهدف';

  @override
  String get weightMaintain => 'الحفاظ';

  @override
  String get weightFewPoints => 'سجّل وزنك بانتظام لترى مسارك هنا';

  @override
  String get weightLogToday => 'سجّل وزنك اليوم';

  @override
  String weightDays(Object days) {
    return '$days يومًا';
  }

  @override
  String weightChartSummary(Object count, Object first, Object last) {
    return '$count قياسات للوزن، من $first إلى $last كغ';
  }

  @override
  String caloriesChartSummary(Object values) {
    return 'سعرات الأسبوع: $values';
  }

  @override
  String adherenceRing(Object percent) {
    return 'التزام $percent%';
  }

  @override
  String get rateTitle => 'كيف كانت الوجبة؟';

  @override
  String get rateLater => 'لاحقًا';

  @override
  String get rateThanks => 'شكرًا، سنقترح ما يناسب ذوقك أكثر';

  @override
  String rateStar(Object value) {
    return '$value من 5';
  }

  @override
  String get rateThisMeal => 'قيّم الوجبة';

  @override
  String get didNotEat => 'لم آكلها';

  @override
  String get didNotEatConfirm => 'سنقلل اقتراح هذه الوجبة قليلًا. متابعة؟';

  @override
  String get didNotEatContinue => 'متابعة';

  @override
  String get didNotEatCancel => 'إلغاء';

  @override
  String get didNotEatMarked => 'سُجلت: لم تؤكل';

  @override
  String get badgeFirstLog => 'البداية';

  @override
  String get badgeFirstLogDesc => 'سجّلت أول وجبة لك';

  @override
  String get badgeFirstAchievedDay => 'يوم متوازن';

  @override
  String get badgeFirstAchievedDayDesc => 'يوم بلغت فيه هدفك';

  @override
  String get badgeStreak3 => 'ثلاثة أيام متتالية';

  @override
  String get badgeStreak3Desc => 'ثلاثة أيام متتالية على هدفك';

  @override
  String get badgeStreak7 => 'أسبوع كامل';

  @override
  String get badgeStreak7Desc => 'سبعة أيام متتالية على هدفك';

  @override
  String get badgeStreak14 => 'أسبوعان بثبات';

  @override
  String get badgeStreak14Desc => 'أربعة عشر يومًا متتالية على هدفك';

  @override
  String get badgeStreak30 => 'شهر من الالتزام';

  @override
  String get badgeStreak30Desc => 'ثلاثون يومًا متتالية على هدفك';

  @override
  String get badgeBalancedWeek => 'أسبوع متوازن';

  @override
  String get badgeBalancedWeekDesc => 'خمسة أيام متوازنة خلال سبعة أيام';

  @override
  String get badgeWaterGoal3 => 'صديق الماء';

  @override
  String get badgeWaterGoal3Desc => 'بلغت هدف الماء في ثلاثة أيام';

  @override
  String get badgeWeightTracker => 'متابع وزنه';

  @override
  String get badgeWeightTrackerDesc => 'أربعة أوزان على مدى ثلاثة أسابيع';

  @override
  String get badgeExplorer10 => 'مستكشف النكهات';

  @override
  String get badgeExplorer10Desc => 'جرّبت عشر وجبات مختلفة';

  @override
  String badgeEarnedOn(Object date) {
    return 'حصلت عليها في $date';
  }

  @override
  String badgeProgress(Object current, Object target) {
    return '$current من $target';
  }

  @override
  String get badgeWaterHint => 'حدّد هدف الماء لتبدأ';

  @override
  String badgeCelebrate(Object name) {
    return 'أحسنت! حصلت على $name';
  }

  @override
  String get accountEditProfile => 'تعديل بياناتي';

  @override
  String get editIntro => 'اختر ما تريد تعديله، ثم احفظ';

  @override
  String get editStepAbout => 'عنك';

  @override
  String get editStepMeasure => 'الطول';

  @override
  String get editStepGoal => 'الهدف';

  @override
  String get editStepPace => 'الوزن المستهدف والسرعة';

  @override
  String get editStepActivity => 'النشاط';

  @override
  String get editStepCare => 'الحالات الصحية';

  @override
  String get editStepAllergy => 'الحساسية';

  @override
  String get editStepSafety => 'الإنسولين';

  @override
  String get editStepRhythm => 'يومك';

  @override
  String get editStepFluid => 'الماء مع طبيبك';

  @override
  String get editSave => 'حفظ';

  @override
  String get editDone => 'تم';

  @override
  String get editWeightHint => 'الوزن يُسجّل من شاشة الوزن';

  @override
  String get editSavedNote => 'الخطط القادمة ستُبنى بهدفك الجديد';

  @override
  String get accountAppearance => 'المظهر';

  @override
  String get themeSystem => 'حسب الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get accountDelete => 'حذف الحساب';

  @override
  String get deleteBody =>
      'سيُحذف نهائيًا: ملفك الشخصي، وخططك، وسجلات أكلك، وأوزانك، وسجلات الماء، وما تعلّمه التطبيق من تفاعلاتك على الخادم، وكل بياناتك على هذا الهاتف. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteTypeHint => 'اكتب «حذف» للتأكيد';

  @override
  String get deleteWord => 'حذف';

  @override
  String get deleteConfirm => 'حذف حسابي نهائيًا';

  @override
  String get deletePending =>
      'لديك عناصر لم تُرسل بعد إلى الخادم، وستُحذف أيضًا.';

  @override
  String get deleteFailed =>
      'تعذّر حذف الحساب الآن. لم يُحذف شيء، حاول مرة أخرى.';

  @override
  String get deleteDone => 'حُذف حسابك وكل بياناتك';

  @override
  String get accountAbout => 'عن التطبيق والخصوصية';

  @override
  String get aboutVersionLabel => 'الإصدار';

  @override
  String get aboutDisclaimerTitle => 'تنبيه صحي';

  @override
  String get aboutDisclaimer =>
      'يقدّم التطبيق إرشادات غذائية عامة، ولا يغني عن الطبيب أو أخصائي التغذية. إذا كان لديك السكري أو ارتفاع ضغط الدم أو مرض القلب فاتبع توجيهات فريقك الطبي.';

  @override
  String get aboutDataTitle => 'مصدر البيانات';

  @override
  String aboutData(Object source) {
    return 'القيم الغذائية مبنية على قاعدة بيانات $source.';
  }

  @override
  String get aboutLearnTitle => 'كيف يتعلّم التطبيق منك';

  @override
  String get aboutLearn =>
      'يستفيد التطبيق مما تفعله: الوجبات التي تأكلها، وما تستبدله، وتقييماتك، وما لم تأكله، وما تحفظه. ويختار فقط بين وجبات تجتاز كل القواعد الصحية. حذف حسابك يحذف سجل التعلّم هذا.';

  @override
  String get accountReminders => 'التذكيرات';

  @override
  String get remindersIntro =>
      'كل التذكيرات متوقفة حتى تشغّلها، وقد تصل قبل موعدها أو بعده بقليل.';

  @override
  String get remindersMeals => 'تذكير الوجبات';

  @override
  String get remindersMealsSub => 'في بداية وقت كل وجبة';

  @override
  String get remindersWater => 'تذكير الماء';

  @override
  String get remindersWaterSub => 'كل ساعتين من 9 صباحًا إلى 9 مساءً';

  @override
  String get remindersWeighIn => 'تذكير الوزن الأسبوعي';

  @override
  String get remindersWeighInSub => 'كل جمعة الساعة 9 صباحًا';

  @override
  String get remindersNeedWaterGoal =>
      'حدّد هدف الماء أولًا لتفعيل هذا التذكير';

  @override
  String get remindersDenied =>
      'لم يُسمح بالإشعارات. يمكنك السماح بها من إعدادات التطبيق.';

  @override
  String get remindersOpenSettings => 'فتح الإعدادات';

  @override
  String reminderMealBody(Object meal) {
    return 'حان وقت $meal. وجبتك في خطة اليوم';
  }

  @override
  String get reminderWaterBody => 'وقت كوب ماء';

  @override
  String get reminderWeighInBody => 'وقت وزنك الأسبوعي';

  @override
  String get caloriesTitle => 'السعرات';

  @override
  String macroOfTarget(String target) {
    return ' / $target غ';
  }

  @override
  String get remindersOpen => 'التذكيرات';

  @override
  String streakPill(String count) {
    return '$count أيام متتالية';
  }

  @override
  String mealMetaLine(String kcal, String grams) {
    return '$kcal سعرة · ≈ $grams غ';
  }

  @override
  String waterRemaining(String ml) {
    return 'متبقٍ $ml مل';
  }

  @override
  String get waterGoalReached => 'أحسنت! وصلت هدفك اليوم';

  @override
  String get waterSessions => 'جلسات الشرب';

  @override
  String waterSessionsCount(String done, String total) {
    return '$done من $total';
  }

  @override
  String get waterSessionDone => 'تمت';

  @override
  String get waterSessionLater => 'لاحقًا';

  @override
  String get waterSessionTip =>
      'كوب واحد (نحو 250 مل) في كل مرة يكفي. وزّع الباقي على يومك، ولا حاجة لشرب كمية كبيرة دفعة واحدة.';

  @override
  String get waterAnyAmount => 'أي كمية';

  @override
  String get waterMlUnit => 'مل';

  @override
  String planChartTarget(String kcal) {
    return 'الهدف $kcal';
  }

  @override
  String get adherenceThisWeek => 'التزامك هذا الأسبوع';

  @override
  String get accountHello => 'أهلًا بك';

  @override
  String get accountStreakDays => 'أيام';

  @override
  String get accountGoal => 'هدفي';

  @override
  String get accountHeightWeight => 'الطول والوزن';

  @override
  String get accountActivity => 'نشاطي';

  @override
  String get accountCare => 'ما نراعيه في أكلي';

  @override
  String get accountAvoid => 'ما أتجنبه';

  @override
  String get accountDislikes => 'وجبات لا أحبها';

  @override
  String get accountRhythm => 'مواعيد يومي';

  @override
  String get accountEditShort => 'تعديل';

  @override
  String accountWakeSleep(String sleep, String wake) {
    return 'أستيقظ $wake · أنام $sleep';
  }

  @override
  String get accountDisclaimer =>
      'NutriGuide يساعدك على الأكل الصحي ولا يغني عن استشارة طبيبك أو أخصائي التغذية.';

  @override
  String get genWeekDays => 'أيام الأسبوع';

  @override
  String get onbNameTitle => 'ماذا نناديك؟';

  @override
  String get onbNameSubtitle => 'لنناديك باسمك داخل التطبيق';

  @override
  String get onbNameHint => 'اسمك';

  @override
  String get onbNameSkip => 'تخطي';

  @override
  String get onbNamePrivacy =>
      'اختياري، ويبقى على هاتفك فقط ولا يُرسل إلى الخادم.';

  @override
  String get photoSheetTitle => 'صورتك';

  @override
  String get photoGallery => 'اختر صورة';

  @override
  String get photoCamera => 'التقط صورة';

  @override
  String get photoReset => 'استخدم الرسمة';

  @override
  String get photoPrivacy => 'تبقى صورتك على هاتفك فقط ولا تُرفع إلى الخادم.';

  @override
  String get photoChange => 'تغيير صورتك';

  @override
  String greetName(String name) {
    return 'نهارك سعيد، $name';
  }

  @override
  String get accentTitle => 'لون التطبيق';

  @override
  String get accentAuto => 'حسب هدفي';

  @override
  String get accentEmerald => 'أخضر منعش';

  @override
  String get accentTeal => 'فيروزي هادئ';

  @override
  String get accentPlum => 'برقوقي دافئ';

  @override
  String get accentNote =>
      'يتبع اللون هدفك تلقائيًا. أما ألوان السعرات والبروتين والماء فثابتة دائمًا حتى لا تختلط عليك.';

  @override
  String get themeTitle => 'المظهر';

  @override
  String get smartAddLabel => 'إضافة ذكية';

  @override
  String get smartAddTitle => 'إضافة ذكية';

  @override
  String get smartAddSubtitle => 'اختر طريقة التسجيل';

  @override
  String get smartPhotoTitle => 'صوّر طبقك';

  @override
  String get smartPhotoHint => 'نقدّر مكوّنات طبقك من صورة';

  @override
  String get smartScanTitle => 'امسح منتجًا';

  @override
  String get smartScanHint => 'الباركود يكشف درجة المنتج الصحية';

  @override
  String get smartVoiceTitle => 'تكلّم';

  @override
  String get smartVoiceHint => 'قل ما أكلته بصوتك';

  @override
  String get smartAskTitle => 'اسأل المساعد';

  @override
  String get smartAskHint => 'أسئلة عن أكلك وخطتك';

  @override
  String get smartReadingTitle => 'سجّل قراءة';

  @override
  String get smartReadingHint => 'ضغط الدم أو سكر الدم';

  @override
  String get smartSoon => 'قريبًا';

  @override
  String get smartQuickSection => 'سجّل بسرعة';

  @override
  String get smartSmartSection => 'بالذكاء';

  @override
  String get gradeCapHighLight => 'يوجد عنصر مرتفع، لذا الدرجة لا تتجاوز ج';

  @override
  String get gradeCapHighCondition => 'عنصر مهم لحالتك مرتفع، لذا الدرجة د';

  @override
  String get gradeCapMediumCondition =>
      'عنصر مهم لحالتك متوسط، لذا الدرجة لا تتجاوز ب';

  @override
  String get gradeCapDrinkSugars =>
      'سكريات المشروب متوسطة، لذا الدرجة لا تتجاوز ب';

  @override
  String get healthTitle => 'قراءاتي';

  @override
  String get healthBp => 'الضغط';

  @override
  String get healthGlucose => 'السكر';

  @override
  String get healthAdd => 'أضف قراءة';

  @override
  String get healthEmptyBp => 'لا توجد قراءات ضغط بعد';

  @override
  String get healthEmptyGlucose => 'لا توجد قراءات سكر بعد';

  @override
  String get healthEmptyBody => 'سجّل قراءتك الأولى لتتابع تغيّرها مع أكلك';

  @override
  String healthUrgentBanner(String number) {
    return 'راجع طبيبك أو اتصل بالإسعاف $number إذا شعرت بأعراض';
  }

  @override
  String get healthPending => 'بانتظار الرفع';

  @override
  String get healthRejected => 'لم يقبلها الخادم';

  @override
  String get healthChartOpen => 'الرسم البياني';

  @override
  String get healthLatestTitle => 'آخر قراءة';

  @override
  String get healthLatestEmpty => 'سجّل قراءة ضغط أو سكر';

  @override
  String healthPulseValue(String bpm) {
    return 'النبض $bpm';
  }

  @override
  String get catBpNormal => 'طبيعي';

  @override
  String get catBpElevated => 'مرتفع قليلًا';

  @override
  String get catBpStage1 => 'ارتفاع درجة أولى';

  @override
  String get catBpStage2 => 'ارتفاع درجة ثانية';

  @override
  String get catBpCrisis => 'مرتفع جدًا';

  @override
  String get catGlucoseLow => 'منخفض';

  @override
  String get catGlucoseBelow => 'أقل من الهدف';

  @override
  String get catGlucoseIn => 'ضمن الهدف';

  @override
  String get catGlucoseAbove => 'أعلى من الهدف';

  @override
  String get catGlucoseHigh => 'مرتفع جدًا';

  @override
  String get ctxFasting => 'صائم';

  @override
  String get ctxBeforeMeal => 'قبل الأكل';

  @override
  String get ctxAfterMeal => 'بعد الأكل بساعتين';

  @override
  String get ctxRandom => 'وقت عشوائي';

  @override
  String get readingSheetAdd => 'قراءة جديدة';

  @override
  String get readingSheetEdit => 'تعديل القراءة';

  @override
  String get readingSystolic => 'الانقباضي';

  @override
  String get readingDiastolic => 'الانبساطي';

  @override
  String get readingPulse => 'النبض';

  @override
  String get readingPulseAdd => 'أضف النبض';

  @override
  String get readingPulseRemove => 'بدون نبض';

  @override
  String get readingGlucose => 'سكر الدم';

  @override
  String get readingUnitMmhg => 'ملم زئبق';

  @override
  String get readingUnitMgdl => 'ملغ/دسل';

  @override
  String get readingContext => 'متى قستها؟';

  @override
  String get readingTime => 'الوقت';

  @override
  String get readingSave => 'احفظ';

  @override
  String get readingDelete => 'احذف القراءة';

  @override
  String get readingSaved => 'حُفظت القراءة';

  @override
  String get readingDeleted => 'حُذفت القراءة';

  @override
  String get readingErrorRange => 'القيمة خارج المدى المسموح';

  @override
  String get readingErrorSystolic => 'يجب أن يكون الانقباضي أعلى من الانبساطي';

  @override
  String get readingErrorFuture => 'لا يمكن تسجيل قراءة في المستقبل';

  @override
  String get chartTitle => 'قراءاتك مع أكلك';

  @override
  String get chartWeek => 'أسبوع';

  @override
  String get chartMonth => 'شهر';

  @override
  String get chartTargetBand => 'النطاق المستهدف';

  @override
  String get chartSystolic => 'الانقباضي';

  @override
  String get chartDiastolic => 'الانبساطي';

  @override
  String get chartSodium => 'الملح اليومي';

  @override
  String get chartCarbs => 'الكربوهيدرات اليومية';

  @override
  String get chartEmpty => 'لا توجد قراءات في هذه الفترة';

  @override
  String get chartIntakeNote =>
      'تظهر أعمدة الأكل للأيام التي حُسب التزامها في صفحة تقدّمي';

  @override
  String chartSummary(String count, String days) {
    return '$count أيام فيها قراءات من $days';
  }

  @override
  String get insightsTitle => 'ملاحظة من بياناتك';

  @override
  String get insightsMore => 'سجّل قراءات أكثر لنعطيك ملاحظة';

  @override
  String insightsBp(
    String limit,
    String over,
    String overN,
    String within,
    String withinN,
  ) {
    return 'في الأيام التي تلت تجاوز الملح حدّك ($limit غ) كان متوسط ضغطك الانقباضي صباحًا $over، مقابل $within بعد الأيام الأخرى (عدد القراءات $overN و$withinN).';
  }

  @override
  String insightsGlucose(String max, String mean, String min, String n) {
    return 'بعد وجبات فيها $min–$max غ كربوهيدرات كان متوسط سكرك $mean ملغ/دسل (عدد القراءات $n).';
  }

  @override
  String get insightsDisclaimer => 'ملاحظة وليست تشخيصًا؛ ناقشها مع طبيبك.';

  @override
  String get insightsOffline => 'تظهر الملاحظة عند الاتصال بالإنترنت';

  @override
  String get scanTitle => 'امسح منتجًا';

  @override
  String get scanHint => 'وجّه الكاميرا إلى الباركود';

  @override
  String get scanTorch => 'الإضاءة';

  @override
  String get scanManual => 'أدخل الرقم يدويًا';

  @override
  String get scanManualTitle => 'رقم الباركود';

  @override
  String get scanManualHint => 'من 8 إلى 14 رقمًا';

  @override
  String get scanManualGo => 'ابحث';

  @override
  String get scanInvalidCode => 'رقم الباركود غير صحيح';

  @override
  String get scanHistory => 'آخر ما مسحت';

  @override
  String get scanHistoryEmpty => 'لم تمسح أي منتج بعد';

  @override
  String get cameraWhyTitle => 'نحتاج الكاميرا لقراءة الباركود';

  @override
  String get cameraWhyBody =>
      'نستخدم الكاميرا لقراءة رقم الباركود فقط، ولا نحفظ الصور ولا نرسلها.';

  @override
  String get cameraAllow => 'متابعة';

  @override
  String get cameraDenied =>
      'الكاميرا غير مسموحة. أدخل الرقم يدويًا أو اسمح بها من إعدادات الهاتف.';

  @override
  String get productGradeLabel => 'الدرجة الصحية';

  @override
  String get productGradeUnknown => 'بيانات غير كافية لتقييم المنتج';

  @override
  String get productReasons => 'لماذا هذه الدرجة؟';

  @override
  String get productDrink => 'مشروب';

  @override
  String get lightFat => 'الدهون';

  @override
  String get lightSaturates => 'الدهون المشبعة';

  @override
  String get lightSugars => 'السكريات';

  @override
  String get lightSalt => 'الملح';

  @override
  String get levelLow => 'منخفض';

  @override
  String get levelMedium => 'متوسط';

  @override
  String get levelHigh => 'مرتفع';

  @override
  String get levelUnknown => 'غير معروف';

  @override
  String reasonPer100(String amount) {
    return '$amount غ لكل 100';
  }

  @override
  String reasonPerPortion(String amount) {
    return '$amount غ في الحصة';
  }

  @override
  String reasonCondition(String condition) {
    return 'يهمّك بسبب $condition';
  }

  @override
  String productAllergens(String list) {
    return 'يحتوي على ما تتجنبه: $list';
  }

  @override
  String get portionTitle => 'الكمية';

  @override
  String get portionGrams => 'غرام';

  @override
  String get portionServings => 'حصص';

  @override
  String portionGramsValue(String grams) {
    return '$grams غ';
  }

  @override
  String portionServingsValue(String count) {
    return '$count حصة';
  }

  @override
  String get portionKcal => 'سعرات';

  @override
  String get portionSugar => 'سكر (غ)';

  @override
  String get portionSalt => 'ملح (غ)';

  @override
  String get productAddLog => 'أضف إلى سجلي';

  @override
  String get productAdded => 'أُضيف إلى سجلك';

  @override
  String get productNotFoundTitle => 'لم نجد هذا المنتج';

  @override
  String get productNotFoundBody =>
      'أدخل القيم من جدول القيم الغذائية على العبوة لنقيّمه لك.';

  @override
  String get productPhotoLabel => 'صوّر جدول القيم الغذائية';

  @override
  String get productManualEntry => 'أدخل القيم يدويًا';

  @override
  String get productBusy => 'البحث مشغول الآن، حاول بعد دقيقة';

  @override
  String get productOffline =>
      'لا يوجد اتصال. البحث عن المنتجات يحتاج الإنترنت.';

  @override
  String get productError => 'تعذّر جلب المنتج';

  @override
  String get productRetry => 'حاول مجددًا';

  @override
  String get labelFormTitle => 'قيم المنتج';

  @override
  String get labelFormPer100 => 'القيم لكل 100 غ أو 100 مل';

  @override
  String get labelName => 'اسم المنتج';

  @override
  String get labelEnergy => 'السعرات';

  @override
  String get labelFat => 'الدهون (غ)';

  @override
  String get labelSaturates => 'الدهون المشبعة (غ)';

  @override
  String get labelSugars => 'السكريات (غ)';

  @override
  String get labelSalt => 'الملح (غ)';

  @override
  String get labelCarbs => 'الكربوهيدرات (غ)';

  @override
  String get labelProtein => 'البروتين (غ)';

  @override
  String get labelServing => 'حجم الحصة (غ)';

  @override
  String get labelIsDrink => 'هذا مشروب';

  @override
  String get labelSave => 'احفظ وقيّم';

  @override
  String get labelEnergyRequired => 'أدخل السعرات لكل 100';

  @override
  String get labelInvalid => 'تحقق من القيم';

  @override
  String get devicesTitle => 'الأجهزة الذكية';

  @override
  String get devicesExplain =>
      'نقرأ بياناتك من Health Connect، الذي تكتب فيه ساعتك أو جهاز الضغط أو حساس السكر.';

  @override
  String get devicesMissing => 'Health Connect غير مثبّت على هذا الهاتف.';

  @override
  String get devicesInstall => 'ثبّت Health Connect';

  @override
  String get devicesConnect => 'اتصال';

  @override
  String get devicesSyncNow => 'مزامنة الآن';

  @override
  String get devicesDisconnect => 'قطع الاتصال';

  @override
  String get devicesLastSync => 'آخر مزامنة الآن';

  @override
  String get devicesNotice =>
      'التطبيق ليس جهاز إنذار طبي ولا يراقبك لحظيًا. في الطوارئ اتصل بالإسعاف.';

  @override
  String get devicesHeart => 'نبض القلب';

  @override
  String get devicesSleep => 'النوم';

  @override
  String get devicesSteps => 'الخطوات';

  @override
  String get devicesReadingAlert => 'قراءتك مرتفعة';

  @override
  String get devicesReadingBody =>
      'أعد القياس بعد 5 دقائق وأنت مرتاح. إذا استمرت أو شعرت بأعراض، راجع طبيبك.';

  @override
  String devicesCallAmbulance(String number) {
    return 'اتصال بالإسعاف $number';
  }

  @override
  String get devicesMorning => 'ملخص الصباح عند الاستيقاظ';

  @override
  String get visionGuideTitle => 'صوّر الطبق من الأعلى';

  @override
  String get visionGuideBody => 'صوّر الطبق من الأعلى وفي إضاءة جيدة';

  @override
  String get visionCamera => 'الكاميرا';

  @override
  String get visionGallery => 'المعرض';

  @override
  String get visionAnalysing => 'نتعرف على المكونات...';

  @override
  String get visionHintIngredients => 'نتعرف على المكونات...';

  @override
  String get visionHintAmounts => 'نقدّر الكميات...';

  @override
  String get visionHintMatch => 'نطابقها مع وجباتنا...';

  @override
  String get visionCancel => 'إلغاء';

  @override
  String get visionNotFood => 'هذه الصورة ليست طبق طعام';

  @override
  String get visionDisabled => 'التعرف بالصورة متوقف على هذا الخادم';

  @override
  String visionQuota(String when) {
    return 'انتهت محاولات اليوم. تتجدد عند $when';
  }

  @override
  String get visionOffline => 'التعرّف على الصورة يحتاج اتصالاً بالشبكة';

  @override
  String get visionConsent =>
      'نرسل الصورة إلى نموذج للتعرّف على الطعام، بلا اسمك أو بريدك';

  @override
  String get visionConsentAccept => 'أوافق';

  @override
  String get aiConsentTitle => 'قبل أن نبدأ';

  @override
  String get aiConsentGemini =>
      'تُرسل الأسئلة والصوت والصور إلى مزود الذكاء الاصطناعي المُختار على الخادم (GroqCloud أو Google Gemini).';

  @override
  String get aiConsentReviewers =>
      'قد يحتفظ المزود بالمحتوى وفق سياسة بياناته. لا تصوّر وجوهًا أو وثائق ولا تكتب معلومات شخصية. استخدم بيانات تجريبية عند الاختبار.';

  @override
  String get aiConsentNever =>
      'نقلّل البيانات المرسلة تلقائيًا، وقد نرسل الهدف والحساسيات والحالات الصحية وملخصات تقريبية. تجنّب كتابة معلومات تعرّف بك أو بيانات طبية شخصية.';

  @override
  String get aiConsentNotMedical =>
      'المساعد يعطي معلومات غذائية عامة، وليس نصيحة طبية أو تشخيصًا.';

  @override
  String get aiConsentAdults => 'للبالغين من 18 سنة فما فوق.';

  @override
  String get aiConsentLater => 'ليس الآن';

  @override
  String get visionNoneOfThese => 'ليست أيًا منها';

  @override
  String get visionAddIngredient => 'أضف مكونًا';

  @override
  String get visionLogMeal => 'سجّل الوجبة';

  @override
  String get visionPortionSmall => 'صغيرة';

  @override
  String get visionPortionMedium => 'متوسطة';

  @override
  String get visionPortionLarge => 'كبيرة';

  @override
  String get visionAnchorFist => 'قبضة يد ≈ 150 غ';

  @override
  String get visionAnchorCup => 'كوب ≈ 240 غ';

  @override
  String get visionAnchorSpoon => 'ملعقة كبيرة ≈ 15 غ';

  @override
  String get visionConfidenceLow => 'ثقة منخفضة';

  @override
  String get visionConfidenceMedium => 'ثقة متوسطة';

  @override
  String get visionConfidenceHigh => 'ثقة عالية';

  @override
  String get visionUnmatched => 'اختر المكوّن من البحث قبل التسجيل';

  @override
  String get visionSafe => 'مناسبة لخطتك';

  @override
  String get visionReview => 'راجعها قبل التسجيل';

  @override
  String get visionDelete => 'حذف';

  @override
  String get assistantWelcome => 'مرحبًا، أنا المرشد';

  @override
  String get assistantTyping => 'يكتب الآن...';

  @override
  String get assistantHint => 'اكتب سؤالك';

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantUrgent => 'هذا يحتاج رعاية عاجلة.';

  @override
  String get assistantSources => 'المصادر';

  @override
  String get assistantConfirm => 'تأكيد';

  @override
  String get assistantCancel => 'إلغاء';

  @override
  String get assistantHistory => 'المحادثات السابقة';

  @override
  String get assistantDeleteAll => 'حذف الكل';

  @override
  String get assistantQuota => 'وصلت إلى حد اليوم. تتجدد المحاولات لاحقًا.';

  @override
  String get assistantConsentServerDisabled =>
      'خدمة المرشد غير مفعلة على الخادم. تحقق من AI_ENABLED وAI_PROVIDER ومفتاح Groq أو Gemini في Backend.';

  @override
  String get assistantConsentAgeRestricted =>
      'المرشد متاح للبالغين من عمر 18 عامًا وفق تاريخ الميلاد المسجل.';

  @override
  String get assistantConsentSessionExpired =>
      'انتهت جلسة تسجيل الدخول. سجّل الدخول مرة أخرى.';

  @override
  String get assistantLocalVoice =>
      'الإملاء الصوتي يحتاج إلى مزوّد خارجي. يمكنك كتابة سؤالك هنا.';

  @override
  String get assistantLocalTitle => 'مرشد التطبيق';

  @override
  String get assistantLocalNotice =>
      'يعالج خادم التطبيق سؤالك الحالي فقط، دون إرساله إلى مزوّد خارجي.';

  @override
  String get assistantLocalIntro =>
      'اختر سؤالًا عن وجباتك أو سعراتك أو قراءاتك. يمكنك أيضًا كتابة «اقترح فطور» أو «ما هو نظام داش؟».';

  @override
  String get assistantLocalAction => 'استخدم مرشد التطبيق فقط';

  @override
  String get assistantLocalRetry => 'جرّب السؤال مع مرشد التطبيق فقط';

  @override
  String get assistantProviderUnavailable =>
      'تعذّر إكمال الإجابة من مزوّد الذكاء الاصطناعي. يمكنك إعادة المحاولة أو استخدام مرشد التطبيق.';

  @override
  String get assistantProviderBlocked =>
      'تعذّر الرد على هذا السؤال. جرّب صياغة سؤال آخر عن التغذية.';

  @override
  String get assistantStatusError =>
      'تعذّر التحقق من حالة المرشد. حاول مرة أخرى.';

  @override
  String get assistantInterrupted => 'انقطع الرد قبل اكتماله. أعد المحاولة.';

  @override
  String get assistantError => 'تعذّر الحصول على إجابة. حاول مرة أخرى.';

  @override
  String get assistantNetworkError => 'تعذّر الاتصال. تحقق من الإنترنت.';

  @override
  String get assistantTimeout => 'الخدمة مشغولة أو انتهت مهلة الرد.';

  @override
  String get assistantDisabled => 'المرشد غير متاح لهذا الحساب حاليًا.';

  @override
  String get assistantStopped => 'تم إيقاف انتظار الإجابة.';

  @override
  String get assistantStop => 'إيقاف الرد';

  @override
  String get assistantTooLong => 'اكتب سؤالًا لا يتجاوز 2000 حرف.';

  @override
  String get assistantContextNotice =>
      'تُرسل الرسائل الأخيرة إلى مزود الذكاء الاصطناعي لفهم السياق. لا تكتب بيانات شخصية.';

  @override
  String get assistantCopySource => 'نسخ رابط المصدر';

  @override
  String get assistantHistoryFailed => 'ظهرت الإجابة، لكن تعذّر حفظها محليًا.';

  @override
  String get assistantMic => 'صوت';

  @override
  String get assistantMicWhyTitle => 'نحتاج الميكروفون للكلام';

  @override
  String get assistantMicWhyBody =>
      'نحوّل كلامك إلى نص. التسجيل يُرفع ثم يُحذف من الهاتف، ولا يُرسل السؤال حتى تضغط إرسال.';

  @override
  String get assistantMicDenied => 'لم يُمنح إذن الميكروفون';

  @override
  String get assistantSwapDone => 'تم الاستبدال';

  @override
  String get assistantChipKcal => 'كم باقي من سعراتي؟';

  @override
  String get assistantChipNext => 'شن الوجبة الجاية؟';

  @override
  String get assistantChipReading => 'ملخص آخر 7 أيام للقراءات';

  @override
  String get assistantChipSodium => 'كم الملح المسموح في اليوم؟';

  @override
  String get assistantAskMeal => 'اسأل عن هذه الوجبة';

  @override
  String get assistantToday => 'رؤية اليوم';

  @override
  String get adaptiveTitle => 'سعراتك حسب وزنك الحقيقي';

  @override
  String get adaptiveTrendLegend =>
      'الخط: اتجاه وزنك (متوسط متحرك). النقاط: أوزانك المسجّلة.';

  @override
  String adaptiveInsufficient(
    Object logged,
    Object minDays,
    Object minWeights,
    Object percent,
    Object weights,
  ) {
    return 'نحتاج $minDays يومًا على الأقل تُسجَّل وجباتك في $percent% منها، و$minWeights أوزان. حتى الآن: $logged يومًا مسجّلًا و$weights أوزان.';
  }

  @override
  String get adaptiveUnreliable =>
      'الأرقام لا تبدو مكتملة، ربما لم تُسجَّل كل الوجبات، لذلك لن نقترح أي تغيير.';

  @override
  String adaptiveNoChange(Object target) {
    return 'احتياجك الفعلي قريب من المحسوب، فهدفك الحالي $target سعرة مناسب.';
  }

  @override
  String adaptiveCooldown(Object date) {
    return 'عُدِّل هدفك مؤخرًا. نراجعه من جديد يوم $date.';
  }

  @override
  String get adaptiveAtLimit => 'لا يمكن تعديل هدفك أكثر من ذلك بأمان.';

  @override
  String adaptiveReason(
    Object change,
    Object current,
    Object days,
    Object estimated,
    Object intake,
  ) {
    return 'متوسط ما سجّلته $intake سعرة يوميًا، وتغيّر وزنك $change خلال $days يومًا، فاحتياجك الفعلي حوالي $estimated سعرة بدل $current.';
  }

  @override
  String adaptiveProposal(Object from, Object to) {
    return 'نقترح تغيير هدفك اليومي من $from إلى $to سعرة.';
  }

  @override
  String get adaptiveNote =>
      'لا يتغير شيء إلا بموافقتك، والتغيير لا يتجاوز 150 سعرة في الأسبوع.';

  @override
  String get adaptiveAccept => 'اعتمد الهدف الجديد';

  @override
  String get adaptiveLater => 'ليس الآن';

  @override
  String get adaptiveAccepted => 'تم تحديث هدفك اليومي';

  @override
  String get adaptiveAcceptFailed => 'تعذّر تحديث الهدف، حاول لاحقًا';

  @override
  String get reportTitle => 'تقرير لأخصائي التغذية';

  @override
  String get reportAccountRow => 'تقرير PDF لأخصائي التغذية';

  @override
  String get reportIntro =>
      'ملخص لما سجّلته في التطبيق خلال الفترة التي تختارها، تشاركه مع أخصائي التغذية أو طبيبك.';

  @override
  String get reportPrivacy =>
      'يُنشأ التقرير على هاتفك ولا يُرفع إلى أي خادم، ولا يحتوي بريدك الإلكتروني. أنت تختار مع من تشاركه.';

  @override
  String reportDays(Object days) {
    return 'آخر $days يومًا';
  }

  @override
  String reportPreview(Object logged, Object readings, Object weights) {
    return 'في هذه الفترة: $logged يومًا مسجّلًا، و$weights أوزان، و$readings قراءات.';
  }

  @override
  String get reportShare => 'أنشئ التقرير وشاركه';

  @override
  String get reportBuilding => 'نجهّز التقرير...';

  @override
  String get reportFailed => 'تعذّر إنشاء التقرير';

  @override
  String reportPeriod(Object days, Object from, Object to) {
    return 'الفترة: من $from إلى $to ($days يومًا)';
  }

  @override
  String reportGenerated(Object date) {
    return 'أُنشئ في $date';
  }

  @override
  String get reportDisclaimer =>
      'بيانات سجّلها المستخدم بنفسه في تطبيق NutriGuideAI. ليست تشخيصًا طبيًا.';

  @override
  String get reportProfile => 'الملف الصحي';

  @override
  String get reportGoal => 'الهدف';

  @override
  String get reportConditions => 'الحالات الصحية';

  @override
  String get reportNone => 'لا يوجد';

  @override
  String get reportSex => 'الجنس';

  @override
  String get reportMale => 'ذكر';

  @override
  String get reportFemale => 'أنثى';

  @override
  String get reportHeight => 'الطول';

  @override
  String get reportTarget => 'هدف السعرات اليومي';

  @override
  String get reportWeight => 'الوزن';

  @override
  String reportWeightLine(
    Object change,
    Object count,
    Object first,
    Object last,
  ) {
    return 'أول وزن $first، وآخر وزن $last، والتغيّر $change ($count أوزان).';
  }

  @override
  String get reportNoData => 'لا توجد بيانات في هذه الفترة.';

  @override
  String get reportBp => 'ضغط الدم';

  @override
  String reportBpLine(Object count, Object diastolic, Object systolic) {
    return '$count قراءة، والمتوسط $systolic/$diastolic ملم زئبق.';
  }

  @override
  String get reportGlucose => 'سكر الدم';

  @override
  String reportGlucoseLine(Object count, Object mean) {
    return '$count قراءة، والمتوسط $mean ملغ/دل.';
  }

  @override
  String reportFastingLine(Object mean) {
    return 'متوسط القراءات الصائمة: $mean ملغ/دل.';
  }

  @override
  String get reportCategory => 'التصنيف';

  @override
  String get reportCount => 'العدد';

  @override
  String get reportAdherence => 'الالتزام بالخطة';

  @override
  String reportAdherenceLine(
    Object achieved,
    Object logged,
    Object missed,
    Object partial,
    Object rate,
  ) {
    return '$logged يومًا مسجّلًا: $achieved محقق، $partial جزئي، $missed غير محقق. نسبة الالتزام $rate%.';
  }

  @override
  String get reportNutrients =>
      'السعرات والعناصر الغذائية (متوسط يومي في الأيام المسجّلة)';

  @override
  String get reportItem => 'البند';

  @override
  String get reportMean => 'المتوسط';

  @override
  String get reportKnownDays => 'أيام معروفة';

  @override
  String get reportUnknownDays => 'أيام غير معروفة';

  @override
  String get reportEnergy => 'السعرات (سعرة)';

  @override
  String get reportTargetMean => 'متوسط الهدف';

  @override
  String get reportSodium => 'الصوديوم (ملغ)';

  @override
  String get reportSugars => 'السكريات (غ)';

  @override
  String get reportSatFat => 'الدهون المشبعة (غ)';

  @override
  String get reportFiber => 'الألياف (غ)';

  @override
  String get reportUnknownNote =>
      '«غير معروفة» تعني أن بعض وجبات اليوم ليس لها قيمة معروفة لهذا العنصر، فلا يُحسب اليوم صفرًا.';

  @override
  String get reportTopMeals => 'أكثر الوجبات تناولًا';

  @override
  String reportTimes(Object count) {
    return '$count مرة';
  }

  @override
  String reportLessons(Object count) {
    return 'الدروس المكتملة: $count';
  }

  @override
  String get reportSources =>
      'تصنيف ضغط الدم حسب AHA/ACC 2017 (دون تغيير في إرشادات 2025)، وتصنيف السكر حسب ADA Standards of Care. القيم الغذائية من بيانات USDA.';

  @override
  String reportWeightDown(Object kg) {
    return 'نقص $kg';
  }

  @override
  String reportWeightUp(Object kg) {
    return 'زيادة $kg';
  }

  @override
  String get ramadanAccountRow => 'وضع رمضان';

  @override
  String get ramadanTitle => 'وضع رمضان';

  @override
  String get ramadanIntro =>
      'عند التفعيل تُبنى خطط الأيام القادمة على وجبتين: السحور (40٪ من سعرات اليوم) والإفطار (45٪)، مع وجبة خفيفة واحدة بينهما (15٪). يبقى هدف اليوم وحدود الملح والسكر والدهون كما هي.';

  @override
  String get ramadanSwitch => 'تفعيل وضع رمضان';

  @override
  String get ramadanExistingPlans =>
      'الخطط الموجودة لا تتغير؛ يُطبَّق الوضع على الخطط التي تُنشأ بعد الآن.';

  @override
  String get ramadanSuhoorTime => 'وقت السحور';

  @override
  String get ramadanIftarTime => 'وقت الإفطار';

  @override
  String get ramadanTimesNote =>
      'الأوقات محفوظة على جهازك فقط، وتُستخدم لمواعيد الوجبات وتذكيراتها. تذكيرات الماء في رمضان تكون بين الإفطار والسحور فقط.';

  @override
  String get ramadanDiabetesWarning =>
      'لديك سكري: راجع طبيبك قبل الصيام لتقييم الخطر وضبط الأدوية ومواعيدها. أوقف الصيام فورًا إذا كان سكر الدم أقل من 70 أو أعلى من 300 mg/dL، وأعد القياس بعد ساعة إلى ساعتين.';

  @override
  String get ramadanGeneralNote =>
      'الصيام قرار صحي شخصي. إن كانت لديك حالة في القلب أو ارتفاع في ضغط الدم فاستشر طبيبك قبل الصيام، واشرب الماء بين الإفطار والسحور.';

  @override
  String get ramadanSource =>
      'المصدر: IDF–DAR, Diabetes and Ramadan: Practical Guidelines 2021، ودليل IDF–DAR للصيام الآمن.';

  @override
  String get ramadanSaveFailed =>
      'تعذّر حفظ وضع رمضان. تحقّق من الاتصال وحاول مجددًا.';

  @override
  String get ramadanOn => 'وضع رمضان مفعّل: السحور والإفطار';

  @override
  String get mealSlotSuhoor => 'السحور';

  @override
  String get mealSlotIftar => 'الإفطار';

  @override
  String get lessonTodayTitle => 'مهمة اليوم';

  @override
  String get lessonTodayOpen => 'درس دقيقة واحدة';

  @override
  String get lessonTaskDone => 'أنجزت مهمة اليوم';

  @override
  String get lessonTaskReadingMorning => 'سجّل قراءة ضغط قبل الساعة 12 ظهرًا';

  @override
  String lessonTaskSodium(Object mg) {
    return 'اجعل ملح اليوم أقل من $mg غ';
  }

  @override
  String get lessonTaskAllMeals => 'سجّل كل وجبات خطة اليوم';

  @override
  String get lessonTaskWater => 'اشرب هدف الماء اليوم';

  @override
  String get lessonTaskPostMeal => 'سجّل قراءة سكر بعد الوجبة بساعتين';

  @override
  String get lessonTaskOther => 'أكمل مهمة الدرس';

  @override
  String get lessonTaskPending =>
      'يتحقق التطبيق من سجلاتك ويضع علامة النجاح وحده.';

  @override
  String get lessonTakeaway => 'الخلاصة';

  @override
  String get lessonQuiz => 'سؤال سريع';

  @override
  String get lessonQuizRight => 'إجابة صحيحة';

  @override
  String get lessonQuizWrong => 'ليست هذه؛ سيعود الدرس بعد 3 أيام للمراجعة.';

  @override
  String get lessonTask => 'مهمتك اليوم';

  @override
  String lessonSource(Object name) {
    return 'المصدر: $name';
  }

  @override
  String get lessonDraft => 'مسودة يراجعها الفريق';

  @override
  String get lessonNext => 'التالي';

  @override
  String get lessonFinish => 'تم';

  @override
  String get lessonAllDone => 'أنهيت كل الدروس المتاحة لك. دروس جديدة قريبًا.';

  @override
  String get lessonReview => 'مراجعة';

  @override
  String get lessonSaveFailed => 'تعذّر حفظ تقدّمك، حاول لاحقًا.';

  @override
  String get cookTitle => 'ماذا أطبخ بما عندي؟';

  @override
  String get cookSubtitle => 'اختر مكوناتك ونقترح وجبات تناسبك';

  @override
  String get cookIntro =>
      'اختر المكونات الموجودة عندك، وسنرتب لك وجبات الكتالوج الأنسب: الأكثر استخدامًا لمكوناتك أولًا، ثم الأقرب لما تبقى من سعراتك اليوم. لا تظهر وجبة لا تناسب حساسيتك أو حالتك.';

  @override
  String get cookSearchHint => 'ابحث عن مكوّن';

  @override
  String get cookCommon => 'مكونات شائعة';

  @override
  String get cookSelected => 'عندك';

  @override
  String get cookFind => 'اعرض الوجبات';

  @override
  String cookHave(Object have, Object total) {
    return 'لديك $have من $total';
  }

  @override
  String cookMissing(Object items) {
    return 'ينقصك: $items';
  }

  @override
  String get cookNothingMissing => 'كل المكونات عندك';

  @override
  String cookRemaining(Object kcal) {
    return 'تبقّى لك اليوم $kcal سعرة';
  }

  @override
  String get cookEmpty => 'لا توجد وجبة مناسبة بهذه المكونات. أضف مكونًا آخر.';

  @override
  String get cookAddToPlan => 'أضف للخطة';

  @override
  String cookAdded(Object slot) {
    return 'أُضيفت إلى خطة اليوم بدل $slot';
  }

  @override
  String get cookNoSlot => 'لا توجد في خطة اليوم وجبة مناسبة لاستبدالها.';

  @override
  String get cookRejected => 'لا يمكن إضافتها لخطة اليوم دون تجاوز حدودك.';

  @override
  String get cookFailed => 'تعذّر الاتصال، حاول لاحقًا.';

  @override
  String get assistantTitle => 'المرشد الغذائي';

  @override
  String get assistantAsk => 'اسأل المرشد';

  @override
  String get assistantTodaySubtitle => 'مساعدك الشخصي للتغذية';

  @override
  String get assistantTodayCurrent => 'اسألني عن الوجبة الحالية أو بدائلها.';

  @override
  String get assistantTodayNext => 'هل تحتاج مساعدة في اختيار وجبتك القادمة؟';

  @override
  String get assistantTodaySummary => 'راجع ملخص يومك واسأل عن اختياراتك.';

  @override
  String get assistantTodayGeneral => 'اسأل عن الأكل الصحي وخياراتك الغذائية.';

  @override
  String get assistantChipCurrent => 'ما بدائل وجبتي الحالية؟';

  @override
  String get assistantLogMeal => 'تسجيل وجبة';

  @override
  String get assistantLogWater => 'تسجيل الماء';

  @override
  String get assistantPhoto => 'صورة الطعام';

  @override
  String get assistantLogProposal => 'اقتراح تسجيل الوجبة';

  @override
  String get assistantLogNotSaved =>
      'لم تُسجَّل أي وجبة بعد. اخترها وحدّد الحصة ثم أكّد من شاشة التسجيل.';

  @override
  String get assistantProductTitle => 'تقييم منتج';

  @override
  String get assistantProductMissing => 'لم يتوفر تقييم لهذا المنتج.';

  @override
  String get assistantProductGrade => 'درجة المنتج';

  @override
  String get assistantProductScan => 'افتح ماسح المنتجات';

  @override
  String get assistantReadingsTitle => 'ملخص القراءات المسجلة';

  @override
  String get assistantReadingsPeriod => 'الفترة بالأيام:';

  @override
  String get assistantReadingBp => 'متوسط الانقباضي التقريبي (ملم زئبق)';

  @override
  String get assistantReadingGlucose => 'متوسط السكر التقريبي (ملغ/دل)';

  @override
  String get assistantReadingsCaution =>
      'هذه بيانات وصفية وليست تشخيصًا. راجع القراءات الأصلية مع أخصائي عند الحاجة.';

  @override
  String get assistantReadingsOpen => 'عرض سجل القراءات';

  @override
  String get assistantProgress => 'تقرير التقدم';

  @override
  String get assistantRecipes => 'استعراض الوصفات';

  @override
  String get assistantDeleteConfirmTitle => 'تأكيد حذف المحادثة';

  @override
  String get assistantDeleteConfirmBody =>
      'ستُحذف الرسائل من هذا الجهاز. لا يمكن التراجع عن الحذف.';

  @override
  String get assistantVoiceFailed =>
      'تعذّر تسجيل الصوت أو تحويله إلى نص. جرّب مجددًا.';

  @override
  String get assistantVoiceEmpty =>
      'لم أسمع كلامًا واضحًا، جرّب تسجيلًا جديدًا.';

  @override
  String get assistantSpeak => 'اقرأ الرد بصوت';

  @override
  String get assistantSpeechStop => 'أوقف القراءة';

  @override
  String get assistantSpeechUnavailable =>
      'الصوت غير متاح على هذا الجهاز أو لهذه اللغة.';

  @override
  String get assistantOnline => 'جاهز لأسئلتك';

  @override
  String get assistantNewChat => 'محادثة جديدة';

  @override
  String get assistantIntro =>
      'اسألني عن أكلك وخطتك وقراءاتك. الأرقام تأتي من بيانات التطبيق، وليس من التخمين.';

  @override
  String get assistantThanks => 'شكرًا على رأيك';

  @override
  String get assistantHelpful => 'إجابة مفيدة';

  @override
  String get assistantNotHelpful => 'إجابة غير مفيدة';

  @override
  String get assistantTryInstead => 'أستطيع المساعدة في هذه بدلًا من ذلك';

  @override
  String get assistantMealsTitle => 'وجبات تناسبك';

  @override
  String get assistantNoMeals => 'لم أجد وجبة مناسبة الآن.';

  @override
  String get assistantNoOptions => 'لا توجد بدائل مناسبة الآن.';

  @override
  String get assistantSwapPick => 'اختر البديل';

  @override
  String get assistantSwapFailed => 'تعذّر الاستبدال، حاول لاحقًا.';

  @override
  String get assistantSwapRejected =>
      'لا يمكن هذا الاستبدال دون تجاوز حدودك اليوم.';

  @override
  String get assistantHistoryEmpty => 'لا توجد محادثات محفوظة بعد.';

  @override
  String get assistantHistoryNote => 'المحادثات محفوظة على هاتفك فقط.';

  @override
  String get swipeDelete => 'حذف';

  @override
  String get waterDeleted => 'حُذف الكوب';

  @override
  String get undoAction => 'تراجع';

  @override
  String saltGrams(String grams) {
    return '$grams غ';
  }

  @override
  String saltWithSodium(String grams, String mg) {
    return '$grams غ ملح · $mg ملغ صوديوم';
  }

  @override
  String get reportSalt => 'الملح (غ)';

  @override
  String get waterChooseAmount => 'اختر كمية الماء';

  @override
  String get waterQuickHint =>
      'اضغط لاختيار كمية، أو اضغط مطولًا واسحب ثم ارفع إصبعك للتسجيل.';

  @override
  String get waterDragHint =>
      'اسحب إلى الكمية ثم ارفع إصبعك. ارفع خارج الخيارات للإلغاء.';

  @override
  String get waterQuickStandard => 'زجاجة صغيرة';

  @override
  String get waterQuickTitle => 'تسجيل سريع';

  @override
  String get waterIncreaseAmount => 'زيادة الكمية 50 مل';

  @override
  String get waterDecreaseAmount => 'تقليل الكمية 50 مل';

  @override
  String get waterLoggingHelp => 'حول تسجيل الماء';

  @override
  String get onbBasicsSubtitle =>
      'بيانات جسمك وهدفك في خطوة واحدة. يمكنك تعديل التفاصيل في أي وقت.';

  @override
  String get onbBirthDate => 'تاريخ الميلاد';

  @override
  String get onbRoutineTitle => 'يومك وتفضيلاتك';

  @override
  String get onbRoutineSubtitle =>
      'اضبط نشاطك ومواعيدك، وافتح التفاصيل التي تحتاجها.';

  @override
  String get onbDetailsRequired => 'أكمل التفاصيل المطلوبة للمتابعة';

  @override
  String get onbChooseHealth => 'اختر الحالات المناسبة أو «لا شيء»';

  @override
  String get onbNoAllergies => 'لم تُحدد مكونات لتجنبها';

  @override
  String onbPaceSummary(String rate) {
    return '$rate كجم أسبوعيًا';
  }

  @override
  String get onbHelp => 'توضيح';

  @override
  String get onbDifferentTimes => 'اختر وقتين مختلفين للنوم والاستيقاظ';

  @override
  String get onbReviewDetails => 'مراجعة التفاصيل';

  @override
  String get uiSummaryInfoTitle => 'كيف أقرأ ملخص اليوم؟';

  @override
  String get uiSummaryInfoBody =>
      'المأكول هو مجموع الوجبات التي سجلتها اليوم، والمتبقي هو ما بقي من هدفك اليومي. تُضاف التسجيلات المحفوظة على الجهاز إلى العرض أثناء انتظار المزامنة. القيم الغذائية مأخوذة من بيانات الوجبات وأهداف حسابك.';

  @override
  String get uiPlanInfoTitle => 'عن خطة الوجبات';

  @override
  String get uiPlanInfoBody =>
      'تعرض الخطة وجبات تناسب بيانات حسابك وتفضيلاتك والقيود الصحية المسجلة. يمكنك فتح تفاصيل أي وجبة أو اختيار بديل من البدائل المتاحة. يعيد التطبيق التحقق من حدود اليوم عند الاستبدال.';

  @override
  String get uiProgressSubtitle => 'وجباتك ووزنك وإنجازاتك في مكان واحد';

  @override
  String get uiAccountSubtitle => 'بياناتك وتفضيلاتك وإعدادات التطبيق';

  @override
  String get waterHistory => 'السجل';

  @override
  String get waterCardGestureHint => 'انقر لاختيار كمية، أو اضغط مطولًا واسحب';

  @override
  String get customNutritionCouldNotCompleteTheAction =>
      'تعذر إتمام العملية. تحقق من الاتصال أو حدّث الخطة.';

  @override
  String get customNutritionCancel => 'إلغاء';

  @override
  String get customNutritionConfirm => 'تأكيد';

  @override
  String get customNutritionServings => 'عدد الحصص';

  @override
  String get customNutritionDietitianPlanUserEntered =>
      'خطة أخصائي (أدخلها المستخدم)';

  @override
  String get customNutritionPersonalPlan => 'خطة شخصية';

  @override
  String get customNutritionMealsLogged => 'وجبات مسجلة';

  @override
  String get customNutritionPlannedEnergy => 'السعرات المخططة';

  @override
  String get customNutritionIncomplete => 'غير مكتملة';

  @override
  String get customNutritionSeparatePlanTarget => 'هدف الخطة المنفصل';

  @override
  String get customNutritionPlannedPortion => 'المخطط';

  @override
  String get customNutritionRecordedPortion => 'الكمية التي تناولتها';

  @override
  String get customNutritionServings2 => 'حصة';

  @override
  String get customNutritionAwaitingSyncOrReview =>
      'بانتظار المزامنة أو المراجعة';

  @override
  String get customNutritionUndo => 'تراجع';

  @override
  String get customNutritionIAteIt => 'أكلتها';

  @override
  String get customNutritionEditReplace => 'تعديل / استبدال';

  @override
  String get customNutritionCorrectPortion => 'تصحيح الحصة';

  @override
  String get customNutritionUndoThisMealLog => 'حذف تسجيل هذه الوجبة؟';

  @override
  String get customNutritionYourEditsAreNotDietitian =>
      'تعديلك ليس معتمداً من الأخصائي.';

  @override
  String get customNutritionAddPlannedMeal => 'إضافة وجبة للخطة';

  @override
  String get customNutritionReturnToSystemPlansFrom =>
      'العودة إلى خطة النظام من هذا التاريخ؟ تبقى التسجيلات السابقة محفوظة.';

  @override
  String get customNutritionReturnToSystemPlan => 'العودة لخطة النظام';

  @override
  String get customNutritionChooseMatchingIngredient => 'اختر المكون المطابق';

  @override
  String get customNutritionNoResults => 'لا توجد نتائج';

  @override
  String get customNutritionCheckTheNameNumbersAnd =>
      'تحقق من الاسم والأرقام وتنسيق الوجبات.';

  @override
  String get customNutritionCouldNotCompleteTheAction2 =>
      'تعذر إتمام العملية. تحقق من الاتصال أو الصلاحيات وحاول مرة أخرى.';

  @override
  String get customNutritionReviewWarnings => 'راجع التحذيرات';

  @override
  String get customNutritionActivatePlan => 'تفعيل الخطة';

  @override
  String get customNutritionConfirmWarnings => 'تأكيد التحذيرات';

  @override
  String get customNutritionImportPhoto => 'استيراد صورة';

  @override
  String get customNutritionThePhotoWillBeSent =>
      'سترسل الصورة إلى مزود الذكاء الاصطناعي. احذف الأسماء والبيانات الشخصية أولاً. راجع النص المستخرج قبل الحفظ.';

  @override
  String get customNutritionImportPdf => 'استيراد PDF';

  @override
  String get customNutritionUpTo5PagesAnd =>
      'حتى 5 صفحات و10 MB. سترسل صور الصفحات لمزود الذكاء الاصطناعي، صفحة لكل طلب. أزل البيانات الشخصية قبل الاختيار.';

  @override
  String get customNutritionSavedMeals => 'وجباتي المحفوظة';

  @override
  String get customNutritionNoSavedMeals => 'لا توجد وجبات';

  @override
  String get customNutritionSavedPlans => 'الخطط المحفوظة';

  @override
  String get customNutritionNoSavedPlans => 'لا توجد خطط';

  @override
  String get customNutritionCustomPlan => 'خطة خاصة';

  @override
  String get customNutritionCustomMeal => 'وجبة خاصة';

  @override
  String get customNutritionOpenSavedItems => 'فتح المحفوظات';

  @override
  String get customNutritionName => 'الاسم';

  @override
  String get customNutritionPersonal => 'شخصية';

  @override
  String get customNutritionDietitianUserEntered =>
      'من الأخصائي (إدخال المستخدم)';

  @override
  String get customNutritionOneMealPerLineBlank =>
      'وجبة في كل سطر، وسطر فارغ بين الأيام. اختياري: 08:00 | BREAKFAST | اسم الوجبة. يمكن لصق نص من PDF ومراجعته.';

  @override
  String get customNutritionExtractTextFromPhoto => 'استخراج نص من صورة';

  @override
  String get customNutritionMealsToReview => 'الوجبات للمراجعة';

  @override
  String get customNutritionSeparatePlanTargetOptional =>
      'هدف الخطة المنفصل (اختياري)';

  @override
  String get customNutritionStartDate => 'تاريخ البدء';

  @override
  String get customNutritionDays192 => 'عدد الأيام (1–92)';

  @override
  String get customNutritionRepeatSchedule => 'تكرار جدول الوجبات';

  @override
  String get customNutritionLeaveUnknownValuesBlankValues =>
      'اترك القيم غير المعروفة فارغة. القيم لكل حصة من إدخالك.';

  @override
  String get customNutritionEnterIngredients => 'إدخال المكونات';

  @override
  String get customNutritionIngredientName => 'اسم المكون';

  @override
  String get customNutritionGrams => 'الجرام';

  @override
  String get customNutritionSearchCatalogAndAdd => 'بحث في الكتالوج وإضافة';

  @override
  String get customNutritionAddUnmatchedIngredient => 'إضافة باسم فقط';

  @override
  String get customNutritionEnergyKcal => 'السعرات (kcal)';

  @override
  String get customNutritionProteinG => 'البروتين (g)';

  @override
  String get customNutritionCarbsG => 'الكربوهيدرات (g)';

  @override
  String get customNutritionFatG => 'الدهون (g)';

  @override
  String get customNutritionFiberG => 'الألياف (g)';

  @override
  String get customNutritionSodiumMg => 'الصوديوم (mg)';

  @override
  String get customNutritionSugarsG => 'السكريات (g)';

  @override
  String get customNutritionSaturatedFatG => 'الدهون المشبعة (g)';

  @override
  String get customNutritionPreviewPerServingValues => 'معاينة القيم للحصة';

  @override
  String get customNutritionEnergyPerServing => 'سعرات الحصة';

  @override
  String get customNutritionCompleteData => 'قيم مكتملة';

  @override
  String get customNutritionIncompleteData => 'قيم غير مكتملة';

  @override
  String get customNutritionDeleteSavedMeal => 'حذف الوجبة المحفوظة';

  @override
  String get customNutritionPastLogsWillRemain => 'لن تحذف تسجيلاتك السابقة.';

  @override
  String get customNutritionDeleteFromLibrary => 'حذف من مكتبتي';

  @override
  String get customNutritionOptionalTime => 'وقت اختياري';

  @override
  String get customNutritionSaveToMyLibrary => 'حفظ في مكتبتي';

  @override
  String get customNutritionLogAsEaten => 'تسجيل أنني أكلتها';

  @override
  String get customNutritionSaveDraftOnly => 'حفظ المسودة فقط';

  @override
  String get customNutritionSaveAndActivateAfterReview =>
      'حفظ وتفعيل بعد المراجعة';

  @override
  String get customNutritionConfirmMeal => 'تأكيد الوجبة';

  @override
  String get customNutritionBreakfast => 'فطور';

  @override
  String get customNutritionLunch => 'غداء';

  @override
  String get customNutritionDinner => 'عشاء';

  @override
  String get customNutritionSnack => 'وجبة خفيفة';

  @override
  String get customNutritionThisIsAUserEntered =>
      'هذه خطة مدخلة وليست اعتماداً طبياً. راجع القيم والحساسية مع الأخصائي؛ لن تتغير أهداف التطبيق.';

  @override
  String get customNutritionConfirmedIntake => 'ملخص التسجيلات المؤكدة';

  @override
  String get customNutritionEnergy => 'السعرات';

  @override
  String get customNutritionProtein => 'البروتين';

  @override
  String get customNutritionCarbs => 'الكربوهيدرات';

  @override
  String get customNutritionFat => 'الدهون';

  @override
  String get customNutritionAppTarget => 'هدف التطبيق';

  @override
  String get customNutritionMeansIncompleteDataPendingLogs =>
      '— تعني أن القيمة غير مكتملة. التسجيلات المعلقة غير مؤكدة.';

  @override
  String get customNutritionManageCustomPlan => 'إدارة خطة خاصة';

  @override
  String get customNutritionLogOrSaveARecipe => 'سجل أو احفظ وصفة';

  @override
  String get customNutritionEnterOrImportASchedule => 'أدخل جدولاً أو استورده';

  @override
  String get customNutritionWhatIsMyPlanToday => 'ما هي وجبات اليوم';

  @override
  String get planTitleField => 'اسم الخطة';

  @override
  String get planTitleHint => 'مثال، خطة الأسبوع';

  @override
  String get planSource => 'من أعدّ الخطة؟';

  @override
  String get planSelf => 'أنا';

  @override
  String get planExpert => 'أخصائي تغذية';

  @override
  String get planMenu => 'جدول الوجبات';

  @override
  String get planDayLabel => 'اليوم';

  @override
  String get planAddDay => 'يوم جديد';

  @override
  String get planCopyDay => 'نسخ اليوم';

  @override
  String get planRemoveDay => 'حذف اليوم';

  @override
  String get planRemoveMeal => 'حذف الوجبة';

  @override
  String get planImport => 'استيراد';

  @override
  String get planPaste => 'لصق نص';

  @override
  String get planPhoto => 'صورة';

  @override
  String get planParse => 'مراجعة الوجبات';

  @override
  String get planImportHelp =>
      'اكتب وجبة في كل سطر، وافصل الأيام بسطر فارغ. راجع النوع والوقت بعد الاستيراد.';

  @override
  String get planExample => '٨:٠٠ فطور: بيض وخبز\nغداء: أرز ودجاج';

  @override
  String get planImportLine => 'راجع اسم الوجبة والوقت في السطر';

  @override
  String get planImportLimit =>
      'أدخل من يوم إلى ٣١ يومًا، وبحد أقصى ٢٠ وجبة يوميًا و١٢٠٠٠ حرف للنص.';

  @override
  String get planImportFailed =>
      'تعذر استخراج النص. تحقق من الملف واتصالك وتفعيل خدمة الصور، أو الصق النص يدويًا.';

  @override
  String get planAppend => 'إضافة الأيام المستوردة إلى نهاية الجدول';

  @override
  String get planReview => 'مراجعة الخطة';

  @override
  String get planContinue => 'متابعة للمراجعة';

  @override
  String get planEmptyDay => 'أضف وجبة واحدة على الأقل لهذا اليوم.';

  @override
  String get planMissing => 'اختر نوع الوجبة';

  @override
  String get planNameError => 'أدخل اسمًا من ١ إلى ١٢٠ حرفًا.';

  @override
  String get planSlot => 'نوع الوجبة';

  @override
  String get planMealName => 'اسم الوجبة';

  @override
  String get planMealHint => 'مثال، بيض وخبز';

  @override
  String get planPortionError =>
      'أدخل عدد الحصص من ٠٫٠٠١ إلى ١٠، بثلاث منازل عشرية كحد أقصى.';

  @override
  String get planSaveMeal => 'حفظ الوجبة في الجدول';

  @override
  String get planNutrition => 'المكونات والقيم الغذائية';

  @override
  String get planUnknown => 'السعرات غير معروفة';

  @override
  String get planNoEstimate =>
      'الاسم وحده لا يكفي لحساب السعرات. أضف مكونات من الدليل أو أدخل القيم لكل حصة.';

  @override
  String get planTimeClear => 'إزالة الوقت';

  @override
  String get planEdit => 'تعديل';

  @override
  String get planDates => 'موعد التطبيق';

  @override
  String get planEnd => 'آخر يوم';

  @override
  String get planTarget => 'السعرات اليومية للخطة (اختياري)';

  @override
  String get planTargetHelp => 'سعرة حرارية يوميًا. لن يتغير هدف التطبيق.';

  @override
  String get planTargetError =>
      'أدخل قيمة أكبر من صفر وحتى ١٠٠٠٠، أو اترك الحقل فارغًا.';

  @override
  String get planDuration => 'إجمالي أيام التطبيق';

  @override
  String get planDurationError =>
      'اختر مدة أطول من الجدول وحتى ٩٢ يومًا، أو أوقف التكرار.';

  @override
  String get planCycle => 'يتكرر الجدول بالترتيب حتى آخر يوم.';

  @override
  String get planDayCount => 'عدد أيام الجدول';

  @override
  String get planMealCount => 'عدد الوجبات';

  @override
  String get planConfirmPeriod =>
      'سيحل هذا الجدول محل خطة الأيام المحددة. تبقى تسجيلاتك السابقة محفوظة.';

  @override
  String get planDraftDone => 'حُفظت الخطة في المحفوظات دون تفعيل.';

  @override
  String get planActiveDone => 'تم تفعيل الخطة للفترة المحددة.';

  @override
  String get planDraftPending =>
      'تم حفظ الخطة ولم تُفعّل. راجعها أو حاول التفعيل مجددًا.';

  @override
  String get planConflict =>
      'حُفظت الخطة دون تفعيل. توجد وجبة مسجّلة ضمن الفترة، اختر تاريخًا لاحقًا.';

  @override
  String get planDiscard => 'تجاهل التعديلات غير المحفوظة؟';

  @override
  String get planSavedUpdate => 'سيتم تحديث الخطة المحفوظة عند الحفظ.';

  @override
  String get planWarnAllergen => 'يتعارض مع حساسية مسجّلة';

  @override
  String get planWarnMissing => 'لم نتمكن من التحقق من مكونات الوجبة';

  @override
  String get planWarnExcluded => 'تحتوي الوجبة على مكوّن مستبعد';

  @override
  String get planWarnCondition => 'راجع هذا المكوّن مع الأخصائي';

  @override
  String get planWarnLimits => 'تعذّر التحقق من الحدود الصحية';

  @override
  String get planWarnEnergy => 'السعرات غير مكتملة للوجبة';

  @override
  String get planWarnNutrient => 'قيمة غذائية غير معروفة';

  @override
  String get planWarnMeal => 'تجاوز حد الوجبة';

  @override
  String get planWarnDay => 'تجاوز الحد اليومي';

  @override
  String get planAddMore => 'إضافة وجبة';

  @override
  String get planNumberError =>
      'استخدم رقمًا موجبًا أو صفرًا وبحد أقصى ٣ منازل عشرية.';

  @override
  String get planLimit => 'وصلت إلى الحد الأقصى للجدول.';

  @override
  String get planSelectSource => 'اختر طريقة الاستيراد';

  @override
  String get planByIngredients => 'حسب المكونات';

  @override
  String get planCheckActivation =>
      'حُفظت الخطة. تعذّر تأكيد التفعيل، تحقّق من الجدول قبل المحاولة مجددًا.';

  @override
  String get planIngredientError =>
      'اختر مكوّنًا وأدخل وزنه بالجرام من ٠٫٠٠١ إلى ٣٠٠٠. الحد الأقصى ٢٠ مكوّنًا.';

  @override
  String get planPendingIngredient =>
      'أضف المكوّن المكتوب إلى القائمة أو امسح حقليه قبل الحفظ.';
}
