// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NutriGuide';

  @override
  String get serverCheckLoading => 'Checking the server';

  @override
  String get serverCheckConnected => 'Server connected';

  @override
  String get serverCheckNeedsUpdate => 'The app needs an update';

  @override
  String get serverCheckRetry => 'Retry';

  @override
  String get serverCheckApiVersionLabel => 'API version';

  @override
  String get serverCheckDatasetVersionLabel => 'Catalog version';

  @override
  String get serverCheckPlannerLabel => 'Planner';

  @override
  String get serverCheckUnknownValue => 'Unknown';

  @override
  String get failureRateLimited => 'Too many requests. Try again shortly.';

  @override
  String get failurePlannerBusy => 'The planner is busy. Try again shortly.';

  @override
  String get failurePlannerTimeout =>
      'The plan could not be built right now. Try again in a little while.';

  @override
  String get failureNotEligible =>
      'A personal plan is not available for this account.';

  @override
  String get failureNoTarget => 'There is no calorie target yet.';

  @override
  String get failureConditionConflict =>
      'The health conditions conflict with a personal plan.';

  @override
  String get failureNoFeasiblePlan => 'No plan fits this day\'s limits.';

  @override
  String get failureSwapRejected =>
      'This swap is not possible because it would pass your day\'s limits.';

  @override
  String get failurePlanItemNotFound => 'This plan meal was not found.';

  @override
  String get failurePlanItemAlreadyLogged =>
      'You logged this meal, so it cannot be swapped.';

  @override
  String get failureUnauthorized => 'The session has ended. Sign in again.';

  @override
  String get failureTokenReused =>
      'The session ended for security reasons. Sign in again.';

  @override
  String get failureValidation => 'Some of the data is not valid.';

  @override
  String get failureServiceUnavailable =>
      'The service is unavailable right now. Try later.';

  @override
  String get failureInternal => 'The server ran into an error. Try later.';

  @override
  String get failureNetwork => 'Cannot reach the server.';

  @override
  String get failureTimeout => 'The connection to the server timed out.';

  @override
  String get failureUnexpectedResponse =>
      'The server response could not be read.';

  @override
  String get failureGeneric => 'Something unexpected went wrong.';

  @override
  String failureRateLimitedSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Too many attempts. Try again after $seconds seconds.',
      one: 'Too many attempts. Try again after 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get failureEmailTaken =>
      'This email is already registered. Sign in instead.';

  @override
  String get failureInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get failureTokenInvalid => 'The session has ended. Sign in again.';

  @override
  String get splashLoading => 'Opening the app';

  @override
  String get welcomeSlide1Title => 'A plan built for you';

  @override
  String get welcomeSlide1Body =>
      'A smart engine picks meals from our local kitchen for your body, goal and taste.';

  @override
  String get welcomeSlide2Title => 'Fits your day';

  @override
  String get welcomeSlide2Body =>
      'Meal and water times follow when you wake up and sleep.';

  @override
  String get welcomeSlide3Title => 'See your progress';

  @override
  String get welcomeSlide3Body =>
      'Clear charts, a weekly report and badges that keep you going.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeHaveAccount => 'I have an account';

  @override
  String get authBack => 'Back';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'One minute, then we build your plan';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerFooterPrompt => 'Already have an account?';

  @override
  String get registerFooterAction => 'Sign in';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue your plan';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginFooterPrompt => 'No account?';

  @override
  String get loginFooterAction => 'Create one';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authPasswordHint => 'At least 8 characters';

  @override
  String get authEmailRequired => 'Enter an email address.';

  @override
  String get authEmailInvalid => 'The email address is not valid.';

  @override
  String get authPasswordRequired => 'Enter a password.';

  @override
  String get authPasswordTooShort => 'At least 8 characters.';

  @override
  String get authPasswordTooLong => 'At most 128 characters.';

  @override
  String get authPasswordInvalid => 'The password is not valid.';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get logout => 'Sign out';

  @override
  String get failureTargetValidation =>
      'The target weight or pace is not valid.';

  @override
  String get failureNoWeight => 'The weight is missing. Try again.';

  @override
  String get failureInvalidTimezone => 'The timezone was not accepted.';

  @override
  String get failureUnknownCode => 'One of the choices is not recognized.';

  @override
  String get failureProfileNotFound => 'The profile was not found.';

  @override
  String get failureMealNotFound => 'This meal is no longer in the catalog.';

  @override
  String get onbContinue => 'Continue';

  @override
  String get onbBack => 'Back';

  @override
  String get onbRetry => 'Try again';

  @override
  String onbStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onbChecking => 'Checking your account...';

  @override
  String get onbCalculating => 'Calculating your needs...';

  @override
  String get onbReferenceError => 'The setup lists could not be loaded.';

  @override
  String get onbJustForYou => 'Just for you';

  @override
  String get onbBecauseWeight => 'because your goal changes weight';

  @override
  String get onbBecauseHeart =>
      'because heart health needs a fluid plan with your doctor';

  @override
  String get onbAboutTitle => 'Tell us about you';

  @override
  String get onbAboutSubtitle => 'Sex and age change your daily energy needs';

  @override
  String get onbSexMale => 'Male';

  @override
  String get onbSexFemale => 'Female';

  @override
  String onbAge(String age) {
    return 'Age: $age years';
  }

  @override
  String get onbMeasureTitle => 'Height and weight';

  @override
  String get onbMeasureSubtitle => 'Used for your needs and your progress';

  @override
  String get onbHeight => 'Height';

  @override
  String get onbWeight => 'Weight';

  @override
  String get onbCm => 'cm';

  @override
  String get onbKg => 'kg';

  @override
  String get onbBmi => 'Body mass index';

  @override
  String get onbBmiUnder => 'Below normal';

  @override
  String get onbBmiNormal => 'Normal';

  @override
  String get onbBmiOver => 'Above normal';

  @override
  String get onbBmiHigh => 'High';

  @override
  String get onbBmiExplainTitle => 'What is BMI?';

  @override
  String get onbBmiExplainBody =>
      'A rough number from weight and height (kg ÷ m²). We use it only as a general guide; it does not measure fat or muscle.';

  @override
  String onbGoalTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'What is your goal?',
      'other': 'What is your goal?',
    });
    return '$_temp0';
  }

  @override
  String get onbGoalSubtitle => 'We build your daily calories around it';

  @override
  String get onbGoalLose => 'Lose weight';

  @override
  String get onbGoalLoseBody => 'A little under your needs, at a moderate pace';

  @override
  String get onbGoalMaintain => 'Keep my weight';

  @override
  String get onbGoalMaintainBody =>
      'Calories that match your needs, to keep your weight';

  @override
  String get onbGoalGain => 'Gain weight';

  @override
  String get onbGoalGainBody => 'A little over your needs, at a gentle pace';

  @override
  String get onbLoseUnavailable =>
      'We do not suggest a goal below a healthy weight for your height';

  @override
  String onbPaceLoseTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Where do you want to get to?',
      'other': 'Where do you want to get to?',
    });
    return '$_temp0';
  }

  @override
  String onbPaceGainTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'How much do you want to gain?',
      'other': 'How much do you want to gain?',
    });
    return '$_temp0';
  }

  @override
  String onbPaceSubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Pick your target weight and pace',
      'other': 'Pick your target weight and pace',
    });
    return '$_temp0';
  }

  @override
  String get onbTargetWeight => 'Target weight';

  @override
  String get onbPaceHeading => 'Pace';

  @override
  String get onbRateGentle => 'Gentle · easiest to keep';

  @override
  String get onbRateGentleBody => '0.25 kg a week';

  @override
  String get onbRateBalanced => 'Balanced · recommended';

  @override
  String get onbRateBalancedBody => '0.5 kg a week';

  @override
  String get onbRateFaster => 'Faster';

  @override
  String get onbRateFasterBody => '0.75 kg a week';

  @override
  String get onbRateMax => 'Maximum';

  @override
  String get onbRateMaxBody => '1 kg a week';

  @override
  String get onbRateUnavailable =>
      'Not available for your weight now: faster than 1% of your weight a week';

  @override
  String get onbGainCap => 'We keep gain to at most 0.5 kg a week';

  @override
  String onbArrival(String sex, String weight, String weeks, String when) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'You reach $weight kg in about $weeks weeks, around $when',
      'other': 'You reach $weight kg in about $weeks weeks, around $when',
    });
    return '$_temp0';
  }

  @override
  String onbActivityTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'How active is your day?',
      'other': 'How active is your day?',
    });
    return '$_temp0';
  }

  @override
  String onbActivitySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Pick what describes a normal week',
      'other': 'Pick what describes a normal week',
    });
    return '$_temp0';
  }

  @override
  String get onbActSedentary => 'Mostly sitting';

  @override
  String get onbActSedentaryBody => 'Desk work, little walking';

  @override
  String get onbActLight => 'Lightly active';

  @override
  String get onbActLightBody => 'Walks or light exercise 1–3 days';

  @override
  String get onbActModerate => 'Moderately active';

  @override
  String get onbActModerateBody => 'Moderate exercise 3–5 days';

  @override
  String get onbActHigh => 'Very active';

  @override
  String get onbActHighBody => 'Hard exercise 6–7 days';

  @override
  String get onbActAthlete => 'Athlete';

  @override
  String get onbActAthleteBody =>
      'Daily intense training or hard physical work';

  @override
  String onbActivityTip(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Activity sets how much you burn. If unsure between two, pick the lower one.',
      'other': 'Activity sets how much you burn. If unsure between two, pick the lower one.',
    });
    return '$_temp0';
  }

  @override
  String onbCareTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Anything we should keep in mind?',
      'other': 'Anything we should keep in mind?',
    });
    return '$_temp0';
  }

  @override
  String onbCareSubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Pick what applies and we choose meals that suit it',
      'other': 'Pick what applies and we choose meals that suit it',
    });
    return '$_temp0';
  }

  @override
  String get onbCareNone => 'Nothing';

  @override
  String get onbCareNoneBody => 'Just healthy, balanced eating';

  @override
  String get onbCareDiabetesBody => 'Less sugar, carbs spread across meals';

  @override
  String get onbCarePressureBody => 'Less salt in your daily meals';

  @override
  String get onbCareHeartBody => 'Less saturated fat and less salt';

  @override
  String get onbCareExplainTitle => 'How do we handle this?';

  @override
  String get onbCareExplainBody =>
      'NutriGuide does not treat any condition and does not replace your doctor. It only keeps out of your plan what may not suit you, like extra salt or sugar, following WHO and medical association guidance.';

  @override
  String onbAllergyTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Any ingredient you avoid?',
      'other': 'Any ingredient you avoid?',
    });
    return '$_temp0';
  }

  @override
  String onbAllergySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Tap once to avoid, twice for a severe allergy',
      'other': 'Tap once to avoid, twice for a severe allergy',
    });
    return '$_temp0';
  }

  @override
  String get onbAvoid => 'Avoid';

  @override
  String get onbSevere => 'Severe';

  @override
  String get onbAllergyTip =>
      '“Avoid” keeps it out of your plan. “Severe” also warns you clearly if it appears in any meal you browse.';

  @override
  String get onbSafetyTitle => 'One last check';

  @override
  String onbSafetySubtitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'So we are sure a personal plan suits you',
      'other': 'So we are sure a personal plan suits you',
    });
    return '$_temp0';
  }

  @override
  String onbInsulinQuestion(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'Do you use insulin?',
      'other': 'Do you use insulin?',
    });
    return '$_temp0';
  }

  @override
  String get onbYes => 'Yes';

  @override
  String get onbNo => 'No';

  @override
  String get onbWhyAsk => 'Why do we ask?';

  @override
  String get onbWhyAskBody =>
      'With insulin, each meal\'s carbohydrate is matched to the dose. The app does not do that, so it uses the general mode.';

  @override
  String onbRhythmTitle(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'FEMALE': 'What does your day look like?',
      'other': 'What does your day look like?',
    });
    return '$_temp0';
  }

  @override
  String get onbRhythmSubtitle =>
      'We arrange meals and water around when you wake and sleep';

  @override
  String get onbWake => 'I wake up';

  @override
  String get onbSleep => 'I sleep';

  @override
  String get onbSuggestedDay => 'Your suggested day';

  @override
  String get onbBreakfast => 'Breakfast';

  @override
  String get onbLunch => 'Lunch';

  @override
  String get onbSnack => 'Snack';

  @override
  String get onbDinner => 'Dinner';

  @override
  String onbWindow(String start, String end) {
    return '$start – $end';
  }

  @override
  String get onbFluidTitle => 'Water, with your doctor';

  @override
  String get onbFluidSubtitle =>
      'For some heart conditions a doctor sets a daily fluid amount';

  @override
  String get onbFluidNone => 'My doctor did not set an amount';

  @override
  String get onbFluidNoneBody =>
      'That is fine. We will record what you drink without setting a goal or reminding you to drink.';

  @override
  String get onbFluidDoctor => 'My doctor set a daily amount';

  @override
  String get onbFluidRange => 'Between 500 and 5000 ml';

  @override
  String get onbMl => 'ml';

  @override
  String get onbResultTitle => 'Your daily needs, calculated for you';

  @override
  String get onbDailyCalories => 'Daily calories';

  @override
  String get onbLineLose => 'To lose weight';

  @override
  String get onbLineMaintain => 'To keep your weight';

  @override
  String get onbLineGain => 'To gain weight';

  @override
  String get onbProtein => 'Protein';

  @override
  String get onbCarbs => 'Carbs';

  @override
  String get onbFat => 'Fat';

  @override
  String get onbFiber => 'Fiber';

  @override
  String get onbWater => 'Water';

  @override
  String get onbGrams => 'g';

  @override
  String onbMacroShare(String share) {
    return '$share of calories';
  }

  @override
  String get onbWaterClinician => 'With your doctor';

  @override
  String get onbWaterNone => 'No goal';

  @override
  String get onbHowTitle => 'How did we calculate this?';

  @override
  String onbHowRestTitle(Object formula) {
    return 'Resting energy ($formula)';
  }

  @override
  String get onbHowRestBody =>
      'This is the energy your body needs at complete rest, from the Mifflin-St Jeor equation.';

  @override
  String get onbHowActivityTitle => '× your activity factor';

  @override
  String onbHowActivityBody(String factor) {
    return 'We multiply resting energy by your activity factor ($factor) to get what you burn on a usual day.';
  }

  @override
  String get onbHowDeficitTitle => '− weight-loss deficit';

  @override
  String get onbHowDeficitBody =>
      'This is what we take off your needs so your weight goes down at the pace you chose.';

  @override
  String get onbHowSurplusTitle => '+ gain surplus';

  @override
  String get onbHowSurplusBody =>
      'This is what we add to your needs so your weight goes up at the pace you chose.';

  @override
  String get onbHowFloorTitle => 'Calories were raised to the safe minimum';

  @override
  String get onbHowFloorBody =>
      'Your plan never goes below a minimum number of calories, so we raised it to that.';

  @override
  String get onbHowDailyTitle => 'Your daily target';

  @override
  String onbHowBasedOn(String weight) {
    return 'Calculated from a weight of $weight kg';
  }

  @override
  String get onbBuildPlan => 'Build my first plan';

  @override
  String get onbGeneralTitle => 'Your account is ready in general mode';

  @override
  String get onbReasonUnder18 => 'A personal plan is for adults.';

  @override
  String get onbReasonInsulin =>
      'Insulin use needs planning with your doctor that this app does not cover.';

  @override
  String get onbReasonGeneric =>
      'Your situation needs a calculation the personal plan does not cover.';

  @override
  String get onbCanDo => 'What you can do';

  @override
  String get onbCanMeals => 'Browse healthy meals with nutrition facts';

  @override
  String get onbCanLog => 'Log your food and water';

  @override
  String get onbCanProgress => 'Track weight and progress';

  @override
  String get onbCanShop => 'Build your shopping list';

  @override
  String get onbEnterApp => 'Enter the app';

  @override
  String onbTimezoneNote(Object zone) {
    return 'The device timezone was not accepted, so the profile was saved with $zone.';
  }

  @override
  String get browseMeals => 'Browse meals';

  @override
  String get mealSearchHint => 'Search meals';

  @override
  String get mealSlotAll => 'All';

  @override
  String get mealSlotBreakfast => 'Breakfast';

  @override
  String get mealSlotLunch => 'Lunch';

  @override
  String get mealSlotDinner => 'Dinner';

  @override
  String get mealSlotSnack => 'Snack';

  @override
  String get mealHideAvoided => 'Hide meals with something I avoid';

  @override
  String mealFooter(int count, String updated) {
    return '$count meals · updated $updated';
  }

  @override
  String get mealOfflineEmpty =>
      'We need a connection once to download meals, then they work offline';

  @override
  String get mealNoResults => 'No meals with this name';

  @override
  String get mealClearFilters => 'Clear filters';

  @override
  String get mealRetry => 'Try again';

  @override
  String mealKcal(String kcal) {
    return '$kcal kcal';
  }

  @override
  String mealProtein(String grams) {
    return '$grams g protein';
  }

  @override
  String mealServing(String grams) {
    return '$grams g';
  }

  @override
  String get mealAllergenBadge => 'Contains something you avoid';

  @override
  String mealAllergenWarning(String names) {
    return 'Contains $names, which you said you avoid';
  }

  @override
  String get mealMacroKcal => 'kcal';

  @override
  String get mealSodium => 'Salt';

  @override
  String get mealSaturatedFat => 'Saturated fat';

  @override
  String get mealFacts => 'Full nutrition facts';

  @override
  String get mealIngredients => 'Ingredients';

  @override
  String get mealOptional => 'Optional';

  @override
  String get mealSteps => 'Preparation';

  @override
  String get mealStepsSoon => 'Preparation steps will be added soon';

  @override
  String get mealDislike => 'I don’t like this meal, don’t suggest it again';

  @override
  String get mealDislikeUndo => 'We won’t suggest it again · Undo';

  @override
  String get mealFavourite => 'Favourite';

  @override
  String get mealPrefSaveFailed => 'Couldn’t save, check your connection';

  @override
  String get mealFavouritesTitle => 'Favourite meals';

  @override
  String get mealFavouritesHint => 'We suggest these more often in your plan';

  @override
  String get mealDislikesTitle => 'I don’t like';

  @override
  String get mealDislikesHint => 'They won’t appear in your plan';

  @override
  String get mealFavouritesEmpty =>
      'No favourites yet. Tap the heart on any meal you like.';

  @override
  String get mealDislikesEmpty => 'None.';

  @override
  String get mealRemove => 'Remove';

  @override
  String get mealMg => 'mg';

  @override
  String get nutrientEnergy => 'Energy';

  @override
  String get nutrientProtein => 'Protein';

  @override
  String get nutrientCarbs => 'Carbs';

  @override
  String get nutrientFat => 'Fat';

  @override
  String get nutrientFiber => 'Fiber';

  @override
  String get nutrientSugars => 'Sugars';

  @override
  String get nutrientSaturatedFat => 'Saturated fat';

  @override
  String get nutrientCholesterol => 'Cholesterol';

  @override
  String get nutrientSodium => 'Salt';

  @override
  String get nutrientPotassium => 'Potassium';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenMilk => 'Milk';

  @override
  String get allergenEgg => 'Egg';

  @override
  String get allergenFish => 'Fish';

  @override
  String get allergenPeanut => 'Peanuts';

  @override
  String get allergenTreeNuts => 'Tree nuts';

  @override
  String get allergenSesame => 'Sesame';

  @override
  String get allergenSoy => 'Soy';

  @override
  String get tabToday => 'Today';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabWater => 'Water';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabMe => 'Me';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get waterSoon => 'Water logging arrives in the next step.';

  @override
  String get progressSoon =>
      'Adherence, the weekly report and badges come later.';

  @override
  String get greetMorning => 'Good morning';

  @override
  String get greetEvening => 'Good evening';

  @override
  String get kcalModeEaten => 'Eaten';

  @override
  String get kcalModeLeft => 'Left';

  @override
  String get kcalEatenCaption => 'kcal eaten today';

  @override
  String get kcalLeftCaption => 'kcal left today';

  @override
  String kcalOfTarget(String kcal) {
    return 'of a $kcal kcal target';
  }

  @override
  String get todayNoPlan => 'Today\'s plan has not been built yet';

  @override
  String get todayBuildWeek => 'Build the week\'s plan';

  @override
  String nowCard(String slot, String time) {
    return '$slot time · until $time';
  }

  @override
  String get todayDailySummary => 'Daily summary';

  @override
  String todayNextMeal(String slot, String time) {
    return 'Next meal: $slot · $time';
  }

  @override
  String get waterWithDoctor => 'With your doctor';

  @override
  String get todayMeals => 'Today\'s meals';

  @override
  String get fullPlan => 'Full plan';

  @override
  String get stateDone => 'Done';

  @override
  String get stateNow => 'Now';

  @override
  String get stateMissed => 'Missed window';

  @override
  String get generalTitle => 'General mode';

  @override
  String get generalBody =>
      'You log food and water and see progress. There is no personal calorie plan.';

  @override
  String get healthyTitle => 'Healthy meals to try';

  @override
  String get offlineBar => 'Offline · showing the last saved copy';

  @override
  String get serverWaking => 'The server is waking up. This can take a minute.';

  @override
  String get planTitle => 'Your week';

  @override
  String planRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planOptimizer => 'Built by the optimizer';

  @override
  String get planRebuild => 'Rebuild';

  @override
  String get planRebuildBody =>
      'We will build the days of the week again. Days where you logged a meal stay as they are.';

  @override
  String get planRebuildConfirm => 'Rebuild';

  @override
  String get planCancel => 'Cancel';

  @override
  String get planChartTitle => 'Planned calories this week';

  @override
  String planTargetLabel(String kcal) {
    return 'Target $kcal';
  }

  @override
  String get withinBand => 'Within ±10% of your target';

  @override
  String belowMinimum(String nutrient) {
    return 'Below the minimum: $nutrient';
  }

  @override
  String get planEmpty => 'There is no plan for this day';

  @override
  String get generalPlanTip =>
      'In general mode we don\'t build a personal plan, but you can browse meals and save the ones you like to favourites.';

  @override
  String planDayKcal(String day, String kcal) {
    return '$day · $kcal kcal';
  }

  @override
  String itemPortion(String multiplier, String grams) {
    return 'Your amount: $multiplier serving · ≈ $grams g';
  }

  @override
  String get whyChosen => 'Why did we choose it for you?';

  @override
  String get perServingFacts => 'Nutrition for one serving';

  @override
  String get perServingNote => 'per serving';

  @override
  String get swapAction => 'Swap';

  @override
  String get swapLoggedNote => 'This meal is logged, so it cannot be swapped.';

  @override
  String get swapTitle => 'Alternatives that fit your plan';

  @override
  String get swapSubtitle => 'Each one keeps your day\'s calories and limits';

  @override
  String get swapEmpty => 'No suitable alternatives right now';

  @override
  String get swapOffline => 'Swapping needs a connection';

  @override
  String get swapDone => 'Swapped';

  @override
  String get genTitle => 'Building your plan';

  @override
  String get genSkip => 'Skip';

  @override
  String get genNeeds => 'Calculating your needs';

  @override
  String get genFilter => 'Removing what does not suit you';

  @override
  String get genSearch => 'The optimizer searches for the best mix';

  @override
  String get genWeek => 'Building the week';

  @override
  String get genKcalPerDay => 'kcal a day';

  @override
  String get genMealsInKitchen => 'meals in the kitchen';

  @override
  String genAvoid(String name) {
    return 'Avoid $name';
  }

  @override
  String get genLessSalt => 'Less salt';

  @override
  String get genLessSugar => 'Less sugar';

  @override
  String get genNoDislike => 'No disliked meals';

  @override
  String get genWithin => 'Calories within ±10%';

  @override
  String get genProtein => 'Protein';

  @override
  String get genFiber => 'Fiber';

  @override
  String get genNoRepeat => 'No repeat from yesterday';

  @override
  String genSolver(String status, String seconds) {
    return 'CP-SAT · $status · $seconds s';
  }

  @override
  String get genReady => 'Your plan is ready';

  @override
  String get genStart => 'Start your day';

  @override
  String genPartial(int built) {
    return 'We built $built of 7 days';
  }

  @override
  String get genRetryLeft => 'Try again for the remaining days';

  @override
  String get onbCuisineTitle => 'Which cuisines do you like?';

  @override
  String get onbCuisineSubtitle => 'Pick one or more, or leave it empty';

  @override
  String get onbCuisineTip =>
      'This is a preference, not a rule: your plan favours dishes from the cuisines you pick and never drops the others, because each cuisine has a different number of dishes.';

  @override
  String get onbCuisineAny => 'No preference';

  @override
  String get editStepCuisine => 'Favourite cuisine';

  @override
  String get accountCuisine => 'My cuisines';

  @override
  String get cuisineLibyan => 'Libyan';

  @override
  String get cuisineLevantine => 'Levantine';

  @override
  String get cuisineEgyptian => 'Egyptian';

  @override
  String get cuisineGeneral => 'General';

  @override
  String get cuisineLibyanHint => 'Couscous, bazeen, mbakbaka';

  @override
  String get cuisineLevantineHint => 'Maqluba, kibbeh, fattoush';

  @override
  String get cuisineEgyptianHint => 'Koshari, ful, ta’meya';

  @override
  String get cuisineGeneralHint => 'Varied healthy dishes';

  @override
  String genElapsed(String time) {
    return '$time elapsed';
  }

  @override
  String genBuildingDay(int day, int total) {
    return 'Building day $day of $total';
  }

  @override
  String get genWaitOptimizer =>
      'The optimizer is trying thousands of combinations to meet all your limits';

  @override
  String get genWaitLong =>
      'The first day can take up to a minute on the server. We are still working.';

  @override
  String get genContinuesInBackground =>
      'The other days keep building in the background. You can start now.';

  @override
  String weekBuildingPill(int done, int total) {
    return 'Building the rest of the week $done/$total';
  }

  @override
  String weekBuildFailed(int count) {
    return '$count days of the week could not be built';
  }

  @override
  String get weekBuildRetry => 'Try again';

  @override
  String get genNetwork =>
      'The connection failed. Days already built are saved. Try again.';

  @override
  String get genGeneric => 'The build could not be finished.';

  @override
  String get genIneligible =>
      'Your account is in general mode, so we will not build a personal plan.';

  @override
  String get shopTitle => 'Shopping list';

  @override
  String get shopNote =>
      'Calculated from your week\'s meals, without optional ingredients';

  @override
  String shopProgress(int done, int total) {
    return '$done of $total items';
  }

  @override
  String get shopFromPlan => 'From this week\'s plan';

  @override
  String get favouritesCard => 'Favourites';

  @override
  String favouritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
  }

  @override
  String shopInMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count meals',
      one: 'In 1 meal',
    );
    return '$_temp0';
  }

  @override
  String get shopNeedsNet => 'We need a connection to calculate the list';

  @override
  String shopShareHeader(String from, String to) {
    return 'My shopping list ($from – $to)';
  }

  @override
  String shopGrams(String grams) {
    return '≈ $grams g';
  }

  @override
  String shopKg(String kg) {
    return '$kg kg';
  }

  @override
  String get shopShare => 'Share';

  @override
  String get shopSubtitle => 'Calculated from your plan\'s meals';

  @override
  String get shopScopePlan => 'Whole plan';

  @override
  String get shopScopeToday => 'Today';

  @override
  String get shopScopeMeal => 'Current meal';

  @override
  String get shopMealNow => 'Your meal now';

  @override
  String get shopMealNext => 'Your next meal';

  @override
  String get shopAllItems => 'Items';

  @override
  String shopGroupCount(int count) {
    return '($count)';
  }

  @override
  String shopBought(int count) {
    return 'Bought ($count)';
  }

  @override
  String get shopMarked => 'Moved to «Bought»';

  @override
  String get shopUndo => 'Undo';

  @override
  String get shopEmptyTitle => 'Nothing to buy here';

  @override
  String get shopEmptyPlan =>
      'Once your plan is built, its ingredients show up here.';

  @override
  String get shopEmptyToday => 'Today\'s plan has no meals yet.';

  @override
  String get shopEmptyMeal => 'No meal now and none coming up today.';

  @override
  String get shopAllBought => 'You\'ve bought everything here. Nice!';

  @override
  String shopItemSemantics(String name, String quantity) {
    return '$name, $quantity';
  }

  @override
  String get chartNoPlan => 'No plan';

  @override
  String get accountLanguage => 'العربية';

  @override
  String get eatAction => 'I ate it';

  @override
  String get eatLogged => 'Logged';

  @override
  String get eatUndo => 'Undo';

  @override
  String get eatOtherAmount => 'Different amount';

  @override
  String get eatAmountTitle => 'How much of the planned portion did you eat?';

  @override
  String get eatAmountHalf => 'Half';

  @override
  String get eatAmountFull => 'All of it';

  @override
  String get eatAmountOneHalf => 'One and a half';

  @override
  String get eatSaved => 'Meal logged';

  @override
  String get eatUndone => 'Log removed';

  @override
  String get eatFailed => 'Could not log the meal';

  @override
  String missedTitle(Object slot) {
    return 'You missed $slot';
  }

  @override
  String get missedBody =>
      'Did you eat it? Log it now so your day stays accurate';

  @override
  String get missedAction => 'Log it';

  @override
  String get provisionalNote => 'Provisional until sync';

  @override
  String get syncUploading => '⟳ Uploading';

  @override
  String syncWaiting(Object count) {
    return '⇡ $count waiting for a connection';
  }

  @override
  String get syncRejected => 'A log could not be saved';

  @override
  String get syncRejectedTitle => 'Logs not saved';

  @override
  String get syncDelete => 'Delete';

  @override
  String get syncClose => 'Close';

  @override
  String get logoutPendingBody =>
      'You have logs that are not uploaded yet. Signing out deletes them from this phone.';

  @override
  String get logoutPendingConfirm => 'Sign out and delete';

  @override
  String get failureClientUuidConflict =>
      'This log is already stored with different content.';

  @override
  String get failureLogNotFound => 'This log no longer exists.';

  @override
  String get failureClockSkew =>
      'Your phone\'s clock is ahead of the correct time. Fix it and try again.';

  @override
  String get logRejectedGeneric => 'This log could not be saved';

  @override
  String waterAmountMl(Object ml) {
    return '$ml ml';
  }

  @override
  String waterTotalOfGoal(Object goal, Object total) {
    return '$total / $goal ml';
  }

  @override
  String get waterTodayGoal => 'Today\'s goal';

  @override
  String get waterDoctorGoal => 'The goal your doctor set';

  @override
  String get waterTotalOnly => 'Today\'s total';

  @override
  String get waterQuickSmall => 'Small cup';

  @override
  String get waterQuickCup => 'Cup';

  @override
  String get waterQuickBottle => 'Bottle';

  @override
  String get waterCustom => 'Custom';

  @override
  String get waterCustomTitle => 'Custom amount';

  @override
  String get waterAdd => 'Add';

  @override
  String get waterLargeTip =>
      'That is a lot at once. It is easier to split it in two.';

  @override
  String get waterTodayList => 'Today\'s drinks';

  @override
  String get waterEmpty => 'No water logged today yet';

  @override
  String get waterSaved => 'Water logged';

  @override
  String get waterClinicianTitle => 'Your doctor sets your water amount';

  @override
  String get waterClinicianAction => 'Enter the amount your doctor set';

  @override
  String get waterSetGoal => 'Set a goal';

  @override
  String get waterGoalSheetTitle => 'Daily amount';

  @override
  String get waterGoalSave => 'Save';

  @override
  String get waterGoalSaved => 'Goal saved';

  @override
  String get waterNeedsConnection => 'Needs a connection';

  @override
  String get waterRangeError => 'The amount must be between 50 and 1000 ml';

  @override
  String get weightTitle => 'Log your weight';

  @override
  String weightKgValue(Object kg) {
    return '$kg kg';
  }

  @override
  String get weightSave => 'Save';

  @override
  String get weightSaved => 'Weight saved';

  @override
  String get weightQueued => 'Weight saved; it will upload when you are online';

  @override
  String get weightStale => 'A newer weight is already saved for today';

  @override
  String weightGoalReached(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'You reached your goal!',
      'other': 'You reached your goal!',
    });
    return '$_temp0';
  }

  @override
  String weightGoalReachedBody(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'Well done, keep up your good habits.',
      'other': 'Well done, keep up your good habits.',
    });
    return '$_temp0';
  }

  @override
  String get weightRangeError => 'Weight must be between 20 and 400 kg';

  @override
  String weightLatest(Object kg) {
    return 'Latest weight: $kg kg';
  }

  @override
  String get weightNone => 'No weight logged yet';

  @override
  String get targetNoticeBody =>
      'Your daily target was updated from your new weight';

  @override
  String get targetNoticeRebuild => 'Rebuild the coming days';

  @override
  String get targetNoticeLater => 'Later';

  @override
  String get otherMealTitle => 'I ate another meal';

  @override
  String get otherMealServings => 'How many servings did you eat?';

  @override
  String get otherMealSlot => 'Which meal?';

  @override
  String servingsCount(Object count) {
    return '$count servings';
  }

  @override
  String get extrasTitle => 'Today\'s extras';

  @override
  String get extraPending => 'Waiting to sync';

  @override
  String get quickTitle => 'What would you like to add?';

  @override
  String get quickWater => 'Log water';

  @override
  String get fabLabel => 'Add';

  @override
  String get progressSegReport => 'Weekly report';

  @override
  String get progressSegWeight => 'Weight';

  @override
  String get progressSegBadges => 'Achievements';

  @override
  String get progressBadgesSoon => 'Coming soon: badges and achievements.';

  @override
  String weekRange(Object from, Object to) {
    return '$from – $to';
  }

  @override
  String get weekPrev => 'Previous week';

  @override
  String get weekNext => 'Next week';

  @override
  String get headlineExcellent => 'An excellent week!';

  @override
  String get headlineGood => 'A good week';

  @override
  String get headlineFresh => 'Every day is a fresh start';

  @override
  String weekAchievedOf(Object achieved, Object counted, String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'female': 'You hit your goal on $achieved of $counted days',
      'other': 'You hit your goal on $achieved of $counted days',
    });
    return '$_temp0';
  }

  @override
  String get bestDayTitle => 'Best day';

  @override
  String bestDayBody(Object day, Object percent) {
    return '$day · $percent% of target';
  }

  @override
  String get mostMissedTitle => 'What you miss most';

  @override
  String mostMissedBody(
    Object days,
    Object minimum,
    Object nutrient,
    Object total,
  ) {
    return '$nutrient: $total of $minimum on average, on $days days';
  }

  @override
  String get mostMissedNone => 'Nothing missing this week. Nice!';

  @override
  String get bestDayPlaceholder => 'Log your first meal to see your best day';

  @override
  String get mostMissedPlaceholder =>
      'We\'ll show here what your meals are short of';

  @override
  String get mostMissedPartial =>
      'No gaps so far. Log a full day for a clear picture';

  @override
  String get energyTitle => 'Where your energy came from';

  @override
  String get energyEaten => 'What you ate';

  @override
  String get energyTarget => 'Your target';

  @override
  String energyShare(String name, String percent) {
    return '$name $percent%';
  }

  @override
  String get mealsWeekTitle => 'Your meals this week';

  @override
  String get mealsEaten => 'Eaten';

  @override
  String get mealsSkipped => 'Skipped';

  @override
  String get mealsNotLogged => 'Not logged';

  @override
  String withinLimitsDays(String days, String total) {
    return 'Days within your health limits: $days of $total';
  }

  @override
  String get waterAvgTitle => 'Average water';

  @override
  String waterAvgBody(Object ml) {
    return '$ml ml a day';
  }

  @override
  String get caloriesChartTitle => 'Calories vs target';

  @override
  String get legendAchieved => 'On target';

  @override
  String get legendPartial => 'Close';

  @override
  String get legendNot => 'Far';

  @override
  String get legendNone => 'No log';

  @override
  String get macrosTitle => 'Average nutrients';

  @override
  String macroValue(Object avg, Object target) {
    return '$avg / $target g';
  }

  @override
  String exceededTitle(Object days) {
    return 'Went over a health limit on $days days';
  }

  @override
  String exceededLine(Object limit, Object nutrient, Object total) {
    return '$nutrient: $total vs a limit of $limit';
  }

  @override
  String get emptyWeek => 'Log your meals this week to see your report here';

  @override
  String get emptyWeekAction => 'Go to Today';

  @override
  String calendarStreak(Object count) {
    return '🔥 $count days in a row';
  }

  @override
  String get weightStart => 'Start';

  @override
  String get weightNow => 'Now';

  @override
  String get weightGoal => 'Goal';

  @override
  String get weightMaintain => 'Maintain';

  @override
  String get weightFewPoints =>
      'Log your weight regularly to see your trend here';

  @override
  String get weightLogToday => 'Log today\'s weight';

  @override
  String weightDays(Object days) {
    return '$days days';
  }

  @override
  String weightChartSummary(Object count, Object first, Object last) {
    return '$count weights, from $first to $last kg';
  }

  @override
  String caloriesChartSummary(Object values) {
    return 'Calories this week: $values';
  }

  @override
  String adherenceRing(Object percent) {
    return '$percent% adherence';
  }

  @override
  String get rateTitle => 'How was this meal?';

  @override
  String get rateLater => 'Later';

  @override
  String get rateThanks => 'Thanks, we\'ll suggest more of what you like';

  @override
  String rateStar(Object value) {
    return '$value of 5';
  }

  @override
  String get rateThisMeal => 'Rate this meal';

  @override
  String get didNotEat => 'I didn\'t eat it';

  @override
  String get didNotEatConfirm =>
      'We\'ll suggest this meal a little less. Continue?';

  @override
  String get didNotEatContinue => 'Continue';

  @override
  String get didNotEatCancel => 'Cancel';

  @override
  String get didNotEatMarked => 'Marked: not eaten';

  @override
  String get badgeFirstLog => 'First step';

  @override
  String get badgeFirstLogDesc => 'You logged your first meal';

  @override
  String get badgeFirstAchievedDay => 'Balanced day';

  @override
  String get badgeFirstAchievedDayDesc => 'A day that met your target';

  @override
  String get badgeStreak3 => '3-day streak';

  @override
  String get badgeStreak3Desc => 'Three days in a row on target';

  @override
  String get badgeStreak7 => 'Full week';

  @override
  String get badgeStreak7Desc => 'Seven days in a row on target';

  @override
  String get badgeStreak14 => 'Two steady weeks';

  @override
  String get badgeStreak14Desc => 'Fourteen days in a row on target';

  @override
  String get badgeStreak30 => 'A month of commitment';

  @override
  String get badgeStreak30Desc => 'Thirty days in a row on target';

  @override
  String get badgeBalancedWeek => 'Balanced week';

  @override
  String get badgeBalancedWeekDesc => 'Five balanced days within a week';

  @override
  String get badgeWaterGoal3 => 'Water friend';

  @override
  String get badgeWaterGoal3Desc => 'Reached your water goal on three days';

  @override
  String get badgeWeightTracker => 'Weight tracker';

  @override
  String get badgeWeightTrackerDesc => 'Four weigh-ins over three weeks';

  @override
  String get badgeExplorer10 => 'Flavor explorer';

  @override
  String get badgeExplorer10Desc => 'Tried ten different meals';

  @override
  String badgeEarnedOn(Object date) {
    return 'Earned on $date';
  }

  @override
  String badgeProgress(Object current, Object target) {
    return '$current of $target';
  }

  @override
  String get badgeWaterHint => 'Set a water goal to start';

  @override
  String badgeCelebrate(Object name) {
    return 'Well done! You earned $name';
  }

  @override
  String get accountEditProfile => 'Edit my details';

  @override
  String get editIntro => 'Choose what to change, then save';

  @override
  String get editStepAbout => 'About you';

  @override
  String get editStepMeasure => 'Height';

  @override
  String get editStepGoal => 'Goal';

  @override
  String get editStepPace => 'Target and pace';

  @override
  String get editStepActivity => 'Activity';

  @override
  String get editStepCare => 'Health conditions';

  @override
  String get editStepAllergy => 'Allergies';

  @override
  String get editStepSafety => 'Insulin';

  @override
  String get editStepRhythm => 'Your day';

  @override
  String get editStepFluid => 'Water with your doctor';

  @override
  String get editSave => 'Save';

  @override
  String get editDone => 'Done';

  @override
  String get editWeightHint => 'Weight is logged from the weight sheet';

  @override
  String get editSavedNote => 'Upcoming plans will use your new target';

  @override
  String get accountAppearance => 'Appearance';

  @override
  String get themeSystem => 'Use device setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get deleteBody =>
      'This permanently deletes your profile, plans, meal logs, weights, water logs, what the app learned from your actions on the server, and all your data on this phone. It cannot be undone.';

  @override
  String get deleteTypeHint => 'Type DELETE to confirm';

  @override
  String get deleteWord => 'DELETE';

  @override
  String get deleteConfirm => 'Delete my account';

  @override
  String get deletePending =>
      'Some items were not sent to the server yet; they will be discarded too.';

  @override
  String get deleteFailed =>
      'Could not delete the account now. Nothing was deleted; try again.';

  @override
  String get deleteDone => 'Your account and all your data were deleted';

  @override
  String get accountAbout => 'About and privacy';

  @override
  String get aboutVersionLabel => 'Version';

  @override
  String get aboutDisclaimerTitle => 'Health note';

  @override
  String get aboutDisclaimer =>
      'The app gives general dietary guidance and does not replace a doctor or dietitian. If you have diabetes, high blood pressure or heart disease, follow your care team.';

  @override
  String get aboutDataTitle => 'Data source';

  @override
  String aboutData(Object source) {
    return 'Nutrition values are based on $source.';
  }

  @override
  String get aboutLearnTitle => 'How the app learns from you';

  @override
  String get aboutLearn =>
      'The app uses what you do: meals you eat, swap, rate, did not eat, or save. It only chooses between meals that already pass every health rule. Deleting your account deletes this learning history.';

  @override
  String get accountReminders => 'Reminders';

  @override
  String get remindersIntro =>
      'All reminders stay off until you turn them on. They may arrive a little before or after the set time.';

  @override
  String get remindersMeals => 'Meal reminders';

  @override
  String get remindersMealsSub => 'At the start of each meal window';

  @override
  String get remindersWater => 'Water reminders';

  @override
  String get remindersWaterSub => 'Every 2 hours from 9 am to 9 pm';

  @override
  String get remindersWeighIn => 'Weekly weigh-in';

  @override
  String get remindersWeighInSub => 'Fridays at 9 am';

  @override
  String get remindersNeedWaterGoal => 'Set a water goal first to turn this on';

  @override
  String get remindersDenied =>
      'Notifications are not allowed. You can allow them in the app settings.';

  @override
  String get remindersOpenSettings => 'Open settings';

  @override
  String reminderMealBody(Object meal) {
    return 'Time for $meal. Your meal is in today\'s plan';
  }

  @override
  String get reminderWaterBody => 'Time for a glass of water';

  @override
  String get reminderWeighInBody => 'Time for your weekly weigh-in';

  @override
  String get caloriesTitle => 'Calories';

  @override
  String macroOfTarget(String target) {
    return ' / $target g';
  }

  @override
  String get remindersOpen => 'Reminders';

  @override
  String streakPill(String count) {
    return '$count-day streak';
  }

  @override
  String mealMetaLine(String kcal, String grams) {
    return '$kcal kcal · ≈ $grams g';
  }

  @override
  String waterRemaining(String ml) {
    return '$ml ml to go';
  }

  @override
  String get waterGoalReached => 'Well done! You reached today’s goal';

  @override
  String get waterSessions => 'Drinking sessions';

  @override
  String waterSessionsCount(String done, String total) {
    return '$done of $total';
  }

  @override
  String get waterSessionDone => 'Done';

  @override
  String get waterSessionLater => 'Later';

  @override
  String get waterSessionTip =>
      'One glass (about 250 ml) at a time is enough. Spread the rest over your day; there is no need to drink a lot at once.';

  @override
  String get waterAnyAmount => 'Any amount';

  @override
  String get waterMlUnit => 'ml';

  @override
  String planChartTarget(String kcal) {
    return 'Target $kcal';
  }

  @override
  String get adherenceThisWeek => 'Your adherence this week';

  @override
  String get accountHello => 'Welcome';

  @override
  String get accountStreakDays => 'days';

  @override
  String get accountGoal => 'My goal';

  @override
  String get accountHeightWeight => 'Height and weight';

  @override
  String get accountActivity => 'Activity';

  @override
  String get accountCare => 'What we keep in mind';

  @override
  String get accountAvoid => 'What I avoid';

  @override
  String get accountDislikes => 'Meals I don’t like';

  @override
  String get accountRhythm => 'My daily rhythm';

  @override
  String get accountEditShort => 'Edit';

  @override
  String accountWakeSleep(String sleep, String wake) {
    return 'Wake $wake · Sleep $sleep';
  }

  @override
  String get accountDisclaimer =>
      'NutriGuide helps you eat well and does not replace your doctor or dietitian.';

  @override
  String get genWeekDays => 'Days of the week';

  @override
  String get onbNameTitle => 'What should we call you?';

  @override
  String get onbNameSubtitle => 'So we can call you by your name in the app';

  @override
  String get onbNameHint => 'Your name';

  @override
  String get onbNameSkip => 'Skip';

  @override
  String get onbNamePrivacy =>
      'Optional. It stays on this phone and is never sent to the server.';

  @override
  String get photoSheetTitle => 'Your photo';

  @override
  String get photoGallery => 'Choose a photo';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoReset => 'Use the drawing';

  @override
  String get photoPrivacy =>
      'Your photo stays on this phone and is never uploaded.';

  @override
  String get photoChange => 'Change your photo';

  @override
  String greetName(String name) {
    return 'Have a good day, $name';
  }

  @override
  String get accentTitle => 'App colour';

  @override
  String get accentAuto => 'From my goal';

  @override
  String get accentEmerald => 'Fresh green';

  @override
  String get accentTeal => 'Calm teal';

  @override
  String get accentPlum => 'Warm plum';

  @override
  String get accentNote =>
      'The colour follows your goal by default; protein, calorie and water colours never change so their meaning stays clear.';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get smartAddLabel => 'Smart add';

  @override
  String get smartAddTitle => 'Smart add';

  @override
  String get smartAddSubtitle => 'Choose how to log';

  @override
  String get smartPhotoTitle => 'Snap your plate';

  @override
  String get smartPhotoHint => 'We estimate your plate from a photo';

  @override
  String get smartScanTitle => 'Scan a product';

  @override
  String get smartScanHint => 'The barcode shows the product\'s health grade';

  @override
  String get smartVoiceTitle => 'Speak';

  @override
  String get smartVoiceHint => 'Say what you ate';

  @override
  String get smartAskTitle => 'Ask the assistant';

  @override
  String get smartAskHint => 'Questions about your food and plan';

  @override
  String get smartReadingTitle => 'Log a reading';

  @override
  String get smartReadingHint => 'Blood pressure or blood sugar';

  @override
  String get smartSoon => 'Soon';

  @override
  String get smartQuickSection => 'Log quickly';

  @override
  String get smartSmartSection => 'Smart tools';

  @override
  String get gradeCapHighLight => 'A high nutrient caps the grade at C';

  @override
  String get gradeCapHighCondition =>
      'A high nutrient that matters for your condition caps the grade at D';

  @override
  String get gradeCapMediumCondition =>
      'A medium nutrient that matters for your condition caps the grade at B';

  @override
  String get gradeCapDrinkSugars =>
      'Medium sugar in a drink caps the grade at B';

  @override
  String get healthTitle => 'My readings';

  @override
  String get healthBp => 'Pressure';

  @override
  String get healthGlucose => 'Sugar';

  @override
  String get healthAdd => 'Add a reading';

  @override
  String get healthEmptyBp => 'No blood pressure readings yet';

  @override
  String get healthEmptyGlucose => 'No blood sugar readings yet';

  @override
  String get healthEmptyBody =>
      'Log your first reading to follow it alongside your food';

  @override
  String healthUrgentBanner(String number) {
    return 'See your doctor or call an ambulance on $number if you have symptoms';
  }

  @override
  String get healthPending => 'Waiting to upload';

  @override
  String get healthRejected => 'Not accepted by the server';

  @override
  String get healthChartOpen => 'Chart';

  @override
  String get healthLatestTitle => 'Latest reading';

  @override
  String get healthLatestEmpty => 'Log a blood pressure or sugar reading';

  @override
  String healthPulseValue(String bpm) {
    return 'Pulse $bpm';
  }

  @override
  String get catBpNormal => 'Normal';

  @override
  String get catBpElevated => 'Elevated';

  @override
  String get catBpStage1 => 'Stage 1 high';

  @override
  String get catBpStage2 => 'Stage 2 high';

  @override
  String get catBpCrisis => 'Very high';

  @override
  String get catGlucoseLow => 'Low';

  @override
  String get catGlucoseBelow => 'Below target';

  @override
  String get catGlucoseIn => 'In target';

  @override
  String get catGlucoseAbove => 'Above target';

  @override
  String get catGlucoseHigh => 'Very high';

  @override
  String get ctxFasting => 'Fasting';

  @override
  String get ctxBeforeMeal => 'Before a meal';

  @override
  String get ctxAfterMeal => '2 h after a meal';

  @override
  String get ctxRandom => 'Any time';

  @override
  String get readingSheetAdd => 'New reading';

  @override
  String get readingSheetEdit => 'Edit reading';

  @override
  String get readingSystolic => 'Systolic';

  @override
  String get readingDiastolic => 'Diastolic';

  @override
  String get readingPulse => 'Pulse';

  @override
  String get readingPulseAdd => 'Add pulse';

  @override
  String get readingPulseRemove => 'No pulse';

  @override
  String get readingGlucose => 'Blood sugar';

  @override
  String get readingUnitMmhg => 'mmHg';

  @override
  String get readingUnitMgdl => 'mg/dL';

  @override
  String get readingContext => 'When did you measure?';

  @override
  String get readingTime => 'Time';

  @override
  String get readingSave => 'Save';

  @override
  String get readingDelete => 'Delete reading';

  @override
  String get readingSaved => 'Reading saved';

  @override
  String get readingDeleted => 'Reading deleted';

  @override
  String get readingErrorRange => 'The value is out of range';

  @override
  String get readingErrorSystolic => 'Systolic must be higher than diastolic';

  @override
  String get readingErrorFuture => 'A reading cannot be in the future';

  @override
  String get chartTitle => 'Your readings and your food';

  @override
  String get chartWeek => 'Week';

  @override
  String get chartMonth => 'Month';

  @override
  String get chartTargetBand => 'Target range';

  @override
  String get chartSystolic => 'Systolic';

  @override
  String get chartDiastolic => 'Diastolic';

  @override
  String get chartSodium => 'Daily salt';

  @override
  String get chartCarbs => 'Daily carbohydrate';

  @override
  String get chartEmpty => 'No readings in this period';

  @override
  String get chartIntakeNote =>
      'Food bars show for days whose adherence is loaded in Progress';

  @override
  String chartSummary(String count, String days) {
    return '$count days with readings out of $days';
  }

  @override
  String get insightsTitle => 'From your data';

  @override
  String get insightsMore => 'Log more readings so we can share an observation';

  @override
  String insightsBp(
    String limit,
    String over,
    String overN,
    String within,
    String withinN,
  ) {
    return 'On days after your salt went over your limit ($limit g), your mean morning systolic was $over, against $within after other days ($overN and $withinN readings).';
  }

  @override
  String insightsGlucose(String max, String mean, String min, String n) {
    return 'After meals with $min–$max g of carbohydrate your mean sugar was $mean mg/dL ($n readings).';
  }

  @override
  String get insightsDisclaimer =>
      'An observation, not a diagnosis; discuss it with your doctor.';

  @override
  String get insightsOffline => 'The observation shows when you are online';

  @override
  String get scanTitle => 'Scan a product';

  @override
  String get scanHint => 'Point the camera at the barcode';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanManual => 'Enter the number';

  @override
  String get scanManualTitle => 'Barcode number';

  @override
  String get scanManualHint => '8 to 14 digits';

  @override
  String get scanManualGo => 'Look up';

  @override
  String get scanInvalidCode => 'That barcode is not valid';

  @override
  String get scanHistory => 'Recent scans';

  @override
  String get scanHistoryEmpty => 'You have not scanned anything yet';

  @override
  String get cameraWhyTitle => 'We need the camera to read barcodes';

  @override
  String get cameraWhyBody =>
      'The camera only reads the barcode number; no picture is kept or sent.';

  @override
  String get cameraAllow => 'Continue';

  @override
  String get cameraDenied =>
      'The camera is not allowed. Enter the number, or allow it in the phone settings.';

  @override
  String get productGradeLabel => 'Health grade';

  @override
  String get productGradeUnknown => 'Not enough data to grade this product';

  @override
  String get productReasons => 'Why this grade?';

  @override
  String get productDrink => 'Drink';

  @override
  String get lightFat => 'Fat';

  @override
  String get lightSaturates => 'Saturates';

  @override
  String get lightSugars => 'Sugars';

  @override
  String get lightSalt => 'Salt';

  @override
  String get levelLow => 'Low';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHigh => 'High';

  @override
  String get levelUnknown => 'Unknown';

  @override
  String reasonPer100(String amount) {
    return '$amount g per 100';
  }

  @override
  String reasonPerPortion(String amount) {
    return '$amount g per portion';
  }

  @override
  String reasonCondition(String condition) {
    return 'Matters for $condition';
  }

  @override
  String productAllergens(String list) {
    return 'Contains what you avoid: $list';
  }

  @override
  String get portionTitle => 'Amount';

  @override
  String get portionGrams => 'Grams';

  @override
  String get portionServings => 'Servings';

  @override
  String portionGramsValue(String grams) {
    return '$grams g';
  }

  @override
  String portionServingsValue(String count) {
    return '$count serving';
  }

  @override
  String get portionKcal => 'Calories';

  @override
  String get portionSugar => 'Sugar (g)';

  @override
  String get portionSalt => 'Salt (g)';

  @override
  String get productAddLog => 'Add to my log';

  @override
  String get productAdded => 'Added to your log';

  @override
  String get productNotFoundTitle => 'We could not find this product';

  @override
  String get productNotFoundBody =>
      'Enter the values from the nutrition table on the pack and we will grade it.';

  @override
  String get productPhotoLabel => 'Photograph the nutrition table';

  @override
  String get productManualEntry => 'Enter the values';

  @override
  String get productBusy => 'Lookups are busy, try again in a minute';

  @override
  String get productOffline =>
      'No connection. Product lookup needs the internet.';

  @override
  String get productError => 'Could not load the product';

  @override
  String get productRetry => 'Try again';

  @override
  String get labelFormTitle => 'Product values';

  @override
  String get labelFormPer100 => 'Values per 100 g or 100 ml';

  @override
  String get labelName => 'Product name';

  @override
  String get labelEnergy => 'Calories';

  @override
  String get labelFat => 'Fat (g)';

  @override
  String get labelSaturates => 'Saturates (g)';

  @override
  String get labelSugars => 'Sugars (g)';

  @override
  String get labelSalt => 'Salt (g)';

  @override
  String get labelCarbs => 'Carbohydrate (g)';

  @override
  String get labelProtein => 'Protein (g)';

  @override
  String get labelServing => 'Serving size (g)';

  @override
  String get labelIsDrink => 'This is a drink';

  @override
  String get labelSave => 'Save and grade';

  @override
  String get labelEnergyRequired => 'Enter the calories per 100';

  @override
  String get labelInvalid => 'Check the values';

  @override
  String get devicesTitle => 'Smart devices';

  @override
  String get devicesExplain =>
      'We read your data from Health Connect, where your watch, blood-pressure monitor or glucose sensor writes it.';

  @override
  String get devicesMissing => 'Health Connect is not installed on this phone.';

  @override
  String get devicesInstall => 'Install Health Connect';

  @override
  String get devicesConnect => 'Connect';

  @override
  String get devicesSyncNow => 'Sync now';

  @override
  String get devicesDisconnect => 'Disconnect';

  @override
  String get devicesLastSync => 'Last sync just now';

  @override
  String get devicesNotice =>
      'This app is not a medical alarm and does not watch you in real time. In an emergency, call an ambulance.';

  @override
  String get devicesHeart => 'Heart rate';

  @override
  String get devicesSleep => 'Sleep';

  @override
  String get devicesSteps => 'Steps';

  @override
  String get devicesReadingAlert => 'Your reading is high';

  @override
  String get devicesReadingBody =>
      'Measure again after 5 minutes while you are resting. If it stays high or you feel symptoms, see your doctor.';

  @override
  String devicesCallAmbulance(String number) {
    return 'Call an ambulance $number';
  }

  @override
  String get devicesMorning => 'Morning summary at wake time';

  @override
  String get visionGuideTitle => 'Photograph the plate from above';

  @override
  String get visionGuideBody => 'Photograph the plate from above in good light';

  @override
  String get visionCamera => 'Camera';

  @override
  String get visionGallery => 'Gallery';

  @override
  String get visionAnalysing => 'Recognising the ingredients...';

  @override
  String get visionHintIngredients => 'Recognising the ingredients...';

  @override
  String get visionHintAmounts => 'Estimating the amounts...';

  @override
  String get visionHintMatch => 'Matching them with our meals...';

  @override
  String get visionCancel => 'Cancel';

  @override
  String get visionNotFood => 'This photo is not a plate of food';

  @override
  String get visionDisabled => 'Photo recognition is turned off on this server';

  @override
  String visionQuota(String when) {
    return 'Today\'s tries are used up. They reset at $when';
  }

  @override
  String get visionOffline => 'Recognising a photo needs a network connection';

  @override
  String get visionConsent =>
      'We send the photo to a model to recognise food, without your name or email';

  @override
  String get visionConsentAccept => 'I agree';

  @override
  String get aiConsentTitle => 'Before we start';

  @override
  String get aiConsentGemini =>
      'Questions, audio and photos go to the AI provider selected on the server (GroqCloud or Google Gemini).';

  @override
  String get aiConsentReviewers =>
      'The provider may retain content under its data policy. Do not photograph faces or documents or enter personal details. Use test data while testing.';

  @override
  String get aiConsentNever =>
      'We minimize automatically shared data; goals, allergies, health conditions and rounded summaries may be sent. Avoid entering identifying or personal medical details.';

  @override
  String get aiConsentNotMedical =>
      'The assistant gives general nutrition information, not medical advice or diagnosis.';

  @override
  String get aiConsentAdults => 'For adults 18+ only.';

  @override
  String get aiConsentLater => 'Not now';

  @override
  String get visionNoneOfThese => 'None of these';

  @override
  String get visionAddIngredient => 'Add an ingredient';

  @override
  String get visionLogMeal => 'Log the meal';

  @override
  String get visionPortionSmall => 'Small';

  @override
  String get visionPortionMedium => 'Medium';

  @override
  String get visionPortionLarge => 'Large';

  @override
  String get visionAnchorFist => 'A fist ≈ 150 g';

  @override
  String get visionAnchorCup => 'A cup ≈ 240 g';

  @override
  String get visionAnchorSpoon => 'A tablespoon ≈ 15 g';

  @override
  String get visionConfidenceLow => 'Low confidence';

  @override
  String get visionConfidenceMedium => 'Medium confidence';

  @override
  String get visionConfidenceHigh => 'High confidence';

  @override
  String get visionUnmatched =>
      'Choose the ingredient from search before logging';

  @override
  String get visionSafe => 'Fits your plan';

  @override
  String get visionReview => 'Review it before logging';

  @override
  String get visionDelete => 'Delete';

  @override
  String get assistantWelcome => 'Hello, I\'m the guide';

  @override
  String get assistantTyping => 'Writing...';

  @override
  String get assistantHint => 'Type your question';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantUrgent => 'This needs urgent care.';

  @override
  String get assistantSources => 'Sources';

  @override
  String get assistantConfirm => 'Confirm';

  @override
  String get assistantCancel => 'Cancel';

  @override
  String get assistantHistory => 'Past conversations';

  @override
  String get assistantDeleteAll => 'Delete all';

  @override
  String get assistantQuota =>
      'You\'ve reached today\'s limit. Tries reset later.';

  @override
  String get assistantConsentServerDisabled =>
      'The assistant is disabled on the server. Check AI_ENABLED, AI_PROVIDER and the Groq or Gemini key in the backend.';

  @override
  String get assistantConsentAgeRestricted =>
      'The assistant is available only to adults aged 18 or older, based on the registered birth date.';

  @override
  String get assistantConsentSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get assistantLocalVoice =>
      'Voice input requires an external provider. Type your question here.';

  @override
  String get assistantLocalTitle => 'App guide';

  @override
  String get assistantLocalNotice =>
      'Only your current question goes to the app server. No external AI provider is used.';

  @override
  String get assistantLocalIntro =>
      'Choose a question about meals, calories or readings. You can also type “Suggest breakfast” or “What is the DASH diet?”';

  @override
  String get assistantLocalAction => 'Use the app guide only';

  @override
  String get assistantLocalRetry => 'Try with the app guide only';

  @override
  String get assistantProviderUnavailable =>
      'The AI provider could not complete your answer. Retry or use the app guide.';

  @override
  String get assistantProviderBlocked =>
      'This question could not be answered. Try a different nutrition question.';

  @override
  String get assistantStatusError =>
      'Could not check guide availability. Please retry.';

  @override
  String get assistantInterrupted => 'The reply was interrupted. Please retry.';

  @override
  String get assistantError => 'Could not get an answer. Try again.';

  @override
  String get assistantNetworkError => 'Connection failed. Check your internet.';

  @override
  String get assistantTimeout =>
      'The service is busy or the request timed out.';

  @override
  String get assistantDisabled =>
      'The assistant is not available for this account.';

  @override
  String get assistantStopped => 'Stopped waiting for the answer.';

  @override
  String get assistantStop => 'Stop response';

  @override
  String get assistantTooLong => 'Keep your question within 2000 characters.';

  @override
  String get assistantContextNotice =>
      'Recent messages are sent to the AI provider for context. Avoid personal details.';

  @override
  String get assistantCopySource => 'Copy source link';

  @override
  String get assistantHistoryFailed =>
      'The reply is visible but could not be saved locally.';

  @override
  String get assistantMic => 'Voice';

  @override
  String get assistantMicWhyTitle => 'We need the microphone to listen';

  @override
  String get assistantMicWhyBody =>
      'We turn your speech into text. The recording is uploaded and then deleted from the phone, and the question is not sent until you tap send.';

  @override
  String get assistantMicDenied => 'Microphone permission was not granted';

  @override
  String get assistantSwapDone => 'Swapped';

  @override
  String get assistantChipKcal => 'How many calories do I have left?';

  @override
  String get assistantChipNext => 'What\'s the next meal?';

  @override
  String get assistantChipReading => 'My last 7 days of readings';

  @override
  String get assistantChipSodium => 'How much salt is allowed a day?';

  @override
  String get assistantAskMeal => 'Ask about this meal';

  @override
  String get assistantToday => 'Today\'s view';

  @override
  String get adaptiveTitle => 'Calories from your real weight';

  @override
  String get adaptiveTrendLegend =>
      'Line: your weight trend (moving average). Dots: your weigh-ins.';

  @override
  String adaptiveInsufficient(
    Object logged,
    Object minDays,
    Object minWeights,
    Object percent,
    Object weights,
  ) {
    return 'We need at least $minDays days with your meals logged on $percent% of them, and $minWeights weigh-ins. So far: $logged logged days and $weights weigh-ins.';
  }

  @override
  String get adaptiveUnreliable =>
      'The numbers look incomplete, maybe some meals were not logged, so we suggest no change.';

  @override
  String adaptiveNoChange(Object target) {
    return 'Your real needs are close to the estimate, so your current target of $target kcal fits.';
  }

  @override
  String adaptiveCooldown(Object date) {
    return 'Your target changed recently. We will check again on $date.';
  }

  @override
  String get adaptiveAtLimit => 'Your target cannot safely change any further.';

  @override
  String adaptiveReason(
    Object change,
    Object current,
    Object days,
    Object estimated,
    Object intake,
  ) {
    return 'You logged $intake kcal a day on average and your weight changed $change in $days days, so your real needs are about $estimated kcal instead of $current.';
  }

  @override
  String adaptiveProposal(Object from, Object to) {
    return 'We suggest changing your daily target from $from to $to kcal.';
  }

  @override
  String get adaptiveNote =>
      'Nothing changes without your approval, and a change is at most 150 kcal a week.';

  @override
  String get adaptiveAccept => 'Use the new target';

  @override
  String get adaptiveLater => 'Not now';

  @override
  String get adaptiveAccepted => 'Your daily target was updated';

  @override
  String get adaptiveAcceptFailed =>
      'Could not update the target, try again later';

  @override
  String get reportTitle => 'Report for your dietitian';

  @override
  String get reportAccountRow => 'PDF report for your dietitian';

  @override
  String get reportIntro =>
      'A summary of what you logged in the app over the period you choose, to share with your dietitian or doctor.';

  @override
  String get reportPrivacy =>
      'The report is made on your phone and is not uploaded to any server. It does not include your e-mail. You choose who gets it.';

  @override
  String reportDays(Object days) {
    return 'Last $days days';
  }

  @override
  String reportPreview(Object logged, Object readings, Object weights) {
    return 'In this period: $logged logged days, $weights weigh-ins and $readings readings.';
  }

  @override
  String get reportShare => 'Create and share the report';

  @override
  String get reportBuilding => 'Preparing the report...';

  @override
  String get reportFailed => 'Could not create the report';

  @override
  String reportPeriod(Object days, Object from, Object to) {
    return 'Period: $from to $to ($days days)';
  }

  @override
  String reportGenerated(Object date) {
    return 'Created on $date';
  }

  @override
  String get reportDisclaimer =>
      'Data logged by the user in the NutriGuideAI app. Not a medical diagnosis.';

  @override
  String get reportProfile => 'Health profile';

  @override
  String get reportGoal => 'Goal';

  @override
  String get reportConditions => 'Health conditions';

  @override
  String get reportNone => 'None';

  @override
  String get reportSex => 'Sex';

  @override
  String get reportMale => 'Male';

  @override
  String get reportFemale => 'Female';

  @override
  String get reportHeight => 'Height';

  @override
  String get reportTarget => 'Daily calorie target';

  @override
  String get reportWeight => 'Weight';

  @override
  String reportWeightLine(
    Object change,
    Object count,
    Object first,
    Object last,
  ) {
    return 'First $first, last $last, change $change ($count weigh-ins).';
  }

  @override
  String get reportNoData => 'No data in this period.';

  @override
  String get reportBp => 'Blood pressure';

  @override
  String reportBpLine(Object count, Object diastolic, Object systolic) {
    return '$count readings, mean $systolic/$diastolic mmHg.';
  }

  @override
  String get reportGlucose => 'Blood glucose';

  @override
  String reportGlucoseLine(Object count, Object mean) {
    return '$count readings, mean $mean mg/dL.';
  }

  @override
  String reportFastingLine(Object mean) {
    return 'Mean fasting reading: $mean mg/dL.';
  }

  @override
  String get reportCategory => 'Category';

  @override
  String get reportCount => 'Count';

  @override
  String get reportAdherence => 'Plan adherence';

  @override
  String reportAdherenceLine(
    Object achieved,
    Object logged,
    Object missed,
    Object partial,
    Object rate,
  ) {
    return '$logged logged days: $achieved achieved, $partial partial, $missed not achieved. Adherence $rate%.';
  }

  @override
  String get reportNutrients =>
      'Calories and nutrients (daily mean on logged days)';

  @override
  String get reportItem => 'Item';

  @override
  String get reportMean => 'Mean';

  @override
  String get reportKnownDays => 'Known days';

  @override
  String get reportUnknownDays => 'Unknown days';

  @override
  String get reportEnergy => 'Calories (kcal)';

  @override
  String get reportTargetMean => 'Mean target';

  @override
  String get reportSodium => 'Sodium (mg)';

  @override
  String get reportSugars => 'Sugars (g)';

  @override
  String get reportSatFat => 'Saturated fat (g)';

  @override
  String get reportFiber => 'Fiber (g)';

  @override
  String get reportUnknownNote =>
      '\"Unknown\" means some meals that day have no known value for this nutrient, so the day is not counted as zero.';

  @override
  String get reportTopMeals => 'Most eaten meals';

  @override
  String reportTimes(Object count) {
    return '$count times';
  }

  @override
  String reportLessons(Object count) {
    return 'Lessons completed: $count';
  }

  @override
  String get reportSources =>
      'Blood pressure categories per AHA/ACC 2017 (unchanged in the 2025 guideline); glucose categories per the ADA Standards of Care. Nutrient values from USDA data.';

  @override
  String reportWeightDown(Object kg) {
    return 'down $kg';
  }

  @override
  String reportWeightUp(Object kg) {
    return 'up $kg';
  }

  @override
  String get ramadanAccountRow => 'Ramadan mode';

  @override
  String get ramadanTitle => 'Ramadan mode';

  @override
  String get ramadanIntro =>
      'When on, plans for the coming days have two meals: suhoor (40% of the day\'s calories) and iftar (45%), with one snack between them (15%). The day\'s target and the salt, sugar and fat limits stay the same.';

  @override
  String get ramadanSwitch => 'Turn on Ramadan mode';

  @override
  String get ramadanExistingPlans =>
      'Existing plans do not change; the mode applies to plans created from now on.';

  @override
  String get ramadanSuhoorTime => 'Suhoor time';

  @override
  String get ramadanIftarTime => 'Iftar time';

  @override
  String get ramadanTimesNote =>
      'The times are kept on your phone only and set meal times and their reminders. In Ramadan, water reminders are only between iftar and suhoor.';

  @override
  String get ramadanDiabetesWarning =>
      'You have diabetes: see your doctor before fasting to assess the risk and adjust your medicines and their timing. Stop fasting at once if blood glucose is below 70 or above 300 mg/dL, and measure again after 1 to 2 hours.';

  @override
  String get ramadanGeneralNote =>
      'Fasting is a personal health decision. If you have a heart condition or high blood pressure, ask your doctor before fasting, and drink water between iftar and suhoor.';

  @override
  String get ramadanSource =>
      'Source: IDF–DAR, Diabetes and Ramadan: Practical Guidelines 2021, and the IDF–DAR guide to a safe fast.';

  @override
  String get ramadanSaveFailed =>
      'Could not save Ramadan mode. Check the connection and try again.';

  @override
  String get ramadanOn => 'Ramadan mode is on: suhoor and iftar';

  @override
  String get mealSlotSuhoor => 'Suhoor';

  @override
  String get mealSlotIftar => 'Iftar';

  @override
  String get lessonTodayTitle => 'Today\'s task';

  @override
  String get lessonTodayOpen => 'A one-minute lesson';

  @override
  String get lessonTaskDone => 'Today\'s task is done';

  @override
  String get lessonTaskReadingMorning =>
      'Log a blood pressure reading before noon';

  @override
  String lessonTaskSodium(Object mg) {
    return 'Keep today\'s salt under $mg g';
  }

  @override
  String get lessonTaskAllMeals => 'Log every meal in today\'s plan';

  @override
  String get lessonTaskWater => 'Reach your water goal today';

  @override
  String get lessonTaskPostMeal => 'Log a glucose reading 2 hours after a meal';

  @override
  String get lessonTaskOther => 'Complete the lesson task';

  @override
  String get lessonTaskPending =>
      'The app checks your logs and marks it done by itself.';

  @override
  String get lessonTakeaway => 'Takeaway';

  @override
  String get lessonQuiz => 'Quick question';

  @override
  String get lessonQuizRight => 'Correct';

  @override
  String get lessonQuizWrong =>
      'Not this one; the lesson comes back in 3 days for review.';

  @override
  String get lessonTask => 'Your task today';

  @override
  String lessonSource(Object name) {
    return 'Source: $name';
  }

  @override
  String get lessonDraft => 'Draft for team review';

  @override
  String get lessonNext => 'Next';

  @override
  String get lessonFinish => 'Done';

  @override
  String get lessonAllDone =>
      'You have finished every lesson available to you. New lessons soon.';

  @override
  String get lessonReview => 'Review';

  @override
  String get lessonSaveFailed => 'Could not save your progress, try later.';

  @override
  String get cookTitle => 'What can I cook?';

  @override
  String get cookSubtitle =>
      'Pick your ingredients and we suggest meals that suit you';

  @override
  String get cookIntro =>
      'Pick the ingredients you have and we rank the catalog meals for you: the ones that use most of your ingredients first, then the closest to the calories you have left today. A meal that does not suit your allergies or condition never shows.';

  @override
  String get cookSearchHint => 'Search an ingredient';

  @override
  String get cookCommon => 'Common ingredients';

  @override
  String get cookSelected => 'You have';

  @override
  String get cookFind => 'Show meals';

  @override
  String cookHave(Object have, Object total) {
    return 'You have $have of $total';
  }

  @override
  String cookMissing(Object items) {
    return 'Missing: $items';
  }

  @override
  String get cookNothingMissing => 'You have every ingredient';

  @override
  String cookRemaining(Object kcal) {
    return '$kcal kcal left today';
  }

  @override
  String get cookEmpty =>
      'No suitable meal with these ingredients. Add another one.';

  @override
  String get cookAddToPlan => 'Add to plan';

  @override
  String cookAdded(Object slot) {
    return 'Added to today\'s plan instead of $slot';
  }

  @override
  String get cookNoSlot => 'Today\'s plan has no matching meal to replace.';

  @override
  String get cookRejected =>
      'It cannot be added to today\'s plan without going over your limits.';

  @override
  String get cookFailed => 'Could not connect, try later.';

  @override
  String get assistantTitle => 'Nutrition guide';

  @override
  String get assistantAsk => 'Ask the guide';

  @override
  String get assistantTodaySubtitle => 'Your nutrition assistant';

  @override
  String get assistantTodayCurrent =>
      'Ask about your current meal or its alternatives.';

  @override
  String get assistantTodayNext => 'Need help with your upcoming meal?';

  @override
  String get assistantTodaySummary =>
      'Review your daily summary and ask about your choices.';

  @override
  String get assistantTodayGeneral =>
      'Ask about healthy eating and food choices.';

  @override
  String get assistantChipCurrent => 'What are my current meal alternatives?';

  @override
  String get assistantLogMeal => 'Log a meal';

  @override
  String get assistantLogWater => 'Log water';

  @override
  String get assistantPhoto => 'Food photo';

  @override
  String get assistantLogProposal => 'Meal logging suggestion';

  @override
  String get assistantLogNotSaved =>
      'No meal was recorded. Choose the meal and portion, then confirm on the logging screen.';

  @override
  String get assistantProductTitle => 'Product evaluation';

  @override
  String get assistantProductMissing =>
      'No assessment is available for this product.';

  @override
  String get assistantProductGrade => 'Product grade';

  @override
  String get assistantProductScan => 'Open product scanner';

  @override
  String get assistantReadingsTitle => 'Recorded readings summary';

  @override
  String get assistantReadingsPeriod => 'Period in days:';

  @override
  String get assistantReadingBp => 'Approximate systolic average (mmHg)';

  @override
  String get assistantReadingGlucose => 'Approximate glucose average (mg/dL)';

  @override
  String get assistantReadingsCaution =>
      'These are descriptive values, not a diagnosis. Review original readings with your clinician if needed.';

  @override
  String get assistantReadingsOpen => 'View reading history';

  @override
  String get assistantProgress => 'Progress report';

  @override
  String get assistantRecipes => 'Browse recipes';

  @override
  String get assistantDeleteConfirmTitle => 'Delete conversation?';

  @override
  String get assistantDeleteConfirmBody =>
      'Messages will be deleted from this device. This cannot be undone.';

  @override
  String get assistantVoiceFailed =>
      'Recording or transcription failed. Please try again.';

  @override
  String get assistantVoiceEmpty =>
      'No clear speech was detected. Please try again.';

  @override
  String get assistantSpeak => 'Read answer aloud';

  @override
  String get assistantSpeechStop => 'Stop reading';

  @override
  String get assistantSpeechUnavailable =>
      'Speech is not available on this device or for this language.';

  @override
  String get assistantOnline => 'Ready for your questions';

  @override
  String get assistantNewChat => 'New chat';

  @override
  String get assistantIntro =>
      'Ask about your food, plan and readings. Numbers come from the app\'s data, not from guesses.';

  @override
  String get assistantThanks => 'Thanks for the feedback';

  @override
  String get assistantHelpful => 'Helpful answer';

  @override
  String get assistantNotHelpful => 'Not helpful';

  @override
  String get assistantTryInstead => 'I can help with these instead';

  @override
  String get assistantMealsTitle => 'Meals that fit you';

  @override
  String get assistantNoMeals => 'I found no suitable meal right now.';

  @override
  String get assistantNoOptions => 'No suitable replacement right now.';

  @override
  String get assistantSwapPick => 'Pick a replacement';

  @override
  String get assistantSwapFailed => 'Could not swap. Try again later.';

  @override
  String get assistantSwapRejected =>
      'This swap would go over today\'s limits.';

  @override
  String get assistantHistoryEmpty => 'No saved conversations yet.';

  @override
  String get assistantHistoryNote =>
      'Conversations are kept on your phone only.';

  @override
  String get swipeDelete => 'Delete';

  @override
  String get waterDeleted => 'Glass removed';

  @override
  String get undoAction => 'Undo';

  @override
  String saltGrams(String grams) {
    return '$grams g';
  }

  @override
  String saltWithSodium(String grams, String mg) {
    return '$grams g salt · $mg mg sodium';
  }

  @override
  String get reportSalt => 'Salt (g)';

  @override
  String get waterChooseAmount => 'Choose a water amount';

  @override
  String get waterQuickHint =>
      'Tap to choose an amount, or hold, slide and release to log.';

  @override
  String get waterDragHint =>
      'Slide to an amount and release. Release outside the options to cancel.';

  @override
  String get waterQuickStandard => 'Small bottle';

  @override
  String get waterQuickTitle => 'Quick log';

  @override
  String get waterIncreaseAmount => 'Increase amount by 50 ml';

  @override
  String get waterDecreaseAmount => 'Decrease amount by 50 ml';

  @override
  String get waterLoggingHelp => 'About water logging';

  @override
  String get onbBasicsSubtitle =>
      'Your body details and goal in one step. You can edit the details at any time.';

  @override
  String get onbBirthDate => 'Date of birth';

  @override
  String get onbRoutineTitle => 'Your day and preferences';

  @override
  String get onbRoutineSubtitle =>
      'Set your activity and routine, then open the details you need.';

  @override
  String get onbDetailsRequired => 'Complete the required details to continue';

  @override
  String get onbChooseHealth =>
      'Choose any conditions that apply, or “Nothing”';

  @override
  String get onbNoAllergies => 'No ingredients selected to avoid';

  @override
  String onbPaceSummary(String rate) {
    return '$rate kg per week';
  }

  @override
  String get onbHelp => 'More information';

  @override
  String get onbDifferentTimes =>
      'Choose different times for waking and sleeping';

  @override
  String get onbReviewDetails => 'Review details';

  @override
  String get uiSummaryInfoTitle => 'How do I read today’s summary?';

  @override
  String get uiSummaryInfoBody =>
      'Consumed is the total from the meals you logged today; remaining is what is left of your daily target. Logs saved on this device are included while waiting to sync. Nutrition values come from meal data and your account targets.';

  @override
  String get uiPlanInfoTitle => 'About your meal plan';

  @override
  String get uiPlanInfoBody =>
      'Your plan uses your account details, preferences and recorded health restrictions. Open any meal for details or choose from the available alternatives. The app checks the daily limits again when you swap a meal.';

  @override
  String get uiProgressSubtitle =>
      'Your meals, weight and milestones in one place';

  @override
  String get uiAccountSubtitle => 'Your details, preferences and app settings';

  @override
  String get waterHistory => 'History';

  @override
  String get waterCardGestureHint => 'Tap for amounts, or hold and slide';

  @override
  String get customNutritionCouldNotCompleteTheAction =>
      'Could not complete the action. Check your connection or refresh the plan.';

  @override
  String get customNutritionCancel => 'Cancel';

  @override
  String get customNutritionConfirm => 'Confirm';

  @override
  String get customNutritionServings => 'Servings';

  @override
  String get customNutritionDietitianPlanUserEntered =>
      'Dietitian plan (user-entered)';

  @override
  String get customNutritionPersonalPlan => 'Personal plan';

  @override
  String get customNutritionMealsLogged => 'meals logged';

  @override
  String get customNutritionPlannedEnergy => 'Planned energy';

  @override
  String get customNutritionIncomplete => 'Incomplete';

  @override
  String get customNutritionSeparatePlanTarget => 'Separate plan target';

  @override
  String get customNutritionPlannedPortion => 'Planned';

  @override
  String get customNutritionRecordedPortion => 'Amount eaten';

  @override
  String get customNutritionServings2 => 'servings';

  @override
  String get customNutritionAwaitingSyncOrReview => 'Awaiting sync or review';

  @override
  String get customNutritionUndo => 'Undo';

  @override
  String get customNutritionIAteIt => 'I ate it';

  @override
  String get customNutritionEditReplace => 'Edit / replace';

  @override
  String get customNutritionCorrectPortion => 'Correct portion';

  @override
  String get customNutritionUndoThisMealLog => 'Undo this meal log?';

  @override
  String get customNutritionYourEditsAreNotDietitian =>
      'Your edits are not dietitian-approved.';

  @override
  String get customNutritionAddPlannedMeal => 'Add planned meal';

  @override
  String get customNutritionReturnToSystemPlansFrom =>
      'Return to system plans from this date? Past logs will be retained.';

  @override
  String get customNutritionReturnToSystemPlan => 'Return to system plan';

  @override
  String get customNutritionChooseMatchingIngredient =>
      'Choose matching ingredient';

  @override
  String get customNutritionNoResults => 'No results';

  @override
  String get customNutritionCheckTheNameNumbersAnd =>
      'Check the name, numbers and meal format.';

  @override
  String get customNutritionCouldNotCompleteTheAction2 =>
      'Could not complete the action. Check connection or permissions and retry.';

  @override
  String get customNutritionReviewWarnings => 'Review warnings';

  @override
  String get customNutritionActivatePlan => 'Activate plan';

  @override
  String get customNutritionConfirmWarnings => 'Confirm warnings';

  @override
  String get customNutritionImportPhoto => 'Import photo';

  @override
  String get customNutritionThePhotoWillBeSent =>
      'The photo will be sent to the AI provider. Remove personal identifiers first. Review the extracted text before saving.';

  @override
  String get customNutritionImportPdf => 'Import PDF';

  @override
  String get customNutritionUpTo5PagesAnd =>
      'Up to 5 pages and 10 MB. Page images are sent to the AI provider, one request per page. Remove personal identifiers before selecting.';

  @override
  String get customNutritionSavedMeals => 'Saved meals';

  @override
  String get customNutritionNoSavedMeals => 'No saved meals';

  @override
  String get customNutritionSavedPlans => 'Saved plans';

  @override
  String get customNutritionNoSavedPlans => 'No saved plans';

  @override
  String get customNutritionCustomPlan => 'Custom plan';

  @override
  String get customNutritionCustomMeal => 'Custom meal';

  @override
  String get customNutritionOpenSavedItems => 'Open saved items';

  @override
  String get customNutritionName => 'Name';

  @override
  String get customNutritionPersonal => 'Personal';

  @override
  String get customNutritionDietitianUserEntered => 'Dietitian (user-entered)';

  @override
  String get customNutritionOneMealPerLineBlank =>
      'One meal per line; blank line between days. Optional: 08:00 | BREAKFAST | meal name. Paste and review text copied from PDF.';

  @override
  String get customNutritionExtractTextFromPhoto => 'Extract text from photo';

  @override
  String get customNutritionMealsToReview => 'Meals to review';

  @override
  String get customNutritionSeparatePlanTargetOptional =>
      'Separate plan target (optional)';

  @override
  String get customNutritionStartDate => 'Start date';

  @override
  String get customNutritionDays192 => 'Days (1–92)';

  @override
  String get customNutritionRepeatSchedule => 'Repeat schedule';

  @override
  String get customNutritionLeaveUnknownValuesBlankValues =>
      'Leave unknown values blank. Values per serving are user-entered.';

  @override
  String get customNutritionEnterIngredients => 'Enter ingredients';

  @override
  String get customNutritionIngredientName => 'Ingredient name';

  @override
  String get customNutritionGrams => 'Grams';

  @override
  String get customNutritionSearchCatalogAndAdd => 'Search catalog and add';

  @override
  String get customNutritionAddUnmatchedIngredient =>
      'Add unmatched ingredient';

  @override
  String get customNutritionEnergyKcal => 'Energy (kcal)';

  @override
  String get customNutritionProteinG => 'Protein (g)';

  @override
  String get customNutritionCarbsG => 'Carbs (g)';

  @override
  String get customNutritionFatG => 'Fat (g)';

  @override
  String get customNutritionFiberG => 'Fiber (g)';

  @override
  String get customNutritionSodiumMg => 'Sodium (mg)';

  @override
  String get customNutritionSugarsG => 'Sugars (g)';

  @override
  String get customNutritionSaturatedFatG => 'Saturated fat (g)';

  @override
  String get customNutritionPreviewPerServingValues =>
      'Preview per-serving values';

  @override
  String get customNutritionEnergyPerServing => 'Energy per serving';

  @override
  String get customNutritionCompleteData => 'Complete data';

  @override
  String get customNutritionIncompleteData => 'Incomplete data';

  @override
  String get customNutritionDeleteSavedMeal => 'Delete saved meal';

  @override
  String get customNutritionPastLogsWillRemain => 'Past logs will remain.';

  @override
  String get customNutritionDeleteFromLibrary => 'Delete from library';

  @override
  String get customNutritionOptionalTime => 'Optional time';

  @override
  String get customNutritionSaveToMyLibrary => 'Save to my library';

  @override
  String get customNutritionLogAsEaten => 'Log as eaten';

  @override
  String get customNutritionSaveDraftOnly => 'Save draft only';

  @override
  String get customNutritionSaveAndActivateAfterReview =>
      'Save and activate after review';

  @override
  String get customNutritionConfirmMeal => 'Confirm meal';

  @override
  String get customNutritionBreakfast => 'Breakfast';

  @override
  String get customNutritionLunch => 'Lunch';

  @override
  String get customNutritionDinner => 'Dinner';

  @override
  String get customNutritionSnack => 'Snack';

  @override
  String get customNutritionThisIsAUserEntered =>
      'This is a user-entered plan, not medical approval. Review values and allergies with your dietitian; app targets will not change.';

  @override
  String get customNutritionConfirmedIntake => 'Confirmed intake';

  @override
  String get customNutritionEnergy => 'Energy';

  @override
  String get customNutritionProtein => 'Protein';

  @override
  String get customNutritionCarbs => 'Carbs';

  @override
  String get customNutritionFat => 'Fat';

  @override
  String get customNutritionAppTarget => 'App target';

  @override
  String get customNutritionMeansIncompleteDataPendingLogs =>
      '— means incomplete data. Pending logs are not confirmed.';

  @override
  String get customNutritionManageCustomPlan => 'Manage custom plan';

  @override
  String get customNutritionLogOrSaveARecipe => 'Log or save a recipe';

  @override
  String get customNutritionEnterOrImportASchedule =>
      'Enter or import a schedule';

  @override
  String get customNutritionWhatIsMyPlanToday => 'What is my plan today';

  @override
  String get planTitleField => 'Plan name';

  @override
  String get planTitleHint => 'e.g. My weekly plan';

  @override
  String get planSource => 'Who created this plan?';

  @override
  String get planSelf => 'Me';

  @override
  String get planExpert => 'Dietitian';

  @override
  String get planMenu => 'Meal schedule';

  @override
  String get planDayLabel => 'Day';

  @override
  String get planAddDay => 'New day';

  @override
  String get planCopyDay => 'Copy day';

  @override
  String get planRemoveDay => 'Delete day';

  @override
  String get planRemoveMeal => 'Delete meal';

  @override
  String get planImport => 'Import';

  @override
  String get planPaste => 'Paste text';

  @override
  String get planPhoto => 'Photo';

  @override
  String get planParse => 'Review meals';

  @override
  String get planImportHelp =>
      'One meal per line. Leave a blank line between days. Check types and times after importing.';

  @override
  String get planExample =>
      '08:00 Breakfast: Eggs and toast\nLunch: Rice and chicken';

  @override
  String get planImportLine => 'Check meal name and time on line';

  @override
  String get planImportLimit =>
      'Enter 1–31 days, up to 20 meals per day and 12,000 characters in total.';

  @override
  String get planImportFailed =>
      'Could not extract text. Check the file, connection and vision service, or paste the text.';

  @override
  String get planAppend => 'Append imported days to your schedule';

  @override
  String get planReview => 'Review plan';

  @override
  String get planContinue => 'Continue to review';

  @override
  String get planEmptyDay => 'Add at least one meal for this day.';

  @override
  String get planMissing => 'Choose a meal type';

  @override
  String get planNameError => 'Enter a name of 1–120 characters.';

  @override
  String get planSlot => 'Meal type';

  @override
  String get planMealName => 'Meal name';

  @override
  String get planMealHint => 'e.g. Eggs and toast';

  @override
  String get planPortionError =>
      'Enter 0.001–10 servings, with up to three decimal places.';

  @override
  String get planSaveMeal => 'Save meal to schedule';

  @override
  String get planNutrition => 'Ingredients and nutrients';

  @override
  String get planUnknown => 'Calories unknown';

  @override
  String get planNoEstimate =>
      'A name alone cannot determine calories. Choose catalogue ingredients or enter per-serving values.';

  @override
  String get planTimeClear => 'Clear time';

  @override
  String get planEdit => 'Edit';

  @override
  String get planDates => 'Schedule dates';

  @override
  String get planEnd => 'Last day';

  @override
  String get planTarget => 'Daily plan target (optional)';

  @override
  String get planTargetHelp => 'kcal per day. Your app target stays the same.';

  @override
  String get planTargetError =>
      'Enter a value above 0 and up to 10,000, or leave blank.';

  @override
  String get planDuration => 'Total active days';

  @override
  String get planDurationError =>
      'Enter more days than the schedule length, up to 92, or turn off repeat.';

  @override
  String get planCycle => 'The schedule repeats in order through the last day.';

  @override
  String get planDayCount => 'Days in schedule';

  @override
  String get planMealCount => 'Meals';

  @override
  String get planConfirmPeriod =>
      'This schedule will replace the plan for the selected dates. Past logs are preserved.';

  @override
  String get planDraftDone => 'Saved to your plans without activating.';

  @override
  String get planActiveDone => 'Plan activated for the selected dates.';

  @override
  String get planDraftPending =>
      'Saved but not activated. Review the plan or retry activation.';

  @override
  String get planConflict =>
      'Plan saved but not activated. A planned meal was logged in this period. Choose a later start.';

  @override
  String get planDiscard => 'Discard unsaved changes?';

  @override
  String get planSavedUpdate => 'Saving will update the selected plan.';

  @override
  String get planWarnAllergen => 'Matches a recorded allergy';

  @override
  String get planWarnMissing => 'Ingredients could not be verified';

  @override
  String get planWarnExcluded => 'Contains an excluded ingredient';

  @override
  String get planWarnCondition => 'Review this dietary tag with a dietitian';

  @override
  String get planWarnLimits => 'Health limits could not be verified';

  @override
  String get planWarnEnergy => 'Incomplete energy data';

  @override
  String get planWarnNutrient => 'Unknown nutrient';

  @override
  String get planWarnMeal => 'Meal limit exceeded';

  @override
  String get planWarnDay => 'Daily limit exceeded';

  @override
  String get planAddMore => 'Add meal';

  @override
  String get planNumberError =>
      'Use a non-negative number with up to three decimal places.';

  @override
  String get planLimit => 'Schedule limit reached.';

  @override
  String get planSelectSource => 'Choose an import method';

  @override
  String get planByIngredients => 'From ingredients';

  @override
  String get planCheckActivation =>
      'Saved. Activation could not be confirmed. Check your schedule before retrying.';

  @override
  String get planIngredientError =>
      'Choose an ingredient and enter 0.001–3,000 grams. Up to 20 ingredients.';

  @override
  String get planPendingIngredient =>
      'Add the pending ingredient to the list or clear its fields before saving.';
}
