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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
  ];

  /// Application name shown in the interface.
  ///
  /// In ar, this message translates to:
  /// **'NutriGuide'**
  String get appTitle;

  /// Accessibility label while the health check is running.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الخادم'**
  String get serverCheckLoading;

  /// Shown when GET /api/v1/health succeeds on a compatible API.
  ///
  /// In ar, this message translates to:
  /// **'الخادم متصل'**
  String get serverCheckConnected;

  /// Shown when the server API major version is not 1.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق يحتاج تحديثًا'**
  String get serverCheckNeedsUpdate;

  /// Button that repeats the health check.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get serverCheckRetry;

  /// Label for the API version value.
  ///
  /// In ar, this message translates to:
  /// **'إصدار الواجهة'**
  String get serverCheckApiVersionLabel;

  /// Label for the catalog dataset version.
  ///
  /// In ar, this message translates to:
  /// **'إصدار الكتالوج'**
  String get serverCheckDatasetVersionLabel;

  /// Label for the default planner name.
  ///
  /// In ar, this message translates to:
  /// **'المخطّط'**
  String get serverCheckPlannerLabel;

  /// Placeholder when a health field is null.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف'**
  String get serverCheckUnknownValue;

  /// No description provided for @failureRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'طلبات كثيرة. حاول بعد قليل.'**
  String get failureRateLimited;

  /// No description provided for @failurePlannerBusy.
  ///
  /// In ar, this message translates to:
  /// **'المخطّط مشغول الآن. حاول بعد قليل.'**
  String get failurePlannerBusy;

  /// No description provided for @failurePlannerTimeout.
  ///
  /// In ar, this message translates to:
  /// **'تعذر بناء الخطة الآن، حاول مرة أخرى بعد قليل.'**
  String get failurePlannerTimeout;

  /// No description provided for @failureNotEligible.
  ///
  /// In ar, this message translates to:
  /// **'الخطة الشخصية غير متاحة لهذا الحساب.'**
  String get failureNotEligible;

  /// No description provided for @failureNoTarget.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد هدف سعرات بعد.'**
  String get failureNoTarget;

  /// No description provided for @failureConditionConflict.
  ///
  /// In ar, this message translates to:
  /// **'الحالات الصحية تتعارض مع بناء خطة شخصية.'**
  String get failureConditionConflict;

  /// No description provided for @failureNoFeasiblePlan.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة تناسب حدود هذا اليوم.'**
  String get failureNoFeasiblePlan;

  /// No description provided for @failureSwapRejected.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن هذا الاستبدال لأنه يتجاوز حدود يومك.'**
  String get failureSwapRejected;

  /// No description provided for @failurePlanItemNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم تعد هذه الوجبة في الخطة.'**
  String get failurePlanItemNotFound;

  /// No description provided for @failurePlanItemAlreadyLogged.
  ///
  /// In ar, this message translates to:
  /// **'سجلت هذه الوجبة، لا يمكن استبدالها.'**
  String get failurePlanItemAlreadyLogged;

  /// No description provided for @failureUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول من جديد.'**
  String get failureUnauthorized;

  /// No description provided for @failureTokenReused.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة لأسباب أمنية. سجّل الدخول من جديد.'**
  String get failureTokenReused;

  /// No description provided for @failureValidation.
  ///
  /// In ar, this message translates to:
  /// **'بعض البيانات غير صالحة.'**
  String get failureValidation;

  /// No description provided for @failureServiceUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة غير متاحة الآن. حاول لاحقًا.'**
  String get failureServiceUnavailable;

  /// No description provided for @failureInternal.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في الخادم. حاول لاحقًا.'**
  String get failureInternal;

  /// No description provided for @failureNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالخادم.'**
  String get failureNetwork;

  /// No description provided for @failureTimeout.
  ///
  /// In ar, this message translates to:
  /// **'انتهت مهلة الاتصال بالخادم.'**
  String get failureTimeout;

  /// No description provided for @failureUnexpectedResponse.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قراءة رد الخادم.'**
  String get failureUnexpectedResponse;

  /// No description provided for @failureGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع.'**
  String get failureGeneric;

  /// Rate limit message when Retry-After is known.
  ///
  /// In ar, this message translates to:
  /// **'{seconds, plural, zero{محاولات كثيرة. حاول بعد {seconds} ثانية.} one{محاولات كثيرة. حاول بعد ثانية واحدة.} two{محاولات كثيرة. حاول بعد ثانيتين.} few{محاولات كثيرة. حاول بعد {seconds} ثوانٍ.} many{محاولات كثيرة. حاول بعد {seconds} ثانية.} other{محاولات كثيرة. حاول بعد {seconds} ثانية.}}'**
  String failureRateLimitedSeconds(int seconds);

  /// No description provided for @failureEmailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجل مسبقًا. سجّل الدخول بدلًا من ذلك.'**
  String get failureEmailTaken;

  /// No description provided for @failureInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة.'**
  String get failureInvalidCredentials;

  /// No description provided for @failureTokenInvalid.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول من جديد.'**
  String get failureTokenInvalid;

  /// No description provided for @splashLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ فتح التطبيق'**
  String get splashLoading;

  /// No description provided for @welcomeSlide1Title.
  ///
  /// In ar, this message translates to:
  /// **'خطة تُبنى لك أنت'**
  String get welcomeSlide1Title;

  /// No description provided for @welcomeSlide1Body.
  ///
  /// In ar, this message translates to:
  /// **'محرك ذكي يختار وجباتك من مطبخنا المحلي حسب جسمك وهدفك وما تحب.'**
  String get welcomeSlide1Body;

  /// No description provided for @welcomeSlide2Title.
  ///
  /// In ar, this message translates to:
  /// **'تناسب يومك'**
  String get welcomeSlide2Title;

  /// No description provided for @welcomeSlide2Body.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد الوجبات والماء تُرتب حسب وقت استيقاظك ونومك.'**
  String get welcomeSlide2Body;

  /// No description provided for @welcomeSlide3Title.
  ///
  /// In ar, this message translates to:
  /// **'ترى تقدمك'**
  String get welcomeSlide3Title;

  /// No description provided for @welcomeSlide3Body.
  ///
  /// In ar, this message translates to:
  /// **'رسوم واضحة وتقرير أسبوعي وإنجازات تحفزك.'**
  String get welcomeSlide3Body;

  /// No description provided for @welcomeStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ رحلتك'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لدي حساب'**
  String get welcomeHaveAccount;

  /// No description provided for @authBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get authBack;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة واحدة، ثم نبني خطتك'**
  String get registerSubtitle;

  /// No description provided for @registerSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get registerSubmit;

  /// No description provided for @registerFooterPrompt.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟'**
  String get registerFooterPrompt;

  /// No description provided for @registerFooterAction.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك'**
  String get registerFooterAction;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بعودتك'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل دخولك لتكمل خطتك'**
  String get loginSubtitle;

  /// No description provided for @loginSubmit.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginSubmit;

  /// No description provided for @loginFooterPrompt.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get loginFooterPrompt;

  /// No description provided for @loginFooterAction.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابًا'**
  String get loginFooterAction;

  /// No description provided for @authEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get authHidePassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'٨ أحرف على الأقل'**
  String get authPasswordHint;

  /// No description provided for @authEmailRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الإلكتروني.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صالح.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور.'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'٨ أحرف على الأقل.'**
  String get authPasswordTooShort;

  /// No description provided for @authPasswordTooLong.
  ///
  /// In ar, this message translates to:
  /// **'١٢٨ حرفًا كحد أقصى.'**
  String get authPasswordTooLong;

  /// No description provided for @authPasswordInvalid.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور غير صالحة.'**
  String get authPasswordInvalid;

  /// No description provided for @homeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا'**
  String get homeGreeting;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get logout;

  /// No description provided for @failureTargetValidation.
  ///
  /// In ar, this message translates to:
  /// **'الوزن المستهدف أو السرعة غير صالحة.'**
  String get failureTargetValidation;

  /// No description provided for @failureNoWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن غير موجود. حاول مرة أخرى.'**
  String get failureNoWeight;

  /// No description provided for @failureInvalidTimezone.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الزمنية غير مقبولة.'**
  String get failureInvalidTimezone;

  /// No description provided for @failureUnknownCode.
  ///
  /// In ar, this message translates to:
  /// **'أحد الاختيارات غير معروف.'**
  String get failureUnknownCode;

  /// No description provided for @failureProfileNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الملف غير موجود.'**
  String get failureProfileNotFound;

  /// No description provided for @failureMealNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه الوجبة لم تعد في الكتالوج.'**
  String get failureMealNotFound;

  /// No description provided for @onbContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get onbContinue;

  /// No description provided for @onbBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get onbBack;

  /// No description provided for @onbRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get onbRetry;

  /// No description provided for @onbStepProgress.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {current} من {total}'**
  String onbStepProgress(int current, int total);

  /// No description provided for @onbChecking.
  ///
  /// In ar, this message translates to:
  /// **'نتحقق من حسابك...'**
  String get onbChecking;

  /// No description provided for @onbCalculating.
  ///
  /// In ar, this message translates to:
  /// **'نحسب احتياجاتك...'**
  String get onbCalculating;

  /// No description provided for @onbReferenceError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قوائم الإعداد.'**
  String get onbReferenceError;

  /// No description provided for @onbJustForYou.
  ///
  /// In ar, this message translates to:
  /// **'سؤال خاص بك'**
  String get onbJustForYou;

  /// No description provided for @onbBecauseWeight.
  ///
  /// In ar, this message translates to:
  /// **'لأن هدفك تغيير الوزن'**
  String get onbBecauseWeight;

  /// No description provided for @onbBecauseHeart.
  ///
  /// In ar, this message translates to:
  /// **'لأن صحة القلب تحتاج متابعة الماء مع الطبيب'**
  String get onbBecauseHeart;

  /// No description provided for @onbAboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عرّفنا بنفسك'**
  String get onbAboutTitle;

  /// No description provided for @onbAboutSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الجنس والعمر يغيران احتياجك اليومي من الطاقة'**
  String get onbAboutSubtitle;

  /// No description provided for @onbSexMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get onbSexMale;

  /// No description provided for @onbSexFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get onbSexFemale;

  /// No description provided for @onbAge.
  ///
  /// In ar, this message translates to:
  /// **'العمر: {age} سنة'**
  String onbAge(String age);

  /// No description provided for @onbMeasureTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطول والوزن'**
  String get onbMeasureTitle;

  /// No description provided for @onbMeasureSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نحسب بهما احتياجك ونتابع تقدمك'**
  String get onbMeasureSubtitle;

  /// No description provided for @onbHeight.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get onbHeight;

  /// No description provided for @onbWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get onbWeight;

  /// No description provided for @onbCm.
  ///
  /// In ar, this message translates to:
  /// **'سم'**
  String get onbCm;

  /// No description provided for @onbKg.
  ///
  /// In ar, this message translates to:
  /// **'كغ'**
  String get onbKg;

  /// No description provided for @onbBmi.
  ///
  /// In ar, this message translates to:
  /// **'مؤشر كتلة الجسم'**
  String get onbBmi;

  /// No description provided for @onbBmiUnder.
  ///
  /// In ar, this message translates to:
  /// **'أقل من الطبيعي'**
  String get onbBmiUnder;

  /// No description provided for @onbBmiNormal.
  ///
  /// In ar, this message translates to:
  /// **'طبيعي'**
  String get onbBmiNormal;

  /// No description provided for @onbBmiOver.
  ///
  /// In ar, this message translates to:
  /// **'فوق الطبيعي'**
  String get onbBmiOver;

  /// No description provided for @onbBmiHigh.
  ///
  /// In ar, this message translates to:
  /// **'مرتفع'**
  String get onbBmiHigh;

  /// No description provided for @onbBmiExplainTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما هو مؤشر كتلة الجسم؟'**
  String get onbBmiExplainTitle;

  /// No description provided for @onbBmiExplainBody.
  ///
  /// In ar, this message translates to:
  /// **'رقم تقريبي من الوزن والطول (الوزن ÷ مربع الطول بالمتر). نستخدمه دليلًا عامًا فقط، فهو لا يقيس الدهون ولا العضلات.'**
  String get onbBmiExplainBody;

  /// No description provided for @onbGoalTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{ما هدفكِ؟} other{ما هدفك؟}}'**
  String onbGoalTitle(String sex);

  /// No description provided for @onbGoalSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نبني سعراتك اليومية حول هدفك'**
  String get onbGoalSubtitle;

  /// No description provided for @onbGoalLose.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص الوزن'**
  String get onbGoalLose;

  /// No description provided for @onbGoalLoseBody.
  ///
  /// In ar, this message translates to:
  /// **'سعرات أقل قليلًا من احتياجك، بوتيرة معتدلة'**
  String get onbGoalLoseBody;

  /// No description provided for @onbGoalMaintain.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة على وزني'**
  String get onbGoalMaintain;

  /// No description provided for @onbGoalMaintainBody.
  ///
  /// In ar, this message translates to:
  /// **'سعرات على قدر احتياجك لتحافظ على وزنك'**
  String get onbGoalMaintainBody;

  /// No description provided for @onbGoalGain.
  ///
  /// In ar, this message translates to:
  /// **'زيادة الوزن'**
  String get onbGoalGain;

  /// No description provided for @onbGoalGainBody.
  ///
  /// In ar, this message translates to:
  /// **'سعرات أكثر قليلًا من احتياجك، بوتيرة هادئة'**
  String get onbGoalGainBody;

  /// No description provided for @onbLoseUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لا نقترح هدفًا أقل من الوزن الطبيعي لطولك'**
  String get onbLoseUnavailable;

  /// No description provided for @onbPaceLoseTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{إلى أين تريدين أن تصلي؟} other{إلى أين تريد أن تصل؟}}'**
  String onbPaceLoseTitle(String sex);

  /// No description provided for @onbPaceGainTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{كم تريدين أن تزيدي؟} other{كم تريد أن تزيد؟}}'**
  String onbPaceGainTitle(String sex);

  /// No description provided for @onbPaceSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{اختاري وزنكِ المستهدف وسرعة الوصول} other{اختر وزنك المستهدف وسرعة الوصول}}'**
  String onbPaceSubtitle(String sex);

  /// No description provided for @onbTargetWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن المستهدف'**
  String get onbTargetWeight;

  /// No description provided for @onbPaceHeading.
  ///
  /// In ar, this message translates to:
  /// **'السرعة'**
  String get onbPaceHeading;

  /// No description provided for @onbRateGentle.
  ///
  /// In ar, this message translates to:
  /// **'هادئة · الأسهل للاستمرار'**
  String get onbRateGentle;

  /// No description provided for @onbRateGentleBody.
  ///
  /// In ar, this message translates to:
  /// **'ربع كغ أسبوعيًا'**
  String get onbRateGentleBody;

  /// No description provided for @onbRateBalanced.
  ///
  /// In ar, this message translates to:
  /// **'متوازنة · ننصح بها'**
  String get onbRateBalanced;

  /// No description provided for @onbRateBalancedBody.
  ///
  /// In ar, this message translates to:
  /// **'نصف كغ أسبوعيًا'**
  String get onbRateBalancedBody;

  /// No description provided for @onbRateFaster.
  ///
  /// In ar, this message translates to:
  /// **'أسرع'**
  String get onbRateFaster;

  /// No description provided for @onbRateFasterBody.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أرباع كغ أسبوعيًا'**
  String get onbRateFasterBody;

  /// No description provided for @onbRateMax.
  ///
  /// In ar, this message translates to:
  /// **'الأقصى'**
  String get onbRateMax;

  /// No description provided for @onbRateMaxBody.
  ///
  /// In ar, this message translates to:
  /// **'كغ أسبوعيًا'**
  String get onbRateMaxBody;

  /// No description provided for @onbRateUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متاحة لوزنك الآن: أسرع من 1% من وزنك في الأسبوع'**
  String get onbRateUnavailable;

  /// No description provided for @onbGainCap.
  ///
  /// In ar, this message translates to:
  /// **'نجعل الزيادة نصف كغ في الأسبوع على الأكثر'**
  String get onbGainCap;

  /// No description provided for @onbArrival.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{تصلين إلى {weight} كغ بعد نحو {weeks} أسبوعًا، تقريبًا في {when}} other{تصل إلى {weight} كغ بعد نحو {weeks} أسبوعًا، تقريبًا في {when}}}'**
  String onbArrival(String sex, String weight, String weeks, String when);

  /// No description provided for @onbActivityTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{كم تتحركين في يومكِ؟} other{كم تتحرك في يومك؟}}'**
  String onbActivityTitle(String sex);

  /// No description provided for @onbActivitySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{اختاري ما يصف أسبوعكِ المعتاد} other{اختر ما يصف أسبوعك المعتاد}}'**
  String onbActivitySubtitle(String sex);

  /// No description provided for @onbActSedentary.
  ///
  /// In ar, this message translates to:
  /// **'قليل الحركة'**
  String get onbActSedentary;

  /// No description provided for @onbActSedentaryBody.
  ///
  /// In ar, this message translates to:
  /// **'عمل مكتبي، مشي قليل'**
  String get onbActSedentaryBody;

  /// No description provided for @onbActLight.
  ///
  /// In ar, this message translates to:
  /// **'نشاط خفيف'**
  String get onbActLight;

  /// No description provided for @onbActLightBody.
  ///
  /// In ar, this message translates to:
  /// **'مشي أو رياضة خفيفة 1 إلى 3 أيام'**
  String get onbActLightBody;

  /// No description provided for @onbActModerate.
  ///
  /// In ar, this message translates to:
  /// **'نشاط معتدل'**
  String get onbActModerate;

  /// No description provided for @onbActModerateBody.
  ///
  /// In ar, this message translates to:
  /// **'رياضة متوسطة 3 إلى 5 أيام'**
  String get onbActModerateBody;

  /// No description provided for @onbActHigh.
  ///
  /// In ar, this message translates to:
  /// **'نشيط جدًا'**
  String get onbActHigh;

  /// No description provided for @onbActHighBody.
  ///
  /// In ar, this message translates to:
  /// **'رياضة قوية 6 إلى 7 أيام'**
  String get onbActHighBody;

  /// No description provided for @onbActAthlete.
  ///
  /// In ar, this message translates to:
  /// **'رياضي'**
  String get onbActAthlete;

  /// No description provided for @onbActAthleteBody.
  ///
  /// In ar, this message translates to:
  /// **'تدريب يومي مكثف أو عمل بدني شاق'**
  String get onbActAthleteBody;

  /// No description provided for @onbActivityTip.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{نشاطكِ يحدد كم تحرقين في يومكِ. إن احترتِ بين خيارين، فاختاري الأقل.} other{نشاطك يحدد كم تحرق في يومك. إن احترت بين خيارين، فاختر الأقل.}}'**
  String onbActivityTip(String sex);

  /// No description provided for @onbCareTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{هل نراعي شيئًا في أكلكِ؟} other{هل نراعي شيئًا في أكلك؟}}'**
  String onbCareTitle(String sex);

  /// No description provided for @onbCareSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{اختاري ما ينطبق عليكِ، ونختار لكِ وجبات لا تتعارض معه} other{اختر ما ينطبق عليك، ونختار لك وجبات لا تتعارض معه}}'**
  String onbCareSubtitle(String sex);

  /// No description provided for @onbCareNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء'**
  String get onbCareNone;

  /// No description provided for @onbCareNoneBody.
  ///
  /// In ar, this message translates to:
  /// **'أريد أكلًا صحيًا ومتوازنًا فقط'**
  String get onbCareNoneBody;

  /// No description provided for @onbCareDiabetesBody.
  ///
  /// In ar, this message translates to:
  /// **'سكريات أقل وكربوهيدرات موزعة على وجباتك'**
  String get onbCareDiabetesBody;

  /// No description provided for @onbCarePressureBody.
  ///
  /// In ar, this message translates to:
  /// **'ملح أقل في وجباتك اليومية'**
  String get onbCarePressureBody;

  /// No description provided for @onbCareHeartBody.
  ///
  /// In ar, this message translates to:
  /// **'دهون مشبعة أقل وملح أقل'**
  String get onbCareHeartBody;

  /// No description provided for @onbCareExplainTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف نراعي ذلك؟'**
  String get onbCareExplainTitle;

  /// No description provided for @onbCareExplainBody.
  ///
  /// In ar, this message translates to:
  /// **'NutriGuide لا يعالج أي حالة ولا يغني عن طبيبك. كل ما يفعله أنه يُبعد عن خطتك ما قد لا يناسبك، مثل الملح الزائد أو السكر، وفق إرشادات منظمة الصحة العالمية والجمعيات الطبية.'**
  String get onbCareExplainBody;

  /// No description provided for @onbAllergyTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{هل تتجنبين أي مكون؟} other{هل تتجنب أي مكون؟}}'**
  String onbAllergyTitle(String sex);

  /// No description provided for @onbAllergySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{اضغطي مرة للتجنب، ومرتين إذا كانت حساسية شديدة} other{اضغط مرة للتجنب، ومرتين إذا كانت حساسية شديدة}}'**
  String onbAllergySubtitle(String sex);

  /// No description provided for @onbAvoid.
  ///
  /// In ar, this message translates to:
  /// **'تجنب'**
  String get onbAvoid;

  /// No description provided for @onbSevere.
  ///
  /// In ar, this message translates to:
  /// **'شديدة'**
  String get onbSevere;

  /// No description provided for @onbAllergyTip.
  ///
  /// In ar, this message translates to:
  /// **'«تجنب» يعني أننا لا نضعه في خطتك. «شديدة» تعني أيضًا أننا نحذرك بوضوح إذا ظهر في أي وجبة تتصفحها.'**
  String get onbAllergyTip;

  /// No description provided for @onbSafetyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سؤال أخير للاطمئنان'**
  String get onbSafetyTitle;

  /// No description provided for @onbSafetySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{حتى نتأكد أن الخطة الشخصية مناسبة لكِ} other{حتى نتأكد أن الخطة الشخصية مناسبة لك}}'**
  String onbSafetySubtitle(String sex);

  /// No description provided for @onbInsulinQuestion.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{هل تستخدمين الإنسولين؟} other{هل تستخدم الإنسولين؟}}'**
  String onbInsulinQuestion(String sex);

  /// No description provided for @onbYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get onbYes;

  /// No description provided for @onbNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get onbNo;

  /// No description provided for @onbWhyAsk.
  ///
  /// In ar, this message translates to:
  /// **'لماذا نسأل؟'**
  String get onbWhyAsk;

  /// No description provided for @onbWhyAskBody.
  ///
  /// In ar, this message translates to:
  /// **'مع الإنسولين يُطابَق نصيب كل وجبة من الكربوهيدرات مع الجرعة، وهذا لا يقدمه التطبيق، لذلك نستخدم الوضع العام.'**
  String get onbWhyAskBody;

  /// No description provided for @onbRhythmTitle.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, FEMALE{كيف يبدو يومكِ؟} other{كيف يبدو يومك؟}}'**
  String onbRhythmTitle(String sex);

  /// No description provided for @onbRhythmSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نرتب مواعيد وجباتك ومائك حول وقت استيقاظك ونومك'**
  String get onbRhythmSubtitle;

  /// No description provided for @onbWake.
  ///
  /// In ar, this message translates to:
  /// **'أستيقظ'**
  String get onbWake;

  /// No description provided for @onbSleep.
  ///
  /// In ar, this message translates to:
  /// **'أنام'**
  String get onbSleep;

  /// No description provided for @onbSuggestedDay.
  ///
  /// In ar, this message translates to:
  /// **'يومك المقترح'**
  String get onbSuggestedDay;

  /// No description provided for @onbBreakfast.
  ///
  /// In ar, this message translates to:
  /// **'الفطور'**
  String get onbBreakfast;

  /// No description provided for @onbLunch.
  ///
  /// In ar, this message translates to:
  /// **'الغداء'**
  String get onbLunch;

  /// No description provided for @onbSnack.
  ///
  /// In ar, this message translates to:
  /// **'وجبة خفيفة'**
  String get onbSnack;

  /// No description provided for @onbDinner.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get onbDinner;

  /// No description provided for @onbWindow.
  ///
  /// In ar, this message translates to:
  /// **'{start} – {end}'**
  String onbWindow(String start, String end);

  /// No description provided for @onbFluidTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الماء مع طبيبك'**
  String get onbFluidTitle;

  /// No description provided for @onbFluidSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بعض حالات القلب يحدد لها الطبيب كمية سوائل يومية'**
  String get onbFluidSubtitle;

  /// No description provided for @onbFluidNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يحدد لي طبيبي كمية'**
  String get onbFluidNone;

  /// No description provided for @onbFluidNoneBody.
  ///
  /// In ar, this message translates to:
  /// **'لا بأس. سنسجل ما تشربه ونعرضه لك دون أن نضع هدفًا أو نذكرك بالشرب.'**
  String get onbFluidNoneBody;

  /// No description provided for @onbFluidDoctor.
  ///
  /// In ar, this message translates to:
  /// **'حدد لي طبيبي كمية يومية'**
  String get onbFluidDoctor;

  /// No description provided for @onbFluidRange.
  ///
  /// In ar, this message translates to:
  /// **'بين 500 و5000 مل'**
  String get onbFluidRange;

  /// No description provided for @onbMl.
  ///
  /// In ar, this message translates to:
  /// **'مل'**
  String get onbMl;

  /// No description provided for @onbResultTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذه احتياجاتك اليومية، محسوبة لك أنت'**
  String get onbResultTitle;

  /// No description provided for @onbDailyCalories.
  ///
  /// In ar, this message translates to:
  /// **'سعراتك اليومية'**
  String get onbDailyCalories;

  /// No description provided for @onbLineLose.
  ///
  /// In ar, this message translates to:
  /// **'لإنقاص وزنك'**
  String get onbLineLose;

  /// No description provided for @onbLineMaintain.
  ///
  /// In ar, this message translates to:
  /// **'للمحافظة على وزنك'**
  String get onbLineMaintain;

  /// No description provided for @onbLineGain.
  ///
  /// In ar, this message translates to:
  /// **'لزيادة وزنك'**
  String get onbLineGain;

  /// No description provided for @onbProtein.
  ///
  /// In ar, this message translates to:
  /// **'بروتين'**
  String get onbProtein;

  /// No description provided for @onbCarbs.
  ///
  /// In ar, this message translates to:
  /// **'كربوهيدرات'**
  String get onbCarbs;

  /// No description provided for @onbFat.
  ///
  /// In ar, this message translates to:
  /// **'دهون'**
  String get onbFat;

  /// No description provided for @onbFiber.
  ///
  /// In ar, this message translates to:
  /// **'ألياف'**
  String get onbFiber;

  /// No description provided for @onbWater.
  ///
  /// In ar, this message translates to:
  /// **'الماء'**
  String get onbWater;

  /// No description provided for @onbGrams.
  ///
  /// In ar, this message translates to:
  /// **'غ'**
  String get onbGrams;

  /// No description provided for @onbMacroShare.
  ///
  /// In ar, this message translates to:
  /// **'{share} من السعرات'**
  String onbMacroShare(String share);

  /// No description provided for @onbWaterClinician.
  ///
  /// In ar, this message translates to:
  /// **'بالتنسيق مع طبيبك'**
  String get onbWaterClinician;

  /// No description provided for @onbWaterNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون هدف'**
  String get onbWaterNone;

  /// No description provided for @onbHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف حسبناها؟'**
  String get onbHowTitle;

  /// No description provided for @onbHowRestTitle.
  ///
  /// In ar, this message translates to:
  /// **'الطاقة وقت الراحة (معادلة {formula})'**
  String onbHowRestTitle(Object formula);

  /// No description provided for @onbHowRestBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا ما يحتاجه جسمك للطاقة وأنت مرتاح تمامًا، بحسب معادلة ميفلين-سانت جيور.'**
  String get onbHowRestBody;

  /// No description provided for @onbHowActivityTitle.
  ///
  /// In ar, this message translates to:
  /// **'× معامل نشاطك'**
  String get onbHowActivityTitle;

  /// No description provided for @onbHowActivityBody.
  ///
  /// In ar, this message translates to:
  /// **'نضرب طاقة الراحة في معامل نشاطك ({factor}) لنحصل على ما تحرقه في يومك المعتاد.'**
  String onbHowActivityBody(String factor);

  /// No description provided for @onbHowDeficitTitle.
  ///
  /// In ar, this message translates to:
  /// **'− عجز إنقاص الوزن'**
  String get onbHowDeficitTitle;

  /// No description provided for @onbHowDeficitBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا ما ننقصه من احتياجك لينزل وزنك بالوتيرة التي اخترتها.'**
  String get onbHowDeficitBody;

  /// No description provided for @onbHowSurplusTitle.
  ///
  /// In ar, this message translates to:
  /// **'+ فائض الزيادة'**
  String get onbHowSurplusTitle;

  /// No description provided for @onbHowSurplusBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا ما نزيده على احتياجك ليرتفع وزنك بالوتيرة التي اخترتها.'**
  String get onbHowSurplusBody;

  /// No description provided for @onbHowFloorTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفعنا السعرات إلى الحد الأدنى الآمن'**
  String get onbHowFloorTitle;

  /// No description provided for @onbHowFloorBody.
  ///
  /// In ar, this message translates to:
  /// **'لا تنزل خطتك عن حد أدنى من السعرات، لذلك رفعناها إليه.'**
  String get onbHowFloorBody;

  /// No description provided for @onbHowDailyTitle.
  ///
  /// In ar, this message translates to:
  /// **'هدفك اليومي'**
  String get onbHowDailyTitle;

  /// No description provided for @onbHowBasedOn.
  ///
  /// In ar, this message translates to:
  /// **'محسوبة على وزن {weight} كغ'**
  String onbHowBasedOn(String weight);

  /// No description provided for @onbBuildPlan.
  ///
  /// In ar, this message translates to:
  /// **'ابنِ خطتي الأولى'**
  String get onbBuildPlan;

  /// No description provided for @onbGeneralTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك جاهز في الوضع العام'**
  String get onbGeneralTitle;

  /// No description provided for @onbReasonUnder18.
  ///
  /// In ar, this message translates to:
  /// **'الخطة الشخصية مخصصة للبالغين'**
  String get onbReasonUnder18;

  /// No description provided for @onbReasonInsulin.
  ///
  /// In ar, this message translates to:
  /// **'استخدام الإنسولين يحتاج تخطيطًا مع طبيبك لا يغطيه التطبيق'**
  String get onbReasonInsulin;

  /// No description provided for @onbReasonGeneric.
  ///
  /// In ar, this message translates to:
  /// **'وضعك يحتاج حسابًا لا تغطيه الخطة الشخصية.'**
  String get onbReasonGeneric;

  /// No description provided for @onbCanDo.
  ///
  /// In ar, this message translates to:
  /// **'ماذا يمكنك أن تفعل؟'**
  String get onbCanDo;

  /// No description provided for @onbCanMeals.
  ///
  /// In ar, this message translates to:
  /// **'تصفح وجبات صحية مع قيمها الغذائية'**
  String get onbCanMeals;

  /// No description provided for @onbCanLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل أكلك ومائك يوميًا'**
  String get onbCanLog;

  /// No description provided for @onbCanProgress.
  ///
  /// In ar, this message translates to:
  /// **'تابع وزنك وتقدمك برسوم واضحة'**
  String get onbCanProgress;

  /// No description provided for @onbCanShop.
  ///
  /// In ar, this message translates to:
  /// **'اصنع قائمة مشترياتك'**
  String get onbCanShop;

  /// No description provided for @onbEnterApp.
  ///
  /// In ar, this message translates to:
  /// **'ادخل التطبيق'**
  String get onbEnterApp;

  /// No description provided for @onbTimezoneNote.
  ///
  /// In ar, this message translates to:
  /// **'لم تُقبل المنطقة الزمنية للجهاز، فحُفظ الملف بتوقيت {zone}.'**
  String onbTimezoneNote(Object zone);

  /// No description provided for @browseMeals.
  ///
  /// In ar, this message translates to:
  /// **'تصفح الوجبات'**
  String get browseMeals;

  /// No description provided for @mealSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن وجبة'**
  String get mealSearchHint;

  /// No description provided for @mealSlotAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get mealSlotAll;

  /// No description provided for @mealSlotBreakfast.
  ///
  /// In ar, this message translates to:
  /// **'فطور'**
  String get mealSlotBreakfast;

  /// No description provided for @mealSlotLunch.
  ///
  /// In ar, this message translates to:
  /// **'غداء'**
  String get mealSlotLunch;

  /// No description provided for @mealSlotDinner.
  ///
  /// In ar, this message translates to:
  /// **'عشاء'**
  String get mealSlotDinner;

  /// No description provided for @mealSlotSnack.
  ///
  /// In ar, this message translates to:
  /// **'خفيفة'**
  String get mealSlotSnack;

  /// No description provided for @mealHideAvoided.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء ما يحتوي على ما أتجنبه'**
  String get mealHideAvoided;

  /// No description provided for @mealFooter.
  ///
  /// In ar, this message translates to:
  /// **'{count} وجبة · آخر تحديث {updated}'**
  String mealFooter(int count, String updated);

  /// No description provided for @mealOfflineEmpty.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج اتصالًا مرة واحدة لتحميل الوجبات، ثم تعمل دون إنترنت'**
  String get mealOfflineEmpty;

  /// No description provided for @mealNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وجبات بهذا الاسم'**
  String get mealNoResults;

  /// No description provided for @mealClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح التصفية'**
  String get mealClearFilters;

  /// No description provided for @mealRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get mealRetry;

  /// No description provided for @mealKcal.
  ///
  /// In ar, this message translates to:
  /// **'{kcal} سعرة'**
  String mealKcal(String kcal);

  /// No description provided for @mealProtein.
  ///
  /// In ar, this message translates to:
  /// **'{grams} غ بروتين'**
  String mealProtein(String grams);

  /// No description provided for @mealServing.
  ///
  /// In ar, this message translates to:
  /// **'{grams} غ'**
  String mealServing(String grams);

  /// No description provided for @mealAllergenBadge.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على ما تتجنبه'**
  String get mealAllergenBadge;

  /// No description provided for @mealAllergenWarning.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على {names} مما سجلت أنك تتجنبه'**
  String mealAllergenWarning(String names);

  /// No description provided for @mealMacroKcal.
  ///
  /// In ar, this message translates to:
  /// **'سعرة'**
  String get mealMacroKcal;

  /// No description provided for @mealSodium.
  ///
  /// In ar, this message translates to:
  /// **'الملح'**
  String get mealSodium;

  /// No description provided for @mealSaturatedFat.
  ///
  /// In ar, this message translates to:
  /// **'الدهون المشبعة'**
  String get mealSaturatedFat;

  /// No description provided for @mealFacts.
  ///
  /// In ar, this message translates to:
  /// **'القيم الغذائية كاملة'**
  String get mealFacts;

  /// No description provided for @mealIngredients.
  ///
  /// In ar, this message translates to:
  /// **'المكونات'**
  String get mealIngredients;

  /// No description provided for @mealOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get mealOptional;

  /// No description provided for @mealSteps.
  ///
  /// In ar, this message translates to:
  /// **'التحضير'**
  String get mealSteps;

  /// No description provided for @mealStepsSoon.
  ///
  /// In ar, this message translates to:
  /// **'خطوات التحضير ستضاف قريبًا'**
  String get mealStepsSoon;

  /// No description provided for @mealDislike.
  ///
  /// In ar, this message translates to:
  /// **'لا أحب هذه الوجبة، لا تقترحها مجددًا'**
  String get mealDislike;

  /// No description provided for @mealDislikeUndo.
  ///
  /// In ar, this message translates to:
  /// **'لن نقترحها مجددًا · تراجع'**
  String get mealDislikeUndo;

  /// No description provided for @mealFavourite.
  ///
  /// In ar, this message translates to:
  /// **'مفضلة'**
  String get mealFavourite;

  /// No description provided for @mealPrefSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الحفظ، تحقق من الاتصال'**
  String get mealPrefSaveFailed;

  /// No description provided for @mealFavouritesTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجباتي المفضلة'**
  String get mealFavouritesTitle;

  /// No description provided for @mealFavouritesHint.
  ///
  /// In ar, this message translates to:
  /// **'نقترحها لك أكثر في خطتك'**
  String get mealFavouritesHint;

  /// No description provided for @mealDislikesTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا أحبها'**
  String get mealDislikesTitle;

  /// No description provided for @mealDislikesHint.
  ///
  /// In ar, this message translates to:
  /// **'لن تظهر في خطتك'**
  String get mealDislikesHint;

  /// No description provided for @mealFavouritesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مفضلات بعد. اضغط القلب على أي وجبة تعجبك.'**
  String get mealFavouritesEmpty;

  /// No description provided for @mealDislikesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد.'**
  String get mealDislikesEmpty;

  /// No description provided for @mealRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get mealRemove;

  /// No description provided for @mealMg.
  ///
  /// In ar, this message translates to:
  /// **'ملغ'**
  String get mealMg;

  /// No description provided for @nutrientEnergy.
  ///
  /// In ar, this message translates to:
  /// **'الطاقة'**
  String get nutrientEnergy;

  /// No description provided for @nutrientProtein.
  ///
  /// In ar, this message translates to:
  /// **'بروتين'**
  String get nutrientProtein;

  /// No description provided for @nutrientCarbs.
  ///
  /// In ar, this message translates to:
  /// **'كربوهيدرات'**
  String get nutrientCarbs;

  /// No description provided for @nutrientFat.
  ///
  /// In ar, this message translates to:
  /// **'دهون'**
  String get nutrientFat;

  /// No description provided for @nutrientFiber.
  ///
  /// In ar, this message translates to:
  /// **'ألياف'**
  String get nutrientFiber;

  /// No description provided for @nutrientSugars.
  ///
  /// In ar, this message translates to:
  /// **'سكريات'**
  String get nutrientSugars;

  /// No description provided for @nutrientSaturatedFat.
  ///
  /// In ar, this message translates to:
  /// **'دهون مشبعة'**
  String get nutrientSaturatedFat;

  /// No description provided for @nutrientCholesterol.
  ///
  /// In ar, this message translates to:
  /// **'كوليسترول'**
  String get nutrientCholesterol;

  /// No description provided for @nutrientSodium.
  ///
  /// In ar, this message translates to:
  /// **'الملح'**
  String get nutrientSodium;

  /// No description provided for @nutrientPotassium.
  ///
  /// In ar, this message translates to:
  /// **'بوتاسيوم'**
  String get nutrientPotassium;

  /// No description provided for @allergenGluten.
  ///
  /// In ar, this message translates to:
  /// **'الغلوتين'**
  String get allergenGluten;

  /// No description provided for @allergenMilk.
  ///
  /// In ar, this message translates to:
  /// **'الحليب'**
  String get allergenMilk;

  /// No description provided for @allergenEgg.
  ///
  /// In ar, this message translates to:
  /// **'البيض'**
  String get allergenEgg;

  /// No description provided for @allergenFish.
  ///
  /// In ar, this message translates to:
  /// **'السمك'**
  String get allergenFish;

  /// No description provided for @allergenPeanut.
  ///
  /// In ar, this message translates to:
  /// **'الفول السوداني'**
  String get allergenPeanut;

  /// No description provided for @allergenTreeNuts.
  ///
  /// In ar, this message translates to:
  /// **'المكسرات'**
  String get allergenTreeNuts;

  /// No description provided for @allergenSesame.
  ///
  /// In ar, this message translates to:
  /// **'السمسم'**
  String get allergenSesame;

  /// No description provided for @allergenSoy.
  ///
  /// In ar, this message translates to:
  /// **'الصويا'**
  String get allergenSoy;

  /// No description provided for @tabToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tabToday;

  /// No description provided for @tabPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة'**
  String get tabPlan;

  /// No description provided for @tabWater.
  ///
  /// In ar, this message translates to:
  /// **'الماء'**
  String get tabWater;

  /// No description provided for @tabProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقدمي'**
  String get tabProgress;

  /// No description provided for @tabMe.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabMe;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get comingSoon;

  /// No description provided for @waterSoon.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الماء يأتي في الخطوة التالية.'**
  String get waterSoon;

  /// No description provided for @progressSoon.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام والتقرير الأسبوعي والإنجازات تأتي لاحقًا.'**
  String get progressSoon;

  /// No description provided for @greetMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير'**
  String get greetMorning;

  /// No description provided for @greetEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير'**
  String get greetEvening;

  /// No description provided for @kcalModeEaten.
  ///
  /// In ar, this message translates to:
  /// **'المستهلك'**
  String get kcalModeEaten;

  /// No description provided for @kcalModeLeft.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get kcalModeLeft;

  /// No description provided for @kcalEatenCaption.
  ///
  /// In ar, this message translates to:
  /// **'سعرة أكلتها اليوم'**
  String get kcalEatenCaption;

  /// No description provided for @kcalLeftCaption.
  ///
  /// In ar, this message translates to:
  /// **'سعرة متبقية لك'**
  String get kcalLeftCaption;

  /// No description provided for @kcalOfTarget.
  ///
  /// In ar, this message translates to:
  /// **'من هدف {kcal} سعرة'**
  String kcalOfTarget(String kcal);

  /// No description provided for @todayNoPlan.
  ///
  /// In ar, this message translates to:
  /// **'لم تُبنَ خطة اليوم بعد'**
  String get todayNoPlan;

  /// No description provided for @todayBuildWeek.
  ///
  /// In ar, this message translates to:
  /// **'ابنِ خطة الأسبوع'**
  String get todayBuildWeek;

  /// No description provided for @nowCard.
  ///
  /// In ar, this message translates to:
  /// **'وقت {slot} الآن · حتى {time}'**
  String nowCard(String slot, String time);

  /// No description provided for @todayDailySummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص اليوم'**
  String get todayDailySummary;

  /// No description provided for @todayNextMeal.
  ///
  /// In ar, this message translates to:
  /// **'الوجبة القادمة: {slot} · {time}'**
  String todayNextMeal(String slot, String time);

  /// No description provided for @waterWithDoctor.
  ///
  /// In ar, this message translates to:
  /// **'بالتنسيق مع طبيبك'**
  String get waterWithDoctor;

  /// No description provided for @todayMeals.
  ///
  /// In ar, this message translates to:
  /// **'وجبات اليوم'**
  String get todayMeals;

  /// No description provided for @fullPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة كاملة'**
  String get fullPlan;

  /// No description provided for @stateDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت'**
  String get stateDone;

  /// No description provided for @stateNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get stateNow;

  /// No description provided for @stateMissed.
  ///
  /// In ar, this message translates to:
  /// **'فات موعدها'**
  String get stateMissed;

  /// No description provided for @generalTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوضع العام'**
  String get generalTitle;

  /// No description provided for @generalBody.
  ///
  /// In ar, this message translates to:
  /// **'تسجّل أكلك وماءك وترى تقدمك، دون خطة سعرات شخصية.'**
  String get generalBody;

  /// No description provided for @healthyTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجبات صحية لتجربتها'**
  String get healthyTitle;

  /// No description provided for @offlineBar.
  ///
  /// In ar, this message translates to:
  /// **'دون اتصال · تعرض آخر نسخة محفوظة'**
  String get offlineBar;

  /// No description provided for @serverWaking.
  ///
  /// In ar, this message translates to:
  /// **'الخادم يستيقظ، قد يستغرق دقيقة'**
  String get serverWaking;

  /// No description provided for @planTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطتك للأسبوع'**
  String get planTitle;

  /// No description provided for @planRange.
  ///
  /// In ar, this message translates to:
  /// **'{from} – {to}'**
  String planRange(String from, String to);

  /// No description provided for @planOptimizer.
  ///
  /// In ar, this message translates to:
  /// **'بُنيت بالمحسّن'**
  String get planOptimizer;

  /// No description provided for @planRebuild.
  ///
  /// In ar, this message translates to:
  /// **'إعادة البناء'**
  String get planRebuild;

  /// No description provided for @planRebuildBody.
  ///
  /// In ar, this message translates to:
  /// **'سنبني أيام الأسبوع من جديد. الأيام التي سجلت فيها وجبة تبقى كما هي.'**
  String get planRebuildBody;

  /// No description provided for @planRebuildConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إعادة البناء'**
  String get planRebuildConfirm;

  /// No description provided for @planCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get planCancel;

  /// No description provided for @planChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعرات الأسبوع المخطط'**
  String get planChartTitle;

  /// No description provided for @planTargetLabel.
  ///
  /// In ar, this message translates to:
  /// **'الهدف {kcal}'**
  String planTargetLabel(String kcal);

  /// No description provided for @withinBand.
  ///
  /// In ar, this message translates to:
  /// **'ضمن ‎±10%‎ من هدفك'**
  String get withinBand;

  /// No description provided for @belowMinimum.
  ///
  /// In ar, this message translates to:
  /// **'أقل من الحد الأدنى: {nutrient}'**
  String belowMinimum(String nutrient);

  /// No description provided for @planEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة لهذا اليوم'**
  String get planEmpty;

  /// No description provided for @generalPlanTip.
  ///
  /// In ar, this message translates to:
  /// **'في الوضع العام لا نبني خطة شخصية، لكن يمكنك تصفح الوجبات وحفظ ما يعجبك في المفضلة.'**
  String get generalPlanTip;

  /// No description provided for @planDayKcal.
  ///
  /// In ar, this message translates to:
  /// **'{day} · {kcal} سعرة'**
  String planDayKcal(String day, String kcal);

  /// No description provided for @itemPortion.
  ///
  /// In ar, this message translates to:
  /// **'كميتك: {multiplier} حصة · ≈ {grams} غ'**
  String itemPortion(String multiplier, String grams);

  /// No description provided for @whyChosen.
  ///
  /// In ar, this message translates to:
  /// **'لماذا اخترناها لك؟'**
  String get whyChosen;

  /// No description provided for @perServingFacts.
  ///
  /// In ar, this message translates to:
  /// **'القيم الغذائية لحصة واحدة'**
  String get perServingFacts;

  /// No description provided for @perServingNote.
  ///
  /// In ar, this message translates to:
  /// **'لكل حصة'**
  String get perServingNote;

  /// No description provided for @swapAction.
  ///
  /// In ar, this message translates to:
  /// **'استبدال'**
  String get swapAction;

  /// No description provided for @swapLoggedNote.
  ///
  /// In ar, this message translates to:
  /// **'سجلت هذه الوجبة، لا يمكن استبدالها.'**
  String get swapLoggedNote;

  /// No description provided for @swapTitle.
  ///
  /// In ar, this message translates to:
  /// **'بدائل تناسب خطتك'**
  String get swapTitle;

  /// No description provided for @swapSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كلها تحافظ على سعرات يومك وحدودك'**
  String get swapSubtitle;

  /// No description provided for @swapEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بدائل مناسبة الآن'**
  String get swapEmpty;

  /// No description provided for @swapOffline.
  ///
  /// In ar, this message translates to:
  /// **'الاستبدال يحتاج اتصالًا'**
  String get swapOffline;

  /// No description provided for @swapDone.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستبدال'**
  String get swapDone;

  /// No description provided for @genTitle.
  ///
  /// In ar, this message translates to:
  /// **'نبني خطتك الآن'**
  String get genTitle;

  /// No description provided for @genSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get genSkip;

  /// No description provided for @genNeeds.
  ///
  /// In ar, this message translates to:
  /// **'نحسب احتياجك'**
  String get genNeeds;

  /// No description provided for @genFilter.
  ///
  /// In ar, this message translates to:
  /// **'نستبعد ما لا يناسبك'**
  String get genFilter;

  /// No description provided for @genSearch.
  ///
  /// In ar, this message translates to:
  /// **'المحسّن يبحث عن أفضل تركيبة'**
  String get genSearch;

  /// No description provided for @genWeek.
  ///
  /// In ar, this message translates to:
  /// **'نبني أيام الأسبوع'**
  String get genWeek;

  /// No description provided for @genKcalPerDay.
  ///
  /// In ar, this message translates to:
  /// **'سعرة يوميًا'**
  String get genKcalPerDay;

  /// No description provided for @genMealsInKitchen.
  ///
  /// In ar, this message translates to:
  /// **'وجبة في المطبخ'**
  String get genMealsInKitchen;

  /// No description provided for @genAvoid.
  ///
  /// In ar, this message translates to:
  /// **'تجنب {name}'**
  String genAvoid(String name);

  /// No description provided for @genLessSalt.
  ///
  /// In ar, this message translates to:
  /// **'ملح أقل'**
  String get genLessSalt;

  /// No description provided for @genLessSugar.
  ///
  /// In ar, this message translates to:
  /// **'سكريات أقل'**
  String get genLessSugar;

  /// No description provided for @genNoDislike.
  ///
  /// In ar, this message translates to:
  /// **'بدون ما لا تحبه'**
  String get genNoDislike;

  /// No description provided for @genWithin.
  ///
  /// In ar, this message translates to:
  /// **'السعرات ضمن ‎±10%‎'**
  String get genWithin;

  /// No description provided for @genProtein.
  ///
  /// In ar, this message translates to:
  /// **'البروتين'**
  String get genProtein;

  /// No description provided for @genFiber.
  ///
  /// In ar, this message translates to:
  /// **'الألياف'**
  String get genFiber;

  /// No description provided for @genNoRepeat.
  ///
  /// In ar, this message translates to:
  /// **'بدون تكرار مع أمس'**
  String get genNoRepeat;

  /// No description provided for @genSolver.
  ///
  /// In ar, this message translates to:
  /// **'CP-SAT · {status} · {seconds} ث'**
  String genSolver(String status, String seconds);

  /// No description provided for @genReady.
  ///
  /// In ar, this message translates to:
  /// **'خطتك جاهزة'**
  String get genReady;

  /// No description provided for @genStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ يومك'**
  String get genStart;

  /// No description provided for @genPartial.
  ///
  /// In ar, this message translates to:
  /// **'بنينا {built} من 7 أيام'**
  String genPartial(int built);

  /// No description provided for @genRetryLeft.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى للأيام الباقية'**
  String get genRetryLeft;

  /// No description provided for @onbCuisineTitle.
  ///
  /// In ar, this message translates to:
  /// **'أي المطابخ تحب؟'**
  String get onbCuisineTitle;

  /// No description provided for @onbCuisineSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر مطبخًا أو أكثر، أو اتركها بدون اختيار'**
  String get onbCuisineSubtitle;

  /// No description provided for @onbCuisineTip.
  ///
  /// In ar, this message translates to:
  /// **'هذا تفضيل وليس شرطًا: نرجّح أطباق المطابخ التي تختارها في خطتك ولا نستبعد غيرها، لأن عدد الأطباق يختلف من مطبخ لآخر.'**
  String get onbCuisineTip;

  /// No description provided for @onbCuisineAny.
  ///
  /// In ar, this message translates to:
  /// **'بدون تفضيل'**
  String get onbCuisineAny;

  /// No description provided for @editStepCuisine.
  ///
  /// In ar, this message translates to:
  /// **'المطبخ المفضل'**
  String get editStepCuisine;

  /// No description provided for @accountCuisine.
  ///
  /// In ar, this message translates to:
  /// **'مطبخي المفضل'**
  String get accountCuisine;

  /// No description provided for @cuisineLibyan.
  ///
  /// In ar, this message translates to:
  /// **'ليبي'**
  String get cuisineLibyan;

  /// No description provided for @cuisineLevantine.
  ///
  /// In ar, this message translates to:
  /// **'شامي'**
  String get cuisineLevantine;

  /// No description provided for @cuisineEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'مصري'**
  String get cuisineEgyptian;

  /// No description provided for @cuisineGeneral.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get cuisineGeneral;

  /// No description provided for @cuisineLibyanHint.
  ///
  /// In ar, this message translates to:
  /// **'كسكسي، بازين، مبكبكة'**
  String get cuisineLibyanHint;

  /// No description provided for @cuisineLevantineHint.
  ///
  /// In ar, this message translates to:
  /// **'مقلوبة، كبة، فتوش'**
  String get cuisineLevantineHint;

  /// No description provided for @cuisineEgyptianHint.
  ///
  /// In ar, this message translates to:
  /// **'كشري، فول، طعمية'**
  String get cuisineEgyptianHint;

  /// No description provided for @cuisineGeneralHint.
  ///
  /// In ar, this message translates to:
  /// **'أطباق صحية متنوعة'**
  String get cuisineGeneralHint;

  /// No description provided for @genElapsed.
  ///
  /// In ar, this message translates to:
  /// **'مضى {time}'**
  String genElapsed(String time);

  /// No description provided for @genBuildingDay.
  ///
  /// In ar, this message translates to:
  /// **'نبني اليوم {day} من {total}'**
  String genBuildingDay(int day, int total);

  /// No description provided for @genWaitOptimizer.
  ///
  /// In ar, this message translates to:
  /// **'المحسّن يجرب آلاف التركيبات حتى تتحقق كل حدودك'**
  String get genWaitOptimizer;

  /// No description provided for @genWaitLong.
  ///
  /// In ar, this message translates to:
  /// **'قد يستغرق اليوم الأول حتى دقيقة على الخادم، وما زلنا نعمل'**
  String get genWaitLong;

  /// No description provided for @genContinuesInBackground.
  ///
  /// In ar, this message translates to:
  /// **'نكمل باقي الأيام في الخلفية، ويمكنك البدء الآن'**
  String get genContinuesInBackground;

  /// No description provided for @weekBuildingPill.
  ///
  /// In ar, this message translates to:
  /// **'نبني باقي الأسبوع {done}/{total}'**
  String weekBuildingPill(int done, int total);

  /// No description provided for @weekBuildFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكن من بناء {count} من أيام الأسبوع'**
  String weekBuildFailed(int count);

  /// No description provided for @weekBuildRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get weekBuildRetry;

  /// No description provided for @genNetwork.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الاتصال. الأيام التي بُنيت محفوظة. حاول مرة أخرى.'**
  String get genNetwork;

  /// No description provided for @genGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال البناء.'**
  String get genGeneric;

  /// No description provided for @genIneligible.
  ///
  /// In ar, this message translates to:
  /// **'حسابك في الوضع العام، ولن نبني خطة شخصية.'**
  String get genIneligible;

  /// No description provided for @shopTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المشتريات'**
  String get shopTitle;

  /// No description provided for @shopNote.
  ///
  /// In ar, this message translates to:
  /// **'محسوبة من وجبات أسبوعك، دون المكونات الاختيارية'**
  String get shopNote;

  /// No description provided for @shopProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} مشتريات'**
  String shopProgress(int done, int total);

  /// No description provided for @shopFromPlan.
  ///
  /// In ar, this message translates to:
  /// **'من خطة الأسبوع'**
  String get shopFromPlan;

  /// No description provided for @favouritesCard.
  ///
  /// In ar, this message translates to:
  /// **'مفضلاتي'**
  String get favouritesCard;

  /// No description provided for @favouritesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا وجبات} =1{وجبة واحدة} =2{وجبتان} few{{count} وجبات} other{{count} وجبة}}'**
  String favouritesCount(int count);

  /// No description provided for @shopInMeals.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{في وجبة واحدة} =2{في وجبتين} few{في {count} وجبات} other{في {count} وجبة}}'**
  String shopInMeals(int count);

  /// No description provided for @shopNeedsNet.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج اتصالًا لحساب القائمة'**
  String get shopNeedsNet;

  /// No description provided for @shopShareHeader.
  ///
  /// In ar, this message translates to:
  /// **'قائمة مشترياتي ({from} – {to})'**
  String shopShareHeader(String from, String to);

  /// No description provided for @shopGrams.
  ///
  /// In ar, this message translates to:
  /// **'≈ {grams} غ'**
  String shopGrams(String grams);

  /// No description provided for @shopKg.
  ///
  /// In ar, this message translates to:
  /// **'{kg} كغ'**
  String shopKg(String kg);

  /// No description provided for @shopShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get shopShare;

  /// No description provided for @shopSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'محسوبة من وجبات خطتك'**
  String get shopSubtitle;

  /// No description provided for @shopScopePlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة كاملة'**
  String get shopScopePlan;

  /// No description provided for @shopScopeToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get shopScopeToday;

  /// No description provided for @shopScopeMeal.
  ///
  /// In ar, this message translates to:
  /// **'الوجبة الحالية'**
  String get shopScopeMeal;

  /// No description provided for @shopMealNow.
  ///
  /// In ar, this message translates to:
  /// **'وجبتك الآن'**
  String get shopMealNow;

  /// No description provided for @shopMealNext.
  ///
  /// In ar, this message translates to:
  /// **'وجبتك القادمة'**
  String get shopMealNext;

  /// No description provided for @shopAllItems.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get shopAllItems;

  /// No description provided for @shopGroupCount.
  ///
  /// In ar, this message translates to:
  /// **'({count})'**
  String shopGroupCount(int count);

  /// No description provided for @shopBought.
  ///
  /// In ar, this message translates to:
  /// **'اشتريتها ({count})'**
  String shopBought(int count);

  /// No description provided for @shopMarked.
  ///
  /// In ar, this message translates to:
  /// **'نقلناها إلى «اشتريتها»'**
  String get shopMarked;

  /// No description provided for @shopUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get shopUndo;

  /// No description provided for @shopEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا مشتريات هنا'**
  String get shopEmptyTitle;

  /// No description provided for @shopEmptyPlan.
  ///
  /// In ar, this message translates to:
  /// **'حين تُبنى خطتك ستظهر مكوناتها هنا.'**
  String get shopEmptyPlan;

  /// No description provided for @shopEmptyToday.
  ///
  /// In ar, this message translates to:
  /// **'لا وجبات في خطة اليوم بعد.'**
  String get shopEmptyToday;

  /// No description provided for @shopEmptyMeal.
  ///
  /// In ar, this message translates to:
  /// **'لا وجبة الآن ولا وجبة قادمة اليوم.'**
  String get shopEmptyMeal;

  /// No description provided for @shopAllBought.
  ///
  /// In ar, this message translates to:
  /// **'اشتريت كل شيء هنا. أحسنت!'**
  String get shopAllBought;

  /// No description provided for @shopItemSemantics.
  ///
  /// In ar, this message translates to:
  /// **'{name}، {quantity}'**
  String shopItemSemantics(String name, String quantity);

  /// No description provided for @chartNoPlan.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة'**
  String get chartNoPlan;

  /// No description provided for @accountLanguage.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get accountLanguage;

  /// No description provided for @eatAction.
  ///
  /// In ar, this message translates to:
  /// **'أكلتها'**
  String get eatAction;

  /// No description provided for @eatLogged.
  ///
  /// In ar, this message translates to:
  /// **'سجلتها'**
  String get eatLogged;

  /// No description provided for @eatUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get eatUndo;

  /// No description provided for @eatOtherAmount.
  ///
  /// In ar, this message translates to:
  /// **'كمية مختلفة'**
  String get eatOtherAmount;

  /// No description provided for @eatAmountTitle.
  ///
  /// In ar, this message translates to:
  /// **'كم أكلت من الكمية المخططة؟'**
  String get eatAmountTitle;

  /// No description provided for @eatAmountHalf.
  ///
  /// In ar, this message translates to:
  /// **'النصف'**
  String get eatAmountHalf;

  /// No description provided for @eatAmountFull.
  ///
  /// In ar, this message translates to:
  /// **'الكمية كاملة'**
  String get eatAmountFull;

  /// No description provided for @eatAmountOneHalf.
  ///
  /// In ar, this message translates to:
  /// **'مرة ونصف'**
  String get eatAmountOneHalf;

  /// No description provided for @eatSaved.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت الوجبة'**
  String get eatSaved;

  /// No description provided for @eatUndone.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي التسجيل'**
  String get eatUndone;

  /// No description provided for @eatFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الوجبة'**
  String get eatFailed;

  /// No description provided for @missedTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتك موعد {slot}'**
  String missedTitle(Object slot);

  /// No description provided for @missedBody.
  ///
  /// In ar, this message translates to:
  /// **'هل أكلتها؟ سجّلها الآن ليبقى يومك صحيحًا'**
  String get missedBody;

  /// No description provided for @missedAction.
  ///
  /// In ar, this message translates to:
  /// **'سجّلها'**
  String get missedAction;

  /// No description provided for @provisionalNote.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت حتى المزامنة'**
  String get provisionalNote;

  /// No description provided for @syncUploading.
  ///
  /// In ar, this message translates to:
  /// **'⟳ جارٍ الرفع'**
  String get syncUploading;

  /// No description provided for @syncWaiting.
  ///
  /// In ar, this message translates to:
  /// **'⇡ {count} بانتظار الاتصال'**
  String syncWaiting(Object count);

  /// No description provided for @syncRejected.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ تسجيل'**
  String get syncRejected;

  /// No description provided for @syncRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلات لم تُحفظ'**
  String get syncRejectedTitle;

  /// No description provided for @syncDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get syncDelete;

  /// No description provided for @syncClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get syncClose;

  /// No description provided for @logoutPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك تسجيلات لم تُرفع بعد. الخروج سيحذفها من الهاتف.'**
  String get logoutPendingBody;

  /// No description provided for @logoutPendingConfirm.
  ///
  /// In ar, this message translates to:
  /// **'خروج وحذف'**
  String get logoutPendingConfirm;

  /// No description provided for @failureClientUuidConflict.
  ///
  /// In ar, this message translates to:
  /// **'هذا التسجيل محفوظ مسبقًا بمحتوى مختلف.'**
  String get failureClientUuidConflict;

  /// No description provided for @failureLogNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا التسجيل موجودًا.'**
  String get failureLogNotFound;

  /// No description provided for @failureClockSkew.
  ///
  /// In ar, this message translates to:
  /// **'وقت هاتفك متقدم على الوقت الصحيح. صحّحه ثم حاول مرة أخرى.'**
  String get failureClockSkew;

  /// No description provided for @logRejectedGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ هذا التسجيل'**
  String get logRejectedGeneric;

  /// No description provided for @waterAmountMl.
  ///
  /// In ar, this message translates to:
  /// **'{ml} مل'**
  String waterAmountMl(Object ml);

  /// No description provided for @waterTotalOfGoal.
  ///
  /// In ar, this message translates to:
  /// **'{total} / {goal} مل'**
  String waterTotalOfGoal(Object goal, Object total);

  /// No description provided for @waterTodayGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدف اليوم'**
  String get waterTodayGoal;

  /// No description provided for @waterDoctorGoal.
  ///
  /// In ar, this message translates to:
  /// **'الهدف الذي حدده طبيبك'**
  String get waterDoctorGoal;

  /// No description provided for @waterTotalOnly.
  ///
  /// In ar, this message translates to:
  /// **'مجموع اليوم'**
  String get waterTotalOnly;

  /// No description provided for @waterQuickSmall.
  ///
  /// In ar, this message translates to:
  /// **'كوب صغير'**
  String get waterQuickSmall;

  /// No description provided for @waterQuickCup.
  ///
  /// In ar, this message translates to:
  /// **'كوب'**
  String get waterQuickCup;

  /// No description provided for @waterQuickBottle.
  ///
  /// In ar, this message translates to:
  /// **'زجاجة'**
  String get waterQuickBottle;

  /// No description provided for @waterCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصص'**
  String get waterCustom;

  /// No description provided for @waterCustomTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمية مخصصة'**
  String get waterCustomTitle;

  /// No description provided for @waterAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف'**
  String get waterAdd;

  /// No description provided for @waterLargeTip.
  ///
  /// In ar, this message translates to:
  /// **'هذه كمية كبيرة دفعة واحدة. الأريح أن تقسمها على مرتين.'**
  String get waterLargeTip;

  /// No description provided for @waterTodayList.
  ///
  /// In ar, this message translates to:
  /// **'شرب اليوم'**
  String get waterTodayList;

  /// No description provided for @waterEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجل ماء اليوم بعد'**
  String get waterEmpty;

  /// No description provided for @waterSaved.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل الماء'**
  String get waterSaved;

  /// No description provided for @waterClinicianTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمية الماء يحددها طبيبك'**
  String get waterClinicianTitle;

  /// No description provided for @waterClinicianAction.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الكمية التي حددها طبيبك'**
  String get waterClinicianAction;

  /// No description provided for @waterSetGoal.
  ///
  /// In ar, this message translates to:
  /// **'حدد هدفًا'**
  String get waterSetGoal;

  /// No description provided for @waterGoalSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكمية اليومية'**
  String get waterGoalSheetTitle;

  /// No description provided for @waterGoalSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get waterGoalSave;

  /// No description provided for @waterGoalSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ الهدف'**
  String get waterGoalSaved;

  /// No description provided for @waterNeedsConnection.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج اتصالًا'**
  String get waterNeedsConnection;

  /// No description provided for @waterRangeError.
  ///
  /// In ar, this message translates to:
  /// **'الكمية بين 50 و1000 مل'**
  String get waterRangeError;

  /// No description provided for @weightTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وزنك'**
  String get weightTitle;

  /// No description provided for @weightKgValue.
  ///
  /// In ar, this message translates to:
  /// **'{kg} كغ'**
  String weightKgValue(Object kg);

  /// No description provided for @weightSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get weightSave;

  /// No description provided for @weightSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ وزنك'**
  String get weightSaved;

  /// No description provided for @weightQueued.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ وزنك وسيُرفع عند الاتصال'**
  String get weightQueued;

  /// No description provided for @weightStale.
  ///
  /// In ar, this message translates to:
  /// **'يوجد وزن أحدث محفوظ لهذا اليوم'**
  String get weightStale;

  /// No description provided for @weightGoalReached.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, female{وصلتِ إلى هدفكِ!} other{وصلت إلى هدفك!}}'**
  String weightGoalReached(String sex);

  /// No description provided for @weightGoalReachedBody.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, female{أحسنتِ، استمري على عاداتكِ الجيدة.} other{أحسنت، استمر على عاداتك الجيدة.}}'**
  String weightGoalReachedBody(String sex);

  /// No description provided for @weightRangeError.
  ///
  /// In ar, this message translates to:
  /// **'الوزن بين 20 و400 كغ'**
  String get weightRangeError;

  /// No description provided for @weightLatest.
  ///
  /// In ar, this message translates to:
  /// **'آخر وزن: {kg} كغ'**
  String weightLatest(Object kg);

  /// No description provided for @weightNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تسجل وزنًا بعد'**
  String get weightNone;

  /// No description provided for @targetNoticeBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث هدفك اليومي بناءً على وزنك الجديد'**
  String get targetNoticeBody;

  /// No description provided for @targetNoticeRebuild.
  ///
  /// In ar, this message translates to:
  /// **'أعد بناء خطة الأيام القادمة'**
  String get targetNoticeRebuild;

  /// No description provided for @targetNoticeLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get targetNoticeLater;

  /// No description provided for @otherMealTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكلت وجبة أخرى'**
  String get otherMealTitle;

  /// No description provided for @otherMealServings.
  ///
  /// In ar, this message translates to:
  /// **'كم حصة أكلت؟'**
  String get otherMealServings;

  /// No description provided for @otherMealSlot.
  ///
  /// In ar, this message translates to:
  /// **'أي وجبة؟'**
  String get otherMealSlot;

  /// No description provided for @servingsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} حصة'**
  String servingsCount(Object count);

  /// No description provided for @extrasTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافات اليوم'**
  String get extrasTitle;

  /// No description provided for @extraPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المزامنة'**
  String get extraPending;

  /// No description provided for @quickTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن تضيف؟'**
  String get quickTitle;

  /// No description provided for @quickWater.
  ///
  /// In ar, this message translates to:
  /// **'سجّل ماء'**
  String get quickWater;

  /// No description provided for @fabLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get fabLabel;

  /// No description provided for @progressSegReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الأسبوع'**
  String get progressSegReport;

  /// No description provided for @progressSegWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get progressSegWeight;

  /// No description provided for @progressSegBadges.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get progressSegBadges;

  /// No description provided for @progressBadgesSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا: الشارات والإنجازات.'**
  String get progressBadgesSoon;

  /// No description provided for @weekRange.
  ///
  /// In ar, this message translates to:
  /// **'{from} – {to}'**
  String weekRange(Object from, Object to);

  /// No description provided for @weekPrev.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع السابق'**
  String get weekPrev;

  /// No description provided for @weekNext.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع التالي'**
  String get weekNext;

  /// No description provided for @headlineExcellent.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع ممتاز!'**
  String get headlineExcellent;

  /// No description provided for @headlineGood.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع جيد'**
  String get headlineGood;

  /// No description provided for @headlineFresh.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم فرصة جديدة'**
  String get headlineFresh;

  /// No description provided for @weekAchievedOf.
  ///
  /// In ar, this message translates to:
  /// **'{sex, select, female{حققتِ هدفكِ في {achieved} من {counted} أيام} other{حققت هدفك في {achieved} من {counted} أيام}}'**
  String weekAchievedOf(Object achieved, Object counted, String sex);

  /// No description provided for @bestDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'أفضل يوم'**
  String get bestDayTitle;

  /// No description provided for @bestDayBody.
  ///
  /// In ar, this message translates to:
  /// **'{day} · {percent}% من الهدف'**
  String bestDayBody(Object day, Object percent);

  /// No description provided for @mostMissedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكثر ما ينقصك'**
  String get mostMissedTitle;

  /// No description provided for @mostMissedBody.
  ///
  /// In ar, this message translates to:
  /// **'{nutrient}: {total} من {minimum} في المتوسط، في {days} أيام'**
  String mostMissedBody(
    Object days,
    Object minimum,
    Object nutrient,
    Object total,
  );

  /// No description provided for @mostMissedNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء ناقص هذا الأسبوع. أحسنت!'**
  String get mostMissedNone;

  /// No description provided for @bestDayPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول وجبة لنعرف أفضل أيامك'**
  String get bestDayPlaceholder;

  /// No description provided for @mostMissedPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'سنعرض هنا ما ينقص أكلك'**
  String get mostMissedPlaceholder;

  /// No description provided for @mostMissedPartial.
  ///
  /// In ar, this message translates to:
  /// **'لم يظهر نقص بعد. سجّل يومًا كاملًا لتتضح الصورة'**
  String get mostMissedPartial;

  /// No description provided for @energyTitle.
  ///
  /// In ar, this message translates to:
  /// **'توزيع طاقتك'**
  String get energyTitle;

  /// No description provided for @energyEaten.
  ///
  /// In ar, this message translates to:
  /// **'ما أكلته'**
  String get energyEaten;

  /// No description provided for @energyTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدفك'**
  String get energyTarget;

  /// No description provided for @energyShare.
  ///
  /// In ar, this message translates to:
  /// **'{name} {percent}%'**
  String energyShare(String name, String percent);

  /// No description provided for @mealsWeekTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجباتك هذا الأسبوع'**
  String get mealsWeekTitle;

  /// No description provided for @mealsEaten.
  ///
  /// In ar, this message translates to:
  /// **'أكلتها'**
  String get mealsEaten;

  /// No description provided for @mealsSkipped.
  ///
  /// In ar, this message translates to:
  /// **'لم تأكلها'**
  String get mealsSkipped;

  /// No description provided for @mealsNotLogged.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل'**
  String get mealsNotLogged;

  /// No description provided for @withinLimitsDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام ضمن حدودك الصحية: {days} من {total}'**
  String withinLimitsDays(String days, String total);

  /// No description provided for @waterAvgTitle.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الماء'**
  String get waterAvgTitle;

  /// No description provided for @waterAvgBody.
  ///
  /// In ar, this message translates to:
  /// **'{ml} مل في اليوم'**
  String waterAvgBody(Object ml);

  /// No description provided for @caloriesChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'السعرات مقابل الهدف'**
  String get caloriesChartTitle;

  /// No description provided for @legendAchieved.
  ///
  /// In ar, this message translates to:
  /// **'ضمن الهدف'**
  String get legendAchieved;

  /// No description provided for @legendPartial.
  ///
  /// In ar, this message translates to:
  /// **'قريب'**
  String get legendPartial;

  /// No description provided for @legendNot.
  ///
  /// In ar, this message translates to:
  /// **'بعيد'**
  String get legendNot;

  /// No description provided for @legendNone.
  ///
  /// In ar, this message translates to:
  /// **'لا تسجيل'**
  String get legendNone;

  /// No description provided for @macrosTitle.
  ///
  /// In ar, this message translates to:
  /// **'متوسط العناصر'**
  String get macrosTitle;

  /// No description provided for @macroValue.
  ///
  /// In ar, this message translates to:
  /// **'{avg} / {target} غ'**
  String macroValue(Object avg, Object target);

  /// No description provided for @exceededTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت حدًا صحيًا في {days} أيام'**
  String exceededTitle(Object days);

  /// No description provided for @exceededLine.
  ///
  /// In ar, this message translates to:
  /// **'{nutrient}: {total} مقابل حد {limit}'**
  String exceededLine(Object limit, Object nutrient, Object total);

  /// No description provided for @emptyWeek.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وجباتك هذا الأسبوع لترى تقريرك هنا'**
  String get emptyWeek;

  /// No description provided for @emptyWeekAction.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى اليوم'**
  String get emptyWeekAction;

  /// No description provided for @calendarStreak.
  ///
  /// In ar, this message translates to:
  /// **'🔥 {count} أيام متتالية'**
  String calendarStreak(Object count);

  /// No description provided for @weightStart.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get weightStart;

  /// No description provided for @weightNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get weightNow;

  /// No description provided for @weightGoal.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get weightGoal;

  /// No description provided for @weightMaintain.
  ///
  /// In ar, this message translates to:
  /// **'الحفاظ'**
  String get weightMaintain;

  /// No description provided for @weightFewPoints.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وزنك بانتظام لترى مسارك هنا'**
  String get weightFewPoints;

  /// No description provided for @weightLogToday.
  ///
  /// In ar, this message translates to:
  /// **'سجّل وزنك اليوم'**
  String get weightLogToday;

  /// No description provided for @weightDays.
  ///
  /// In ar, this message translates to:
  /// **'{days} يومًا'**
  String weightDays(Object days);

  /// No description provided for @weightChartSummary.
  ///
  /// In ar, this message translates to:
  /// **'{count} قياسات للوزن، من {first} إلى {last} كغ'**
  String weightChartSummary(Object count, Object first, Object last);

  /// No description provided for @caloriesChartSummary.
  ///
  /// In ar, this message translates to:
  /// **'سعرات الأسبوع: {values}'**
  String caloriesChartSummary(Object values);

  /// No description provided for @adherenceRing.
  ///
  /// In ar, this message translates to:
  /// **'التزام {percent}%'**
  String adherenceRing(Object percent);

  /// No description provided for @rateTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت الوجبة؟'**
  String get rateTitle;

  /// No description provided for @rateLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get rateLater;

  /// No description provided for @rateThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا، سنقترح ما يناسب ذوقك أكثر'**
  String get rateThanks;

  /// No description provided for @rateStar.
  ///
  /// In ar, this message translates to:
  /// **'{value} من 5'**
  String rateStar(Object value);

  /// No description provided for @rateThisMeal.
  ///
  /// In ar, this message translates to:
  /// **'قيّم الوجبة'**
  String get rateThisMeal;

  /// No description provided for @didNotEat.
  ///
  /// In ar, this message translates to:
  /// **'لم آكلها'**
  String get didNotEat;

  /// No description provided for @didNotEatConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سنقلل اقتراح هذه الوجبة قليلًا. متابعة؟'**
  String get didNotEatConfirm;

  /// No description provided for @didNotEatContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get didNotEatContinue;

  /// No description provided for @didNotEatCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get didNotEatCancel;

  /// No description provided for @didNotEatMarked.
  ///
  /// In ar, this message translates to:
  /// **'سُجلت: لم تؤكل'**
  String get didNotEatMarked;

  /// No description provided for @badgeFirstLog.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get badgeFirstLog;

  /// No description provided for @badgeFirstLogDesc.
  ///
  /// In ar, this message translates to:
  /// **'سجّلت أول وجبة لك'**
  String get badgeFirstLogDesc;

  /// No description provided for @badgeFirstAchievedDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم متوازن'**
  String get badgeFirstAchievedDay;

  /// No description provided for @badgeFirstAchievedDayDesc.
  ///
  /// In ar, this message translates to:
  /// **'يوم بلغت فيه هدفك'**
  String get badgeFirstAchievedDayDesc;

  /// No description provided for @badgeStreak3.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أيام متتالية'**
  String get badgeStreak3;

  /// No description provided for @badgeStreak3Desc.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أيام متتالية على هدفك'**
  String get badgeStreak3Desc;

  /// No description provided for @badgeStreak7.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع كامل'**
  String get badgeStreak7;

  /// No description provided for @badgeStreak7Desc.
  ///
  /// In ar, this message translates to:
  /// **'سبعة أيام متتالية على هدفك'**
  String get badgeStreak7Desc;

  /// No description provided for @badgeStreak14.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعان بثبات'**
  String get badgeStreak14;

  /// No description provided for @badgeStreak14Desc.
  ///
  /// In ar, this message translates to:
  /// **'أربعة عشر يومًا متتالية على هدفك'**
  String get badgeStreak14Desc;

  /// No description provided for @badgeStreak30.
  ///
  /// In ar, this message translates to:
  /// **'شهر من الالتزام'**
  String get badgeStreak30;

  /// No description provided for @badgeStreak30Desc.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثون يومًا متتالية على هدفك'**
  String get badgeStreak30Desc;

  /// No description provided for @badgeBalancedWeek.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع متوازن'**
  String get badgeBalancedWeek;

  /// No description provided for @badgeBalancedWeekDesc.
  ///
  /// In ar, this message translates to:
  /// **'خمسة أيام متوازنة خلال سبعة أيام'**
  String get badgeBalancedWeekDesc;

  /// No description provided for @badgeWaterGoal3.
  ///
  /// In ar, this message translates to:
  /// **'صديق الماء'**
  String get badgeWaterGoal3;

  /// No description provided for @badgeWaterGoal3Desc.
  ///
  /// In ar, this message translates to:
  /// **'بلغت هدف الماء في ثلاثة أيام'**
  String get badgeWaterGoal3Desc;

  /// No description provided for @badgeWeightTracker.
  ///
  /// In ar, this message translates to:
  /// **'متابع وزنه'**
  String get badgeWeightTracker;

  /// No description provided for @badgeWeightTrackerDesc.
  ///
  /// In ar, this message translates to:
  /// **'أربعة أوزان على مدى ثلاثة أسابيع'**
  String get badgeWeightTrackerDesc;

  /// No description provided for @badgeExplorer10.
  ///
  /// In ar, this message translates to:
  /// **'مستكشف النكهات'**
  String get badgeExplorer10;

  /// No description provided for @badgeExplorer10Desc.
  ///
  /// In ar, this message translates to:
  /// **'جرّبت عشر وجبات مختلفة'**
  String get badgeExplorer10Desc;

  /// No description provided for @badgeEarnedOn.
  ///
  /// In ar, this message translates to:
  /// **'حصلت عليها في {date}'**
  String badgeEarnedOn(Object date);

  /// No description provided for @badgeProgress.
  ///
  /// In ar, this message translates to:
  /// **'{current} من {target}'**
  String badgeProgress(Object current, Object target);

  /// No description provided for @badgeWaterHint.
  ///
  /// In ar, this message translates to:
  /// **'حدّد هدف الماء لتبدأ'**
  String get badgeWaterHint;

  /// No description provided for @badgeCelebrate.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! حصلت على {name}'**
  String badgeCelebrate(Object name);

  /// No description provided for @accountEditProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بياناتي'**
  String get accountEditProfile;

  /// No description provided for @editIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر ما تريد تعديله، ثم احفظ'**
  String get editIntro;

  /// No description provided for @editStepAbout.
  ///
  /// In ar, this message translates to:
  /// **'عنك'**
  String get editStepAbout;

  /// No description provided for @editStepMeasure.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get editStepMeasure;

  /// No description provided for @editStepGoal.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get editStepGoal;

  /// No description provided for @editStepPace.
  ///
  /// In ar, this message translates to:
  /// **'الوزن المستهدف والسرعة'**
  String get editStepPace;

  /// No description provided for @editStepActivity.
  ///
  /// In ar, this message translates to:
  /// **'النشاط'**
  String get editStepActivity;

  /// No description provided for @editStepCare.
  ///
  /// In ar, this message translates to:
  /// **'الحالات الصحية'**
  String get editStepCare;

  /// No description provided for @editStepAllergy.
  ///
  /// In ar, this message translates to:
  /// **'الحساسية'**
  String get editStepAllergy;

  /// No description provided for @editStepSafety.
  ///
  /// In ar, this message translates to:
  /// **'الإنسولين'**
  String get editStepSafety;

  /// No description provided for @editStepRhythm.
  ///
  /// In ar, this message translates to:
  /// **'يومك'**
  String get editStepRhythm;

  /// No description provided for @editStepFluid.
  ///
  /// In ar, this message translates to:
  /// **'الماء مع طبيبك'**
  String get editStepFluid;

  /// No description provided for @editSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get editSave;

  /// No description provided for @editDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get editDone;

  /// No description provided for @editWeightHint.
  ///
  /// In ar, this message translates to:
  /// **'الوزن يُسجّل من شاشة الوزن'**
  String get editWeightHint;

  /// No description provided for @editSavedNote.
  ///
  /// In ar, this message translates to:
  /// **'الخطط القادمة ستُبنى بهدفك الجديد'**
  String get editSavedNote;

  /// No description provided for @accountAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get accountAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجهاز'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @accountDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get accountDelete;

  /// No description provided for @deleteBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف نهائيًا: ملفك الشخصي، وخططك، وسجلات أكلك، وأوزانك، وسجلات الماء، وما تعلّمه التطبيق من تفاعلاتك على الخادم، وكل بياناتك على هذا الهاتف. لا يمكن التراجع عن ذلك.'**
  String get deleteBody;

  /// No description provided for @deleteTypeHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب «حذف» للتأكيد'**
  String get deleteTypeHint;

  /// No description provided for @deleteWord.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteWord;

  /// No description provided for @deleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابي نهائيًا'**
  String get deleteConfirm;

  /// No description provided for @deletePending.
  ///
  /// In ar, this message translates to:
  /// **'لديك عناصر لم تُرسل بعد إلى الخادم، وستُحذف أيضًا.'**
  String get deletePending;

  /// No description provided for @deleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حذف الحساب الآن. لم يُحذف شيء، حاول مرة أخرى.'**
  String get deleteFailed;

  /// No description provided for @deleteDone.
  ///
  /// In ar, this message translates to:
  /// **'حُذف حسابك وكل بياناتك'**
  String get deleteDone;

  /// No description provided for @accountAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق والخصوصية'**
  String get accountAbout;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get aboutVersionLabel;

  /// No description provided for @aboutDisclaimerTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه صحي'**
  String get aboutDisclaimerTitle;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'يقدّم التطبيق إرشادات غذائية عامة، ولا يغني عن الطبيب أو أخصائي التغذية. إذا كان لديك السكري أو ارتفاع ضغط الدم أو مرض القلب فاتبع توجيهات فريقك الطبي.'**
  String get aboutDisclaimer;

  /// No description provided for @aboutDataTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصدر البيانات'**
  String get aboutDataTitle;

  /// No description provided for @aboutData.
  ///
  /// In ar, this message translates to:
  /// **'القيم الغذائية مبنية على قاعدة بيانات {source}.'**
  String aboutData(Object source);

  /// No description provided for @aboutLearnTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف يتعلّم التطبيق منك'**
  String get aboutLearnTitle;

  /// No description provided for @aboutLearn.
  ///
  /// In ar, this message translates to:
  /// **'يستفيد التطبيق مما تفعله: الوجبات التي تأكلها، وما تستبدله، وتقييماتك، وما لم تأكله، وما تحفظه. ويختار فقط بين وجبات تجتاز كل القواعد الصحية. حذف حسابك يحذف سجل التعلّم هذا.'**
  String get aboutLearn;

  /// No description provided for @accountReminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get accountReminders;

  /// No description provided for @remindersIntro.
  ///
  /// In ar, this message translates to:
  /// **'كل التذكيرات متوقفة حتى تشغّلها، وقد تصل قبل موعدها أو بعده بقليل.'**
  String get remindersIntro;

  /// No description provided for @remindersMeals.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الوجبات'**
  String get remindersMeals;

  /// No description provided for @remindersMealsSub.
  ///
  /// In ar, this message translates to:
  /// **'في بداية وقت كل وجبة'**
  String get remindersMealsSub;

  /// No description provided for @remindersWater.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الماء'**
  String get remindersWater;

  /// No description provided for @remindersWaterSub.
  ///
  /// In ar, this message translates to:
  /// **'كل ساعتين من 9 صباحًا إلى 9 مساءً'**
  String get remindersWaterSub;

  /// No description provided for @remindersWeighIn.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الوزن الأسبوعي'**
  String get remindersWeighIn;

  /// No description provided for @remindersWeighInSub.
  ///
  /// In ar, this message translates to:
  /// **'كل جمعة الساعة 9 صباحًا'**
  String get remindersWeighInSub;

  /// No description provided for @remindersNeedWaterGoal.
  ///
  /// In ar, this message translates to:
  /// **'حدّد هدف الماء أولًا لتفعيل هذا التذكير'**
  String get remindersNeedWaterGoal;

  /// No description provided for @remindersDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالإشعارات. يمكنك السماح بها من إعدادات التطبيق.'**
  String get remindersDenied;

  /// No description provided for @remindersOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get remindersOpenSettings;

  /// No description provided for @reminderMealBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت {meal}. وجبتك في خطة اليوم'**
  String reminderMealBody(Object meal);

  /// No description provided for @reminderWaterBody.
  ///
  /// In ar, this message translates to:
  /// **'وقت كوب ماء'**
  String get reminderWaterBody;

  /// No description provided for @reminderWeighInBody.
  ///
  /// In ar, this message translates to:
  /// **'وقت وزنك الأسبوعي'**
  String get reminderWeighInBody;

  /// No description provided for @caloriesTitle.
  ///
  /// In ar, this message translates to:
  /// **'السعرات'**
  String get caloriesTitle;

  /// No description provided for @macroOfTarget.
  ///
  /// In ar, this message translates to:
  /// **' / {target} غ'**
  String macroOfTarget(String target);

  /// No description provided for @remindersOpen.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get remindersOpen;

  /// No description provided for @streakPill.
  ///
  /// In ar, this message translates to:
  /// **'{count} أيام متتالية'**
  String streakPill(String count);

  /// No description provided for @mealMetaLine.
  ///
  /// In ar, this message translates to:
  /// **'{kcal} سعرة · ≈ {grams} غ'**
  String mealMetaLine(String kcal, String grams);

  /// No description provided for @waterRemaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ {ml} مل'**
  String waterRemaining(String ml);

  /// No description provided for @waterGoalReached.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! وصلت هدفك اليوم'**
  String get waterGoalReached;

  /// No description provided for @waterSessions.
  ///
  /// In ar, this message translates to:
  /// **'جلسات الشرب'**
  String get waterSessions;

  /// No description provided for @waterSessionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String waterSessionsCount(String done, String total);

  /// No description provided for @waterSessionDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت'**
  String get waterSessionDone;

  /// No description provided for @waterSessionLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get waterSessionLater;

  /// No description provided for @waterSessionTip.
  ///
  /// In ar, this message translates to:
  /// **'كوب واحد (نحو 250 مل) في كل مرة يكفي. وزّع الباقي على يومك، ولا حاجة لشرب كمية كبيرة دفعة واحدة.'**
  String get waterSessionTip;

  /// No description provided for @waterAnyAmount.
  ///
  /// In ar, this message translates to:
  /// **'أي كمية'**
  String get waterAnyAmount;

  /// No description provided for @waterMlUnit.
  ///
  /// In ar, this message translates to:
  /// **'مل'**
  String get waterMlUnit;

  /// No description provided for @planChartTarget.
  ///
  /// In ar, this message translates to:
  /// **'الهدف {kcal}'**
  String planChartTarget(String kcal);

  /// No description provided for @adherenceThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'التزامك هذا الأسبوع'**
  String get adherenceThisWeek;

  /// No description provided for @accountHello.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بك'**
  String get accountHello;

  /// No description provided for @accountStreakDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام'**
  String get accountStreakDays;

  /// No description provided for @accountGoal.
  ///
  /// In ar, this message translates to:
  /// **'هدفي'**
  String get accountGoal;

  /// No description provided for @accountHeightWeight.
  ///
  /// In ar, this message translates to:
  /// **'الطول والوزن'**
  String get accountHeightWeight;

  /// No description provided for @accountActivity.
  ///
  /// In ar, this message translates to:
  /// **'نشاطي'**
  String get accountActivity;

  /// No description provided for @accountCare.
  ///
  /// In ar, this message translates to:
  /// **'ما نراعيه في أكلي'**
  String get accountCare;

  /// No description provided for @accountAvoid.
  ///
  /// In ar, this message translates to:
  /// **'ما أتجنبه'**
  String get accountAvoid;

  /// No description provided for @accountDislikes.
  ///
  /// In ar, this message translates to:
  /// **'وجبات لا أحبها'**
  String get accountDislikes;

  /// No description provided for @accountRhythm.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد يومي'**
  String get accountRhythm;

  /// No description provided for @accountEditShort.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get accountEditShort;

  /// No description provided for @accountWakeSleep.
  ///
  /// In ar, this message translates to:
  /// **'أستيقظ {wake} · أنام {sleep}'**
  String accountWakeSleep(String sleep, String wake);

  /// No description provided for @accountDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'NutriGuide يساعدك على الأكل الصحي ولا يغني عن استشارة طبيبك أو أخصائي التغذية.'**
  String get accountDisclaimer;

  /// No description provided for @genWeekDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام الأسبوع'**
  String get genWeekDays;

  /// No description provided for @onbNameTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا نناديك؟'**
  String get onbNameTitle;

  /// No description provided for @onbNameSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لنناديك باسمك داخل التطبيق'**
  String get onbNameSubtitle;

  /// No description provided for @onbNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك'**
  String get onbNameHint;

  /// No description provided for @onbNameSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get onbNameSkip;

  /// No description provided for @onbNamePrivacy.
  ///
  /// In ar, this message translates to:
  /// **'اختياري، ويبقى على هاتفك فقط ولا يُرسل إلى الخادم.'**
  String get onbNamePrivacy;

  /// No description provided for @photoSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'صورتك'**
  String get photoSheetTitle;

  /// No description provided for @photoGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get photoCamera;

  /// No description provided for @photoReset.
  ///
  /// In ar, this message translates to:
  /// **'استخدم الرسمة'**
  String get photoReset;

  /// No description provided for @photoPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'تبقى صورتك على هاتفك فقط ولا تُرفع إلى الخادم.'**
  String get photoPrivacy;

  /// No description provided for @photoChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير صورتك'**
  String get photoChange;

  /// No description provided for @greetName.
  ///
  /// In ar, this message translates to:
  /// **'نهارك سعيد، {name}'**
  String greetName(String name);

  /// No description provided for @accentTitle.
  ///
  /// In ar, this message translates to:
  /// **'لون التطبيق'**
  String get accentTitle;

  /// No description provided for @accentAuto.
  ///
  /// In ar, this message translates to:
  /// **'حسب هدفي'**
  String get accentAuto;

  /// No description provided for @accentEmerald.
  ///
  /// In ar, this message translates to:
  /// **'أخضر منعش'**
  String get accentEmerald;

  /// No description provided for @accentTeal.
  ///
  /// In ar, this message translates to:
  /// **'فيروزي هادئ'**
  String get accentTeal;

  /// No description provided for @accentPlum.
  ///
  /// In ar, this message translates to:
  /// **'برقوقي دافئ'**
  String get accentPlum;

  /// No description provided for @accentNote.
  ///
  /// In ar, this message translates to:
  /// **'يتبع اللون هدفك تلقائيًا. أما ألوان السعرات والبروتين والماء فثابتة دائمًا حتى لا تختلط عليك.'**
  String get accentNote;

  /// No description provided for @themeTitle.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get themeTitle;

  /// No description provided for @smartAddLabel.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكية'**
  String get smartAddLabel;

  /// No description provided for @smartAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ذكية'**
  String get smartAddTitle;

  /// No description provided for @smartAddSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر طريقة التسجيل'**
  String get smartAddSubtitle;

  /// No description provided for @smartPhotoTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر طبقك'**
  String get smartPhotoTitle;

  /// No description provided for @smartPhotoHint.
  ///
  /// In ar, this message translates to:
  /// **'نقدّر مكوّنات طبقك من صورة'**
  String get smartPhotoHint;

  /// No description provided for @smartScanTitle.
  ///
  /// In ar, this message translates to:
  /// **'امسح منتجًا'**
  String get smartScanTitle;

  /// No description provided for @smartScanHint.
  ///
  /// In ar, this message translates to:
  /// **'الباركود يكشف درجة المنتج الصحية'**
  String get smartScanHint;

  /// No description provided for @smartVoiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تكلّم'**
  String get smartVoiceTitle;

  /// No description provided for @smartVoiceHint.
  ///
  /// In ar, this message translates to:
  /// **'قل ما أكلته بصوتك'**
  String get smartVoiceHint;

  /// No description provided for @smartAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسأل المساعد'**
  String get smartAskTitle;

  /// No description provided for @smartAskHint.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة عن أكلك وخطتك'**
  String get smartAskHint;

  /// No description provided for @smartReadingTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءة'**
  String get smartReadingTitle;

  /// No description provided for @smartReadingHint.
  ///
  /// In ar, this message translates to:
  /// **'ضغط الدم أو سكر الدم'**
  String get smartReadingHint;

  /// No description provided for @smartSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get smartSoon;

  /// No description provided for @smartQuickSection.
  ///
  /// In ar, this message translates to:
  /// **'سجّل بسرعة'**
  String get smartQuickSection;

  /// No description provided for @smartSmartSection.
  ///
  /// In ar, this message translates to:
  /// **'بالذكاء'**
  String get smartSmartSection;

  /// No description provided for @gradeCapHighLight.
  ///
  /// In ar, this message translates to:
  /// **'يوجد عنصر مرتفع، لذا الدرجة لا تتجاوز ج'**
  String get gradeCapHighLight;

  /// No description provided for @gradeCapHighCondition.
  ///
  /// In ar, this message translates to:
  /// **'عنصر مهم لحالتك مرتفع، لذا الدرجة د'**
  String get gradeCapHighCondition;

  /// No description provided for @gradeCapMediumCondition.
  ///
  /// In ar, this message translates to:
  /// **'عنصر مهم لحالتك متوسط، لذا الدرجة لا تتجاوز ب'**
  String get gradeCapMediumCondition;

  /// No description provided for @gradeCapDrinkSugars.
  ///
  /// In ar, this message translates to:
  /// **'سكريات المشروب متوسطة، لذا الدرجة لا تتجاوز ب'**
  String get gradeCapDrinkSugars;

  /// No description provided for @healthTitle.
  ///
  /// In ar, this message translates to:
  /// **'قراءاتي'**
  String get healthTitle;

  /// No description provided for @healthBp.
  ///
  /// In ar, this message translates to:
  /// **'الضغط'**
  String get healthBp;

  /// No description provided for @healthGlucose.
  ///
  /// In ar, this message translates to:
  /// **'السكر'**
  String get healthGlucose;

  /// No description provided for @healthAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف قراءة'**
  String get healthAdd;

  /// No description provided for @healthEmptyBp.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قراءات ضغط بعد'**
  String get healthEmptyBp;

  /// No description provided for @healthEmptyGlucose.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قراءات سكر بعد'**
  String get healthEmptyGlucose;

  /// No description provided for @healthEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءتك الأولى لتتابع تغيّرها مع أكلك'**
  String get healthEmptyBody;

  /// No description provided for @healthUrgentBanner.
  ///
  /// In ar, this message translates to:
  /// **'راجع طبيبك أو اتصل بالإسعاف {number} إذا شعرت بأعراض'**
  String healthUrgentBanner(String number);

  /// No description provided for @healthPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الرفع'**
  String get healthPending;

  /// No description provided for @healthRejected.
  ///
  /// In ar, this message translates to:
  /// **'لم يقبلها الخادم'**
  String get healthRejected;

  /// No description provided for @healthChartOpen.
  ///
  /// In ar, this message translates to:
  /// **'الرسم البياني'**
  String get healthChartOpen;

  /// No description provided for @healthLatestTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر قراءة'**
  String get healthLatestTitle;

  /// No description provided for @healthLatestEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءة ضغط أو سكر'**
  String get healthLatestEmpty;

  /// No description provided for @healthPulseValue.
  ///
  /// In ar, this message translates to:
  /// **'النبض {bpm}'**
  String healthPulseValue(String bpm);

  /// No description provided for @catBpNormal.
  ///
  /// In ar, this message translates to:
  /// **'طبيعي'**
  String get catBpNormal;

  /// No description provided for @catBpElevated.
  ///
  /// In ar, this message translates to:
  /// **'مرتفع قليلًا'**
  String get catBpElevated;

  /// No description provided for @catBpStage1.
  ///
  /// In ar, this message translates to:
  /// **'ارتفاع درجة أولى'**
  String get catBpStage1;

  /// No description provided for @catBpStage2.
  ///
  /// In ar, this message translates to:
  /// **'ارتفاع درجة ثانية'**
  String get catBpStage2;

  /// No description provided for @catBpCrisis.
  ///
  /// In ar, this message translates to:
  /// **'مرتفع جدًا'**
  String get catBpCrisis;

  /// No description provided for @catGlucoseLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفض'**
  String get catGlucoseLow;

  /// No description provided for @catGlucoseBelow.
  ///
  /// In ar, this message translates to:
  /// **'أقل من الهدف'**
  String get catGlucoseBelow;

  /// No description provided for @catGlucoseIn.
  ///
  /// In ar, this message translates to:
  /// **'ضمن الهدف'**
  String get catGlucoseIn;

  /// No description provided for @catGlucoseAbove.
  ///
  /// In ar, this message translates to:
  /// **'أعلى من الهدف'**
  String get catGlucoseAbove;

  /// No description provided for @catGlucoseHigh.
  ///
  /// In ar, this message translates to:
  /// **'مرتفع جدًا'**
  String get catGlucoseHigh;

  /// No description provided for @ctxFasting.
  ///
  /// In ar, this message translates to:
  /// **'صائم'**
  String get ctxFasting;

  /// No description provided for @ctxBeforeMeal.
  ///
  /// In ar, this message translates to:
  /// **'قبل الأكل'**
  String get ctxBeforeMeal;

  /// No description provided for @ctxAfterMeal.
  ///
  /// In ar, this message translates to:
  /// **'بعد الأكل بساعتين'**
  String get ctxAfterMeal;

  /// No description provided for @ctxRandom.
  ///
  /// In ar, this message translates to:
  /// **'وقت عشوائي'**
  String get ctxRandom;

  /// No description provided for @readingSheetAdd.
  ///
  /// In ar, this message translates to:
  /// **'قراءة جديدة'**
  String get readingSheetAdd;

  /// No description provided for @readingSheetEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القراءة'**
  String get readingSheetEdit;

  /// No description provided for @readingSystolic.
  ///
  /// In ar, this message translates to:
  /// **'الانقباضي'**
  String get readingSystolic;

  /// No description provided for @readingDiastolic.
  ///
  /// In ar, this message translates to:
  /// **'الانبساطي'**
  String get readingDiastolic;

  /// No description provided for @readingPulse.
  ///
  /// In ar, this message translates to:
  /// **'النبض'**
  String get readingPulse;

  /// No description provided for @readingPulseAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف النبض'**
  String get readingPulseAdd;

  /// No description provided for @readingPulseRemove.
  ///
  /// In ar, this message translates to:
  /// **'بدون نبض'**
  String get readingPulseRemove;

  /// No description provided for @readingGlucose.
  ///
  /// In ar, this message translates to:
  /// **'سكر الدم'**
  String get readingGlucose;

  /// No description provided for @readingUnitMmhg.
  ///
  /// In ar, this message translates to:
  /// **'ملم زئبق'**
  String get readingUnitMmhg;

  /// No description provided for @readingUnitMgdl.
  ///
  /// In ar, this message translates to:
  /// **'ملغ/دسل'**
  String get readingUnitMgdl;

  /// No description provided for @readingContext.
  ///
  /// In ar, this message translates to:
  /// **'متى قستها؟'**
  String get readingContext;

  /// No description provided for @readingTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get readingTime;

  /// No description provided for @readingSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get readingSave;

  /// No description provided for @readingDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف القراءة'**
  String get readingDelete;

  /// No description provided for @readingSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت القراءة'**
  String get readingSaved;

  /// No description provided for @readingDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت القراءة'**
  String get readingDeleted;

  /// No description provided for @readingErrorRange.
  ///
  /// In ar, this message translates to:
  /// **'القيمة خارج المدى المسموح'**
  String get readingErrorRange;

  /// No description provided for @readingErrorSystolic.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون الانقباضي أعلى من الانبساطي'**
  String get readingErrorSystolic;

  /// No description provided for @readingErrorFuture.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تسجيل قراءة في المستقبل'**
  String get readingErrorFuture;

  /// No description provided for @chartTitle.
  ///
  /// In ar, this message translates to:
  /// **'قراءاتك مع أكلك'**
  String get chartTitle;

  /// No description provided for @chartWeek.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع'**
  String get chartWeek;

  /// No description provided for @chartMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get chartMonth;

  /// No description provided for @chartTargetBand.
  ///
  /// In ar, this message translates to:
  /// **'النطاق المستهدف'**
  String get chartTargetBand;

  /// No description provided for @chartSystolic.
  ///
  /// In ar, this message translates to:
  /// **'الانقباضي'**
  String get chartSystolic;

  /// No description provided for @chartDiastolic.
  ///
  /// In ar, this message translates to:
  /// **'الانبساطي'**
  String get chartDiastolic;

  /// No description provided for @chartSodium.
  ///
  /// In ar, this message translates to:
  /// **'الملح اليومي'**
  String get chartSodium;

  /// No description provided for @chartCarbs.
  ///
  /// In ar, this message translates to:
  /// **'الكربوهيدرات اليومية'**
  String get chartCarbs;

  /// No description provided for @chartEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قراءات في هذه الفترة'**
  String get chartEmpty;

  /// No description provided for @chartIntakeNote.
  ///
  /// In ar, this message translates to:
  /// **'تظهر أعمدة الأكل للأيام التي حُسب التزامها في صفحة تقدّمي'**
  String get chartIntakeNote;

  /// No description provided for @chartSummary.
  ///
  /// In ar, this message translates to:
  /// **'{count} أيام فيها قراءات من {days}'**
  String chartSummary(String count, String days);

  /// No description provided for @insightsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة من بياناتك'**
  String get insightsTitle;

  /// No description provided for @insightsMore.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءات أكثر لنعطيك ملاحظة'**
  String get insightsMore;

  /// No description provided for @insightsBp.
  ///
  /// In ar, this message translates to:
  /// **'في الأيام التي تلت تجاوز الملح حدّك ({limit} غ) كان متوسط ضغطك الانقباضي صباحًا {over}، مقابل {within} بعد الأيام الأخرى (عدد القراءات {overN} و{withinN}).'**
  String insightsBp(
    String limit,
    String over,
    String overN,
    String within,
    String withinN,
  );

  /// No description provided for @insightsGlucose.
  ///
  /// In ar, this message translates to:
  /// **'بعد وجبات فيها {min}–{max} غ كربوهيدرات كان متوسط سكرك {mean} ملغ/دسل (عدد القراءات {n}).'**
  String insightsGlucose(String max, String mean, String min, String n);

  /// No description provided for @insightsDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة وليست تشخيصًا؛ ناقشها مع طبيبك.'**
  String get insightsDisclaimer;

  /// No description provided for @insightsOffline.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الملاحظة عند الاتصال بالإنترنت'**
  String get insightsOffline;

  /// No description provided for @scanTitle.
  ///
  /// In ar, this message translates to:
  /// **'امسح منتجًا'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا إلى الباركود'**
  String get scanHint;

  /// No description provided for @scanTorch.
  ///
  /// In ar, this message translates to:
  /// **'الإضاءة'**
  String get scanTorch;

  /// No description provided for @scanManual.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرقم يدويًا'**
  String get scanManual;

  /// No description provided for @scanManualTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقم الباركود'**
  String get scanManualTitle;

  /// No description provided for @scanManualHint.
  ///
  /// In ar, this message translates to:
  /// **'من 8 إلى 14 رقمًا'**
  String get scanManualHint;

  /// No description provided for @scanManualGo.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get scanManualGo;

  /// No description provided for @scanInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'رقم الباركود غير صحيح'**
  String get scanInvalidCode;

  /// No description provided for @scanHistory.
  ///
  /// In ar, this message translates to:
  /// **'آخر ما مسحت'**
  String get scanHistory;

  /// No description provided for @scanHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تمسح أي منتج بعد'**
  String get scanHistoryEmpty;

  /// No description provided for @cameraWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج الكاميرا لقراءة الباركود'**
  String get cameraWhyTitle;

  /// No description provided for @cameraWhyBody.
  ///
  /// In ar, this message translates to:
  /// **'نستخدم الكاميرا لقراءة رقم الباركود فقط، ولا نحفظ الصور ولا نرسلها.'**
  String get cameraWhyBody;

  /// No description provided for @cameraAllow.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get cameraAllow;

  /// No description provided for @cameraDenied.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا غير مسموحة. أدخل الرقم يدويًا أو اسمح بها من إعدادات الهاتف.'**
  String get cameraDenied;

  /// No description provided for @productGradeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة الصحية'**
  String get productGradeLabel;

  /// No description provided for @productGradeUnknown.
  ///
  /// In ar, this message translates to:
  /// **'بيانات غير كافية لتقييم المنتج'**
  String get productGradeUnknown;

  /// No description provided for @productReasons.
  ///
  /// In ar, this message translates to:
  /// **'لماذا هذه الدرجة؟'**
  String get productReasons;

  /// No description provided for @productDrink.
  ///
  /// In ar, this message translates to:
  /// **'مشروب'**
  String get productDrink;

  /// No description provided for @lightFat.
  ///
  /// In ar, this message translates to:
  /// **'الدهون'**
  String get lightFat;

  /// No description provided for @lightSaturates.
  ///
  /// In ar, this message translates to:
  /// **'الدهون المشبعة'**
  String get lightSaturates;

  /// No description provided for @lightSugars.
  ///
  /// In ar, this message translates to:
  /// **'السكريات'**
  String get lightSugars;

  /// No description provided for @lightSalt.
  ///
  /// In ar, this message translates to:
  /// **'الملح'**
  String get lightSalt;

  /// No description provided for @levelLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفض'**
  String get levelLow;

  /// No description provided for @levelMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get levelMedium;

  /// No description provided for @levelHigh.
  ///
  /// In ar, this message translates to:
  /// **'مرتفع'**
  String get levelHigh;

  /// No description provided for @levelUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف'**
  String get levelUnknown;

  /// No description provided for @reasonPer100.
  ///
  /// In ar, this message translates to:
  /// **'{amount} غ لكل 100'**
  String reasonPer100(String amount);

  /// No description provided for @reasonPerPortion.
  ///
  /// In ar, this message translates to:
  /// **'{amount} غ في الحصة'**
  String reasonPerPortion(String amount);

  /// No description provided for @reasonCondition.
  ///
  /// In ar, this message translates to:
  /// **'يهمّك بسبب {condition}'**
  String reasonCondition(String condition);

  /// No description provided for @productAllergens.
  ///
  /// In ar, this message translates to:
  /// **'يحتوي على ما تتجنبه: {list}'**
  String productAllergens(String list);

  /// No description provided for @portionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get portionTitle;

  /// No description provided for @portionGrams.
  ///
  /// In ar, this message translates to:
  /// **'غرام'**
  String get portionGrams;

  /// No description provided for @portionServings.
  ///
  /// In ar, this message translates to:
  /// **'حصص'**
  String get portionServings;

  /// No description provided for @portionGramsValue.
  ///
  /// In ar, this message translates to:
  /// **'{grams} غ'**
  String portionGramsValue(String grams);

  /// No description provided for @portionServingsValue.
  ///
  /// In ar, this message translates to:
  /// **'{count} حصة'**
  String portionServingsValue(String count);

  /// No description provided for @portionKcal.
  ///
  /// In ar, this message translates to:
  /// **'سعرات'**
  String get portionKcal;

  /// No description provided for @portionSugar.
  ///
  /// In ar, this message translates to:
  /// **'سكر (غ)'**
  String get portionSugar;

  /// No description provided for @portionSalt.
  ///
  /// In ar, this message translates to:
  /// **'ملح (غ)'**
  String get portionSalt;

  /// No description provided for @productAddLog.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى سجلي'**
  String get productAddLog;

  /// No description provided for @productAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف إلى سجلك'**
  String get productAdded;

  /// No description provided for @productNotFoundTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد هذا المنتج'**
  String get productNotFoundTitle;

  /// No description provided for @productNotFoundBody.
  ///
  /// In ar, this message translates to:
  /// **'أدخل القيم من جدول القيم الغذائية على العبوة لنقيّمه لك.'**
  String get productNotFoundBody;

  /// No description provided for @productPhotoLabel.
  ///
  /// In ar, this message translates to:
  /// **'صوّر جدول القيم الغذائية'**
  String get productPhotoLabel;

  /// No description provided for @productManualEntry.
  ///
  /// In ar, this message translates to:
  /// **'أدخل القيم يدويًا'**
  String get productManualEntry;

  /// No description provided for @productBusy.
  ///
  /// In ar, this message translates to:
  /// **'البحث مشغول الآن، حاول بعد دقيقة'**
  String get productBusy;

  /// No description provided for @productOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. البحث عن المنتجات يحتاج الإنترنت.'**
  String get productOffline;

  /// No description provided for @productError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر جلب المنتج'**
  String get productError;

  /// No description provided for @productRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول مجددًا'**
  String get productRetry;

  /// No description provided for @labelFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيم المنتج'**
  String get labelFormTitle;

  /// No description provided for @labelFormPer100.
  ///
  /// In ar, this message translates to:
  /// **'القيم لكل 100 غ أو 100 مل'**
  String get labelFormPer100;

  /// No description provided for @labelName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get labelName;

  /// No description provided for @labelEnergy.
  ///
  /// In ar, this message translates to:
  /// **'السعرات'**
  String get labelEnergy;

  /// No description provided for @labelFat.
  ///
  /// In ar, this message translates to:
  /// **'الدهون (غ)'**
  String get labelFat;

  /// No description provided for @labelSaturates.
  ///
  /// In ar, this message translates to:
  /// **'الدهون المشبعة (غ)'**
  String get labelSaturates;

  /// No description provided for @labelSugars.
  ///
  /// In ar, this message translates to:
  /// **'السكريات (غ)'**
  String get labelSugars;

  /// No description provided for @labelSalt.
  ///
  /// In ar, this message translates to:
  /// **'الملح (غ)'**
  String get labelSalt;

  /// No description provided for @labelCarbs.
  ///
  /// In ar, this message translates to:
  /// **'الكربوهيدرات (غ)'**
  String get labelCarbs;

  /// No description provided for @labelProtein.
  ///
  /// In ar, this message translates to:
  /// **'البروتين (غ)'**
  String get labelProtein;

  /// No description provided for @labelServing.
  ///
  /// In ar, this message translates to:
  /// **'حجم الحصة (غ)'**
  String get labelServing;

  /// No description provided for @labelIsDrink.
  ///
  /// In ar, this message translates to:
  /// **'هذا مشروب'**
  String get labelIsDrink;

  /// No description provided for @labelSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ وقيّم'**
  String get labelSave;

  /// No description provided for @labelEnergyRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل السعرات لكل 100'**
  String get labelEnergyRequired;

  /// No description provided for @labelInvalid.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من القيم'**
  String get labelInvalid;

  /// No description provided for @devicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة الذكية'**
  String get devicesTitle;

  /// No description provided for @devicesExplain.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ بياناتك من Health Connect، الذي تكتب فيه ساعتك أو جهاز الضغط أو حساس السكر.'**
  String get devicesExplain;

  /// No description provided for @devicesMissing.
  ///
  /// In ar, this message translates to:
  /// **'Health Connect غير مثبّت على هذا الهاتف.'**
  String get devicesMissing;

  /// No description provided for @devicesInstall.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت Health Connect'**
  String get devicesInstall;

  /// No description provided for @devicesConnect.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get devicesConnect;

  /// No description provided for @devicesSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get devicesSyncNow;

  /// No description provided for @devicesDisconnect.
  ///
  /// In ar, this message translates to:
  /// **'قطع الاتصال'**
  String get devicesDisconnect;

  /// No description provided for @devicesLastSync.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة الآن'**
  String get devicesLastSync;

  /// No description provided for @devicesNotice.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق ليس جهاز إنذار طبي ولا يراقبك لحظيًا. في الطوارئ اتصل بالإسعاف.'**
  String get devicesNotice;

  /// No description provided for @devicesHeart.
  ///
  /// In ar, this message translates to:
  /// **'نبض القلب'**
  String get devicesHeart;

  /// No description provided for @devicesSleep.
  ///
  /// In ar, this message translates to:
  /// **'النوم'**
  String get devicesSleep;

  /// No description provided for @devicesSteps.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات'**
  String get devicesSteps;

  /// No description provided for @devicesReadingAlert.
  ///
  /// In ar, this message translates to:
  /// **'قراءتك مرتفعة'**
  String get devicesReadingAlert;

  /// No description provided for @devicesReadingBody.
  ///
  /// In ar, this message translates to:
  /// **'أعد القياس بعد 5 دقائق وأنت مرتاح. إذا استمرت أو شعرت بأعراض، راجع طبيبك.'**
  String get devicesReadingBody;

  /// No description provided for @devicesCallAmbulance.
  ///
  /// In ar, this message translates to:
  /// **'اتصال بالإسعاف {number}'**
  String devicesCallAmbulance(String number);

  /// No description provided for @devicesMorning.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصباح عند الاستيقاظ'**
  String get devicesMorning;

  /// No description provided for @visionGuideTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الطبق من الأعلى'**
  String get visionGuideTitle;

  /// No description provided for @visionGuideBody.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الطبق من الأعلى وفي إضاءة جيدة'**
  String get visionGuideBody;

  /// No description provided for @visionCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get visionCamera;

  /// No description provided for @visionGallery.
  ///
  /// In ar, this message translates to:
  /// **'المعرض'**
  String get visionGallery;

  /// No description provided for @visionAnalysing.
  ///
  /// In ar, this message translates to:
  /// **'نتعرف على المكونات...'**
  String get visionAnalysing;

  /// No description provided for @visionHintIngredients.
  ///
  /// In ar, this message translates to:
  /// **'نتعرف على المكونات...'**
  String get visionHintIngredients;

  /// No description provided for @visionHintAmounts.
  ///
  /// In ar, this message translates to:
  /// **'نقدّر الكميات...'**
  String get visionHintAmounts;

  /// No description provided for @visionHintMatch.
  ///
  /// In ar, this message translates to:
  /// **'نطابقها مع وجباتنا...'**
  String get visionHintMatch;

  /// No description provided for @visionCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get visionCancel;

  /// No description provided for @visionNotFood.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصورة ليست طبق طعام'**
  String get visionNotFood;

  /// No description provided for @visionDisabled.
  ///
  /// In ar, this message translates to:
  /// **'التعرف بالصورة متوقف على هذا الخادم'**
  String get visionDisabled;

  /// No description provided for @visionQuota.
  ///
  /// In ar, this message translates to:
  /// **'انتهت محاولات اليوم. تتجدد عند {when}'**
  String visionQuota(String when);

  /// No description provided for @visionOffline.
  ///
  /// In ar, this message translates to:
  /// **'التعرّف على الصورة يحتاج اتصالاً بالشبكة'**
  String get visionOffline;

  /// No description provided for @visionConsent.
  ///
  /// In ar, this message translates to:
  /// **'نرسل الصورة إلى نموذج للتعرّف على الطعام، بلا اسمك أو بريدك'**
  String get visionConsent;

  /// No description provided for @visionConsentAccept.
  ///
  /// In ar, this message translates to:
  /// **'أوافق'**
  String get visionConsentAccept;

  /// No description provided for @aiConsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'قبل أن نبدأ'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentGemini.
  ///
  /// In ar, this message translates to:
  /// **'تُرسل الأسئلة والصوت والصور إلى مزود الذكاء الاصطناعي المُختار على الخادم (GroqCloud أو Google Gemini).'**
  String get aiConsentGemini;

  /// No description provided for @aiConsentReviewers.
  ///
  /// In ar, this message translates to:
  /// **'قد يحتفظ المزود بالمحتوى وفق سياسة بياناته. لا تصوّر وجوهًا أو وثائق ولا تكتب معلومات شخصية. استخدم بيانات تجريبية عند الاختبار.'**
  String get aiConsentReviewers;

  /// No description provided for @aiConsentNever.
  ///
  /// In ar, this message translates to:
  /// **'نقلّل البيانات المرسلة تلقائيًا، وقد نرسل الهدف والحساسيات والحالات الصحية وملخصات تقريبية. تجنّب كتابة معلومات تعرّف بك أو بيانات طبية شخصية.'**
  String get aiConsentNever;

  /// No description provided for @aiConsentNotMedical.
  ///
  /// In ar, this message translates to:
  /// **'المساعد يعطي معلومات غذائية عامة، وليس نصيحة طبية أو تشخيصًا.'**
  String get aiConsentNotMedical;

  /// No description provided for @aiConsentAdults.
  ///
  /// In ar, this message translates to:
  /// **'للبالغين من 18 سنة فما فوق.'**
  String get aiConsentAdults;

  /// No description provided for @aiConsentLater.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get aiConsentLater;

  /// No description provided for @visionNoneOfThese.
  ///
  /// In ar, this message translates to:
  /// **'ليست أيًا منها'**
  String get visionNoneOfThese;

  /// No description provided for @visionAddIngredient.
  ///
  /// In ar, this message translates to:
  /// **'أضف مكونًا'**
  String get visionAddIngredient;

  /// No description provided for @visionLogMeal.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الوجبة'**
  String get visionLogMeal;

  /// No description provided for @visionPortionSmall.
  ///
  /// In ar, this message translates to:
  /// **'صغيرة'**
  String get visionPortionSmall;

  /// No description provided for @visionPortionMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get visionPortionMedium;

  /// No description provided for @visionPortionLarge.
  ///
  /// In ar, this message translates to:
  /// **'كبيرة'**
  String get visionPortionLarge;

  /// No description provided for @visionAnchorFist.
  ///
  /// In ar, this message translates to:
  /// **'قبضة يد ≈ 150 غ'**
  String get visionAnchorFist;

  /// No description provided for @visionAnchorCup.
  ///
  /// In ar, this message translates to:
  /// **'كوب ≈ 240 غ'**
  String get visionAnchorCup;

  /// No description provided for @visionAnchorSpoon.
  ///
  /// In ar, this message translates to:
  /// **'ملعقة كبيرة ≈ 15 غ'**
  String get visionAnchorSpoon;

  /// No description provided for @visionConfidenceLow.
  ///
  /// In ar, this message translates to:
  /// **'ثقة منخفضة'**
  String get visionConfidenceLow;

  /// No description provided for @visionConfidenceMedium.
  ///
  /// In ar, this message translates to:
  /// **'ثقة متوسطة'**
  String get visionConfidenceMedium;

  /// No description provided for @visionConfidenceHigh.
  ///
  /// In ar, this message translates to:
  /// **'ثقة عالية'**
  String get visionConfidenceHigh;

  /// No description provided for @visionUnmatched.
  ///
  /// In ar, this message translates to:
  /// **'اختر المكوّن من البحث قبل التسجيل'**
  String get visionUnmatched;

  /// No description provided for @visionSafe.
  ///
  /// In ar, this message translates to:
  /// **'مناسبة لخطتك'**
  String get visionSafe;

  /// No description provided for @visionReview.
  ///
  /// In ar, this message translates to:
  /// **'راجعها قبل التسجيل'**
  String get visionReview;

  /// No description provided for @visionDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get visionDelete;

  /// No description provided for @assistantWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا، أنا المرشد'**
  String get assistantWelcome;

  /// No description provided for @assistantTyping.
  ///
  /// In ar, this message translates to:
  /// **'يكتب الآن...'**
  String get assistantTyping;

  /// No description provided for @assistantHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك'**
  String get assistantHint;

  /// No description provided for @assistantSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get assistantSend;

  /// No description provided for @assistantUrgent.
  ///
  /// In ar, this message translates to:
  /// **'هذا يحتاج رعاية عاجلة.'**
  String get assistantUrgent;

  /// No description provided for @assistantSources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر'**
  String get assistantSources;

  /// No description provided for @assistantConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get assistantConfirm;

  /// No description provided for @assistantCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get assistantCancel;

  /// No description provided for @assistantHistory.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات السابقة'**
  String get assistantHistory;

  /// No description provided for @assistantDeleteAll.
  ///
  /// In ar, this message translates to:
  /// **'حذف الكل'**
  String get assistantDeleteAll;

  /// No description provided for @assistantQuota.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى حد اليوم. تتجدد المحاولات لاحقًا.'**
  String get assistantQuota;

  /// No description provided for @assistantConsentServerDisabled.
  ///
  /// In ar, this message translates to:
  /// **'خدمة المرشد غير مفعلة على الخادم. تحقق من AI_ENABLED وAI_PROVIDER ومفتاح Groq أو Gemini في Backend.'**
  String get assistantConsentServerDisabled;

  /// No description provided for @assistantConsentAgeRestricted.
  ///
  /// In ar, this message translates to:
  /// **'المرشد متاح للبالغين من عمر 18 عامًا وفق تاريخ الميلاد المسجل.'**
  String get assistantConsentAgeRestricted;

  /// No description provided for @assistantConsentSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة تسجيل الدخول. سجّل الدخول مرة أخرى.'**
  String get assistantConsentSessionExpired;

  /// No description provided for @assistantLocalVoice.
  ///
  /// In ar, this message translates to:
  /// **'الإملاء الصوتي يحتاج إلى مزوّد خارجي. يمكنك كتابة سؤالك هنا.'**
  String get assistantLocalVoice;

  /// No description provided for @assistantLocalTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرشد التطبيق'**
  String get assistantLocalTitle;

  /// No description provided for @assistantLocalNotice.
  ///
  /// In ar, this message translates to:
  /// **'يعالج خادم التطبيق سؤالك الحالي فقط، دون إرساله إلى مزوّد خارجي.'**
  String get assistantLocalNotice;

  /// No description provided for @assistantLocalIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر سؤالًا عن وجباتك أو سعراتك أو قراءاتك. يمكنك أيضًا كتابة «اقترح فطور» أو «ما هو نظام داش؟».'**
  String get assistantLocalIntro;

  /// No description provided for @assistantLocalAction.
  ///
  /// In ar, this message translates to:
  /// **'استخدم مرشد التطبيق فقط'**
  String get assistantLocalAction;

  /// No description provided for @assistantLocalRetry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب السؤال مع مرشد التطبيق فقط'**
  String get assistantLocalRetry;

  /// No description provided for @assistantProviderUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إكمال الإجابة من مزوّد الذكاء الاصطناعي. يمكنك إعادة المحاولة أو استخدام مرشد التطبيق.'**
  String get assistantProviderUnavailable;

  /// No description provided for @assistantProviderBlocked.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الرد على هذا السؤال. جرّب صياغة سؤال آخر عن التغذية.'**
  String get assistantProviderBlocked;

  /// No description provided for @assistantStatusError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من حالة المرشد. حاول مرة أخرى.'**
  String get assistantStatusError;

  /// No description provided for @assistantInterrupted.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الرد قبل اكتماله. أعد المحاولة.'**
  String get assistantInterrupted;

  /// No description provided for @assistantError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحصول على إجابة. حاول مرة أخرى.'**
  String get assistantError;

  /// No description provided for @assistantNetworkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال. تحقق من الإنترنت.'**
  String get assistantNetworkError;

  /// No description provided for @assistantTimeout.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة مشغولة أو انتهت مهلة الرد.'**
  String get assistantTimeout;

  /// No description provided for @assistantDisabled.
  ///
  /// In ar, this message translates to:
  /// **'المرشد غير متاح لهذا الحساب حاليًا.'**
  String get assistantDisabled;

  /// No description provided for @assistantStopped.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف انتظار الإجابة.'**
  String get assistantStopped;

  /// No description provided for @assistantStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الرد'**
  String get assistantStop;

  /// No description provided for @assistantTooLong.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالًا لا يتجاوز 2000 حرف.'**
  String get assistantTooLong;

  /// No description provided for @assistantContextNotice.
  ///
  /// In ar, this message translates to:
  /// **'تُرسل الرسائل الأخيرة إلى مزود الذكاء الاصطناعي لفهم السياق. لا تكتب بيانات شخصية.'**
  String get assistantContextNotice;

  /// No description provided for @assistantCopySource.
  ///
  /// In ar, this message translates to:
  /// **'نسخ رابط المصدر'**
  String get assistantCopySource;

  /// No description provided for @assistantHistoryFailed.
  ///
  /// In ar, this message translates to:
  /// **'ظهرت الإجابة، لكن تعذّر حفظها محليًا.'**
  String get assistantHistoryFailed;

  /// No description provided for @assistantMic.
  ///
  /// In ar, this message translates to:
  /// **'صوت'**
  String get assistantMic;

  /// No description provided for @assistantMicWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج الميكروفون للكلام'**
  String get assistantMicWhyTitle;

  /// No description provided for @assistantMicWhyBody.
  ///
  /// In ar, this message translates to:
  /// **'نحوّل كلامك إلى نص. التسجيل يُرفع ثم يُحذف من الهاتف، ولا يُرسل السؤال حتى تضغط إرسال.'**
  String get assistantMicWhyBody;

  /// No description provided for @assistantMicDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُمنح إذن الميكروفون'**
  String get assistantMicDenied;

  /// No description provided for @assistantSwapDone.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستبدال'**
  String get assistantSwapDone;

  /// No description provided for @assistantChipKcal.
  ///
  /// In ar, this message translates to:
  /// **'كم باقي من سعراتي؟'**
  String get assistantChipKcal;

  /// No description provided for @assistantChipNext.
  ///
  /// In ar, this message translates to:
  /// **'شن الوجبة الجاية؟'**
  String get assistantChipNext;

  /// No description provided for @assistantChipReading.
  ///
  /// In ar, this message translates to:
  /// **'ملخص آخر 7 أيام للقراءات'**
  String get assistantChipReading;

  /// No description provided for @assistantChipSodium.
  ///
  /// In ar, this message translates to:
  /// **'كم الملح المسموح في اليوم؟'**
  String get assistantChipSodium;

  /// No description provided for @assistantAskMeal.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن هذه الوجبة'**
  String get assistantAskMeal;

  /// No description provided for @assistantToday.
  ///
  /// In ar, this message translates to:
  /// **'رؤية اليوم'**
  String get assistantToday;

  /// No description provided for @adaptiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعراتك حسب وزنك الحقيقي'**
  String get adaptiveTitle;

  /// No description provided for @adaptiveTrendLegend.
  ///
  /// In ar, this message translates to:
  /// **'الخط: اتجاه وزنك (متوسط متحرك). النقاط: أوزانك المسجّلة.'**
  String get adaptiveTrendLegend;

  /// No description provided for @adaptiveInsufficient.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج {minDays} يومًا على الأقل تُسجَّل وجباتك في {percent}% منها، و{minWeights} أوزان. حتى الآن: {logged} يومًا مسجّلًا و{weights} أوزان.'**
  String adaptiveInsufficient(
    Object logged,
    Object minDays,
    Object minWeights,
    Object percent,
    Object weights,
  );

  /// No description provided for @adaptiveUnreliable.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام لا تبدو مكتملة، ربما لم تُسجَّل كل الوجبات، لذلك لن نقترح أي تغيير.'**
  String get adaptiveUnreliable;

  /// No description provided for @adaptiveNoChange.
  ///
  /// In ar, this message translates to:
  /// **'احتياجك الفعلي قريب من المحسوب، فهدفك الحالي {target} سعرة مناسب.'**
  String adaptiveNoChange(Object target);

  /// No description provided for @adaptiveCooldown.
  ///
  /// In ar, this message translates to:
  /// **'عُدِّل هدفك مؤخرًا. نراجعه من جديد يوم {date}.'**
  String adaptiveCooldown(Object date);

  /// No description provided for @adaptiveAtLimit.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعديل هدفك أكثر من ذلك بأمان.'**
  String get adaptiveAtLimit;

  /// No description provided for @adaptiveReason.
  ///
  /// In ar, this message translates to:
  /// **'متوسط ما سجّلته {intake} سعرة يوميًا، وتغيّر وزنك {change} خلال {days} يومًا، فاحتياجك الفعلي حوالي {estimated} سعرة بدل {current}.'**
  String adaptiveReason(
    Object change,
    Object current,
    Object days,
    Object estimated,
    Object intake,
  );

  /// No description provided for @adaptiveProposal.
  ///
  /// In ar, this message translates to:
  /// **'نقترح تغيير هدفك اليومي من {from} إلى {to} سعرة.'**
  String adaptiveProposal(Object from, Object to);

  /// No description provided for @adaptiveNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يتغير شيء إلا بموافقتك، والتغيير لا يتجاوز 150 سعرة في الأسبوع.'**
  String get adaptiveNote;

  /// No description provided for @adaptiveAccept.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد الهدف الجديد'**
  String get adaptiveAccept;

  /// No description provided for @adaptiveLater.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get adaptiveLater;

  /// No description provided for @adaptiveAccepted.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث هدفك اليومي'**
  String get adaptiveAccepted;

  /// No description provided for @adaptiveAcceptFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديث الهدف، حاول لاحقًا'**
  String get adaptiveAcceptFailed;

  /// No description provided for @reportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقرير لأخصائي التغذية'**
  String get reportTitle;

  /// No description provided for @reportAccountRow.
  ///
  /// In ar, this message translates to:
  /// **'تقرير PDF لأخصائي التغذية'**
  String get reportAccountRow;

  /// No description provided for @reportIntro.
  ///
  /// In ar, this message translates to:
  /// **'ملخص لما سجّلته في التطبيق خلال الفترة التي تختارها، تشاركه مع أخصائي التغذية أو طبيبك.'**
  String get reportIntro;

  /// No description provided for @reportPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'يُنشأ التقرير على هاتفك ولا يُرفع إلى أي خادم، ولا يحتوي بريدك الإلكتروني. أنت تختار مع من تشاركه.'**
  String get reportPrivacy;

  /// No description provided for @reportDays.
  ///
  /// In ar, this message translates to:
  /// **'آخر {days} يومًا'**
  String reportDays(Object days);

  /// No description provided for @reportPreview.
  ///
  /// In ar, this message translates to:
  /// **'في هذه الفترة: {logged} يومًا مسجّلًا، و{weights} أوزان، و{readings} قراءات.'**
  String reportPreview(Object logged, Object readings, Object weights);

  /// No description provided for @reportShare.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ التقرير وشاركه'**
  String get reportShare;

  /// No description provided for @reportBuilding.
  ///
  /// In ar, this message translates to:
  /// **'نجهّز التقرير...'**
  String get reportBuilding;

  /// No description provided for @reportFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء التقرير'**
  String get reportFailed;

  /// No description provided for @reportPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة: من {from} إلى {to} ({days} يومًا)'**
  String reportPeriod(Object days, Object from, Object to);

  /// No description provided for @reportGenerated.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئ في {date}'**
  String reportGenerated(Object date);

  /// No description provided for @reportDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'بيانات سجّلها المستخدم بنفسه في تطبيق NutriGuideAI. ليست تشخيصًا طبيًا.'**
  String get reportDisclaimer;

  /// No description provided for @reportProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الصحي'**
  String get reportProfile;

  /// No description provided for @reportGoal.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get reportGoal;

  /// No description provided for @reportConditions.
  ///
  /// In ar, this message translates to:
  /// **'الحالات الصحية'**
  String get reportConditions;

  /// No description provided for @reportNone.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد'**
  String get reportNone;

  /// No description provided for @reportSex.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get reportSex;

  /// No description provided for @reportMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get reportMale;

  /// No description provided for @reportFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get reportFemale;

  /// No description provided for @reportHeight.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get reportHeight;

  /// No description provided for @reportTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدف السعرات اليومي'**
  String get reportTarget;

  /// No description provided for @reportWeight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get reportWeight;

  /// No description provided for @reportWeightLine.
  ///
  /// In ar, this message translates to:
  /// **'أول وزن {first}، وآخر وزن {last}، والتغيّر {change} ({count} أوزان).'**
  String reportWeightLine(
    Object change,
    Object count,
    Object first,
    Object last,
  );

  /// No description provided for @reportNoData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات في هذه الفترة.'**
  String get reportNoData;

  /// No description provided for @reportBp.
  ///
  /// In ar, this message translates to:
  /// **'ضغط الدم'**
  String get reportBp;

  /// No description provided for @reportBpLine.
  ///
  /// In ar, this message translates to:
  /// **'{count} قراءة، والمتوسط {systolic}/{diastolic} ملم زئبق.'**
  String reportBpLine(Object count, Object diastolic, Object systolic);

  /// No description provided for @reportGlucose.
  ///
  /// In ar, this message translates to:
  /// **'سكر الدم'**
  String get reportGlucose;

  /// No description provided for @reportGlucoseLine.
  ///
  /// In ar, this message translates to:
  /// **'{count} قراءة، والمتوسط {mean} ملغ/دل.'**
  String reportGlucoseLine(Object count, Object mean);

  /// No description provided for @reportFastingLine.
  ///
  /// In ar, this message translates to:
  /// **'متوسط القراءات الصائمة: {mean} ملغ/دل.'**
  String reportFastingLine(Object mean);

  /// No description provided for @reportCategory.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get reportCategory;

  /// No description provided for @reportCount.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get reportCount;

  /// No description provided for @reportAdherence.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام بالخطة'**
  String get reportAdherence;

  /// No description provided for @reportAdherenceLine.
  ///
  /// In ar, this message translates to:
  /// **'{logged} يومًا مسجّلًا: {achieved} محقق، {partial} جزئي، {missed} غير محقق. نسبة الالتزام {rate}%.'**
  String reportAdherenceLine(
    Object achieved,
    Object logged,
    Object missed,
    Object partial,
    Object rate,
  );

  /// No description provided for @reportNutrients.
  ///
  /// In ar, this message translates to:
  /// **'السعرات والعناصر الغذائية (متوسط يومي في الأيام المسجّلة)'**
  String get reportNutrients;

  /// No description provided for @reportItem.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get reportItem;

  /// No description provided for @reportMean.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط'**
  String get reportMean;

  /// No description provided for @reportKnownDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام معروفة'**
  String get reportKnownDays;

  /// No description provided for @reportUnknownDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام غير معروفة'**
  String get reportUnknownDays;

  /// No description provided for @reportEnergy.
  ///
  /// In ar, this message translates to:
  /// **'السعرات (سعرة)'**
  String get reportEnergy;

  /// No description provided for @reportTargetMean.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الهدف'**
  String get reportTargetMean;

  /// No description provided for @reportSodium.
  ///
  /// In ar, this message translates to:
  /// **'الصوديوم (ملغ)'**
  String get reportSodium;

  /// No description provided for @reportSugars.
  ///
  /// In ar, this message translates to:
  /// **'السكريات (غ)'**
  String get reportSugars;

  /// No description provided for @reportSatFat.
  ///
  /// In ar, this message translates to:
  /// **'الدهون المشبعة (غ)'**
  String get reportSatFat;

  /// No description provided for @reportFiber.
  ///
  /// In ar, this message translates to:
  /// **'الألياف (غ)'**
  String get reportFiber;

  /// No description provided for @reportUnknownNote.
  ///
  /// In ar, this message translates to:
  /// **'«غير معروفة» تعني أن بعض وجبات اليوم ليس لها قيمة معروفة لهذا العنصر، فلا يُحسب اليوم صفرًا.'**
  String get reportUnknownNote;

  /// No description provided for @reportTopMeals.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الوجبات تناولًا'**
  String get reportTopMeals;

  /// No description provided for @reportTimes.
  ///
  /// In ar, this message translates to:
  /// **'{count} مرة'**
  String reportTimes(Object count);

  /// No description provided for @reportLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس المكتملة: {count}'**
  String reportLessons(Object count);

  /// No description provided for @reportSources.
  ///
  /// In ar, this message translates to:
  /// **'تصنيف ضغط الدم حسب AHA/ACC 2017 (دون تغيير في إرشادات 2025)، وتصنيف السكر حسب ADA Standards of Care. القيم الغذائية من بيانات USDA.'**
  String get reportSources;

  /// No description provided for @reportWeightDown.
  ///
  /// In ar, this message translates to:
  /// **'نقص {kg}'**
  String reportWeightDown(Object kg);

  /// No description provided for @reportWeightUp.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {kg}'**
  String reportWeightUp(Object kg);

  /// No description provided for @ramadanAccountRow.
  ///
  /// In ar, this message translates to:
  /// **'وضع رمضان'**
  String get ramadanAccountRow;

  /// No description provided for @ramadanTitle.
  ///
  /// In ar, this message translates to:
  /// **'وضع رمضان'**
  String get ramadanTitle;

  /// No description provided for @ramadanIntro.
  ///
  /// In ar, this message translates to:
  /// **'عند التفعيل تُبنى خطط الأيام القادمة على وجبتين: السحور (40٪ من سعرات اليوم) والإفطار (45٪)، مع وجبة خفيفة واحدة بينهما (15٪). يبقى هدف اليوم وحدود الملح والسكر والدهون كما هي.'**
  String get ramadanIntro;

  /// No description provided for @ramadanSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل وضع رمضان'**
  String get ramadanSwitch;

  /// No description provided for @ramadanExistingPlans.
  ///
  /// In ar, this message translates to:
  /// **'الخطط الموجودة لا تتغير؛ يُطبَّق الوضع على الخطط التي تُنشأ بعد الآن.'**
  String get ramadanExistingPlans;

  /// No description provided for @ramadanSuhoorTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت السحور'**
  String get ramadanSuhoorTime;

  /// No description provided for @ramadanIftarTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإفطار'**
  String get ramadanIftarTime;

  /// No description provided for @ramadanTimesNote.
  ///
  /// In ar, this message translates to:
  /// **'الأوقات محفوظة على جهازك فقط، وتُستخدم لمواعيد الوجبات وتذكيراتها. تذكيرات الماء في رمضان تكون بين الإفطار والسحور فقط.'**
  String get ramadanTimesNote;

  /// No description provided for @ramadanDiabetesWarning.
  ///
  /// In ar, this message translates to:
  /// **'لديك سكري: راجع طبيبك قبل الصيام لتقييم الخطر وضبط الأدوية ومواعيدها. أوقف الصيام فورًا إذا كان سكر الدم أقل من 70 أو أعلى من 300 mg/dL، وأعد القياس بعد ساعة إلى ساعتين.'**
  String get ramadanDiabetesWarning;

  /// No description provided for @ramadanGeneralNote.
  ///
  /// In ar, this message translates to:
  /// **'الصيام قرار صحي شخصي. إن كانت لديك حالة في القلب أو ارتفاع في ضغط الدم فاستشر طبيبك قبل الصيام، واشرب الماء بين الإفطار والسحور.'**
  String get ramadanGeneralNote;

  /// No description provided for @ramadanSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: IDF–DAR, Diabetes and Ramadan: Practical Guidelines 2021، ودليل IDF–DAR للصيام الآمن.'**
  String get ramadanSource;

  /// No description provided for @ramadanSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ وضع رمضان. تحقّق من الاتصال وحاول مجددًا.'**
  String get ramadanSaveFailed;

  /// No description provided for @ramadanOn.
  ///
  /// In ar, this message translates to:
  /// **'وضع رمضان مفعّل: السحور والإفطار'**
  String get ramadanOn;

  /// No description provided for @mealSlotSuhoor.
  ///
  /// In ar, this message translates to:
  /// **'السحور'**
  String get mealSlotSuhoor;

  /// No description provided for @mealSlotIftar.
  ///
  /// In ar, this message translates to:
  /// **'الإفطار'**
  String get mealSlotIftar;

  /// No description provided for @lessonTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة اليوم'**
  String get lessonTodayTitle;

  /// No description provided for @lessonTodayOpen.
  ///
  /// In ar, this message translates to:
  /// **'درس دقيقة واحدة'**
  String get lessonTodayOpen;

  /// No description provided for @lessonTaskDone.
  ///
  /// In ar, this message translates to:
  /// **'أنجزت مهمة اليوم'**
  String get lessonTaskDone;

  /// No description provided for @lessonTaskReadingMorning.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءة ضغط قبل الساعة 12 ظهرًا'**
  String get lessonTaskReadingMorning;

  /// No description provided for @lessonTaskSodium.
  ///
  /// In ar, this message translates to:
  /// **'اجعل ملح اليوم أقل من {mg} غ'**
  String lessonTaskSodium(Object mg);

  /// No description provided for @lessonTaskAllMeals.
  ///
  /// In ar, this message translates to:
  /// **'سجّل كل وجبات خطة اليوم'**
  String get lessonTaskAllMeals;

  /// No description provided for @lessonTaskWater.
  ///
  /// In ar, this message translates to:
  /// **'اشرب هدف الماء اليوم'**
  String get lessonTaskWater;

  /// No description provided for @lessonTaskPostMeal.
  ///
  /// In ar, this message translates to:
  /// **'سجّل قراءة سكر بعد الوجبة بساعتين'**
  String get lessonTaskPostMeal;

  /// No description provided for @lessonTaskOther.
  ///
  /// In ar, this message translates to:
  /// **'أكمل مهمة الدرس'**
  String get lessonTaskOther;

  /// No description provided for @lessonTaskPending.
  ///
  /// In ar, this message translates to:
  /// **'يتحقق التطبيق من سجلاتك ويضع علامة النجاح وحده.'**
  String get lessonTaskPending;

  /// No description provided for @lessonTakeaway.
  ///
  /// In ar, this message translates to:
  /// **'الخلاصة'**
  String get lessonTakeaway;

  /// No description provided for @lessonQuiz.
  ///
  /// In ar, this message translates to:
  /// **'سؤال سريع'**
  String get lessonQuiz;

  /// No description provided for @lessonQuizRight.
  ///
  /// In ar, this message translates to:
  /// **'إجابة صحيحة'**
  String get lessonQuizRight;

  /// No description provided for @lessonQuizWrong.
  ///
  /// In ar, this message translates to:
  /// **'ليست هذه؛ سيعود الدرس بعد 3 أيام للمراجعة.'**
  String get lessonQuizWrong;

  /// No description provided for @lessonTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمتك اليوم'**
  String get lessonTask;

  /// No description provided for @lessonSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {name}'**
  String lessonSource(Object name);

  /// No description provided for @lessonDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة يراجعها الفريق'**
  String get lessonDraft;

  /// No description provided for @lessonNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get lessonNext;

  /// No description provided for @lessonFinish.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get lessonFinish;

  /// No description provided for @lessonAllDone.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت كل الدروس المتاحة لك. دروس جديدة قريبًا.'**
  String get lessonAllDone;

  /// No description provided for @lessonReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get lessonReview;

  /// No description provided for @lessonSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ تقدّمك، حاول لاحقًا.'**
  String get lessonSaveFailed;

  /// No description provided for @cookTitle.
  ///
  /// In ar, this message translates to:
  /// **'ماذا أطبخ بما عندي؟'**
  String get cookTitle;

  /// No description provided for @cookSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر مكوناتك ونقترح وجبات تناسبك'**
  String get cookSubtitle;

  /// No description provided for @cookIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر المكونات الموجودة عندك، وسنرتب لك وجبات الكتالوج الأنسب: الأكثر استخدامًا لمكوناتك أولًا، ثم الأقرب لما تبقى من سعراتك اليوم. لا تظهر وجبة لا تناسب حساسيتك أو حالتك.'**
  String get cookIntro;

  /// No description provided for @cookSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مكوّن'**
  String get cookSearchHint;

  /// No description provided for @cookCommon.
  ///
  /// In ar, this message translates to:
  /// **'مكونات شائعة'**
  String get cookCommon;

  /// No description provided for @cookSelected.
  ///
  /// In ar, this message translates to:
  /// **'عندك'**
  String get cookSelected;

  /// No description provided for @cookFind.
  ///
  /// In ar, this message translates to:
  /// **'اعرض الوجبات'**
  String get cookFind;

  /// No description provided for @cookHave.
  ///
  /// In ar, this message translates to:
  /// **'لديك {have} من {total}'**
  String cookHave(Object have, Object total);

  /// No description provided for @cookMissing.
  ///
  /// In ar, this message translates to:
  /// **'ينقصك: {items}'**
  String cookMissing(Object items);

  /// No description provided for @cookNothingMissing.
  ///
  /// In ar, this message translates to:
  /// **'كل المكونات عندك'**
  String get cookNothingMissing;

  /// No description provided for @cookRemaining.
  ///
  /// In ar, this message translates to:
  /// **'تبقّى لك اليوم {kcal} سعرة'**
  String cookRemaining(Object kcal);

  /// No description provided for @cookEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وجبة مناسبة بهذه المكونات. أضف مكونًا آخر.'**
  String get cookEmpty;

  /// No description provided for @cookAddToPlan.
  ///
  /// In ar, this message translates to:
  /// **'أضف للخطة'**
  String get cookAddToPlan;

  /// No description provided for @cookAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت إلى خطة اليوم بدل {slot}'**
  String cookAdded(Object slot);

  /// No description provided for @cookNoSlot.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد في خطة اليوم وجبة مناسبة لاستبدالها.'**
  String get cookNoSlot;

  /// No description provided for @cookRejected.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إضافتها لخطة اليوم دون تجاوز حدودك.'**
  String get cookRejected;

  /// No description provided for @cookFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال، حاول لاحقًا.'**
  String get cookFailed;

  /// No description provided for @assistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'المرشد الغذائي'**
  String get assistantTitle;

  /// No description provided for @assistantAsk.
  ///
  /// In ar, this message translates to:
  /// **'اسأل المرشد'**
  String get assistantAsk;

  /// No description provided for @assistantTodaySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مساعدك الشخصي للتغذية'**
  String get assistantTodaySubtitle;

  /// No description provided for @assistantTodayCurrent.
  ///
  /// In ar, this message translates to:
  /// **'اسألني عن الوجبة الحالية أو بدائلها.'**
  String get assistantTodayCurrent;

  /// No description provided for @assistantTodayNext.
  ///
  /// In ar, this message translates to:
  /// **'هل تحتاج مساعدة في اختيار وجبتك القادمة؟'**
  String get assistantTodayNext;

  /// No description provided for @assistantTodaySummary.
  ///
  /// In ar, this message translates to:
  /// **'راجع ملخص يومك واسأل عن اختياراتك.'**
  String get assistantTodaySummary;

  /// No description provided for @assistantTodayGeneral.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن الأكل الصحي وخياراتك الغذائية.'**
  String get assistantTodayGeneral;

  /// No description provided for @assistantChipCurrent.
  ///
  /// In ar, this message translates to:
  /// **'ما بدائل وجبتي الحالية؟'**
  String get assistantChipCurrent;

  /// No description provided for @assistantLogMeal.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل وجبة'**
  String get assistantLogMeal;

  /// No description provided for @assistantLogWater.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الماء'**
  String get assistantLogWater;

  /// No description provided for @assistantPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة الطعام'**
  String get assistantPhoto;

  /// No description provided for @assistantLogProposal.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح تسجيل الوجبة'**
  String get assistantLogProposal;

  /// No description provided for @assistantLogNotSaved.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل أي وجبة بعد. اخترها وحدّد الحصة ثم أكّد من شاشة التسجيل.'**
  String get assistantLogNotSaved;

  /// No description provided for @assistantProductTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم منتج'**
  String get assistantProductTitle;

  /// No description provided for @assistantProductMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يتوفر تقييم لهذا المنتج.'**
  String get assistantProductMissing;

  /// No description provided for @assistantProductGrade.
  ///
  /// In ar, this message translates to:
  /// **'درجة المنتج'**
  String get assistantProductGrade;

  /// No description provided for @assistantProductScan.
  ///
  /// In ar, this message translates to:
  /// **'افتح ماسح المنتجات'**
  String get assistantProductScan;

  /// No description provided for @assistantReadingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص القراءات المسجلة'**
  String get assistantReadingsTitle;

  /// No description provided for @assistantReadingsPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة بالأيام:'**
  String get assistantReadingsPeriod;

  /// No description provided for @assistantReadingBp.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الانقباضي التقريبي (ملم زئبق)'**
  String get assistantReadingBp;

  /// No description provided for @assistantReadingGlucose.
  ///
  /// In ar, this message translates to:
  /// **'متوسط السكر التقريبي (ملغ/دل)'**
  String get assistantReadingGlucose;

  /// No description provided for @assistantReadingsCaution.
  ///
  /// In ar, this message translates to:
  /// **'هذه بيانات وصفية وليست تشخيصًا. راجع القراءات الأصلية مع أخصائي عند الحاجة.'**
  String get assistantReadingsCaution;

  /// No description provided for @assistantReadingsOpen.
  ///
  /// In ar, this message translates to:
  /// **'عرض سجل القراءات'**
  String get assistantReadingsOpen;

  /// No description provided for @assistantProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقرير التقدم'**
  String get assistantProgress;

  /// No description provided for @assistantRecipes.
  ///
  /// In ar, this message translates to:
  /// **'استعراض الوصفات'**
  String get assistantRecipes;

  /// No description provided for @assistantDeleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حذف المحادثة'**
  String get assistantDeleteConfirmTitle;

  /// No description provided for @assistantDeleteConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف الرسائل من هذا الجهاز. لا يمكن التراجع عن الحذف.'**
  String get assistantDeleteConfirmBody;

  /// No description provided for @assistantVoiceFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الصوت أو تحويله إلى نص. جرّب مجددًا.'**
  String get assistantVoiceFailed;

  /// No description provided for @assistantVoiceEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم أسمع كلامًا واضحًا، جرّب تسجيلًا جديدًا.'**
  String get assistantVoiceEmpty;

  /// No description provided for @assistantSpeak.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الرد بصوت'**
  String get assistantSpeak;

  /// No description provided for @assistantSpeechStop.
  ///
  /// In ar, this message translates to:
  /// **'أوقف القراءة'**
  String get assistantSpeechStop;

  /// No description provided for @assistantSpeechUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الصوت غير متاح على هذا الجهاز أو لهذه اللغة.'**
  String get assistantSpeechUnavailable;

  /// No description provided for @assistantOnline.
  ///
  /// In ar, this message translates to:
  /// **'جاهز لأسئلتك'**
  String get assistantOnline;

  /// No description provided for @assistantNewChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة جديدة'**
  String get assistantNewChat;

  /// No description provided for @assistantIntro.
  ///
  /// In ar, this message translates to:
  /// **'اسألني عن أكلك وخطتك وقراءاتك. الأرقام تأتي من بيانات التطبيق، وليس من التخمين.'**
  String get assistantIntro;

  /// No description provided for @assistantThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكرًا على رأيك'**
  String get assistantThanks;

  /// No description provided for @assistantHelpful.
  ///
  /// In ar, this message translates to:
  /// **'إجابة مفيدة'**
  String get assistantHelpful;

  /// No description provided for @assistantNotHelpful.
  ///
  /// In ar, this message translates to:
  /// **'إجابة غير مفيدة'**
  String get assistantNotHelpful;

  /// No description provided for @assistantTryInstead.
  ///
  /// In ar, this message translates to:
  /// **'أستطيع المساعدة في هذه بدلًا من ذلك'**
  String get assistantTryInstead;

  /// No description provided for @assistantMealsTitle.
  ///
  /// In ar, this message translates to:
  /// **'وجبات تناسبك'**
  String get assistantMealsTitle;

  /// No description provided for @assistantNoMeals.
  ///
  /// In ar, this message translates to:
  /// **'لم أجد وجبة مناسبة الآن.'**
  String get assistantNoMeals;

  /// No description provided for @assistantNoOptions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بدائل مناسبة الآن.'**
  String get assistantNoOptions;

  /// No description provided for @assistantSwapPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر البديل'**
  String get assistantSwapPick;

  /// No description provided for @assistantSwapFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاستبدال، حاول لاحقًا.'**
  String get assistantSwapFailed;

  /// No description provided for @assistantSwapRejected.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن هذا الاستبدال دون تجاوز حدودك اليوم.'**
  String get assistantSwapRejected;

  /// No description provided for @assistantHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد محادثات محفوظة بعد.'**
  String get assistantHistoryEmpty;

  /// No description provided for @assistantHistoryNote.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات محفوظة على هاتفك فقط.'**
  String get assistantHistoryNote;

  /// No description provided for @swipeDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get swipeDelete;

  /// No description provided for @waterDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف الكوب'**
  String get waterDeleted;

  /// No description provided for @undoAction.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undoAction;

  /// No description provided for @saltGrams.
  ///
  /// In ar, this message translates to:
  /// **'{grams} غ'**
  String saltGrams(String grams);

  /// No description provided for @saltWithSodium.
  ///
  /// In ar, this message translates to:
  /// **'{grams} غ ملح · {mg} ملغ صوديوم'**
  String saltWithSodium(String grams, String mg);

  /// No description provided for @reportSalt.
  ///
  /// In ar, this message translates to:
  /// **'الملح (غ)'**
  String get reportSalt;

  /// No description provided for @waterChooseAmount.
  ///
  /// In ar, this message translates to:
  /// **'اختر كمية الماء'**
  String get waterChooseAmount;

  /// No description provided for @waterQuickHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لاختيار كمية، أو اضغط مطولًا واسحب ثم ارفع إصبعك للتسجيل.'**
  String get waterQuickHint;

  /// No description provided for @waterDragHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب إلى الكمية ثم ارفع إصبعك. ارفع خارج الخيارات للإلغاء.'**
  String get waterDragHint;

  /// No description provided for @waterQuickStandard.
  ///
  /// In ar, this message translates to:
  /// **'زجاجة صغيرة'**
  String get waterQuickStandard;

  /// No description provided for @waterQuickTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل سريع'**
  String get waterQuickTitle;

  /// No description provided for @waterIncreaseAmount.
  ///
  /// In ar, this message translates to:
  /// **'زيادة الكمية 50 مل'**
  String get waterIncreaseAmount;

  /// No description provided for @waterDecreaseAmount.
  ///
  /// In ar, this message translates to:
  /// **'تقليل الكمية 50 مل'**
  String get waterDecreaseAmount;

  /// No description provided for @waterLoggingHelp.
  ///
  /// In ar, this message translates to:
  /// **'حول تسجيل الماء'**
  String get waterLoggingHelp;

  /// No description provided for @onbBasicsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات جسمك وهدفك في خطوة واحدة. يمكنك تعديل التفاصيل في أي وقت.'**
  String get onbBasicsSubtitle;

  /// No description provided for @onbBirthDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get onbBirthDate;

  /// No description provided for @onbRoutineTitle.
  ///
  /// In ar, this message translates to:
  /// **'يومك وتفضيلاتك'**
  String get onbRoutineTitle;

  /// No description provided for @onbRoutineSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اضبط نشاطك ومواعيدك، وافتح التفاصيل التي تحتاجها.'**
  String get onbRoutineSubtitle;

  /// No description provided for @onbDetailsRequired.
  ///
  /// In ar, this message translates to:
  /// **'أكمل التفاصيل المطلوبة للمتابعة'**
  String get onbDetailsRequired;

  /// No description provided for @onbChooseHealth.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحالات المناسبة أو «لا شيء»'**
  String get onbChooseHealth;

  /// No description provided for @onbNoAllergies.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدد مكونات لتجنبها'**
  String get onbNoAllergies;

  /// No description provided for @onbPaceSummary.
  ///
  /// In ar, this message translates to:
  /// **'{rate} كجم أسبوعيًا'**
  String onbPaceSummary(String rate);

  /// No description provided for @onbHelp.
  ///
  /// In ar, this message translates to:
  /// **'توضيح'**
  String get onbHelp;

  /// No description provided for @onbDifferentTimes.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقتين مختلفين للنوم والاستيقاظ'**
  String get onbDifferentTimes;

  /// No description provided for @onbReviewDetails.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة التفاصيل'**
  String get onbReviewDetails;

  /// No description provided for @uiSummaryInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف أقرأ ملخص اليوم؟'**
  String get uiSummaryInfoTitle;

  /// No description provided for @uiSummaryInfoBody.
  ///
  /// In ar, this message translates to:
  /// **'المأكول هو مجموع الوجبات التي سجلتها اليوم، والمتبقي هو ما بقي من هدفك اليومي. تُضاف التسجيلات المحفوظة على الجهاز إلى العرض أثناء انتظار المزامنة. القيم الغذائية مأخوذة من بيانات الوجبات وأهداف حسابك.'**
  String get uiSummaryInfoBody;

  /// No description provided for @uiPlanInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن خطة الوجبات'**
  String get uiPlanInfoTitle;

  /// No description provided for @uiPlanInfoBody.
  ///
  /// In ar, this message translates to:
  /// **'تعرض الخطة وجبات تناسب بيانات حسابك وتفضيلاتك والقيود الصحية المسجلة. يمكنك فتح تفاصيل أي وجبة أو اختيار بديل من البدائل المتاحة. يعيد التطبيق التحقق من حدود اليوم عند الاستبدال.'**
  String get uiPlanInfoBody;

  /// No description provided for @uiProgressSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'وجباتك ووزنك وإنجازاتك في مكان واحد'**
  String get uiProgressSubtitle;

  /// No description provided for @uiAccountSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك وتفضيلاتك وإعدادات التطبيق'**
  String get uiAccountSubtitle;

  /// No description provided for @waterHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get waterHistory;

  /// No description provided for @waterCardGestureHint.
  ///
  /// In ar, this message translates to:
  /// **'انقر لاختيار كمية، أو اضغط مطولًا واسحب'**
  String get waterCardGestureHint;

  /// No description provided for @customNutritionCouldNotCompleteTheAction.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إتمام العملية. تحقق من الاتصال أو حدّث الخطة.'**
  String get customNutritionCouldNotCompleteTheAction;

  /// No description provided for @customNutritionCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get customNutritionCancel;

  /// No description provided for @customNutritionConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get customNutritionConfirm;

  /// No description provided for @customNutritionServings.
  ///
  /// In ar, this message translates to:
  /// **'عدد الحصص'**
  String get customNutritionServings;

  /// No description provided for @customNutritionDietitianPlanUserEntered.
  ///
  /// In ar, this message translates to:
  /// **'خطة أخصائي (أدخلها المستخدم)'**
  String get customNutritionDietitianPlanUserEntered;

  /// No description provided for @customNutritionPersonalPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة شخصية'**
  String get customNutritionPersonalPlan;

  /// No description provided for @customNutritionMealsLogged.
  ///
  /// In ar, this message translates to:
  /// **'وجبات مسجلة'**
  String get customNutritionMealsLogged;

  /// No description provided for @customNutritionPlannedEnergy.
  ///
  /// In ar, this message translates to:
  /// **'السعرات المخططة'**
  String get customNutritionPlannedEnergy;

  /// No description provided for @customNutritionIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'غير مكتملة'**
  String get customNutritionIncomplete;

  /// No description provided for @customNutritionSeparatePlanTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدف الخطة المنفصل'**
  String get customNutritionSeparatePlanTarget;

  /// No description provided for @customNutritionPlannedPortion.
  ///
  /// In ar, this message translates to:
  /// **'المخطط'**
  String get customNutritionPlannedPortion;

  /// No description provided for @customNutritionRecordedPortion.
  ///
  /// In ar, this message translates to:
  /// **'الكمية التي تناولتها'**
  String get customNutritionRecordedPortion;

  /// No description provided for @customNutritionServings2.
  ///
  /// In ar, this message translates to:
  /// **'حصة'**
  String get customNutritionServings2;

  /// No description provided for @customNutritionAwaitingSyncOrReview.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المزامنة أو المراجعة'**
  String get customNutritionAwaitingSyncOrReview;

  /// No description provided for @customNutritionUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get customNutritionUndo;

  /// No description provided for @customNutritionIAteIt.
  ///
  /// In ar, this message translates to:
  /// **'أكلتها'**
  String get customNutritionIAteIt;

  /// No description provided for @customNutritionEditReplace.
  ///
  /// In ar, this message translates to:
  /// **'تعديل / استبدال'**
  String get customNutritionEditReplace;

  /// No description provided for @customNutritionCorrectPortion.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح الحصة'**
  String get customNutritionCorrectPortion;

  /// No description provided for @customNutritionUndoThisMealLog.
  ///
  /// In ar, this message translates to:
  /// **'حذف تسجيل هذه الوجبة؟'**
  String get customNutritionUndoThisMealLog;

  /// No description provided for @customNutritionYourEditsAreNotDietitian.
  ///
  /// In ar, this message translates to:
  /// **'تعديلك ليس معتمداً من الأخصائي.'**
  String get customNutritionYourEditsAreNotDietitian;

  /// No description provided for @customNutritionAddPlannedMeal.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وجبة للخطة'**
  String get customNutritionAddPlannedMeal;

  /// No description provided for @customNutritionReturnToSystemPlansFrom.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى خطة النظام من هذا التاريخ؟ تبقى التسجيلات السابقة محفوظة.'**
  String get customNutritionReturnToSystemPlansFrom;

  /// No description provided for @customNutritionReturnToSystemPlan.
  ///
  /// In ar, this message translates to:
  /// **'العودة لخطة النظام'**
  String get customNutritionReturnToSystemPlan;

  /// No description provided for @customNutritionChooseMatchingIngredient.
  ///
  /// In ar, this message translates to:
  /// **'اختر المكون المطابق'**
  String get customNutritionChooseMatchingIngredient;

  /// No description provided for @customNutritionNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get customNutritionNoResults;

  /// No description provided for @customNutritionCheckTheNameNumbersAnd.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاسم والأرقام وتنسيق الوجبات.'**
  String get customNutritionCheckTheNameNumbersAnd;

  /// No description provided for @customNutritionCouldNotCompleteTheAction2.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إتمام العملية. تحقق من الاتصال أو الصلاحيات وحاول مرة أخرى.'**
  String get customNutritionCouldNotCompleteTheAction2;

  /// No description provided for @customNutritionReviewWarnings.
  ///
  /// In ar, this message translates to:
  /// **'راجع التحذيرات'**
  String get customNutritionReviewWarnings;

  /// No description provided for @customNutritionActivatePlan.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل الخطة'**
  String get customNutritionActivatePlan;

  /// No description provided for @customNutritionConfirmWarnings.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التحذيرات'**
  String get customNutritionConfirmWarnings;

  /// No description provided for @customNutritionImportPhoto.
  ///
  /// In ar, this message translates to:
  /// **'استيراد صورة'**
  String get customNutritionImportPhoto;

  /// No description provided for @customNutritionThePhotoWillBeSent.
  ///
  /// In ar, this message translates to:
  /// **'سترسل الصورة إلى مزود الذكاء الاصطناعي. احذف الأسماء والبيانات الشخصية أولاً. راجع النص المستخرج قبل الحفظ.'**
  String get customNutritionThePhotoWillBeSent;

  /// No description provided for @customNutritionImportPdf.
  ///
  /// In ar, this message translates to:
  /// **'استيراد PDF'**
  String get customNutritionImportPdf;

  /// No description provided for @customNutritionUpTo5PagesAnd.
  ///
  /// In ar, this message translates to:
  /// **'حتى 5 صفحات و10 MB. سترسل صور الصفحات لمزود الذكاء الاصطناعي، صفحة لكل طلب. أزل البيانات الشخصية قبل الاختيار.'**
  String get customNutritionUpTo5PagesAnd;

  /// No description provided for @customNutritionSavedMeals.
  ///
  /// In ar, this message translates to:
  /// **'وجباتي المحفوظة'**
  String get customNutritionSavedMeals;

  /// No description provided for @customNutritionNoSavedMeals.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وجبات'**
  String get customNutritionNoSavedMeals;

  /// No description provided for @customNutritionSavedPlans.
  ///
  /// In ar, this message translates to:
  /// **'الخطط المحفوظة'**
  String get customNutritionSavedPlans;

  /// No description provided for @customNutritionNoSavedPlans.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطط'**
  String get customNutritionNoSavedPlans;

  /// No description provided for @customNutritionCustomPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة خاصة'**
  String get customNutritionCustomPlan;

  /// No description provided for @customNutritionCustomMeal.
  ///
  /// In ar, this message translates to:
  /// **'وجبة خاصة'**
  String get customNutritionCustomMeal;

  /// No description provided for @customNutritionOpenSavedItems.
  ///
  /// In ar, this message translates to:
  /// **'فتح المحفوظات'**
  String get customNutritionOpenSavedItems;

  /// No description provided for @customNutritionName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get customNutritionName;

  /// No description provided for @customNutritionPersonal.
  ///
  /// In ar, this message translates to:
  /// **'شخصية'**
  String get customNutritionPersonal;

  /// No description provided for @customNutritionDietitianUserEntered.
  ///
  /// In ar, this message translates to:
  /// **'من الأخصائي (إدخال المستخدم)'**
  String get customNutritionDietitianUserEntered;

  /// No description provided for @customNutritionOneMealPerLineBlank.
  ///
  /// In ar, this message translates to:
  /// **'وجبة في كل سطر، وسطر فارغ بين الأيام. اختياري: 08:00 | BREAKFAST | اسم الوجبة. يمكن لصق نص من PDF ومراجعته.'**
  String get customNutritionOneMealPerLineBlank;

  /// No description provided for @customNutritionExtractTextFromPhoto.
  ///
  /// In ar, this message translates to:
  /// **'استخراج نص من صورة'**
  String get customNutritionExtractTextFromPhoto;

  /// No description provided for @customNutritionMealsToReview.
  ///
  /// In ar, this message translates to:
  /// **'الوجبات للمراجعة'**
  String get customNutritionMealsToReview;

  /// No description provided for @customNutritionSeparatePlanTargetOptional.
  ///
  /// In ar, this message translates to:
  /// **'هدف الخطة المنفصل (اختياري)'**
  String get customNutritionSeparatePlanTargetOptional;

  /// No description provided for @customNutritionStartDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البدء'**
  String get customNutritionStartDate;

  /// No description provided for @customNutritionDays192.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأيام (1–92)'**
  String get customNutritionDays192;

  /// No description provided for @customNutritionRepeatSchedule.
  ///
  /// In ar, this message translates to:
  /// **'تكرار جدول الوجبات'**
  String get customNutritionRepeatSchedule;

  /// No description provided for @customNutritionLeaveUnknownValuesBlankValues.
  ///
  /// In ar, this message translates to:
  /// **'اترك القيم غير المعروفة فارغة. القيم لكل حصة من إدخالك.'**
  String get customNutritionLeaveUnknownValuesBlankValues;

  /// No description provided for @customNutritionEnterIngredients.
  ///
  /// In ar, this message translates to:
  /// **'إدخال المكونات'**
  String get customNutritionEnterIngredients;

  /// No description provided for @customNutritionIngredientName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المكون'**
  String get customNutritionIngredientName;

  /// No description provided for @customNutritionGrams.
  ///
  /// In ar, this message translates to:
  /// **'الجرام'**
  String get customNutritionGrams;

  /// No description provided for @customNutritionSearchCatalogAndAdd.
  ///
  /// In ar, this message translates to:
  /// **'بحث في الكتالوج وإضافة'**
  String get customNutritionSearchCatalogAndAdd;

  /// No description provided for @customNutritionAddUnmatchedIngredient.
  ///
  /// In ar, this message translates to:
  /// **'إضافة باسم فقط'**
  String get customNutritionAddUnmatchedIngredient;

  /// No description provided for @customNutritionEnergyKcal.
  ///
  /// In ar, this message translates to:
  /// **'السعرات (kcal)'**
  String get customNutritionEnergyKcal;

  /// No description provided for @customNutritionProteinG.
  ///
  /// In ar, this message translates to:
  /// **'البروتين (g)'**
  String get customNutritionProteinG;

  /// No description provided for @customNutritionCarbsG.
  ///
  /// In ar, this message translates to:
  /// **'الكربوهيدرات (g)'**
  String get customNutritionCarbsG;

  /// No description provided for @customNutritionFatG.
  ///
  /// In ar, this message translates to:
  /// **'الدهون (g)'**
  String get customNutritionFatG;

  /// No description provided for @customNutritionFiberG.
  ///
  /// In ar, this message translates to:
  /// **'الألياف (g)'**
  String get customNutritionFiberG;

  /// No description provided for @customNutritionSodiumMg.
  ///
  /// In ar, this message translates to:
  /// **'الصوديوم (mg)'**
  String get customNutritionSodiumMg;

  /// No description provided for @customNutritionSugarsG.
  ///
  /// In ar, this message translates to:
  /// **'السكريات (g)'**
  String get customNutritionSugarsG;

  /// No description provided for @customNutritionSaturatedFatG.
  ///
  /// In ar, this message translates to:
  /// **'الدهون المشبعة (g)'**
  String get customNutritionSaturatedFatG;

  /// No description provided for @customNutritionPreviewPerServingValues.
  ///
  /// In ar, this message translates to:
  /// **'معاينة القيم للحصة'**
  String get customNutritionPreviewPerServingValues;

  /// No description provided for @customNutritionEnergyPerServing.
  ///
  /// In ar, this message translates to:
  /// **'سعرات الحصة'**
  String get customNutritionEnergyPerServing;

  /// No description provided for @customNutritionCompleteData.
  ///
  /// In ar, this message translates to:
  /// **'قيم مكتملة'**
  String get customNutritionCompleteData;

  /// No description provided for @customNutritionIncompleteData.
  ///
  /// In ar, this message translates to:
  /// **'قيم غير مكتملة'**
  String get customNutritionIncompleteData;

  /// No description provided for @customNutritionDeleteSavedMeal.
  ///
  /// In ar, this message translates to:
  /// **'حذف الوجبة المحفوظة'**
  String get customNutritionDeleteSavedMeal;

  /// No description provided for @customNutritionPastLogsWillRemain.
  ///
  /// In ar, this message translates to:
  /// **'لن تحذف تسجيلاتك السابقة.'**
  String get customNutritionPastLogsWillRemain;

  /// No description provided for @customNutritionDeleteFromLibrary.
  ///
  /// In ar, this message translates to:
  /// **'حذف من مكتبتي'**
  String get customNutritionDeleteFromLibrary;

  /// No description provided for @customNutritionOptionalTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت اختياري'**
  String get customNutritionOptionalTime;

  /// No description provided for @customNutritionSaveToMyLibrary.
  ///
  /// In ar, this message translates to:
  /// **'حفظ في مكتبتي'**
  String get customNutritionSaveToMyLibrary;

  /// No description provided for @customNutritionLogAsEaten.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل أنني أكلتها'**
  String get customNutritionLogAsEaten;

  /// No description provided for @customNutritionSaveDraftOnly.
  ///
  /// In ar, this message translates to:
  /// **'حفظ المسودة فقط'**
  String get customNutritionSaveDraftOnly;

  /// No description provided for @customNutritionSaveAndActivateAfterReview.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وتفعيل بعد المراجعة'**
  String get customNutritionSaveAndActivateAfterReview;

  /// No description provided for @customNutritionConfirmMeal.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الوجبة'**
  String get customNutritionConfirmMeal;

  /// No description provided for @customNutritionBreakfast.
  ///
  /// In ar, this message translates to:
  /// **'فطور'**
  String get customNutritionBreakfast;

  /// No description provided for @customNutritionLunch.
  ///
  /// In ar, this message translates to:
  /// **'غداء'**
  String get customNutritionLunch;

  /// No description provided for @customNutritionDinner.
  ///
  /// In ar, this message translates to:
  /// **'عشاء'**
  String get customNutritionDinner;

  /// No description provided for @customNutritionSnack.
  ///
  /// In ar, this message translates to:
  /// **'وجبة خفيفة'**
  String get customNutritionSnack;

  /// No description provided for @customNutritionThisIsAUserEntered.
  ///
  /// In ar, this message translates to:
  /// **'هذه خطة مدخلة وليست اعتماداً طبياً. راجع القيم والحساسية مع الأخصائي؛ لن تتغير أهداف التطبيق.'**
  String get customNutritionThisIsAUserEntered;

  /// No description provided for @customNutritionConfirmedIntake.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التسجيلات المؤكدة'**
  String get customNutritionConfirmedIntake;

  /// No description provided for @customNutritionEnergy.
  ///
  /// In ar, this message translates to:
  /// **'السعرات'**
  String get customNutritionEnergy;

  /// No description provided for @customNutritionProtein.
  ///
  /// In ar, this message translates to:
  /// **'البروتين'**
  String get customNutritionProtein;

  /// No description provided for @customNutritionCarbs.
  ///
  /// In ar, this message translates to:
  /// **'الكربوهيدرات'**
  String get customNutritionCarbs;

  /// No description provided for @customNutritionFat.
  ///
  /// In ar, this message translates to:
  /// **'الدهون'**
  String get customNutritionFat;

  /// No description provided for @customNutritionAppTarget.
  ///
  /// In ar, this message translates to:
  /// **'هدف التطبيق'**
  String get customNutritionAppTarget;

  /// No description provided for @customNutritionMeansIncompleteDataPendingLogs.
  ///
  /// In ar, this message translates to:
  /// **'— تعني أن القيمة غير مكتملة. التسجيلات المعلقة غير مؤكدة.'**
  String get customNutritionMeansIncompleteDataPendingLogs;

  /// No description provided for @customNutritionManageCustomPlan.
  ///
  /// In ar, this message translates to:
  /// **'إدارة خطة خاصة'**
  String get customNutritionManageCustomPlan;

  /// No description provided for @customNutritionLogOrSaveARecipe.
  ///
  /// In ar, this message translates to:
  /// **'سجل أو احفظ وصفة'**
  String get customNutritionLogOrSaveARecipe;

  /// No description provided for @customNutritionEnterOrImportASchedule.
  ///
  /// In ar, this message translates to:
  /// **'أدخل جدولاً أو استورده'**
  String get customNutritionEnterOrImportASchedule;

  /// No description provided for @customNutritionWhatIsMyPlanToday.
  ///
  /// In ar, this message translates to:
  /// **'ما هي وجبات اليوم'**
  String get customNutritionWhatIsMyPlanToday;

  /// No description provided for @planTitleField.
  ///
  /// In ar, this message translates to:
  /// **'اسم الخطة'**
  String get planTitleField;

  /// No description provided for @planTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال، خطة الأسبوع'**
  String get planTitleHint;

  /// No description provided for @planSource.
  ///
  /// In ar, this message translates to:
  /// **'من أعدّ الخطة؟'**
  String get planSource;

  /// No description provided for @planSelf.
  ///
  /// In ar, this message translates to:
  /// **'أنا'**
  String get planSelf;

  /// No description provided for @planExpert.
  ///
  /// In ar, this message translates to:
  /// **'أخصائي تغذية'**
  String get planExpert;

  /// No description provided for @planMenu.
  ///
  /// In ar, this message translates to:
  /// **'جدول الوجبات'**
  String get planMenu;

  /// No description provided for @planDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get planDayLabel;

  /// No description provided for @planAddDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم جديد'**
  String get planAddDay;

  /// No description provided for @planCopyDay.
  ///
  /// In ar, this message translates to:
  /// **'نسخ اليوم'**
  String get planCopyDay;

  /// No description provided for @planRemoveDay.
  ///
  /// In ar, this message translates to:
  /// **'حذف اليوم'**
  String get planRemoveDay;

  /// No description provided for @planRemoveMeal.
  ///
  /// In ar, this message translates to:
  /// **'حذف الوجبة'**
  String get planRemoveMeal;

  /// No description provided for @planImport.
  ///
  /// In ar, this message translates to:
  /// **'استيراد'**
  String get planImport;

  /// No description provided for @planPaste.
  ///
  /// In ar, this message translates to:
  /// **'لصق نص'**
  String get planPaste;

  /// No description provided for @planPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get planPhoto;

  /// No description provided for @planParse.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الوجبات'**
  String get planParse;

  /// No description provided for @planImportHelp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وجبة في كل سطر، وافصل الأيام بسطر فارغ. راجع النوع والوقت بعد الاستيراد.'**
  String get planImportHelp;

  /// No description provided for @planExample.
  ///
  /// In ar, this message translates to:
  /// **'٨:٠٠ فطور: بيض وخبز\nغداء: أرز ودجاج'**
  String get planExample;

  /// No description provided for @planImportLine.
  ///
  /// In ar, this message translates to:
  /// **'راجع اسم الوجبة والوقت في السطر'**
  String get planImportLine;

  /// No description provided for @planImportLimit.
  ///
  /// In ar, this message translates to:
  /// **'أدخل من يوم إلى ٣١ يومًا، وبحد أقصى ٢٠ وجبة يوميًا و١٢٠٠٠ حرف للنص.'**
  String get planImportLimit;

  /// No description provided for @planImportFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر استخراج النص. تحقق من الملف واتصالك وتفعيل خدمة الصور، أو الصق النص يدويًا.'**
  String get planImportFailed;

  /// No description provided for @planAppend.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الأيام المستوردة إلى نهاية الجدول'**
  String get planAppend;

  /// No description provided for @planReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الخطة'**
  String get planReview;

  /// No description provided for @planContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة للمراجعة'**
  String get planContinue;

  /// No description provided for @planEmptyDay.
  ///
  /// In ar, this message translates to:
  /// **'أضف وجبة واحدة على الأقل لهذا اليوم.'**
  String get planEmptyDay;

  /// No description provided for @planMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع الوجبة'**
  String get planMissing;

  /// No description provided for @planNameError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمًا من ١ إلى ١٢٠ حرفًا.'**
  String get planNameError;

  /// No description provided for @planSlot.
  ///
  /// In ar, this message translates to:
  /// **'نوع الوجبة'**
  String get planSlot;

  /// No description provided for @planMealName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الوجبة'**
  String get planMealName;

  /// No description provided for @planMealHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال، بيض وخبز'**
  String get planMealHint;

  /// No description provided for @planPortionError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدد الحصص من ٠٫٠٠١ إلى ١٠، بثلاث منازل عشرية كحد أقصى.'**
  String get planPortionError;

  /// No description provided for @planSaveMeal.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الوجبة في الجدول'**
  String get planSaveMeal;

  /// No description provided for @planNutrition.
  ///
  /// In ar, this message translates to:
  /// **'المكونات والقيم الغذائية'**
  String get planNutrition;

  /// No description provided for @planUnknown.
  ///
  /// In ar, this message translates to:
  /// **'السعرات غير معروفة'**
  String get planUnknown;

  /// No description provided for @planNoEstimate.
  ///
  /// In ar, this message translates to:
  /// **'الاسم وحده لا يكفي لحساب السعرات. أضف مكونات من الدليل أو أدخل القيم لكل حصة.'**
  String get planNoEstimate;

  /// No description provided for @planTimeClear.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الوقت'**
  String get planTimeClear;

  /// No description provided for @planEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get planEdit;

  /// No description provided for @planDates.
  ///
  /// In ar, this message translates to:
  /// **'موعد التطبيق'**
  String get planDates;

  /// No description provided for @planEnd.
  ///
  /// In ar, this message translates to:
  /// **'آخر يوم'**
  String get planEnd;

  /// No description provided for @planTarget.
  ///
  /// In ar, this message translates to:
  /// **'السعرات اليومية للخطة (اختياري)'**
  String get planTarget;

  /// No description provided for @planTargetHelp.
  ///
  /// In ar, this message translates to:
  /// **'سعرة حرارية يوميًا. لن يتغير هدف التطبيق.'**
  String get planTargetHelp;

  /// No description provided for @planTargetError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل قيمة أكبر من صفر وحتى ١٠٠٠٠، أو اترك الحقل فارغًا.'**
  String get planTargetError;

  /// No description provided for @planDuration.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي أيام التطبيق'**
  String get planDuration;

  /// No description provided for @planDurationError.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدة أطول من الجدول وحتى ٩٢ يومًا، أو أوقف التكرار.'**
  String get planDurationError;

  /// No description provided for @planCycle.
  ///
  /// In ar, this message translates to:
  /// **'يتكرر الجدول بالترتيب حتى آخر يوم.'**
  String get planCycle;

  /// No description provided for @planDayCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد أيام الجدول'**
  String get planDayCount;

  /// No description provided for @planMealCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الوجبات'**
  String get planMealCount;

  /// No description provided for @planConfirmPeriod.
  ///
  /// In ar, this message translates to:
  /// **'سيحل هذا الجدول محل خطة الأيام المحددة. تبقى تسجيلاتك السابقة محفوظة.'**
  String get planConfirmPeriod;

  /// No description provided for @planDraftDone.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الخطة في المحفوظات دون تفعيل.'**
  String get planDraftDone;

  /// No description provided for @planActiveDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل الخطة للفترة المحددة.'**
  String get planActiveDone;

  /// No description provided for @planDraftPending.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الخطة ولم تُفعّل. راجعها أو حاول التفعيل مجددًا.'**
  String get planDraftPending;

  /// No description provided for @planConflict.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الخطة دون تفعيل. توجد وجبة مسجّلة ضمن الفترة، اختر تاريخًا لاحقًا.'**
  String get planConflict;

  /// No description provided for @planDiscard.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التعديلات غير المحفوظة؟'**
  String get planDiscard;

  /// No description provided for @planSavedUpdate.
  ///
  /// In ar, this message translates to:
  /// **'سيتم تحديث الخطة المحفوظة عند الحفظ.'**
  String get planSavedUpdate;

  /// No description provided for @planWarnAllergen.
  ///
  /// In ar, this message translates to:
  /// **'يتعارض مع حساسية مسجّلة'**
  String get planWarnAllergen;

  /// No description provided for @planWarnMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم نتمكن من التحقق من مكونات الوجبة'**
  String get planWarnMissing;

  /// No description provided for @planWarnExcluded.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي الوجبة على مكوّن مستبعد'**
  String get planWarnExcluded;

  /// No description provided for @planWarnCondition.
  ///
  /// In ar, this message translates to:
  /// **'راجع هذا المكوّن مع الأخصائي'**
  String get planWarnCondition;

  /// No description provided for @planWarnLimits.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من الحدود الصحية'**
  String get planWarnLimits;

  /// No description provided for @planWarnEnergy.
  ///
  /// In ar, this message translates to:
  /// **'السعرات غير مكتملة للوجبة'**
  String get planWarnEnergy;

  /// No description provided for @planWarnNutrient.
  ///
  /// In ar, this message translates to:
  /// **'قيمة غذائية غير معروفة'**
  String get planWarnNutrient;

  /// No description provided for @planWarnMeal.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز حد الوجبة'**
  String get planWarnMeal;

  /// No description provided for @planWarnDay.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز الحد اليومي'**
  String get planWarnDay;

  /// No description provided for @planAddMore.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وجبة'**
  String get planAddMore;

  /// No description provided for @planNumberError.
  ///
  /// In ar, this message translates to:
  /// **'استخدم رقمًا موجبًا أو صفرًا وبحد أقصى ٣ منازل عشرية.'**
  String get planNumberError;

  /// No description provided for @planLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأقصى للجدول.'**
  String get planLimit;

  /// No description provided for @planSelectSource.
  ///
  /// In ar, this message translates to:
  /// **'اختر طريقة الاستيراد'**
  String get planSelectSource;

  /// No description provided for @planByIngredients.
  ///
  /// In ar, this message translates to:
  /// **'حسب المكونات'**
  String get planByIngredients;

  /// No description provided for @planCheckActivation.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الخطة. تعذّر تأكيد التفعيل، تحقّق من الجدول قبل المحاولة مجددًا.'**
  String get planCheckActivation;

  /// No description provided for @planIngredientError.
  ///
  /// In ar, this message translates to:
  /// **'اختر مكوّنًا وأدخل وزنه بالجرام من ٠٫٠٠١ إلى ٣٠٠٠. الحد الأقصى ٢٠ مكوّنًا.'**
  String get planIngredientError;

  /// No description provided for @planPendingIngredient.
  ///
  /// In ar, this message translates to:
  /// **'أضف المكوّن المكتوب إلى القائمة أو امسح حقليه قبل الحفظ.'**
  String get planPendingIngredient;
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
    'that was used.',
  );
}
