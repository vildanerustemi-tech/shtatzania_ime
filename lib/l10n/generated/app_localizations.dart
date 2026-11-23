import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sq.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('en'),
    Locale('sq'),
  ];

  /// No description provided for @appName.
  ///
  /// In sq, this message translates to:
  /// **'Shtatzënia Ime'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se vini'**
  String get welcome;

  /// No description provided for @selectLanguage.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se vini'**
  String get selectLanguage;

  /// No description provided for @chooseLanguage.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni gjuhën që dëshironi të përdorni.'**
  String get chooseLanguage;

  /// No description provided for @shqip.
  ///
  /// In sq, this message translates to:
  /// **'Shqip'**
  String get shqip;

  /// No description provided for @english.
  ///
  /// In sq, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @continueBtn.
  ///
  /// In sq, this message translates to:
  /// **'Vazhdo'**
  String get continueBtn;

  /// No description provided for @skip.
  ///
  /// In sq, this message translates to:
  /// **'Kalo'**
  String get skip;

  /// No description provided for @startNow.
  ///
  /// In sq, this message translates to:
  /// **'Fillo tani'**
  String get startNow;

  /// No description provided for @onboarding1Title.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja javore'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Desc.
  ///
  /// In sq, this message translates to:
  /// **'Ndiqni zhvillimin e bebit tuaj javë pas jave, me informacione të hollësishme dhe këshilla të vlefshme.'**
  String get onboarding1Desc;

  /// No description provided for @onboarding2Title.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti AI'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Desc.
  ///
  /// In sq, this message translates to:
  /// **'Merrni përgjigje të menjëhershme për pyetjet rreth shtatzënisë në çdo kohë.'**
  String get onboarding2Desc;

  /// No description provided for @onboarding3Title.
  ///
  /// In sq, this message translates to:
  /// **'Komuniteti'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Desc.
  ///
  /// In sq, this message translates to:
  /// **'Ndani përvojat tuaja dhe lidhuni me nëna të tjera në një mjedis të sigurt dhe mbështetës.'**
  String get onboarding3Desc;

  /// No description provided for @welcomeBack.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se u rikthyet!'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Vazhdoni rrugëtimin duke u identifikuar në llogarinë tuaj.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In sq, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In sq, this message translates to:
  /// **'Harruat fjalëkalimin?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In sq, this message translates to:
  /// **'Identifikohu'**
  String get login;

  /// No description provided for @dontHaveAccount.
  ///
  /// In sq, this message translates to:
  /// **'Nuk keni llogari?'**
  String get dontHaveAccount;

  /// No description provided for @signup.
  ///
  /// In sq, this message translates to:
  /// **'Regjistrohu'**
  String get signup;

  /// No description provided for @createAccount.
  ///
  /// In sq, this message translates to:
  /// **'Krijo llogari'**
  String get createAccount;

  /// No description provided for @signupSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Filloni rrugëtimin tuaj të mrekullueshëm me ne.'**
  String get signupSubtitle;

  /// No description provided for @fullName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i plotë (i nënës)'**
  String get fullName;

  /// No description provided for @babyNameOptional.
  ///
  /// In sq, this message translates to:
  /// **'Emri i bebit (opsional)'**
  String get babyNameOptional;

  /// No description provided for @confirmPassword.
  ///
  /// In sq, this message translates to:
  /// **'Konfirmo Fjalëkalimin'**
  String get confirmPassword;

  /// No description provided for @haveAccount.
  ///
  /// In sq, this message translates to:
  /// **'Keni llogari? Identifikohuni'**
  String get haveAccount;

  /// No description provided for @loginNow.
  ///
  /// In sq, this message translates to:
  /// **'Identifikohu tani'**
  String get loginNow;

  /// No description provided for @myPregnancy.
  ///
  /// In sq, this message translates to:
  /// **'SHTATZËNIA IME'**
  String get myPregnancy;

  /// No description provided for @helloMom.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se vini, {name}!'**
  String helloMom(String name);

  /// No description provided for @week.
  ///
  /// In sq, this message translates to:
  /// **'Java'**
  String get week;

  /// No description provided for @day.
  ///
  /// In sq, this message translates to:
  /// **'Dita'**
  String get day;

  /// No description provided for @dueDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e parashikuar e lindjes'**
  String get dueDate;

  /// No description provided for @quickTools.
  ///
  /// In sq, this message translates to:
  /// **'Mjetet e shpejta'**
  String get quickTools;

  /// No description provided for @all.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha'**
  String get all;

  /// No description provided for @allAction.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha'**
  String get allAction;

  /// No description provided for @allTools.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha mjetet'**
  String get allTools;

  /// No description provided for @discoverEverything.
  ///
  /// In sq, this message translates to:
  /// **'Zbuloni gjithçka që ju nevojitet'**
  String get discoverEverything;

  /// No description provided for @askAi.
  ///
  /// In sq, this message translates to:
  /// **'Pyet AI'**
  String get askAi;

  /// No description provided for @aiAssistant.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti AI'**
  String get aiAssistant;

  /// No description provided for @forum.
  ///
  /// In sq, this message translates to:
  /// **'Forumi'**
  String get forum;

  /// No description provided for @community.
  ///
  /// In sq, this message translates to:
  /// **'Komuniteti'**
  String get community;

  /// No description provided for @babyDevelopment.
  ///
  /// In sq, this message translates to:
  /// **'Zhvillimi i bebit'**
  String get babyDevelopment;

  /// No description provided for @babySizeAs.
  ///
  /// In sq, this message translates to:
  /// **'Madhësia e {size}'**
  String babySizeAs(String size);

  /// No description provided for @weight.
  ///
  /// In sq, this message translates to:
  /// **'Pesha'**
  String get weight;

  /// No description provided for @length.
  ///
  /// In sq, this message translates to:
  /// **'Gjatësia'**
  String get length;

  /// No description provided for @viewDevelopment.
  ///
  /// In sq, this message translates to:
  /// **'Shiko zhvillimin'**
  String get viewDevelopment;

  /// No description provided for @whoGuidelines.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzimet e OBSH-së'**
  String get whoGuidelines;

  /// No description provided for @medicalAdviceDesc.
  ///
  /// In sq, this message translates to:
  /// **'Këshilla mjekësore për çdo javë të shtatzënisë'**
  String get medicalAdviceDesc;

  /// No description provided for @viewGuidelines.
  ///
  /// In sq, this message translates to:
  /// **'Shiko udhëzimet'**
  String get viewGuidelines;

  /// No description provided for @babyMode.
  ///
  /// In sq, this message translates to:
  /// **'Modaliteti i bebit'**
  String get babyMode;

  /// No description provided for @fillAllFields.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem plotësoni të gjitha fushat'**
  String get fillAllFields;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimet nuk përputhen'**
  String get passwordsDontMatch;

  /// No description provided for @errorEmailInUse.
  ///
  /// In sq, this message translates to:
  /// **'Kjo adresë emaili është tashmë në përdorim.'**
  String get errorEmailInUse;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In sq, this message translates to:
  /// **'Adresa e emailit nuk është e vlefshme.'**
  String get errorInvalidEmail;

  /// No description provided for @errorWeakPassword.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi është shumë i dobët.'**
  String get errorWeakPassword;

  /// No description provided for @errorUserNotFound.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u gjet llogari me këtë adresë emaili.'**
  String get errorUserNotFound;

  /// No description provided for @errorWrongPassword.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi është i pasaktë.'**
  String get errorWrongPassword;

  /// No description provided for @errorNetwork.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolloni lidhjen me internetin.'**
  String get errorNetwork;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In sq, this message translates to:
  /// **'Shumë përpjekje. Provoni përsëri më vonë.'**
  String get errorTooManyRequests;

  /// No description provided for @whoOfficialGuidelines.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzimet zyrtare të OBSH-së'**
  String get whoOfficialGuidelines;

  /// No description provided for @pleaseLoginAgain.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem identifikohuni përsëri'**
  String get pleaseLoginAgain;

  /// No description provided for @mom.
  ///
  /// In sq, this message translates to:
  /// **'Nëna'**
  String get mom;

  /// No description provided for @welcomeGreeting.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se erdhe!'**
  String get welcomeGreeting;

  /// No description provided for @camera.
  ///
  /// In sq, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @bloodPressure.
  ///
  /// In sq, this message translates to:
  /// **'Presioni'**
  String get bloodPressure;

  /// No description provided for @reminders.
  ///
  /// In sq, this message translates to:
  /// **'Kujtesat'**
  String get reminders;

  /// No description provided for @calculator.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësi'**
  String get calculator;

  /// No description provided for @kicks.
  ///
  /// In sq, this message translates to:
  /// **'Goditjet'**
  String get kicks;

  /// No description provided for @ovulation.
  ///
  /// In sq, this message translates to:
  /// **'Ovulimi'**
  String get ovulation;

  /// No description provided for @glucose.
  ///
  /// In sq, this message translates to:
  /// **'Glukoza'**
  String get glucose;

  /// No description provided for @welcomeTitle.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se vini'**
  String get welcomeTitle;

  /// No description provided for @setupDescription.
  ///
  /// In sq, this message translates to:
  /// **'Konfiguro udhëtimin tënd të shtatzënisë'**
  String get setupDescription;

  /// No description provided for @setLmpDate.
  ///
  /// In sq, this message translates to:
  /// **'Vendos datën e menstruacioneve të fundit'**
  String get setLmpDate;

  /// No description provided for @aiKitchen.
  ///
  /// In sq, this message translates to:
  /// **'Kuzhina AI'**
  String get aiKitchen;

  /// No description provided for @nutritionTools.
  ///
  /// In sq, this message translates to:
  /// **'Mjetet e Ushqyerjes'**
  String get nutritionTools;

  /// No description provided for @educationAndTips.
  ///
  /// In sq, this message translates to:
  /// **'Edukimi & Këshilla'**
  String get educationAndTips;

  /// No description provided for @selfCareStartsHere.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi për veten fillon këtu'**
  String get selfCareStartsHere;

  /// No description provided for @newLabel.
  ///
  /// In sq, this message translates to:
  /// **'E RE'**
  String get newLabel;

  /// No description provided for @myTodayPlan.
  ///
  /// In sq, this message translates to:
  /// **'Plani im për sot'**
  String get myTodayPlan;

  /// No description provided for @aiMenuGenerationDesc.
  ///
  /// In sq, this message translates to:
  /// **'AI gjeneron menunë perfekte për fazën tuaj të shtatzënisë.'**
  String get aiMenuGenerationDesc;

  /// No description provided for @scanFood.
  ///
  /// In sq, this message translates to:
  /// **'Skano Ushqimin'**
  String get scanFood;

  /// No description provided for @aiAnalysis.
  ///
  /// In sq, this message translates to:
  /// **'Analiza AI'**
  String get aiAnalysis;

  /// No description provided for @aiRecipes.
  ///
  /// In sq, this message translates to:
  /// **'Receta AI'**
  String get aiRecipes;

  /// No description provided for @cookHealthy.
  ///
  /// In sq, this message translates to:
  /// **'Gatuaj shëndetshëm'**
  String get cookHealthy;

  /// No description provided for @diary.
  ///
  /// In sq, this message translates to:
  /// **'Ditari'**
  String get diary;

  /// No description provided for @myHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku im'**
  String get myHistory;

  /// No description provided for @hydration.
  ///
  /// In sq, this message translates to:
  /// **'Hidratimi'**
  String get hydration;

  /// No description provided for @trackWater.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e ujit'**
  String get trackWater;

  /// No description provided for @nutritionGuide.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzuesi i Ushqyerjes'**
  String get nutritionGuide;

  /// No description provided for @professionalWeeklyTips.
  ///
  /// In sq, this message translates to:
  /// **'Këshilla profesionale për çdo javë'**
  String get professionalWeeklyTips;

  /// No description provided for @educationalGuidance.
  ///
  /// In sq, this message translates to:
  /// **'UDHËZIM EDUKATIV'**
  String get educationalGuidance;

  /// No description provided for @aiNutritionDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Këshillat e AI janë vetëm për qëllime edukative. Konsultohuni me mjekun tuaj për çdo ndryshim në dietë.'**
  String get aiNutritionDisclaimer;

  /// No description provided for @personalizeNutrition.
  ///
  /// In sq, this message translates to:
  /// **'Personalizo ushqyerjen'**
  String get personalizeNutrition;

  /// No description provided for @completeNutritionProfileDesc.
  ///
  /// In sq, this message translates to:
  /// **'Plotësoni profilin tuaj ushqimor për të marrë këshilla të personalizuara nga AI ynë inteligjent.'**
  String get completeNutritionProfileDesc;

  /// No description provided for @startNowCaps.
  ///
  /// In sq, this message translates to:
  /// **'FILLO TANI'**
  String get startNowCaps;

  /// No description provided for @nutritionProfile.
  ///
  /// In sq, this message translates to:
  /// **'Profili ushqimor'**
  String get nutritionProfile;

  /// No description provided for @personalizePlan.
  ///
  /// In sq, this message translates to:
  /// **'Personalizo planin'**
  String get personalizePlan;

  /// No description provided for @tellUsMoreDesc.
  ///
  /// In sq, this message translates to:
  /// **'Na tregoni më shumë për veten, që AI të përgatisë këshilla të përshtatura për ju.'**
  String get tellUsMoreDesc;

  /// No description provided for @physicalData.
  ///
  /// In sq, this message translates to:
  /// **'TË DHËNAT FIZIKE'**
  String get physicalData;

  /// No description provided for @activityLevelLabel.
  ///
  /// In sq, this message translates to:
  /// **'NIVELI I AKTIVITETIT'**
  String get activityLevelLabel;

  /// No description provided for @foodPreferences.
  ///
  /// In sq, this message translates to:
  /// **'PREFERENCAT USHQIMORE'**
  String get foodPreferences;

  /// No description provided for @allergies.
  ///
  /// In sq, this message translates to:
  /// **'ALERGJITË'**
  String get allergies;

  /// No description provided for @saveProfile.
  ///
  /// In sq, this message translates to:
  /// **'RUAJ PROFILIN'**
  String get saveProfile;

  /// No description provided for @height.
  ///
  /// In sq, this message translates to:
  /// **'Gjatësia'**
  String get height;

  /// No description provided for @requiredField.
  ///
  /// In sq, this message translates to:
  /// **'E detyrueshme'**
  String get requiredField;

  /// No description provided for @sedentary.
  ///
  /// In sq, this message translates to:
  /// **'Jetë sedentare'**
  String get sedentary;

  /// No description provided for @sedentaryDesc.
  ///
  /// In sq, this message translates to:
  /// **'Pak ose aspak aktivitet'**
  String get sedentaryDesc;

  /// No description provided for @lightlyActive.
  ///
  /// In sq, this message translates to:
  /// **'Pak aktive'**
  String get lightlyActive;

  /// No description provided for @lightlyActiveDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ecje ose ushtrime 1–2 herë'**
  String get lightlyActiveDesc;

  /// No description provided for @moderate.
  ///
  /// In sq, this message translates to:
  /// **'Mesatarisht aktive'**
  String get moderate;

  /// No description provided for @moderateDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ushtrime 3–5 herë në javë'**
  String get moderateDesc;

  /// No description provided for @active.
  ///
  /// In sq, this message translates to:
  /// **'Aktive'**
  String get active;

  /// No description provided for @activeDesc.
  ///
  /// In sq, this message translates to:
  /// **'Aktivitet fizik intensiv'**
  String get activeDesc;

  /// No description provided for @vegetarian.
  ///
  /// In sq, this message translates to:
  /// **'Vegjetariane'**
  String get vegetarian;

  /// No description provided for @vegan.
  ///
  /// In sq, this message translates to:
  /// **'Vegane'**
  String get vegan;

  /// No description provided for @glutenFree.
  ///
  /// In sq, this message translates to:
  /// **'Pa gluten'**
  String get glutenFree;

  /// No description provided for @lactoseFree.
  ///
  /// In sq, this message translates to:
  /// **'Pa laktozë'**
  String get lactoseFree;

  /// No description provided for @mediterranean.
  ///
  /// In sq, this message translates to:
  /// **'Mesdhetare'**
  String get mediterranean;

  /// No description provided for @nuts.
  ///
  /// In sq, this message translates to:
  /// **'Fruta arrore'**
  String get nuts;

  /// No description provided for @eggs.
  ///
  /// In sq, this message translates to:
  /// **'Vezë'**
  String get eggs;

  /// No description provided for @milk.
  ///
  /// In sq, this message translates to:
  /// **'Qumësht'**
  String get milk;

  /// No description provided for @wheat.
  ///
  /// In sq, this message translates to:
  /// **'Grurë'**
  String get wheat;

  /// No description provided for @fish.
  ///
  /// In sq, this message translates to:
  /// **'Peshk'**
  String get fish;

  /// No description provided for @wellnessAI.
  ///
  /// In sq, this message translates to:
  /// **'Mirëqenia AI'**
  String get wellnessAI;

  /// No description provided for @aiPregnancyScan.
  ///
  /// In sq, this message translates to:
  /// **'Skanimi AI'**
  String get aiPregnancyScan;

  /// No description provided for @home.
  ///
  /// In sq, this message translates to:
  /// **'Ballina'**
  String get home;

  /// No description provided for @weeks.
  ///
  /// In sq, this message translates to:
  /// **'Javë'**
  String get weeks;

  /// No description provided for @baby.
  ///
  /// In sq, this message translates to:
  /// **'Bebi'**
  String get baby;

  /// No description provided for @profile.
  ///
  /// In sq, this message translates to:
  /// **'Profili'**
  String get profile;

  /// No description provided for @daysRemaining.
  ///
  /// In sq, this message translates to:
  /// **'{count} ditë'**
  String daysRemaining(int count);

  /// No description provided for @babyWelcome.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se erdhe, bebush! 💖'**
  String get babyWelcome;

  /// No description provided for @birthDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e lindjes'**
  String get birthDate;

  /// No description provided for @weeklyDevelopmentSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Zhvillimi javor i bebit'**
  String get weeklyDevelopmentSubtitle;

  /// No description provided for @everyWeekNewChanges.
  ///
  /// In sq, this message translates to:
  /// **'Ndryshime të reja çdo javë'**
  String get everyWeekNewChanges;

  /// No description provided for @remainingDays.
  ///
  /// In sq, this message translates to:
  /// **'Ditët e mbetura'**
  String get remainingDays;

  /// No description provided for @weekLabel.
  ///
  /// In sq, this message translates to:
  /// **'Java {week}'**
  String weekLabel(int week);

  /// No description provided for @dayLabel.
  ///
  /// In sq, this message translates to:
  /// **'Dita {day}'**
  String dayLabel(int day);

  /// No description provided for @ai.
  ///
  /// In sq, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @errorGeneric.
  ///
  /// In sq, this message translates to:
  /// **'Gabim: {error}'**
  String errorGeneric(String error);

  /// No description provided for @babySizes.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami,Fara susami,Fara susami,Fara susami,Fara susami,Ulliri i gjelbër,Ulliri,Mjedër,Rrush,Luleshtrydhe,Kumbull,Lime,Kivi,Limon,Mollë,Dardhë,Karrotë,Mango,Banane,Patate e ëmbël,Patate,Papaja,Patëllxhan,Patëllxhan,Misër,Misër,Kokos,Lulelakër,Lulelakër,Lulelakër,Ananas,Ananas,Pjepër,Pjepër,Shalqi,Shalqi,Kungull,Kungull,Kungull,Kungull'**
  String get babySizes;

  /// No description provided for @size1.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami'**
  String get size1;

  /// No description provided for @size2.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami'**
  String get size2;

  /// No description provided for @size3.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami'**
  String get size3;

  /// No description provided for @size4.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami'**
  String get size4;

  /// No description provided for @size5.
  ///
  /// In sq, this message translates to:
  /// **'Fara susami'**
  String get size5;

  /// No description provided for @size6.
  ///
  /// In sq, this message translates to:
  /// **'Ulliri i gjelbër'**
  String get size6;

  /// No description provided for @size7.
  ///
  /// In sq, this message translates to:
  /// **'Ulliri'**
  String get size7;

  /// No description provided for @size8.
  ///
  /// In sq, this message translates to:
  /// **'Mjedër'**
  String get size8;

  /// No description provided for @size9.
  ///
  /// In sq, this message translates to:
  /// **'Rrush'**
  String get size9;

  /// No description provided for @size10.
  ///
  /// In sq, this message translates to:
  /// **'Luleshtrydhe'**
  String get size10;

  /// No description provided for @size11.
  ///
  /// In sq, this message translates to:
  /// **'Kumbull'**
  String get size11;

  /// No description provided for @size12.
  ///
  /// In sq, this message translates to:
  /// **'Lime'**
  String get size12;

  /// No description provided for @size13.
  ///
  /// In sq, this message translates to:
  /// **'Kivi'**
  String get size13;

  /// No description provided for @size14.
  ///
  /// In sq, this message translates to:
  /// **'Limon'**
  String get size14;

  /// No description provided for @size15.
  ///
  /// In sq, this message translates to:
  /// **'Mollë'**
  String get size15;

  /// No description provided for @size16.
  ///
  /// In sq, this message translates to:
  /// **'Dardhë'**
  String get size16;

  /// No description provided for @size17.
  ///
  /// In sq, this message translates to:
  /// **'Karrotë'**
  String get size17;

  /// No description provided for @size18.
  ///
  /// In sq, this message translates to:
  /// **'Mango'**
  String get size18;

  /// No description provided for @size19.
  ///
  /// In sq, this message translates to:
  /// **'Banane'**
  String get size19;

  /// No description provided for @size20.
  ///
  /// In sq, this message translates to:
  /// **'Patate e ëmbël'**
  String get size20;

  /// No description provided for @size21.
  ///
  /// In sq, this message translates to:
  /// **'Patate'**
  String get size21;

  /// No description provided for @size22.
  ///
  /// In sq, this message translates to:
  /// **'Papaja'**
  String get size22;

  /// No description provided for @size23.
  ///
  /// In sq, this message translates to:
  /// **'Patëllxhan'**
  String get size23;

  /// No description provided for @size24.
  ///
  /// In sq, this message translates to:
  /// **'Patëllxhan'**
  String get size24;

  /// No description provided for @size25.
  ///
  /// In sq, this message translates to:
  /// **'Misër'**
  String get size25;

  /// No description provided for @size26.
  ///
  /// In sq, this message translates to:
  /// **'Misër'**
  String get size26;

  /// No description provided for @size27.
  ///
  /// In sq, this message translates to:
  /// **'Kokos'**
  String get size27;

  /// No description provided for @size28.
  ///
  /// In sq, this message translates to:
  /// **'Lulelakër'**
  String get size28;

  /// No description provided for @size29.
  ///
  /// In sq, this message translates to:
  /// **'Lulelakër'**
  String get size29;

  /// No description provided for @size30.
  ///
  /// In sq, this message translates to:
  /// **'Lulelakër'**
  String get size30;

  /// No description provided for @size31.
  ///
  /// In sq, this message translates to:
  /// **'Ananas'**
  String get size31;

  /// No description provided for @size32.
  ///
  /// In sq, this message translates to:
  /// **'Ananas'**
  String get size32;

  /// No description provided for @size33.
  ///
  /// In sq, this message translates to:
  /// **'Pjepër'**
  String get size33;

  /// No description provided for @size34.
  ///
  /// In sq, this message translates to:
  /// **'Pjepër'**
  String get size34;

  /// No description provided for @size35.
  ///
  /// In sq, this message translates to:
  /// **'Shalqi'**
  String get size35;

  /// No description provided for @size36.
  ///
  /// In sq, this message translates to:
  /// **'Shalqi'**
  String get size36;

  /// No description provided for @size37.
  ///
  /// In sq, this message translates to:
  /// **'Kungull'**
  String get size37;

  /// No description provided for @size38.
  ///
  /// In sq, this message translates to:
  /// **'Kungull'**
  String get size38;

  /// No description provided for @size39.
  ///
  /// In sq, this message translates to:
  /// **'Kungull'**
  String get size39;

  /// No description provided for @size40.
  ///
  /// In sq, this message translates to:
  /// **'Kungull'**
  String get size40;

  /// No description provided for @weeklyJourney.
  ///
  /// In sq, this message translates to:
  /// **'Rrugëtimi javor'**
  String get weeklyJourney;

  /// No description provided for @trimesterLabel.
  ///
  /// In sq, this message translates to:
  /// **'Tremujori {number}'**
  String trimesterLabel(int number);

  /// No description provided for @couldNotOpenLink.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të hapej lidhja: {url}'**
  String couldNotOpenLink(String url);

  /// No description provided for @sizeLabel.
  ///
  /// In sq, this message translates to:
  /// **'Madhësia'**
  String get sizeLabel;

  /// No description provided for @motherChanges.
  ///
  /// In sq, this message translates to:
  /// **'Ndryshimet te nëna'**
  String get motherChanges;

  /// No description provided for @weeklyTip.
  ///
  /// In sq, this message translates to:
  /// **'Këshilla javore'**
  String get weeklyTip;

  /// No description provided for @additionalDetails.
  ///
  /// In sq, this message translates to:
  /// **'Detaje shtesë'**
  String get additionalDetails;

  /// No description provided for @readMore.
  ///
  /// In sq, this message translates to:
  /// **'Lexo më shumë'**
  String get readMore;

  /// No description provided for @readLess.
  ///
  /// In sq, this message translates to:
  /// **'Lexo më pak'**
  String get readLess;

  /// No description provided for @disclaimerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Shënim i rëndësishëm:'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerDesc.
  ///
  /// In sq, this message translates to:
  /// **'Kjo përmbajtje është vetëm për informim dhe nuk zëvendëson këshillën, diagnozën ose trajtimin nga profesionistët shëndetësorë.'**
  String get disclaimerDesc;

  /// No description provided for @sources.
  ///
  /// In sq, this message translates to:
  /// **'Burimet:'**
  String get sources;

  /// No description provided for @sourceNhs.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzuesi i shtatzënisë nga NHS'**
  String get sourceNhs;

  /// No description provided for @sourceMayo.
  ///
  /// In sq, this message translates to:
  /// **'Mayo Clinic – Shtatzënia javë pas jave'**
  String get sourceMayo;

  /// No description provided for @searchGuidelinesHint.
  ///
  /// In sq, this message translates to:
  /// **'Kërko udhëzime...'**
  String get searchGuidelinesHint;

  /// No description provided for @nutrition.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja'**
  String get nutrition;

  /// No description provided for @physicalActivity.
  ///
  /// In sq, this message translates to:
  /// **'Aktiviteti fizik'**
  String get physicalActivity;

  /// No description provided for @clinicalCare.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi klinik'**
  String get clinicalCare;

  /// No description provided for @mentalHealth.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti mendor'**
  String get mentalHealth;

  /// No description provided for @lifestyle.
  ///
  /// In sq, this message translates to:
  /// **'Stili i jetesës'**
  String get lifestyle;

  /// No description provided for @today.
  ///
  /// In sq, this message translates to:
  /// **'Sot'**
  String get today;

  /// No description provided for @source.
  ///
  /// In sq, this message translates to:
  /// **'Burimi'**
  String get source;

  /// No description provided for @recommendedByWho.
  ///
  /// In sq, this message translates to:
  /// **'Rekomanduar nga OBSH'**
  String get recommendedByWho;

  /// No description provided for @critical.
  ///
  /// In sq, this message translates to:
  /// **'KRITIKE'**
  String get critical;

  /// No description provided for @noResultsFound.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u gjetën rezultate'**
  String get noResultsFound;

  /// No description provided for @tryOtherKeywords.
  ///
  /// In sq, this message translates to:
  /// **'Provoni të kërkoni me fjalë të tjera.'**
  String get tryOtherKeywords;

  /// No description provided for @errorLoadingData.
  ///
  /// In sq, this message translates to:
  /// **'Gabim gjatë ngarkimit të të dhënave'**
  String get errorLoadingData;

  /// No description provided for @educationalDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Ky informacion është vetëm për qëllime edukative dhe nuk zëvendëson këshillën mjekësore.'**
  String get educationalDisclaimer;

  /// No description provided for @dueDateLabel.
  ///
  /// In sq, this message translates to:
  /// **'{label}: {date}'**
  String dueDateLabel(String label, String date);

  /// No description provided for @toolsAndTracking.
  ///
  /// In sq, this message translates to:
  /// **'Mjetet & Ndjekja'**
  String get toolsAndTracking;

  /// No description provided for @dailyAiCoach.
  ///
  /// In sq, this message translates to:
  /// **'Trajneri AI'**
  String get dailyAiCoach;

  /// No description provided for @shoppingAssistant.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti i Blerjeve'**
  String get shoppingAssistant;

  /// No description provided for @shoppingSafetySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Bëni zgjedhje më të sigurta për nënën dhe bebin.'**
  String get shoppingSafetySubtitle;

  /// No description provided for @scanAction.
  ///
  /// In sq, this message translates to:
  /// **'Skano'**
  String get scanAction;

  /// No description provided for @shoppingProductLabel.
  ///
  /// In sq, this message translates to:
  /// **'Produkti'**
  String get shoppingProductLabel;

  /// No description provided for @shoppingUploadAction.
  ///
  /// In sq, this message translates to:
  /// **'Ngarko'**
  String get shoppingUploadAction;

  /// No description provided for @shoppingFromGallery.
  ///
  /// In sq, this message translates to:
  /// **'nga galeria'**
  String get shoppingFromGallery;

  /// No description provided for @shoppingManagePurchases.
  ///
  /// In sq, this message translates to:
  /// **'Menaxho blerjet'**
  String get shoppingManagePurchases;

  /// No description provided for @shoppingMyList.
  ///
  /// In sq, this message translates to:
  /// **'Lista ime e blerjeve'**
  String get shoppingMyList;

  /// No description provided for @shoppingFavoriteProducts.
  ///
  /// In sq, this message translates to:
  /// **'Produktet e preferuara'**
  String get shoppingFavoriteProducts;

  /// No description provided for @shoppingAnalyzingProduct.
  ///
  /// In sq, this message translates to:
  /// **'AI po analizon produktin...'**
  String get shoppingAnalyzingProduct;

  /// No description provided for @shoppingProcessingTimeDesc.
  ///
  /// In sq, this message translates to:
  /// **'Kjo mund të zgjasë disa sekonda'**
  String get shoppingProcessingTimeDesc;

  /// No description provided for @shoppingOrganizeNeedsDesc.
  ///
  /// In sq, this message translates to:
  /// **'Organizoni nevojat e bebit'**
  String get shoppingOrganizeNeedsDesc;

  /// No description provided for @shoppingSavedScansDesc.
  ///
  /// In sq, this message translates to:
  /// **'Skanimet tuaja të ruajtura'**
  String get shoppingSavedScansDesc;

  /// No description provided for @shoppingAiDisclaimerDesc.
  ///
  /// In sq, this message translates to:
  /// **'Kjo analizë është krijuar nga AI për qëllime edukative. Konsultohuni gjithmonë me profesionistë për produktet e bebit.'**
  String get shoppingAiDisclaimerDesc;

  /// No description provided for @shoppingAiResultTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rezultati i AI'**
  String get shoppingAiResultTitle;

  /// No description provided for @shoppingSafetyAssessment.
  ///
  /// In sq, this message translates to:
  /// **'VLERËSIMI I SIGURISË'**
  String get shoppingSafetyAssessment;

  /// No description provided for @shoppingSafeChoice.
  ///
  /// In sq, this message translates to:
  /// **'Zgjedhje e sigurt'**
  String get shoppingSafeChoice;

  /// No description provided for @shoppingCheckDetails.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolloni detajet'**
  String get shoppingCheckDetails;

  /// No description provided for @shoppingNeedsAttention.
  ///
  /// In sq, this message translates to:
  /// **'Kërkon vëmendje'**
  String get shoppingNeedsAttention;

  /// No description provided for @shoppingAiSummaryHeader.
  ///
  /// In sq, this message translates to:
  /// **'💡 Përmbledhja e AI'**
  String get shoppingAiSummaryHeader;

  /// No description provided for @shoppingPositivePointsHeader.
  ///
  /// In sq, this message translates to:
  /// **'✅ Pikat pozitive'**
  String get shoppingPositivePointsHeader;

  /// No description provided for @shoppingThingsToCheckHeader.
  ///
  /// In sq, this message translates to:
  /// **'⚠️ Çfarë duhet kontrolluar'**
  String get shoppingThingsToCheckHeader;

  /// No description provided for @shoppingDoctorQuestionsHeader.
  ///
  /// In sq, this message translates to:
  /// **'❓ Pyetje për pediatrin'**
  String get shoppingDoctorQuestionsHeader;

  /// No description provided for @shoppingAddToListAction.
  ///
  /// In sq, this message translates to:
  /// **'SHTO NË LISTËN E BLERJEVE'**
  String get shoppingAddToListAction;

  /// No description provided for @shoppingRatingSafe.
  ///
  /// In sq, this message translates to:
  /// **'🟢 Zgjedhje e mirë'**
  String get shoppingRatingSafe;

  /// No description provided for @shoppingRatingCautious.
  ///
  /// In sq, this message translates to:
  /// **'🟡 Kontrolloni detajet'**
  String get shoppingRatingCautious;

  /// No description provided for @shoppingRatingAttention.
  ///
  /// In sq, this message translates to:
  /// **'🔴 Kërkon vëmendje'**
  String get shoppingRatingAttention;

  /// No description provided for @shoppingItemAddedToCart.
  ///
  /// In sq, this message translates to:
  /// **'Produkti u shtua në listën e blerjeve!'**
  String get shoppingItemAddedToCart;

  /// No description provided for @shoppingCategoryNewborn.
  ///
  /// In sq, this message translates to:
  /// **'I porsalindur'**
  String get shoppingCategoryNewborn;

  /// No description provided for @shoppingCategory0to3Months.
  ///
  /// In sq, this message translates to:
  /// **'0–3 muaj'**
  String get shoppingCategory0to3Months;

  /// No description provided for @shoppingCategory3to6Months.
  ///
  /// In sq, this message translates to:
  /// **'3–6 muaj'**
  String get shoppingCategory3to6Months;

  /// No description provided for @shoppingCategoryHospitalBag.
  ///
  /// In sq, this message translates to:
  /// **'Çanta e spitalit'**
  String get shoppingCategoryHospitalBag;

  /// No description provided for @shoppingCategoryFood.
  ///
  /// In sq, this message translates to:
  /// **'Ushqim'**
  String get shoppingCategoryFood;

  /// No description provided for @shoppingCategoryCosmetics.
  ///
  /// In sq, this message translates to:
  /// **'Kozmetikë'**
  String get shoppingCategoryCosmetics;

  /// No description provided for @shoppingShareTitle.
  ///
  /// In sq, this message translates to:
  /// **'Analiza AI për produktin: {name}'**
  String shoppingShareTitle(String name);

  /// No description provided for @shoppingShareRating.
  ///
  /// In sq, this message translates to:
  /// **'Vlerësimi: {rating}'**
  String shoppingShareRating(String rating);

  /// No description provided for @shoppingShareSummary.
  ///
  /// In sq, this message translates to:
  /// **'Përmbledhja: {summary}'**
  String shoppingShareSummary(String summary);

  /// No description provided for @shoppingShareFooter.
  ///
  /// In sq, this message translates to:
  /// **'Zbuluar me ndihmën e AI në aplikacionin \"Shtatzania Ime\".'**
  String get shoppingShareFooter;

  /// No description provided for @anulo.
  ///
  /// In sq, this message translates to:
  /// **'Anulo'**
  String get anulo;

  /// No description provided for @aiDisclaimerPopupTitle.
  ///
  /// In sq, this message translates to:
  /// **'Njoftim për asistentin AI'**
  String get aiDisclaimerPopupTitle;

  /// No description provided for @aiDisclaimerPopupText.
  ///
  /// In sq, this message translates to:
  /// **'Ky asistent AI ofron vetëm informacione dhe përmbajtje edukative.\n\nPërgjigjet e AI mund të mos jenë gjithmonë të sakta dhe nuk duhet të konsiderohen si këshilla, diagnozë apo trajtim mjekësor.\n\nMos u mbështetni te përgjigjet e AI për emergjenca ose vendime të rëndësishme shëndetësore. Gjithmonë konsultohuni me një profesionist të kualifikuar shëndetësor.\n\nDuke vazhduar, pranoni ta përdorni asistentin AI me përgjegjësi dhe të respektoni rregullat e komunitetit.'**
  String get aiDisclaimerPopupText;

  /// No description provided for @aiDisclaimerPopupAgree.
  ///
  /// In sq, this message translates to:
  /// **'E kuptoj dhe pajtohem'**
  String get aiDisclaimerPopupAgree;

  /// No description provided for @aiTermsOfUse.
  ///
  /// In sq, this message translates to:
  /// **'Kushtet e përdorimit'**
  String get aiTermsOfUse;

  /// No description provided for @aiPrivacyPolicy.
  ///
  /// In sq, this message translates to:
  /// **'Politika e privatësisë'**
  String get aiPrivacyPolicy;

  /// No description provided for @shoppingNewProduct.
  ///
  /// In sq, this message translates to:
  /// **'Produkt i ri'**
  String get shoppingNewProduct;

  /// No description provided for @shoppingProductName.
  ///
  /// In sq, this message translates to:
  /// **'EMRI I PRODUKTIT'**
  String get shoppingProductName;

  /// No description provided for @shoppingProductNameHint.
  ///
  /// In sq, this message translates to:
  /// **'p.sh. karrocë, pelena etj.'**
  String get shoppingProductNameHint;

  /// No description provided for @shoppingCategoryLabel.
  ///
  /// In sq, this message translates to:
  /// **'KATEGORIA'**
  String get shoppingCategoryLabel;

  /// No description provided for @shoppingAddAction.
  ///
  /// In sq, this message translates to:
  /// **'SHTO NË LISTË'**
  String get shoppingAddAction;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Lista juaj është bosh'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni produktet që ju nevojiten për bebin.'**
  String get shoppingEmptySubtitle;

  /// No description provided for @shoppingProgressTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria e blerjeve'**
  String get shoppingProgressTitle;

  /// No description provided for @shoppingCompleteCongrats.
  ///
  /// In sq, this message translates to:
  /// **'Urime! I keni përfunduar të gjitha blerjet.'**
  String get shoppingCompleteCongrats;

  /// No description provided for @shoppingIncompleteStatus.
  ///
  /// In sq, this message translates to:
  /// **'Edhe pak dhe e përfundoni listën.'**
  String get shoppingIncompleteStatus;

  /// No description provided for @shoppingFavoritesTitle.
  ///
  /// In sq, this message translates to:
  /// **'Të preferuarat'**
  String get shoppingFavoritesTitle;

  /// No description provided for @shoppingHistoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Historiku'**
  String get shoppingHistoryTitle;

  /// No description provided for @shoppingNoFavoritesTitle.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka të preferuara'**
  String get shoppingNoFavoritesTitle;

  /// No description provided for @shoppingNoHistoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Historiku është bosh'**
  String get shoppingNoHistoryTitle;

  /// No description provided for @shoppingNoFavoritesSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni produktet tuaja të preferuara duke i skanuar.'**
  String get shoppingNoFavoritesSubtitle;

  /// No description provided for @shoppingNoHistorySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Filloni të skanoni produkte për të parë historikun këtu.'**
  String get shoppingNoHistorySubtitle;

  /// No description provided for @shoppingAddProduct.
  ///
  /// In sq, this message translates to:
  /// **'SHTO PRODUKT'**
  String get shoppingAddProduct;

  /// No description provided for @hospitalBagTitle.
  ///
  /// In sq, this message translates to:
  /// **'Çanta e Spitalit'**
  String get hospitalBagTitle;

  /// No description provided for @hospitalBagShareTitle.
  ///
  /// In sq, this message translates to:
  /// **'Checklist-i im i çantës së spitalit (Përgatitja: {progress}%)'**
  String hospitalBagShareTitle(int progress);

  /// No description provided for @hospitalBagResetTooltip.
  ///
  /// In sq, this message translates to:
  /// **'Rifillo listën'**
  String get hospitalBagResetTooltip;

  /// No description provided for @hospitalBagResetTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rifillo Listën?'**
  String get hospitalBagResetTitle;

  /// No description provided for @hospitalBagResetDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ky veprim do të fshijë ecurinë aktuale dhe do t’ju lejojë të krijoni një listë të re me AI.'**
  String get hospitalBagResetDesc;

  /// No description provided for @hospitalBagRestartBtn.
  ///
  /// In sq, this message translates to:
  /// **'RIFILLO'**
  String get hospitalBagRestartBtn;

  /// No description provided for @hospitalBagReady.
  ///
  /// In sq, this message translates to:
  /// **'GATI'**
  String get hospitalBagReady;

  /// No description provided for @hospitalBagReadiness.
  ///
  /// In sq, this message translates to:
  /// **'Gatishmëria'**
  String get hospitalBagReadiness;

  /// No description provided for @hospitalBagSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Jeni 100% e përgatitur për spital! 🎉'**
  String get hospitalBagSuccess;

  /// No description provided for @hospitalBagPending.
  ///
  /// In sq, this message translates to:
  /// **'Keni ende disa artikuj për të përfunduar.'**
  String get hospitalBagPending;

  /// No description provided for @hospitalBagAiTip.
  ///
  /// In sq, this message translates to:
  /// **'KËSHILLA AI'**
  String get hospitalBagAiTip;

  /// No description provided for @hospitalBagAiTipDesc.
  ///
  /// In sq, this message translates to:
  /// **'Mbajeni çantën në një vend lehtësisht të aksesueshëm dhe njoftoni partnerin për vendndodhjen e saj.'**
  String get hospitalBagAiTipDesc;

  /// No description provided for @hospitalBagEssential.
  ///
  /// In sq, this message translates to:
  /// **'THELBËSORE'**
  String get hospitalBagEssential;

  /// No description provided for @hospitalBagPreparing.
  ///
  /// In sq, this message translates to:
  /// **'AI po përgatit listën...'**
  String get hospitalBagPreparing;

  /// No description provided for @hospitalBagPersonalizing.
  ///
  /// In sq, this message translates to:
  /// **'Personalizimi bazuar në sezon dhe lindje'**
  String get hospitalBagPersonalizing;

  /// No description provided for @hospitalBagEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Çanta e spitalit është bosh'**
  String get hospitalBagEmptyTitle;

  /// No description provided for @hospitalBagEmptyDesc.
  ///
  /// In sq, this message translates to:
  /// **'Lejoni AI të gjenerojë një listë të personalizuar të çdo gjëje që ju nevojitet për veten dhe bebin në spital.'**
  String get hospitalBagEmptyDesc;

  /// No description provided for @hospitalBagCreateBtn.
  ///
  /// In sq, this message translates to:
  /// **'KRIJO LISTËN ME AI'**
  String get hospitalBagCreateBtn;

  /// No description provided for @hospitalBagAiPersonalization.
  ///
  /// In sq, this message translates to:
  /// **'Personalizimi AI'**
  String get hospitalBagAiPersonalization;

  /// No description provided for @hospitalBagOnboardingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Përgatituni për ditën e madhe'**
  String get hospitalBagOnboardingTitle;

  /// No description provided for @hospitalBagOnboardingDesc.
  ///
  /// In sq, this message translates to:
  /// **'Na tregoni detajet në mënyrë që AI të krijojë listën perfekte për ju dhe bebin.'**
  String get hospitalBagOnboardingDesc;

  /// No description provided for @hospitalBagDeliveryType.
  ///
  /// In sq, this message translates to:
  /// **'LLOJI I LINDJES'**
  String get hospitalBagDeliveryType;

  /// No description provided for @hospitalBagBabyGender.
  ///
  /// In sq, this message translates to:
  /// **'GJINIA E BEBIT'**
  String get hospitalBagBabyGender;

  /// No description provided for @hospitalBagSeason.
  ///
  /// In sq, this message translates to:
  /// **'SEZONI I LINDJES'**
  String get hospitalBagSeason;

  /// No description provided for @hospitalBagStay.
  ///
  /// In sq, this message translates to:
  /// **'QËNDRIMI NË SPITAL'**
  String get hospitalBagStay;

  /// No description provided for @hospitalBagLoadingDesc.
  ///
  /// In sq, this message translates to:
  /// **'Po analizojmë detajet tuaja për të krijuar\nnjë listë të sigurt dhe të plotë.'**
  String get hospitalBagLoadingDesc;

  /// No description provided for @deliveryNatural.
  ///
  /// In sq, this message translates to:
  /// **'Lindje Natyrale'**
  String get deliveryNatural;

  /// No description provided for @deliveryCSection.
  ///
  /// In sq, this message translates to:
  /// **'Lindje me Operacion (C-Section)'**
  String get deliveryCSection;

  /// No description provided for @deliveryNotDecided.
  ///
  /// In sq, this message translates to:
  /// **'Nuk është vendosur'**
  String get deliveryNotDecided;

  /// No description provided for @genderBoy.
  ///
  /// In sq, this message translates to:
  /// **'Djalë'**
  String get genderBoy;

  /// No description provided for @genderGirl.
  ///
  /// In sq, this message translates to:
  /// **'Vajzë'**
  String get genderGirl;

  /// No description provided for @genderUnknown.
  ///
  /// In sq, this message translates to:
  /// **'E panjohur'**
  String get genderUnknown;

  /// No description provided for @seasonSpring.
  ///
  /// In sq, this message translates to:
  /// **'Pranverë'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In sq, this message translates to:
  /// **'Verë'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In sq, this message translates to:
  /// **'Vjeshtë'**
  String get seasonAutumn;

  /// No description provided for @seasonWinter.
  ///
  /// In sq, this message translates to:
  /// **'Dimër'**
  String get seasonWinter;

  /// No description provided for @stayShort.
  ///
  /// In sq, this message translates to:
  /// **'Qëndrim i shkurtër'**
  String get stayShort;

  /// No description provided for @stayLong.
  ///
  /// In sq, this message translates to:
  /// **'Qëndrim i gjatë'**
  String get stayLong;

  /// No description provided for @boy.
  ///
  /// In sq, this message translates to:
  /// **'Djalë'**
  String get boy;

  /// No description provided for @girl.
  ///
  /// In sq, this message translates to:
  /// **'Vajzë'**
  String get girl;

  /// No description provided for @unisex.
  ///
  /// In sq, this message translates to:
  /// **'Uniseks'**
  String get unisex;

  /// No description provided for @vitamins.
  ///
  /// In sq, this message translates to:
  /// **'Vitaminat'**
  String get vitamins;

  /// No description provided for @vitaminsFolicAcidTitle.
  ///
  /// In sq, this message translates to:
  /// **'Acidi Folik'**
  String get vitaminsFolicAcidTitle;

  /// No description provided for @vitaminsFolicAcidDesc.
  ///
  /// In sq, this message translates to:
  /// **'I rëndësishëm për zhvillimin e tubit neural.'**
  String get vitaminsFolicAcidDesc;

  /// No description provided for @vitaminsIronTitle.
  ///
  /// In sq, this message translates to:
  /// **'Hekuri'**
  String get vitaminsIronTitle;

  /// No description provided for @vitaminsIronDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ndihmon në parandalimin e anemisë.'**
  String get vitaminsIronDesc;

  /// No description provided for @vitaminsCalciumTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kalciumi'**
  String get vitaminsCalciumTitle;

  /// No description provided for @vitaminsCalciumDesc.
  ///
  /// In sq, this message translates to:
  /// **'Për kocka dhe dhëmbë të fortë.'**
  String get vitaminsCalciumDesc;

  /// No description provided for @vitaminsVitaminDTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vitamina D'**
  String get vitaminsVitaminDTitle;

  /// No description provided for @vitaminsVitaminDDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ndihmon në përthithjen e kalciumit.'**
  String get vitaminsVitaminDDesc;

  /// No description provided for @vitaminsDoseLabel.
  ///
  /// In sq, this message translates to:
  /// **'Doza:'**
  String get vitaminsDoseLabel;

  /// No description provided for @vitaminsConsultDoctor.
  ///
  /// In sq, this message translates to:
  /// **'Konsultohuni gjithmonë me mjekun para se të filloni ndonjë suplement.'**
  String get vitaminsConsultDoctor;

  /// No description provided for @vitaminsPerDay.
  ///
  /// In sq, this message translates to:
  /// **'në ditë'**
  String get vitaminsPerDay;

  /// No description provided for @remindersEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Nuk keni kujtesa'**
  String get remindersEmptyTitle;

  /// No description provided for @remindersEmptyDescription.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni kujtesa për barna ose vizita.'**
  String get remindersEmptyDescription;

  /// No description provided for @deleteReminderTitle.
  ///
  /// In sq, this message translates to:
  /// **'Fshi kujtesën'**
  String get deleteReminderTitle;

  /// No description provided for @deleteReminderConfirmation.
  ///
  /// In sq, this message translates to:
  /// **'A jeni të sigurt që dëshironi ta fshini këtë kujtesë?'**
  String get deleteReminderConfirmation;

  /// No description provided for @addNewReminder.
  ///
  /// In sq, this message translates to:
  /// **'Shto kujtesë të re'**
  String get addNewReminder;

  /// No description provided for @editReminder.
  ///
  /// In sq, this message translates to:
  /// **'Ndrysho kujtesën'**
  String get editReminder;

  /// No description provided for @medication.
  ///
  /// In sq, this message translates to:
  /// **'Barna'**
  String get medication;

  /// No description provided for @appointment.
  ///
  /// In sq, this message translates to:
  /// **'Vizitë'**
  String get appointment;

  /// No description provided for @reminderTitle.
  ///
  /// In sq, this message translates to:
  /// **'Titulli (p.sh. acid folik)'**
  String get reminderTitle;

  /// No description provided for @reminderDescription.
  ///
  /// In sq, this message translates to:
  /// **'Përshkrimi (opsional)'**
  String get reminderDescription;

  /// No description provided for @dateAndTime.
  ///
  /// In sq, this message translates to:
  /// **'Data dhe ora'**
  String get dateAndTime;

  /// No description provided for @save.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj'**
  String get save;

  /// No description provided for @update.
  ///
  /// In sq, this message translates to:
  /// **'Përditëso'**
  String get update;

  /// No description provided for @cancel.
  ///
  /// In sq, this message translates to:
  /// **'Anulo'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In sq, this message translates to:
  /// **'Fshi'**
  String get delete;

  /// No description provided for @checkups.
  ///
  /// In sq, this message translates to:
  /// **'Vizitat'**
  String get checkups;

  /// No description provided for @checkupsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kontrollet dhe vizitat'**
  String get checkupsTitle;

  /// No description provided for @checkupFirstVisitTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vizita e parë'**
  String get checkupFirstVisitTitle;

  /// No description provided for @checkupFirstVisitDesc.
  ///
  /// In sq, this message translates to:
  /// **'Java 8–12: Konfirmimi i shtatzënisë dhe dëgjimi i rrahjeve të zemrës së bebit.'**
  String get checkupFirstVisitDesc;

  /// No description provided for @checkupMorphologyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ekografia morfologjike'**
  String get checkupMorphologyTitle;

  /// No description provided for @checkupMorphologyDesc.
  ///
  /// In sq, this message translates to:
  /// **'Java 20–22: Kontroll i hollësishëm i organeve të bebit.'**
  String get checkupMorphologyDesc;

  /// No description provided for @checkupGlucoseTitle.
  ///
  /// In sq, this message translates to:
  /// **'Testi i glukozës'**
  String get checkupGlucoseTitle;

  /// No description provided for @checkupGlucoseDesc.
  ///
  /// In sq, this message translates to:
  /// **'Java 24–28: Kontrolli për diabetin gestacional.'**
  String get checkupGlucoseDesc;

  /// No description provided for @checkupFinalVisitsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vizitat e fundit'**
  String get checkupFinalVisitsTitle;

  /// No description provided for @checkupFinalVisitsDesc.
  ///
  /// In sq, this message translates to:
  /// **'Nga java e 36-të: Kontroll javor i pozicionit të bebit.'**
  String get checkupFinalVisitsDesc;

  /// No description provided for @aiScanResultsInterpretation.
  ///
  /// In sq, this message translates to:
  /// **'Interpretimi i rezultateve'**
  String get aiScanResultsInterpretation;

  /// No description provided for @aiScanUploadDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ngarkoni rezultatet laboratorike për një shpjegim të hollësishëm nga AI.'**
  String get aiScanUploadDesc;

  /// No description provided for @aiScanUploadWays.
  ///
  /// In sq, this message translates to:
  /// **'MËNYRAT E NGARKIMIT'**
  String get aiScanUploadWays;

  /// No description provided for @aiScanWithCamera.
  ///
  /// In sq, this message translates to:
  /// **'Skano me kamerë'**
  String get aiScanWithCamera;

  /// No description provided for @aiScanWithCameraDesc.
  ///
  /// In sq, this message translates to:
  /// **'Bëni një foto të raportit'**
  String get aiScanWithCameraDesc;

  /// No description provided for @aiScanFromGallery.
  ///
  /// In sq, this message translates to:
  /// **'Ngarko nga galeria'**
  String get aiScanFromGallery;

  /// No description provided for @aiScanFromGalleryDesc.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni foton e analizave'**
  String get aiScanFromGalleryDesc;

  /// No description provided for @aiScanPdfDocument.
  ///
  /// In sq, this message translates to:
  /// **'Dokument PDF'**
  String get aiScanPdfDocument;

  /// No description provided for @aiScanPdfDocumentDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ngarkoni raportin në PDF'**
  String get aiScanPdfDocumentDesc;

  /// No description provided for @aiScanAnalyzing.
  ///
  /// In sq, this message translates to:
  /// **'AI po analizon raportin...'**
  String get aiScanAnalyzing;

  /// No description provided for @aiScanAnalyzingWait.
  ///
  /// In sq, this message translates to:
  /// **'Kjo mund të zgjasë pak.'**
  String get aiScanAnalyzingWait;

  /// No description provided for @aiScanDisclaimerTitle.
  ///
  /// In sq, this message translates to:
  /// **'UDHËZIM I RËNDËSISHËM'**
  String get aiScanDisclaimerTitle;

  /// No description provided for @aiScanDisclaimerText.
  ///
  /// In sq, this message translates to:
  /// **'Ky interpretim ofrohet vetëm për qëllime edukative. Nuk zëvendëson këshillën mjekësore profesionale. Konsultohuni gjithmonë me mjekun për rezultatet laboratorike.'**
  String get aiScanDisclaimerText;

  /// No description provided for @aiScanHistoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i skanimeve'**
  String get aiScanHistoryTitle;

  /// No description provided for @aiScanNoHistory.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka skanime'**
  String get aiScanNoHistory;

  /// No description provided for @aiScanNoHistoryDesc.
  ///
  /// In sq, this message translates to:
  /// **'Skanimet e analizave tuaja mjekësore do të shfaqen këtu, që t\'i keni gjithmonë në dispozicion.'**
  String get aiScanNoHistoryDesc;

  /// No description provided for @aiScanResultTitle.
  ///
  /// In sq, this message translates to:
  /// **'Analiza AI'**
  String get aiScanResultTitle;

  /// No description provided for @aiScanMainSummary.
  ///
  /// In sq, this message translates to:
  /// **'PËRMBLEDHJA E AI'**
  String get aiScanMainSummary;

  /// No description provided for @aiScanDetailsSection.
  ///
  /// In sq, this message translates to:
  /// **'DETAJET E ANALIZËS'**
  String get aiScanDetailsSection;

  /// No description provided for @aiScanImportantPoints.
  ///
  /// In sq, this message translates to:
  /// **'Pikat e rëndësishme'**
  String get aiScanImportantPoints;

  /// No description provided for @aiScanAttentionPoints.
  ///
  /// In sq, this message translates to:
  /// **'Kërkojnë vëmendje'**
  String get aiScanAttentionPoints;

  /// No description provided for @aiScanDoctorQuestions.
  ///
  /// In sq, this message translates to:
  /// **'Pyetje për mjekun'**
  String get aiScanDoctorQuestions;

  /// No description provided for @aiScanProfessionalAdvice.
  ///
  /// In sq, this message translates to:
  /// **'KËSHILLË PROFESIONALE'**
  String get aiScanProfessionalAdvice;

  /// No description provided for @aiScanProfessionalAdviceText.
  ///
  /// In sq, this message translates to:
  /// **'Ky raport është krijuar nga AI për qëllime informative. Konsultohuni gjithmonë me mjekun për interpretimin mjekësor.'**
  String get aiScanProfessionalAdviceText;

  /// No description provided for @aiScanShareText.
  ///
  /// In sq, this message translates to:
  /// **'Interpretimi AI i rezultateve mjekësore:\n\nPërmbledhja: {summary}\n\nKrijuar me ndihmën e AI në aplikacionin \"Shtatzënia Ime\".'**
  String aiScanShareText(Object summary);

  /// No description provided for @exercises.
  ///
  /// In sq, this message translates to:
  /// **'Ushtrimet'**
  String get exercises;

  /// No description provided for @exerciseWalkingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ecja'**
  String get exerciseWalkingTitle;

  /// No description provided for @exerciseWalkingDesc.
  ///
  /// In sq, this message translates to:
  /// **'Një nga ushtrimet më të mira dhe më të sigurta gjatë shtatzënisë.'**
  String get exerciseWalkingDesc;

  /// No description provided for @exerciseYogaTitle.
  ///
  /// In sq, this message translates to:
  /// **'Joga gjatë shtatzënisë'**
  String get exerciseYogaTitle;

  /// No description provided for @exerciseYogaDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ndihmon fleksibilitetin, frymëmarrjen dhe uljen e stresit.'**
  String get exerciseYogaDesc;

  /// No description provided for @exerciseSwimmingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Noti'**
  String get exerciseSwimmingTitle;

  /// No description provided for @exerciseSwimmingDesc.
  ///
  /// In sq, this message translates to:
  /// **'Uji mbështet peshën e trupit dhe zvogëlon ngarkesën mbi nyjat.'**
  String get exerciseSwimmingDesc;

  /// No description provided for @exerciseKegelTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ushtrimet Kegel'**
  String get exerciseKegelTitle;

  /// No description provided for @exerciseKegelDesc.
  ///
  /// In sq, this message translates to:
  /// **'Forcojnë muskujt e legenit, të rëndësishëm për lindjen.'**
  String get exerciseKegelDesc;

  /// No description provided for @checklist.
  ///
  /// In sq, this message translates to:
  /// **'Listat'**
  String get checklist;

  /// No description provided for @checklistFirstVisit.
  ///
  /// In sq, this message translates to:
  /// **'Vizita e parë te mjeku'**
  String get checklistFirstVisit;

  /// No description provided for @checklistDailyVitamins.
  ///
  /// In sq, this message translates to:
  /// **'Marrja e vitaminave çdo ditë'**
  String get checklistDailyVitamins;

  /// No description provided for @checklistWaterIntake.
  ///
  /// In sq, this message translates to:
  /// **'Pirja e mjaftueshme e ujit'**
  String get checklistWaterIntake;

  /// No description provided for @checklistBabyClothes.
  ///
  /// In sq, this message translates to:
  /// **'Blerja e rrobave të bebit'**
  String get checklistBabyClothes;

  /// No description provided for @checklistHospitalBag.
  ///
  /// In sq, this message translates to:
  /// **'Përgatitja e çantës e lindjes'**
  String get checklistHospitalBag;

  /// No description provided for @checklistBirthCourse.
  ///
  /// In sq, this message translates to:
  /// **'Regjistrimi në kursin e përgatitjes për lindje'**
  String get checklistBirthCourse;

  /// No description provided for @checklistChooseName.
  ///
  /// In sq, this message translates to:
  /// **'Zgjedhja e emrit'**
  String get checklistChooseName;

  /// No description provided for @journeyMyJourney.
  ///
  /// In sq, this message translates to:
  /// **'Rrugëtimi im'**
  String get journeyMyJourney;

  /// No description provided for @journeyPreciousMemories.
  ///
  /// In sq, this message translates to:
  /// **'Kujtime të çmuara'**
  String get journeyPreciousMemories;

  /// No description provided for @journeyDocumentMoments.
  ///
  /// In sq, this message translates to:
  /// **'Dokumentoni çdo hap të rrugëtimit tuaj.'**
  String get journeyDocumentMoments;

  /// No description provided for @journeyTimeline.
  ///
  /// In sq, this message translates to:
  /// **'RRJEDHA KOHORE'**
  String get journeyTimeline;

  /// No description provided for @journeyStatus.
  ///
  /// In sq, this message translates to:
  /// **'Statusi'**
  String get journeyStatus;

  /// No description provided for @journeyAiReplay.
  ///
  /// In sq, this message translates to:
  /// **'RIKRIJIMI ME AI'**
  String get journeyAiReplay;

  /// No description provided for @journeyAiSummary.
  ///
  /// In sq, this message translates to:
  /// **'Përmbledhja AI'**
  String get journeyAiSummary;

  /// No description provided for @journeyAiDescription.
  ///
  /// In sq, this message translates to:
  /// **'Lejoni AI të krijojë një histori të bukur të rrugëtimit tuaj nga kujtimet e ruajtura.'**
  String get journeyAiDescription;

  /// No description provided for @journeyStartDiary.
  ///
  /// In sq, this message translates to:
  /// **'Filloni ditarin tuaj'**
  String get journeyStartDiary;

  /// No description provided for @journeyEmptySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni fotot dhe shënimet e para për të parë historinë tuaj këtu.'**
  String get journeyEmptySubtitle;

  /// No description provided for @aiSuggestion1.
  ///
  /// In sq, this message translates to:
  /// **'Çfarë mund të haj në tremujorin e parë?'**
  String get aiSuggestion1;

  /// No description provided for @aiSuggestion2.
  ///
  /// In sq, this message translates to:
  /// **'Si të fle më mirë gjatë shtatzënisë?'**
  String get aiSuggestion2;

  /// No description provided for @aiSuggestion3.
  ///
  /// In sq, this message translates to:
  /// **'Cilat janë shenjat e para të lindjes?'**
  String get aiSuggestion3;

  /// No description provided for @aiSuggestion4.
  ///
  /// In sq, this message translates to:
  /// **'Si të përgatitem për ardhjen e bebit?'**
  String get aiSuggestion4;

  /// No description provided for @aiAssistantTitle.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti AI'**
  String get aiAssistantTitle;

  /// No description provided for @aiPleaseLogin.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem identifikohuni për të përdorur asistentin AI.'**
  String get aiPleaseLogin;

  /// No description provided for @aiErrorOccurred.
  ///
  /// In sq, this message translates to:
  /// **'Ndodhi një gabim. Ju lutem provoni përsëri.'**
  String get aiErrorOccurred;

  /// No description provided for @aiMedicalDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'AI ofron vetëm informacion edukativ dhe nuk zëvendëson këshillën mjekësore profesionale.'**
  String get aiMedicalDisclaimer;

  /// No description provided for @aiWelcomeTitle.
  ///
  /// In sq, this message translates to:
  /// **'Përshëndetje! Unë jam Asistenti juaj AI'**
  String get aiWelcomeTitle;

  /// No description provided for @aiWelcomeSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Jam këtu për t\'ju mbështetur me informacione dhe këshilla të personalizuara për shtatzëninë dhe bebin.'**
  String get aiWelcomeSubtitle;

  /// No description provided for @aiClearHistoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Fshij Historikun?'**
  String get aiClearHistoryTitle;

  /// No description provided for @aiClearHistoryContent.
  ///
  /// In sq, this message translates to:
  /// **'A jeni të sigurt që dëshironi të fshini të gjithë bisedën?'**
  String get aiClearHistoryContent;

  /// No description provided for @aiClearHistoryConfirm.
  ///
  /// In sq, this message translates to:
  /// **'FSHIJ'**
  String get aiClearHistoryConfirm;

  /// No description provided for @aiInputPlaceholder.
  ///
  /// In sq, this message translates to:
  /// **'Më pyesni për çdo gjë rreth shtatzënisë...'**
  String get aiInputPlaceholder;

  /// No description provided for @categoryAll.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha'**
  String get categoryAll;

  /// No description provided for @categoryNutrition.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja'**
  String get categoryNutrition;

  /// No description provided for @categoryPhysicalActivity.
  ///
  /// In sq, this message translates to:
  /// **'Aktiviteti fizik'**
  String get categoryPhysicalActivity;

  /// No description provided for @categoryClinicalCare.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi klinik'**
  String get categoryClinicalCare;

  /// No description provided for @categoryMentalHealth.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti mendor'**
  String get categoryMentalHealth;

  /// No description provided for @categorySupplements.
  ///
  /// In sq, this message translates to:
  /// **'Suplementet'**
  String get categorySupplements;

  /// No description provided for @categorySafety.
  ///
  /// In sq, this message translates to:
  /// **'Siguria'**
  String get categorySafety;

  /// No description provided for @categoryMind.
  ///
  /// In sq, this message translates to:
  /// **'Mendja'**
  String get categoryMind;

  /// No description provided for @categoryPreparation.
  ///
  /// In sq, this message translates to:
  /// **'Përgatitja'**
  String get categoryPreparation;

  /// No description provided for @categoryActivity.
  ///
  /// In sq, this message translates to:
  /// **'Aktiviteti'**
  String get categoryActivity;

  /// No description provided for @retry.
  ///
  /// In sq, this message translates to:
  /// **'Provo përsëri'**
  String get retry;

  /// No description provided for @aboutTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rreth aplikacionit'**
  String get aboutTitle;

  /// No description provided for @aboutDesc1.
  ///
  /// In sq, this message translates to:
  /// **'Shtatzënia Ime ju shoqëron gjatë rrugëtimit të prindërimit, duke ndërthurur teknologjinë AI me këshilla profesionale.'**
  String get aboutDesc1;

  /// No description provided for @aboutDesc2.
  ///
  /// In sq, this message translates to:
  /// **'Misioni ynë është t\'i mbështesim nënat me informacione të sakta, mjete inteligjente për ndjekjen e shtatzënisë dhe një komunitet mbështetës.'**
  String get aboutDesc2;

  /// No description provided for @aboutCopyright.
  ///
  /// In sq, this message translates to:
  /// **'© 2024 Shtatzënia Ime. Të gjitha të drejtat e rezervuara.'**
  String get aboutCopyright;

  /// No description provided for @settingsEditMotherName.
  ///
  /// In sq, this message translates to:
  /// **'Ndrysho emrin e nënës'**
  String get settingsEditMotherName;

  /// No description provided for @settingsNewNameLabel.
  ///
  /// In sq, this message translates to:
  /// **'Emri i ri'**
  String get settingsNewNameLabel;

  /// No description provided for @settingsNameUpdated.
  ///
  /// In sq, this message translates to:
  /// **'Emri u përditësua me sukses!'**
  String get settingsNameUpdated;

  /// No description provided for @settingsEditBabyName.
  ///
  /// In sq, this message translates to:
  /// **'Ndrysho emrin e bebit'**
  String get settingsEditBabyName;

  /// No description provided for @settingsBabyNameLabel.
  ///
  /// In sq, this message translates to:
  /// **'Emri i bebit'**
  String get settingsBabyNameLabel;

  /// No description provided for @settingsBabyNameHint.
  ///
  /// In sq, this message translates to:
  /// **'Shkruani emrin e bebit këtu'**
  String get settingsBabyNameHint;

  /// No description provided for @settingsBabyNameUpdated.
  ///
  /// In sq, this message translates to:
  /// **'Emri i bebit u përditësua!'**
  String get settingsBabyNameUpdated;

  /// No description provided for @settingsPleaseEnterName.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem shkruani një emër'**
  String get settingsPleaseEnterName;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In sq, this message translates to:
  /// **'Fshirja e llogarisë'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountContent.
  ///
  /// In sq, this message translates to:
  /// **'Pas dërgimit të kërkesës për fshirje, të dhënat tuaja do të përpunohen brenda 30 ditëve. Ky proces nuk mund të zhbëhet pasi të fillojë.'**
  String get settingsDeleteAccountContent;

  /// No description provided for @settingsDeleteRequestSent.
  ///
  /// In sq, this message translates to:
  /// **'Kërkesa për fshirje u dërgua me sukses.'**
  String get settingsDeleteRequestSent;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In sq, this message translates to:
  /// **'FSHI LLOGARINË'**
  String get settingsDeleteConfirm;

  /// No description provided for @profilePremium.
  ///
  /// In sq, this message translates to:
  /// **'Versioni Premium'**
  String get profilePremium;

  /// No description provided for @profileFavorites.
  ///
  /// In sq, this message translates to:
  /// **'Të preferuarat'**
  String get profileFavorites;

  /// No description provided for @profileNotifications.
  ///
  /// In sq, this message translates to:
  /// **'Njoftimet'**
  String get profileNotifications;

  /// No description provided for @profilePrivacy.
  ///
  /// In sq, this message translates to:
  /// **'Privatësia'**
  String get profilePrivacy;

  /// No description provided for @profileAbout.
  ///
  /// In sq, this message translates to:
  /// **'Rreth nesh'**
  String get profileAbout;

  /// No description provided for @profileLogoutConfirmContent.
  ///
  /// In sq, this message translates to:
  /// **'A jeni të sigurt që dëshironi të dilni nga llogaria?'**
  String get profileLogoutConfirmContent;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In sq, this message translates to:
  /// **'Fotoja e profilit u përditësua!'**
  String get profilePhotoUpdated;

  /// No description provided for @ruaj.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj'**
  String get ruaj;

  /// No description provided for @disclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Njoftim ligjor'**
  String get disclaimer;

  /// No description provided for @settingsLogout.
  ///
  /// In sq, this message translates to:
  /// **'Dil nga llogaria'**
  String get settingsLogout;

  /// No description provided for @settingsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Cilësimet'**
  String get settingsTitle;

  /// No description provided for @settingsSectionProfile.
  ///
  /// In sq, this message translates to:
  /// **'PROFILI'**
  String get settingsSectionProfile;

  /// No description provided for @settingsMotherName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i nënës'**
  String get settingsMotherName;

  /// No description provided for @settingsBabyName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i bebit'**
  String get settingsBabyName;

  /// No description provided for @settingsSectionAppMode.
  ///
  /// In sq, this message translates to:
  /// **'MODALITETI I APLIKACIONIT'**
  String get settingsSectionAppMode;

  /// No description provided for @settingsBabyModeActive.
  ///
  /// In sq, this message translates to:
  /// **'Aktiv: Ndjekja e zhvillimit të bebit pas lindjes.'**
  String get settingsBabyModeActive;

  /// No description provided for @settingsBabyModeInactive.
  ///
  /// In sq, this message translates to:
  /// **'Shtypni për të kaluar te ndjekja e bebit pas lindjes.'**
  String get settingsBabyModeInactive;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In sq, this message translates to:
  /// **'PREFERENCAT'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsAllowNotifications.
  ///
  /// In sq, this message translates to:
  /// **'Lejo njoftimet'**
  String get settingsAllowNotifications;

  /// No description provided for @settingsNotificationSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Merrni këshilla dhe kujtesa çdo ditë.'**
  String get settingsNotificationSubtitle;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In sq, this message translates to:
  /// **'Gjuha e aplikacionit'**
  String get settingsAppLanguage;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In sq, this message translates to:
  /// **'MBËSHTETJA'**
  String get settingsSectionSupport;

  /// No description provided for @settingsContactSupport.
  ///
  /// In sq, this message translates to:
  /// **'Kontakto mbështetjen'**
  String get settingsContactSupport;

  /// No description provided for @settingsContactSupportSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Na shkruani për çdo problem ose pyetje.'**
  String get settingsContactSupportSubtitle;

  /// No description provided for @settingsAboutApp.
  ///
  /// In sq, this message translates to:
  /// **'Rreth aplikacionit'**
  String get settingsAboutApp;

  /// No description provided for @settingsAppVersion.
  ///
  /// In sq, this message translates to:
  /// **'Versioni {version}'**
  String settingsAppVersion(Object version);

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In sq, this message translates to:
  /// **'Politika e privatësisë'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsMedicalDisclaimerTitle.
  ///
  /// In sq, this message translates to:
  /// **'SHËNIM I RËNDËSISHËM MJEKËSOR'**
  String get settingsMedicalDisclaimerTitle;

  /// No description provided for @settingsMedicalDisclaimerText.
  ///
  /// In sq, this message translates to:
  /// **'Ky aplikacion ofron informacione vetëm për qëllime edukative. Nuk zëvendëson këshillën, diagnozën ose trajtimin mjekësor profesional. Konsultohuni gjithmonë me mjekun për çdo pyetje shëndetësore.'**
  String get settingsMedicalDisclaimerText;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In sq, this message translates to:
  /// **'Kërko fshirjen e llogarisë'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsUserDefault.
  ///
  /// In sq, this message translates to:
  /// **'Përdoruesi'**
  String get settingsUserDefault;

  /// No description provided for @settingsBabyDefault.
  ///
  /// In sq, this message translates to:
  /// **'Bebi'**
  String get settingsBabyDefault;

  /// No description provided for @contactSupportTitle.
  ///
  /// In sq, this message translates to:
  /// **'Na kontaktoni'**
  String get contactSupportTitle;

  /// No description provided for @contactSupportDesc.
  ///
  /// In sq, this message translates to:
  /// **'Keni pyetje ose sugjerime? Ekipi ynë është këtu për t\'ju ndihmuar.'**
  String get contactSupportDesc;

  /// No description provided for @contactSupportEmailLabel.
  ///
  /// In sq, this message translates to:
  /// **'NA DËRGONI EMAIL'**
  String get contactSupportEmailLabel;

  /// No description provided for @contactSupportFollowUs.
  ///
  /// In sq, this message translates to:
  /// **'NA NDIQNI'**
  String get contactSupportFollowUs;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Politika e privatësisë'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyLastUpdated.
  ///
  /// In sq, this message translates to:
  /// **'Përditësuar së fundmi: 15 tetor 2024'**
  String get privacyPolicyLastUpdated;

  /// No description provided for @privacySection1Title.
  ///
  /// In sq, this message translates to:
  /// **'1. Mbledhja e të dhënave'**
  String get privacySection1Title;

  /// No description provided for @privacySection1Content.
  ///
  /// In sq, this message translates to:
  /// **'Ne mbledhim vetëm të dhënat e nevojshme për ndjekjen e shtatzënisë, si data e menstruacioneve të fundit, emri i profilit dhe fotot e ngarkuara vullnetarisht.'**
  String get privacySection1Content;

  /// No description provided for @privacySection2Title.
  ///
  /// In sq, this message translates to:
  /// **'2. Siguria'**
  String get privacySection2Title;

  /// No description provided for @privacySection2Content.
  ///
  /// In sq, this message translates to:
  /// **'Të dhënat tuaja ruhen në platformën Firebase të Google dhe nuk ndahen me palë të treta për qëllime marketingu.'**
  String get privacySection2Content;

  /// No description provided for @memoryBookAiTitle.
  ///
  /// In sq, this message translates to:
  /// **'Libri im AI'**
  String get memoryBookAiTitle;

  /// No description provided for @lifeStoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'HISTORIA E JETËS'**
  String get lifeStoryTitle;

  /// No description provided for @memoryChaptersTitle.
  ///
  /// In sq, this message translates to:
  /// **'KAPITUJT E KUJTIMEVE'**
  String get memoryChaptersTitle;

  /// No description provided for @createdByAiWithLove.
  ///
  /// In sq, this message translates to:
  /// **'KRIJUAR ME DASHURI NGA AI'**
  String get createdByAiWithLove;

  /// No description provided for @creationDateLabel.
  ///
  /// In sq, this message translates to:
  /// **'Data e krijimit: {date}'**
  String creationDateLabel(Object date);

  /// No description provided for @memoriesCount.
  ///
  /// In sq, this message translates to:
  /// **'{count} kujtime'**
  String memoriesCount(Object count);

  /// No description provided for @saveAsDocument.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj si dokument'**
  String get saveAsDocument;

  /// No description provided for @exportPdfDesc.
  ///
  /// In sq, this message translates to:
  /// **'Shkarkoni librin e kujtimeve në format PDF për ta printuar ose ruajtur përgjithmonë.'**
  String get exportPdfDesc;

  /// No description provided for @exportBookBtn.
  ///
  /// In sq, this message translates to:
  /// **'EKSPORTO LIBRIN'**
  String get exportBookBtn;

  /// No description provided for @exportComingSoon.
  ///
  /// In sq, this message translates to:
  /// **'Eksportimi në PDF do të jetë së shpejti i disponueshëm!'**
  String get exportComingSoon;

  /// No description provided for @catPregnancy.
  ///
  /// In sq, this message translates to:
  /// **'SHTATZËNIA'**
  String get catPregnancy;

  /// No description provided for @catBirth.
  ///
  /// In sq, this message translates to:
  /// **'LINDJA'**
  String get catBirth;

  /// No description provided for @catGrowth.
  ///
  /// In sq, this message translates to:
  /// **'RRITJA'**
  String get catGrowth;

  /// No description provided for @catMilestone.
  ///
  /// In sq, this message translates to:
  /// **'ARRITJET'**
  String get catMilestone;

  /// No description provided for @catFamily.
  ///
  /// In sq, this message translates to:
  /// **'FAMILJA'**
  String get catFamily;

  /// No description provided for @preciousMoment.
  ///
  /// In sq, this message translates to:
  /// **'Moment i çmuar'**
  String get preciousMoment;

  /// No description provided for @memoryBookShareText.
  ///
  /// In sq, this message translates to:
  /// **'Libri i kujtimeve të bebit tim: {title}\n\n{story}\n\nKrijuar me dashuri në aplikacionin \"Shtatzania Ime\", me mbështetjen e AI.'**
  String memoryBookShareText(Object story, Object title);

  /// No description provided for @nameDiscoveryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Zbulimi i emrave'**
  String get nameDiscoveryTitle;

  /// No description provided for @compareNamesTooltip.
  ///
  /// In sq, this message translates to:
  /// **'Krahaso emrat'**
  String get compareNamesTooltip;

  /// No description provided for @swipeForMore.
  ///
  /// In sq, this message translates to:
  /// **'Rrëshqitni anash për më shumë'**
  String get swipeForMore;

  /// No description provided for @noNamesFound.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u gjetën emra'**
  String get noNamesFound;

  /// No description provided for @tryChangingFilters.
  ///
  /// In sq, this message translates to:
  /// **'Provoni të ndryshoni filtrat e kërkimit.'**
  String get tryChangingFilters;

  /// No description provided for @meaningLabelCaps.
  ///
  /// In sq, this message translates to:
  /// **'KUPTIMI'**
  String get meaningLabelCaps;

  /// No description provided for @whyChooseLabelCaps.
  ///
  /// In sq, this message translates to:
  /// **'PSE TA ZGJIDHNI?'**
  String get whyChooseLabelCaps;

  /// No description provided for @shareNameText.
  ///
  /// In sq, this message translates to:
  /// **'Zbulova emrin e përkryer për bebin tonë: {name}! 🎉\n\nKuptimi: {meaning}\nOrigjina: {origin}\n\nGjetur me ndihmën e AI në aplikacionin \"Shtatzania Ime\".'**
  String shareNameText(Object meaning, Object name, Object origin);

  /// No description provided for @moodCheckIn.
  ///
  /// In sq, this message translates to:
  /// **'KONTROLLI'**
  String get moodCheckIn;

  /// No description provided for @moodVeryGood.
  ///
  /// In sq, this message translates to:
  /// **'Shumë mirë'**
  String get moodVeryGood;

  /// No description provided for @moodGood.
  ///
  /// In sq, this message translates to:
  /// **'Mirë'**
  String get moodGood;

  /// No description provided for @moodNeutral.
  ///
  /// In sq, this message translates to:
  /// **'Neutral'**
  String get moodNeutral;

  /// No description provided for @moodSad.
  ///
  /// In sq, this message translates to:
  /// **'E trishtuar'**
  String get moodSad;

  /// No description provided for @moodAnxious.
  ///
  /// In sq, this message translates to:
  /// **'Ankth'**
  String get moodAnxious;

  /// No description provided for @moodOverwhelmed.
  ///
  /// In sq, this message translates to:
  /// **'E mbingarkuar'**
  String get moodOverwhelmed;

  /// No description provided for @moodGoodMorning.
  ///
  /// In sq, this message translates to:
  /// **'Mirëmëngjes!'**
  String get moodGoodMorning;

  /// No description provided for @moodHowDoYouFeel.
  ///
  /// In sq, this message translates to:
  /// **'Si ndiheni sot?'**
  String get moodHowDoYouFeel;

  /// No description provided for @moodLatestMood.
  ///
  /// In sq, this message translates to:
  /// **'GJENDJA E FUNDIT'**
  String get moodLatestMood;

  /// No description provided for @moodQuickActions.
  ///
  /// In sq, this message translates to:
  /// **'VEPRIMET E SHPEJTA'**
  String get moodQuickActions;

  /// No description provided for @moodMeditation.
  ///
  /// In sq, this message translates to:
  /// **'Meditim'**
  String get moodMeditation;

  /// No description provided for @moodChat.
  ///
  /// In sq, this message translates to:
  /// **'Bisedo'**
  String get moodChat;

  /// No description provided for @moodJournal.
  ///
  /// In sq, this message translates to:
  /// **'Ditari'**
  String get moodJournal;

  /// No description provided for @moodYourProgress.
  ///
  /// In sq, this message translates to:
  /// **'PROGRESI JUAJ'**
  String get moodYourProgress;

  /// No description provided for @moodMotivationalMoment.
  ///
  /// In sq, this message translates to:
  /// **'MOMENT MOTIVUES'**
  String get moodMotivationalMoment;

  /// No description provided for @moodMotivationalMessage.
  ///
  /// In sq, this message translates to:
  /// **'Çdo ditë ju afron më shumë me takimin me mrekullinë tuaj.'**
  String get moodMotivationalMessage;

  /// No description provided for @moodHistoryAiSupport.
  ///
  /// In sq, this message translates to:
  /// **'HISTORIKU & MBËSHTETJA AI'**
  String get moodHistoryAiSupport;

  /// No description provided for @moodAiAssistantResponse.
  ///
  /// In sq, this message translates to:
  /// **'PËRGJIGJA E ASISTENTIT AI'**
  String get moodAiAssistantResponse;

  /// No description provided for @moodStartJourney.
  ///
  /// In sq, this message translates to:
  /// **'Filloni rrugëtimin tuaj të mirëqenies'**
  String get moodStartJourney;

  /// No description provided for @moodTrackForAiSupport.
  ///
  /// In sq, this message translates to:
  /// **'Regjistroni gjendjen tuaj emocionale për të marrë mbështetje dhe këshilla nga AI.'**
  String get moodTrackForAiSupport;

  /// No description provided for @moodNoDataYet.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka regjistrime të gjendjes emocionale.'**
  String get moodNoDataYet;

  /// No description provided for @newMemoryDefaultTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kujtim i ri'**
  String get newMemoryDefaultTitle;

  /// No description provided for @newMemoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kujtim i ri'**
  String get newMemoryTitle;

  /// No description provided for @memoryDetailsLabel.
  ///
  /// In sq, this message translates to:
  /// **'DETAJET E KUJTIMIT'**
  String get memoryDetailsLabel;

  /// No description provided for @memoryDescriptionHint.
  ///
  /// In sq, this message translates to:
  /// **'Shkruani historinë tuaj këtu...'**
  String get memoryDescriptionHint;

  /// No description provided for @enhanceWithAi.
  ///
  /// In sq, this message translates to:
  /// **'PËRMIRËSO ME AI'**
  String get enhanceWithAi;

  /// No description provided for @memoryTitleLabel.
  ///
  /// In sq, this message translates to:
  /// **'Titulli'**
  String get memoryTitleLabel;

  /// No description provided for @saveMemoryBtn.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj kujtimin'**
  String get saveMemoryBtn;

  /// No description provided for @addPhotoLabel.
  ///
  /// In sq, this message translates to:
  /// **'Shto foto'**
  String get addPhotoLabel;

  /// No description provided for @aiAnalyzingPhoto.
  ///
  /// In sq, this message translates to:
  /// **'AI po analizon foton...'**
  String get aiAnalyzingPhoto;

  /// No description provided for @aiEnrichingStory.
  ///
  /// In sq, this message translates to:
  /// **'AI po pasuron historinë tuaj...'**
  String get aiEnrichingStory;

  /// No description provided for @aiErrorLabel.
  ///
  /// In sq, this message translates to:
  /// **'Gabim: {error}'**
  String aiErrorLabel(String error);

  /// No description provided for @aiThinking.
  ///
  /// In sq, this message translates to:
  /// **'AI po mendon...'**
  String get aiThinking;

  /// No description provided for @aiMagicMessage.
  ///
  /// In sq, this message translates to:
  /// **'AI po krijon diçka të veçantë...'**
  String get aiMagicMessage;

  /// No description provided for @memoryBookTitle.
  ///
  /// In sq, this message translates to:
  /// **'Libri i Kujtimeve të Bebes'**
  String get memoryBookTitle;

  /// No description provided for @memorySubTitle.
  ///
  /// In sq, this message translates to:
  /// **'Momente të Çmuara'**
  String get memorySubTitle;

  /// No description provided for @savingMemorySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Duke ruajtur kujtimin...'**
  String get savingMemorySubtitle;

  /// No description provided for @originAlbanian.
  ///
  /// In sq, this message translates to:
  /// **'Shqiptare'**
  String get originAlbanian;

  /// No description provided for @achievements.
  ///
  /// In sq, this message translates to:
  /// **'Arritjet'**
  String get achievements;

  /// No description provided for @activityTitle.
  ///
  /// In sq, this message translates to:
  /// **'Aktiviteti'**
  String get activityTitle;

  /// No description provided for @addConsumption.
  ///
  /// In sq, this message translates to:
  /// **'Shto konsum'**
  String get addConsumption;

  /// No description provided for @addFirstMemoryBtn.
  ///
  /// In sq, this message translates to:
  /// **'Shto kujtimin e parë'**
  String get addFirstMemoryBtn;

  /// No description provided for @addMediaPlaceholder.
  ///
  /// In sq, this message translates to:
  /// **'Shto foto ose video'**
  String get addMediaPlaceholder;

  /// No description provided for @addMemoryBtn.
  ///
  /// In sq, this message translates to:
  /// **'Shto kujtim'**
  String get addMemoryBtn;

  /// No description provided for @addMemoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Shto kujtim të ri'**
  String get addMemoryTitle;

  /// No description provided for @addNewMeasurement.
  ///
  /// In sq, this message translates to:
  /// **'Shto matje të re'**
  String get addNewMeasurement;

  /// No description provided for @addNewWeight.
  ///
  /// In sq, this message translates to:
  /// **'Shto peshë të re'**
  String get addNewWeight;

  /// No description provided for @addPhotoDetails.
  ///
  /// In sq, this message translates to:
  /// **'Shto detajet e fotos'**
  String get addPhotoDetails;

  /// No description provided for @adviceHistory.
  ///
  /// In sq, this message translates to:
  /// **'HISTORIKU I KËSHILLAVE'**
  String get adviceHistory;

  /// No description provided for @adviceMissing.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka këshilla'**
  String get adviceMissing;

  /// No description provided for @aiAnalysisHeader.
  ///
  /// In sq, this message translates to:
  /// **'Analiza AI'**
  String get aiAnalysisHeader;

  /// No description provided for @aiAnalyzingNutrition.
  ///
  /// In sq, this message translates to:
  /// **'AI po analizon ushqyerjen...'**
  String get aiAnalyzingNutrition;

  /// No description provided for @aiBabyNames.
  ///
  /// In sq, this message translates to:
  /// **'Emrat AI'**
  String get aiBabyNames;

  /// No description provided for @aiCoachDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Trajneri AI ofron informacione vetëm për qëllime edukative. Konsultohuni gjithmonë me mjekun për vendimet mjekësore.'**
  String get aiCoachDisclaimer;

  /// No description provided for @aiGenerateDescription.
  ///
  /// In sq, this message translates to:
  /// **'Gjenero me AI'**
  String get aiGenerateDescription;

  /// No description provided for @aiGeneratingDescription.
  ///
  /// In sq, this message translates to:
  /// **'AI po gjeneron...'**
  String get aiGeneratingDescription;

  /// No description provided for @aiGuidanceLabel.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzime nga AI'**
  String get aiGuidanceLabel;

  /// No description provided for @aiJourney.
  ///
  /// In sq, this message translates to:
  /// **'Rrugëtimi AI'**
  String get aiJourney;

  /// No description provided for @styleModern.
  ///
  /// In sq, this message translates to:
  /// **'Modern'**
  String get styleModern;

  /// No description provided for @originEuropean.
  ///
  /// In sq, this message translates to:
  /// **'Evropiane'**
  String get originEuropean;

  /// No description provided for @originArabic.
  ///
  /// In sq, this message translates to:
  /// **'Arabe'**
  String get originArabic;

  /// No description provided for @originBiblical.
  ///
  /// In sq, this message translates to:
  /// **'Biblike'**
  String get originBiblical;

  /// No description provided for @originInternational.
  ///
  /// In sq, this message translates to:
  /// **'Ndërkombëtare'**
  String get originInternational;

  /// No description provided for @styleTraditional.
  ///
  /// In sq, this message translates to:
  /// **'Tradicional'**
  String get styleTraditional;

  /// No description provided for @styleRare.
  ///
  /// In sq, this message translates to:
  /// **'I rrallë'**
  String get styleRare;

  /// No description provided for @styleShort.
  ///
  /// In sq, this message translates to:
  /// **'I shkurtër'**
  String get styleShort;

  /// No description provided for @styleLuxurious.
  ///
  /// In sq, this message translates to:
  /// **'Luksoz'**
  String get styleLuxurious;

  /// No description provided for @styleUnique.
  ///
  /// In sq, this message translates to:
  /// **'Unik'**
  String get styleUnique;

  /// No description provided for @meaningLove.
  ///
  /// In sq, this message translates to:
  /// **'Dashuri'**
  String get meaningLove;

  /// No description provided for @meaningStrength.
  ///
  /// In sq, this message translates to:
  /// **'Forcë'**
  String get meaningStrength;

  /// No description provided for @meaningHope.
  ///
  /// In sq, this message translates to:
  /// **'Shpresë'**
  String get meaningHope;

  /// No description provided for @meaningKnowledge.
  ///
  /// In sq, this message translates to:
  /// **'Dije'**
  String get meaningKnowledge;

  /// No description provided for @meaningHappiness.
  ///
  /// In sq, this message translates to:
  /// **'Lumturi'**
  String get meaningHappiness;

  /// No description provided for @meaningNature.
  ///
  /// In sq, this message translates to:
  /// **'Natyrë'**
  String get meaningNature;

  /// No description provided for @meaningFaith.
  ///
  /// In sq, this message translates to:
  /// **'Besim'**
  String get meaningFaith;

  /// No description provided for @findPerfectName.
  ///
  /// In sq, this message translates to:
  /// **'Gjeni emrin e përkryer'**
  String get findPerfectName;

  /// No description provided for @discoverMeaningfulNames.
  ///
  /// In sq, this message translates to:
  /// **'Zbuloni emra me kuptim'**
  String get discoverMeaningfulNames;

  /// No description provided for @genderLabel.
  ///
  /// In sq, this message translates to:
  /// **'Gjinia'**
  String get genderLabel;

  /// No description provided for @originLabel.
  ///
  /// In sq, this message translates to:
  /// **'Origjina'**
  String get originLabel;

  /// No description provided for @styleLabel.
  ///
  /// In sq, this message translates to:
  /// **'Stili'**
  String get styleLabel;

  /// No description provided for @preferredMeaningLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kuptimi i preferuar'**
  String get preferredMeaningLabel;

  /// No description provided for @coupleMatching.
  ///
  /// In sq, this message translates to:
  /// **'Përputhja e çiftit'**
  String get coupleMatching;

  /// No description provided for @motherFavNames.
  ///
  /// In sq, this message translates to:
  /// **'Emrat e preferuar të nënës'**
  String get motherFavNames;

  /// No description provided for @motherFavHint.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni emrat e preferuar të nënës'**
  String get motherFavHint;

  /// No description provided for @fatherFavNames.
  ///
  /// In sq, this message translates to:
  /// **'Emrat e preferuar të babait'**
  String get fatherFavNames;

  /// No description provided for @fatherFavHint.
  ///
  /// In sq, this message translates to:
  /// **'Shtoni emrat e preferuar të babait'**
  String get fatherFavHint;

  /// No description provided for @generateAiNamesBtn.
  ///
  /// In sq, this message translates to:
  /// **'Gjenero emra me AI'**
  String get generateAiNamesBtn;

  /// No description provided for @aiLookingForNames.
  ///
  /// In sq, this message translates to:
  /// **'AI po kërkon emra...'**
  String get aiLookingForNames;

  /// No description provided for @customizingToStyle.
  ///
  /// In sq, this message translates to:
  /// **'Po përshtatet me stilin tuaj...'**
  String get customizingToStyle;

  /// No description provided for @favoritesTitle.
  ///
  /// In sq, this message translates to:
  /// **'Të preferuarat'**
  String get favoritesTitle;

  /// No description provided for @noSavedNames.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka emra të ruajtur'**
  String get noSavedNames;

  /// No description provided for @savedNamesSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Emrat tuaj të preferuar do të shfaqen këtu.'**
  String get savedNamesSubtitle;

  /// No description provided for @originLabelCaps.
  ///
  /// In sq, this message translates to:
  /// **'ORIGJINA'**
  String get originLabelCaps;

  /// No description provided for @popularityLabelCaps.
  ///
  /// In sq, this message translates to:
  /// **'POPULLARITETI'**
  String get popularityLabelCaps;

  /// No description provided for @shopMoreSafely.
  ///
  /// In sq, this message translates to:
  /// **'Blini më sigurt'**
  String get shopMoreSafely;

  /// No description provided for @moodDailyCheckInTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolli Ditor'**
  String get moodDailyCheckInTitle;

  /// No description provided for @moodTodayDetails.
  ///
  /// In sq, this message translates to:
  /// **'DETAJET E SOTME'**
  String get moodTodayDetails;

  /// No description provided for @moodAiDiary.
  ///
  /// In sq, this message translates to:
  /// **'Ditari AI i gjendjes emocionale'**
  String get moodAiDiary;

  /// No description provided for @moodHowAreYouFeeling.
  ///
  /// In sq, this message translates to:
  /// **'Si ndiheni sot?'**
  String get moodHowAreYouFeeling;

  /// No description provided for @moodMindBodyImportance.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi për mendjen dhe trupin është i rëndësishëm gjatë shtatzënisë.'**
  String get moodMindBodyImportance;

  /// No description provided for @moodEnergyLevel.
  ///
  /// In sq, this message translates to:
  /// **'Niveli i energjisë'**
  String get moodEnergyLevel;

  /// No description provided for @moodStressLevel.
  ///
  /// In sq, this message translates to:
  /// **'Niveli i stresit'**
  String get moodStressLevel;

  /// No description provided for @moodSleepQuality.
  ///
  /// In sq, this message translates to:
  /// **'Cilësia e gjumit'**
  String get moodSleepQuality;

  /// No description provided for @moodNotesHint.
  ///
  /// In sq, this message translates to:
  /// **'Keni ndonjë mendim apo simptomë për të shënuar?'**
  String get moodNotesHint;

  /// No description provided for @moodSaveAndSupport.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj dhe merr mbështetje nga AI'**
  String get moodSaveAndSupport;

  /// No description provided for @moodAiListening.
  ///
  /// In sq, this message translates to:
  /// **'AI po dëgjon...'**
  String get moodAiListening;

  /// No description provided for @moodAiPreparingSupport.
  ///
  /// In sq, this message translates to:
  /// **'Po përgatitet mbështetja e personalizuar...'**
  String get moodAiPreparingSupport;

  /// No description provided for @cookWithWhatYouHave.
  ///
  /// In sq, this message translates to:
  /// **'Gatuani me përbërësit që keni'**
  String get cookWithWhatYouHave;

  /// No description provided for @recipeGeneratorDesc.
  ///
  /// In sq, this message translates to:
  /// **'AI gjeneron receta të sigurta bazuar në përbërësit tuaj.'**
  String get recipeGeneratorDesc;

  /// No description provided for @ingredientsHint.
  ///
  /// In sq, this message translates to:
  /// **'p.sh. spinaq, vezë, mish pule...'**
  String get ingredientsHint;

  /// No description provided for @generateRecipeCaps.
  ///
  /// In sq, this message translates to:
  /// **'GJENERO RECETË'**
  String get generateRecipeCaps;

  /// No description provided for @timePlaceholder.
  ///
  /// In sq, this message translates to:
  /// **'Koha'**
  String get timePlaceholder;

  /// No description provided for @safeLabel.
  ///
  /// In sq, this message translates to:
  /// **'I sigurt gjatë shtatzënisë'**
  String get safeLabel;

  /// No description provided for @ingredientsCaps.
  ///
  /// In sq, this message translates to:
  /// **'PËRBËRËSIT'**
  String get ingredientsCaps;

  /// No description provided for @preparationCaps.
  ///
  /// In sq, this message translates to:
  /// **'PËRGATITJA'**
  String get preparationCaps;

  /// No description provided for @benefitsCaps.
  ///
  /// In sq, this message translates to:
  /// **'PËRFITIMET'**
  String get benefitsCaps;

  /// No description provided for @mealSuggestions.
  ///
  /// In sq, this message translates to:
  /// **'Sugjerime për vakte'**
  String get mealSuggestions;

  /// No description provided for @healthySnacks.
  ///
  /// In sq, this message translates to:
  /// **'Ushqime të lehta të shëndetshme'**
  String get healthySnacks;

  /// No description provided for @breakfast.
  ///
  /// In sq, this message translates to:
  /// **'Mëngjesi'**
  String get breakfast;

  /// No description provided for @lunch.
  ///
  /// In sq, this message translates to:
  /// **'Dreka'**
  String get lunch;

  /// No description provided for @dinner.
  ///
  /// In sq, this message translates to:
  /// **'Darka'**
  String get dinner;

  /// No description provided for @snack.
  ///
  /// In sq, this message translates to:
  /// **'Ushqim i lehtë'**
  String get snack;

  /// No description provided for @water.
  ///
  /// In sq, this message translates to:
  /// **'Uji'**
  String get water;

  /// No description provided for @newEntry.
  ///
  /// In sq, this message translates to:
  /// **'Regjistrim i ri'**
  String get newEntry;

  /// No description provided for @mealTypeLabel.
  ///
  /// In sq, this message translates to:
  /// **'Lloji i vaktit'**
  String get mealTypeLabel;

  /// No description provided for @saveToDiary.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj në ditar'**
  String get saveToDiary;

  /// No description provided for @foodDiaryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ditari ushqimor'**
  String get foodDiaryTitle;

  /// No description provided for @registerBtn.
  ///
  /// In sq, this message translates to:
  /// **'Regjistro'**
  String get registerBtn;

  /// No description provided for @foodDiaryEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka regjistrime'**
  String get foodDiaryEmptyTitle;

  /// No description provided for @foodDiaryEmptySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Regjistroni vaktet tuaja për t\'i parë këtu.'**
  String get foodDiaryEmptySubtitle;

  /// No description provided for @foodScannerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Skaneri AI i ushqimit'**
  String get foodScannerTitle;

  /// No description provided for @photoYourFood.
  ///
  /// In sq, this message translates to:
  /// **'Fotografoni ushqimin'**
  String get photoYourFood;

  /// No description provided for @analysisCompleted.
  ///
  /// In sq, this message translates to:
  /// **'Analiza përfundoi'**
  String get analysisCompleted;

  /// No description provided for @caloriesStat.
  ///
  /// In sq, this message translates to:
  /// **'Kaloritë'**
  String get caloriesStat;

  /// No description provided for @proteinsStat.
  ///
  /// In sq, this message translates to:
  /// **'Proteinat'**
  String get proteinsStat;

  /// No description provided for @fatsStat.
  ///
  /// In sq, this message translates to:
  /// **'Yndyrnat'**
  String get fatsStat;

  /// No description provided for @fibersStat.
  ///
  /// In sq, this message translates to:
  /// **'Fibrat'**
  String get fibersStat;

  /// No description provided for @healthyChoice.
  ///
  /// In sq, this message translates to:
  /// **'Zgjedhje e shëndetshme'**
  String get healthyChoice;

  /// No description provided for @healthyChoiceDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ky vakt përmban përbërës të sigurt dhe ushqyes.'**
  String get healthyChoiceDesc;

  /// No description provided for @foodDescriptionLabel.
  ///
  /// In sq, this message translates to:
  /// **'Përshkrimi i ushqimit'**
  String get foodDescriptionLabel;

  /// No description provided for @foodDescriptionHint.
  ///
  /// In sq, this message translates to:
  /// **'p.sh. salmon i pjekur me sallatë'**
  String get foodDescriptionHint;

  /// No description provided for @photoFoodAction.
  ///
  /// In sq, this message translates to:
  /// **'Bëj foto'**
  String get photoFoodAction;

  /// No description provided for @uploadFromGalleryAction.
  ///
  /// In sq, this message translates to:
  /// **'Ngarko nga galeria'**
  String get uploadFromGalleryAction;

  /// No description provided for @scanAnotherAction.
  ///
  /// In sq, this message translates to:
  /// **'Skano një tjetër'**
  String get scanAnotherAction;

  /// No description provided for @nutritionGuideTitle.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzuesi i ushqyerjes'**
  String get nutritionGuideTitle;

  /// No description provided for @foodByPhase.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja sipas fazës së shtatzënisë'**
  String get foodByPhase;

  /// No description provided for @trimester1Title.
  ///
  /// In sq, this message translates to:
  /// **'Tremujori i parë'**
  String get trimester1Title;

  /// No description provided for @trimester1Focus.
  ///
  /// In sq, this message translates to:
  /// **'Fokusi: Acidi folik dhe kontrolli i të përzierave'**
  String get trimester1Focus;

  /// No description provided for @trimester2Title.
  ///
  /// In sq, this message translates to:
  /// **'Tremujori i dytë'**
  String get trimester2Title;

  /// No description provided for @trimester2Focus.
  ///
  /// In sq, this message translates to:
  /// **'Fokusi: Rritja dhe zhvillimi'**
  String get trimester2Focus;

  /// No description provided for @trimester3Title.
  ///
  /// In sq, this message translates to:
  /// **'Tremujori i tretë'**
  String get trimester3Title;

  /// No description provided for @trimester3Focus.
  ///
  /// In sq, this message translates to:
  /// **'Fokusi: Energjia dhe përgatitja'**
  String get trimester3Focus;

  /// No description provided for @postpartumTitle.
  ///
  /// In sq, this message translates to:
  /// **'Pas lindjes'**
  String get postpartumTitle;

  /// No description provided for @postpartumFocus.
  ///
  /// In sq, this message translates to:
  /// **'Fokusi: Rikuperimi dhe ushqyerja me gji'**
  String get postpartumFocus;

  /// No description provided for @nutritionProteinsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Proteinat dhe hekuri'**
  String get nutritionProteinsTitle;

  /// No description provided for @foodIsMedicine.
  ///
  /// In sq, this message translates to:
  /// **'Ushqimi është shëndet'**
  String get foodIsMedicine;

  /// No description provided for @foodIsMedicineDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ushqehuni duke pasur parasysh shëndetin tuaj dhe të bebit.'**
  String get foodIsMedicineDesc;

  /// No description provided for @recommendedFoodsLabel.
  ///
  /// In sq, this message translates to:
  /// **'Ushqimet e rekomanduara'**
  String get recommendedFoodsLabel;

  /// No description provided for @cautionAndSafetyLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi dhe siguria'**
  String get cautionAndSafetyLabel;

  /// No description provided for @personalizingForNeeds.
  ///
  /// In sq, this message translates to:
  /// **'Po përshtatet sipas nevojave tuaja...'**
  String get personalizingForNeeds;

  /// No description provided for @nutritionSafetyWarning.
  ///
  /// In sq, this message translates to:
  /// **'Konsultohuni me mjekun para ndryshimeve të mëdha në ushqyerje.'**
  String get nutritionSafetyWarning;

  /// No description provided for @waterTrackerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e ujit'**
  String get waterTrackerTitle;

  /// No description provided for @litersToday.
  ///
  /// In sq, this message translates to:
  /// **'Litra sot'**
  String get litersToday;

  /// No description provided for @waterGoal.
  ///
  /// In sq, this message translates to:
  /// **'Synimi: {goal} L'**
  String waterGoal(String goal);

  /// No description provided for @todayHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i sotëm'**
  String get todayHistory;

  /// No description provided for @noEntriesToday.
  ///
  /// In sq, this message translates to:
  /// **'Sot nuk ka regjistrime të ujit.'**
  String get noEntriesToday;

  /// No description provided for @whyHydrationImportant.
  ///
  /// In sq, this message translates to:
  /// **'Pse është i rëndësishëm hidratimi?'**
  String get whyHydrationImportant;

  /// No description provided for @hydrationImportanceDesc.
  ///
  /// In sq, this message translates to:
  /// **'Hidratimi mbështet nivelin e lëngut amniotik dhe ndihmon transportin e lëndëve ushqyese te bebi.'**
  String get hydrationImportanceDesc;

  /// No description provided for @categoryLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kategoria'**
  String get categoryLabel;

  /// No description provided for @dateLabel.
  ///
  /// In sq, this message translates to:
  /// **'Data'**
  String get dateLabel;

  /// No description provided for @memoryTimeline.
  ///
  /// In sq, this message translates to:
  /// **'Rrjedha kohore e kujtimeve'**
  String get memoryTimeline;

  /// No description provided for @memoriesLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kujtimet'**
  String get memoriesLabel;

  /// No description provided for @progressLabel.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria'**
  String get progressLabel;

  /// No description provided for @lastMemoryLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kujtimi i fundit'**
  String get lastMemoryLabel;

  /// No description provided for @processingStatus.
  ///
  /// In sq, this message translates to:
  /// **'Duke përpunuar...'**
  String get processingStatus;

  /// No description provided for @aiStorytellerStatus.
  ///
  /// In sq, this message translates to:
  /// **'AI po shkruan historinë...'**
  String get aiStorytellerStatus;

  /// No description provided for @generatingStatus.
  ///
  /// In sq, this message translates to:
  /// **'Duke gjeneruar...'**
  String get generatingStatus;

  /// No description provided for @aiLabel.
  ///
  /// In sq, this message translates to:
  /// **'ASISTENTI AI'**
  String get aiLabel;

  /// No description provided for @aiPreparingPlan.
  ///
  /// In sq, this message translates to:
  /// **'AI po përgatit planin tuaj të personalizuar...'**
  String get aiPreparingPlan;

  /// No description provided for @allowAiAdvice.
  ///
  /// In sq, this message translates to:
  /// **'Lejoni AI të përgatisë këshilla të personalizuara për rrugëtimin tuaj.'**
  String get allowAiAdvice;

  /// No description provided for @analysis.
  ///
  /// In sq, this message translates to:
  /// **'Analiza'**
  String get analysis;

  /// No description provided for @average.
  ///
  /// In sq, this message translates to:
  /// **'Mesatarja'**
  String get average;

  /// No description provided for @babyDevelopmentTitle.
  ///
  /// In sq, this message translates to:
  /// **'Zhvillimi i bebit'**
  String get babyDevelopmentTitle;

  /// No description provided for @babyDiaryDescription.
  ///
  /// In sq, this message translates to:
  /// **'Kapni dhe ruani çdo moment të çmuar të rritjes së bebit tuaj.'**
  String get babyDiaryDescription;

  /// No description provided for @babyHasBeenBorn.
  ///
  /// In sq, this message translates to:
  /// **'Bebi ka lindur'**
  String get babyHasBeenBorn;

  /// No description provided for @babyNames.
  ///
  /// In sq, this message translates to:
  /// **'Emra për bebe'**
  String get babyNames;

  /// No description provided for @babyTrackers.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e bebit'**
  String get babyTrackers;

  /// No description provided for @backToPregnancy.
  ///
  /// In sq, this message translates to:
  /// **'Kthehu te shtatzënia'**
  String get backToPregnancy;

  /// No description provided for @bloodPressureProgress.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria e presionit të gjakut'**
  String get bloodPressureProgress;

  /// No description provided for @bloodPressureTrackingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e presionit të gjakut'**
  String get bloodPressureTrackingTitle;

  /// No description provided for @breastAndFormula.
  ///
  /// In sq, this message translates to:
  /// **'Gji dhe formulë'**
  String get breastAndFormula;

  /// No description provided for @breastfeeding.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja me gji'**
  String get breastfeeding;

  /// No description provided for @calculatePregnancyAge.
  ///
  /// In sq, this message translates to:
  /// **'Llogarit moshën e shtatzënisë'**
  String get calculatePregnancyAge;

  /// No description provided for @calendar.
  ///
  /// In sq, this message translates to:
  /// **'Kalendari'**
  String get calendar;

  /// No description provided for @care.
  ///
  /// In sq, this message translates to:
  /// **'Kujdesi'**
  String get care;

  /// No description provided for @certificates.
  ///
  /// In sq, this message translates to:
  /// **'Certifikatat'**
  String get certificates;

  /// No description provided for @confirm.
  ///
  /// In sq, this message translates to:
  /// **'Konfirmo'**
  String get confirm;

  /// No description provided for @contactEmail.
  ///
  /// In sq, this message translates to:
  /// **'Emaili i kontaktit'**
  String get contactEmail;

  /// No description provided for @contactEmailSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Dërgoni kërkesë zyrtare'**
  String get contactEmailSubtitle;

  /// No description provided for @contactUsSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Na kontaktoni për ndihmë ose mbështetje teknike. Ekipi ynë do t\'ju përgjigjet së shpejti.'**
  String get contactUsSubtitle;

  /// No description provided for @contactUsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Na kontaktoni'**
  String get contactUsTitle;

  /// No description provided for @contactWhatsApp.
  ///
  /// In sq, this message translates to:
  /// **'Na kontaktoni në WhatsApp'**
  String get contactWhatsApp;

  /// No description provided for @contactWhatsAppSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Bisedoni drejtpërdrejt me ne'**
  String get contactWhatsAppSubtitle;

  /// No description provided for @contractionHistoryDeleted.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i kontraksioneve u fshi'**
  String get contractionHistoryDeleted;

  /// No description provided for @contractionOngoing.
  ///
  /// In sq, this message translates to:
  /// **'Kontraksioni është në vazhdim'**
  String get contractionOngoing;

  /// No description provided for @contractionTimerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kohëmatësi i kontraksioneve'**
  String get contractionTimerTitle;

  /// No description provided for @criticalRecommendation.
  ///
  /// In sq, this message translates to:
  /// **'Rekomandim i rëndësishëm'**
  String get criticalRecommendation;

  /// No description provided for @dailyAiCoachTitle.
  ///
  /// In sq, this message translates to:
  /// **'Trajneri ditor AI'**
  String get dailyAiCoachTitle;

  /// No description provided for @dailyLog.
  ///
  /// In sq, this message translates to:
  /// **'Regjistri ditor'**
  String get dailyLog;

  /// No description provided for @dailyPlanError.
  ///
  /// In sq, this message translates to:
  /// **'Ndodhi një gabim gjatë gjenerimit të planit ditor.'**
  String get dailyPlanError;

  /// No description provided for @basedOnBothLikes.
  ///
  /// In sq, this message translates to:
  /// **'Bazuar në preferencat e të dy prindërve'**
  String get basedOnBothLikes;

  /// No description provided for @dataSavedSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Të dhënat u ruajtën me sukses'**
  String get dataSavedSuccess;

  /// No description provided for @deleteHistoryConfirm.
  ///
  /// In sq, this message translates to:
  /// **'A jeni të sigurt që dëshironi të fshini historikun?'**
  String get deleteHistoryConfirm;

  /// No description provided for @deleteMemory.
  ///
  /// In sq, this message translates to:
  /// **'Fshi kujtimin'**
  String get deleteMemory;

  /// No description provided for @deleteMemoryConfirmation.
  ///
  /// In sq, this message translates to:
  /// **'A jeni të sigurt që dëshironi ta fshini këtë kujtim?'**
  String get deleteMemoryConfirmation;

  /// No description provided for @descriptionRequiredError.
  ///
  /// In sq, this message translates to:
  /// **'Përshkrimi është i detyrueshëm'**
  String get descriptionRequiredError;

  /// No description provided for @detailsLabel.
  ///
  /// In sq, this message translates to:
  /// **'Detajet'**
  String get detailsLabel;

  /// No description provided for @developmentAndMemories.
  ///
  /// In sq, this message translates to:
  /// **'Zhvillimi dhe kujtimet'**
  String get developmentAndMemories;

  /// No description provided for @diapers.
  ///
  /// In sq, this message translates to:
  /// **'Pelenat'**
  String get diapers;

  /// No description provided for @diastolic.
  ///
  /// In sq, this message translates to:
  /// **'Diastolik'**
  String get diastolic;

  /// No description provided for @energy.
  ///
  /// In sq, this message translates to:
  /// **'Energjia'**
  String get energy;

  /// No description provided for @epdsTest.
  ///
  /// In sq, this message translates to:
  /// **'Vlerësimi i depresionit pas lindjes (EPDS)'**
  String get epdsTest;

  /// No description provided for @errorEmailApp.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të hapej aplikacioni i emailit'**
  String get errorEmailApp;

  /// No description provided for @errorInvalidCredential.
  ///
  /// In sq, this message translates to:
  /// **'Të dhënat e identifikimit janë të pavlefshme'**
  String get errorInvalidCredential;

  /// No description provided for @errorLoadingDailyAdvice.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të ngarkohej këshilla e sotme'**
  String get errorLoadingDailyAdvice;

  /// No description provided for @errorSignupFailed.
  ///
  /// In sq, this message translates to:
  /// **'Regjistrimi dështoi'**
  String get errorSignupFailed;

  /// No description provided for @errorUserDisabled.
  ///
  /// In sq, this message translates to:
  /// **'Kjo llogari është çaktivizuar'**
  String get errorUserDisabled;

  /// No description provided for @errorWhatsApp.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të hapej WhatsApp'**
  String get errorWhatsApp;

  /// No description provided for @expectedDueDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e parashikuar e lindjes'**
  String get expectedDueDate;

  /// No description provided for @failedToUpdateFavorites.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të përditësoheshin të preferuarat'**
  String get failedToUpdateFavorites;

  /// No description provided for @feeding.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja'**
  String get feeding;

  /// No description provided for @fillAllRequiredFields.
  ///
  /// In sq, this message translates to:
  /// **'Plotësoni të gjitha fushat e detyrueshme'**
  String get fillAllRequiredFields;

  /// No description provided for @food.
  ///
  /// In sq, this message translates to:
  /// **'Ushqimi'**
  String get food;

  /// No description provided for @foodTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ushqimi'**
  String get foodTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Shkruani emailin për të rivendosur fjalëkalimin.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forMother.
  ///
  /// In sq, this message translates to:
  /// **'Për nënën'**
  String get forMother;

  /// No description provided for @forMothers.
  ///
  /// In sq, this message translates to:
  /// **'Për nënat'**
  String get forMothers;

  /// No description provided for @forumBlockUser.
  ///
  /// In sq, this message translates to:
  /// **'Blloko përdoruesin'**
  String get forumBlockUser;

  /// No description provided for @forumCategoryAll.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha kategoritë'**
  String get forumCategoryAll;

  /// No description provided for @forumCategoryBabyMovements.
  ///
  /// In sq, this message translates to:
  /// **'Lëvizjet e bebit'**
  String get forumCategoryBabyMovements;

  /// No description provided for @forumCategoryFood.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja'**
  String get forumCategoryFood;

  /// No description provided for @forumCategoryLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kategoria'**
  String get forumCategoryLabel;

  /// No description provided for @forumCategoryMeetings.
  ///
  /// In sq, this message translates to:
  /// **'Takime'**
  String get forumCategoryMeetings;

  /// No description provided for @forumCategoryPreparation.
  ///
  /// In sq, this message translates to:
  /// **'Përgatitja'**
  String get forumCategoryPreparation;

  /// No description provided for @forumCategorySupport.
  ///
  /// In sq, this message translates to:
  /// **'Mbështetja'**
  String get forumCategorySupport;

  /// No description provided for @forumCategorySymptoms.
  ///
  /// In sq, this message translates to:
  /// **'Simptomat'**
  String get forumCategorySymptoms;

  /// No description provided for @forumCommunitySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Lidhuni me nëna të tjera'**
  String get forumCommunitySubtitle;

  /// No description provided for @forumConsentAgree.
  ///
  /// In sq, this message translates to:
  /// **'Pajtohem'**
  String get forumConsentAgree;

  /// No description provided for @forumConsentText.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem respektoni rregullat e komunitetit kur publikoni.'**
  String get forumConsentText;

  /// No description provided for @forumConsentTitle.
  ///
  /// In sq, this message translates to:
  /// **'Marrëveshja e komunitetit'**
  String get forumConsentTitle;

  /// No description provided for @forumDeletePost.
  ///
  /// In sq, this message translates to:
  /// **'Fshi postimin'**
  String get forumDeletePost;

  /// No description provided for @forumDiscussion.
  ///
  /// In sq, this message translates to:
  /// **'Diskutim'**
  String get forumDiscussion;

  /// No description provided for @forumDiscuto.
  ///
  /// In sq, this message translates to:
  /// **'Diskuto'**
  String get forumDiscuto;

  /// No description provided for @forumEmptySubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Filloni bisedën e parë.'**
  String get forumEmptySubtitle;

  /// No description provided for @forumEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka postime'**
  String get forumEmptyTitle;

  /// No description provided for @forumJoinConversation.
  ///
  /// In sq, this message translates to:
  /// **'Bashkohuni në bisedë'**
  String get forumJoinConversation;

  /// No description provided for @forumMention.
  ///
  /// In sq, this message translates to:
  /// **'Përmend dikë'**
  String get forumMention;

  /// No description provided for @forumMiresi.
  ///
  /// In sq, this message translates to:
  /// **'Mirësia'**
  String get forumMiresi;

  /// No description provided for @forumNewPost.
  ///
  /// In sq, this message translates to:
  /// **'Postim i ri'**
  String get forumNewPost;

  /// No description provided for @forumNoCommentsSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Bëhuni i pari që komentoni.'**
  String get forumNoCommentsSubtitle;

  /// No description provided for @forumNoCommentsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka komente'**
  String get forumNoCommentsTitle;

  /// No description provided for @forumNotNow.
  ///
  /// In sq, this message translates to:
  /// **'Jo tani'**
  String get forumNotNow;

  /// No description provided for @forumOriginalMessage.
  ///
  /// In sq, this message translates to:
  /// **'Mesazhi origjinal'**
  String get forumOriginalMessage;

  /// No description provided for @forumPhoto.
  ///
  /// In sq, this message translates to:
  /// **'Foto'**
  String get forumPhoto;

  /// No description provided for @forumPleaseWriteSomething.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem shkruani diçka.'**
  String get forumPleaseWriteSomething;

  /// No description provided for @forumPostDeleted.
  ///
  /// In sq, this message translates to:
  /// **'Postimi u fshi'**
  String get forumPostDeleted;

  /// No description provided for @forumPostReported.
  ///
  /// In sq, this message translates to:
  /// **'Postimi u raportua'**
  String get forumPostReported;

  /// No description provided for @forumPublishBtn.
  ///
  /// In sq, this message translates to:
  /// **'Publiko'**
  String get forumPublishBtn;

  /// No description provided for @forumPublishedSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Postimi u publikua me sukses'**
  String get forumPublishedSuccess;

  /// No description provided for @forumReport.
  ///
  /// In sq, this message translates to:
  /// **'Raporto'**
  String get forumReport;

  /// No description provided for @forumReportConfirmContent.
  ///
  /// In sq, this message translates to:
  /// **'Dëshironi ta raportoni këtë përmbajtje?'**
  String get forumReportConfirmContent;

  /// No description provided for @forumReportConfirmTitle.
  ///
  /// In sq, this message translates to:
  /// **'Raporto përmbajtjen'**
  String get forumReportConfirmTitle;

  /// No description provided for @forumReportReasonFalseInfo.
  ///
  /// In sq, this message translates to:
  /// **'Informacion i rremë'**
  String get forumReportReasonFalseInfo;

  /// No description provided for @forumReportReasonInappropriate.
  ///
  /// In sq, this message translates to:
  /// **'Përmbajtje e papërshtatshme'**
  String get forumReportReasonInappropriate;

  /// No description provided for @forumReportReasonOffensive.
  ///
  /// In sq, this message translates to:
  /// **'Përmbajtje fyese'**
  String get forumReportReasonOffensive;

  /// No description provided for @forumReportReasonOther.
  ///
  /// In sq, this message translates to:
  /// **'Tjetër'**
  String get forumReportReasonOther;

  /// No description provided for @forumReportReasonSpam.
  ///
  /// In sq, this message translates to:
  /// **'Spam'**
  String get forumReportReasonSpam;

  /// No description provided for @forumRespekt.
  ///
  /// In sq, this message translates to:
  /// **'Respekti'**
  String get forumRespekt;

  /// No description provided for @forumSafetyAgree.
  ///
  /// In sq, this message translates to:
  /// **'I kuptoj rregullat'**
  String get forumSafetyAgree;

  /// No description provided for @forumSafetyNotice.
  ///
  /// In sq, this message translates to:
  /// **'Njoftim sigurie'**
  String get forumSafetyNotice;

  /// No description provided for @forumSafetyRulesText.
  ///
  /// In sq, this message translates to:
  /// **'Respektoni të tjerët, mbroni privatësinë dhe mos ndani këshilla mjekësore të pasigurta.'**
  String get forumSafetyRulesText;

  /// No description provided for @forumSafetyRulesTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rregullat e sigurisë së komunitetit'**
  String get forumSafetyRulesTitle;

  /// No description provided for @forumSafetyTip.
  ///
  /// In sq, this message translates to:
  /// **'Këshillë sigurie'**
  String get forumSafetyTip;

  /// No description provided for @forumShareMoment.
  ///
  /// In sq, this message translates to:
  /// **'Ndani një moment'**
  String get forumShareMoment;

  /// No description provided for @forumShowOriginal.
  ///
  /// In sq, this message translates to:
  /// **'Shfaq origjinalin'**
  String get forumShowOriginal;

  /// No description provided for @forumSiguri.
  ///
  /// In sq, this message translates to:
  /// **'Siguria'**
  String get forumSiguri;

  /// No description provided for @forumSupportSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Ndani përvojat dhe mbështetni njëra-tjetrën'**
  String get forumSupportSubtitle;

  /// No description provided for @forumThinkingLabel.
  ///
  /// In sq, this message translates to:
  /// **'Duke menduar...'**
  String get forumThinkingLabel;

  /// No description provided for @forumTranslate.
  ///
  /// In sq, this message translates to:
  /// **'Përkthe'**
  String get forumTranslate;

  /// No description provided for @forumTranslating.
  ///
  /// In sq, this message translates to:
  /// **'Duke përkthyer...'**
  String get forumTranslating;

  /// No description provided for @forumTranslationFailed.
  ///
  /// In sq, this message translates to:
  /// **'Përkthimi dështoi'**
  String get forumTranslationFailed;

  /// No description provided for @forumWriteComment.
  ///
  /// In sq, this message translates to:
  /// **'Shkruani koment...'**
  String get forumWriteComment;

  /// No description provided for @frequency.
  ///
  /// In sq, this message translates to:
  /// **'Frekuenca'**
  String get frequency;

  /// No description provided for @generalGuideline.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzim i përgjithshëm'**
  String get generalGuideline;

  /// No description provided for @generateAdvice.
  ///
  /// In sq, this message translates to:
  /// **'Gjenero këshilla'**
  String get generateAdvice;

  /// No description provided for @generateAiBook.
  ///
  /// In sq, this message translates to:
  /// **'Gjenero librin AI'**
  String get generateAiBook;

  /// No description provided for @generateMemories.
  ///
  /// In sq, this message translates to:
  /// **'Gjenero kujtime'**
  String get generateMemories;

  /// No description provided for @glucoseLevel.
  ///
  /// In sq, this message translates to:
  /// **'Niveli i glukozës'**
  String get glucoseLevel;

  /// No description provided for @glucoseProgress.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria e glukozës'**
  String get glucoseProgress;

  /// No description provided for @glucoseTrackingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e glukozës'**
  String get glucoseTrackingTitle;

  /// No description provided for @growth.
  ///
  /// In sq, this message translates to:
  /// **'Rritja'**
  String get growth;

  /// No description provided for @health.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti'**
  String get health;

  /// No description provided for @healthChecker.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolli i shëndetit'**
  String get healthChecker;

  /// No description provided for @helpUsImprove.
  ///
  /// In sq, this message translates to:
  /// **'Na ndihmoni të përmirësohemi'**
  String get helpUsImprove;

  /// No description provided for @highImportance.
  ///
  /// In sq, this message translates to:
  /// **'Rëndësi e lartë'**
  String get highImportance;

  /// No description provided for @history.
  ///
  /// In sq, this message translates to:
  /// **'Historiku'**
  String get history;

  /// No description provided for @hospitalBag.
  ///
  /// In sq, this message translates to:
  /// **'Çanta e spitalit'**
  String get hospitalBag;

  /// No description provided for @kickAddKick.
  ///
  /// In sq, this message translates to:
  /// **'Shto goditje'**
  String get kickAddKick;

  /// No description provided for @kickCount.
  ///
  /// In sq, this message translates to:
  /// **'Numri i goditjeve'**
  String get kickCount;

  /// No description provided for @kickCountLabel.
  ///
  /// In sq, this message translates to:
  /// **'Goditje'**
  String get kickCountLabel;

  /// No description provided for @kickDuration.
  ///
  /// In sq, this message translates to:
  /// **'Kohëzgjatja'**
  String get kickDuration;

  /// No description provided for @kickFinishSession.
  ///
  /// In sq, this message translates to:
  /// **'Përfundo seancën'**
  String get kickFinishSession;

  /// No description provided for @kickNoSessionsYet.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka seanca'**
  String get kickNoSessionsYet;

  /// No description provided for @kickPreviousSessions.
  ///
  /// In sq, this message translates to:
  /// **'Seancat e mëparshme'**
  String get kickPreviousSessions;

  /// No description provided for @kickReset.
  ///
  /// In sq, this message translates to:
  /// **'Rivendos'**
  String get kickReset;

  /// No description provided for @kickStartTime.
  ///
  /// In sq, this message translates to:
  /// **'Koha e fillimit'**
  String get kickStartTime;

  /// No description provided for @kickTapToStart.
  ///
  /// In sq, this message translates to:
  /// **'Prekni për të filluar'**
  String get kickTapToStart;

  /// No description provided for @later.
  ///
  /// In sq, this message translates to:
  /// **'Më vonë'**
  String get later;

  /// No description provided for @mandatoryUpdate.
  ///
  /// In sq, this message translates to:
  /// **'Përditësim i detyrueshëm'**
  String get mandatoryUpdate;

  /// No description provided for @mandatoryUpdateDesc.
  ///
  /// In sq, this message translates to:
  /// **'Përditësoni aplikacionin për të vazhduar.'**
  String get mandatoryUpdateDesc;

  /// No description provided for @memories.
  ///
  /// In sq, this message translates to:
  /// **'Kujtimet'**
  String get memories;

  /// No description provided for @memoryBook.
  ///
  /// In sq, this message translates to:
  /// **'Libri i Kujtimeve'**
  String get memoryBook;

  /// No description provided for @memoryDeletedSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Kujtimi u fshi me sukses'**
  String get memoryDeletedSuccess;

  /// No description provided for @memoryTypeLabel.
  ///
  /// In sq, this message translates to:
  /// **'Lloji i kujtimit'**
  String get memoryTypeLabel;

  /// No description provided for @memoryTypeMoment.
  ///
  /// In sq, this message translates to:
  /// **'Moment'**
  String get memoryTypeMoment;

  /// No description provided for @memoryTypeNote.
  ///
  /// In sq, this message translates to:
  /// **'Shënim'**
  String get memoryTypeNote;

  /// No description provided for @memoryTypePhoto.
  ///
  /// In sq, this message translates to:
  /// **'Foto'**
  String get memoryTypePhoto;

  /// No description provided for @menstrualCycle.
  ///
  /// In sq, this message translates to:
  /// **'Cikli menstrual'**
  String get menstrualCycle;

  /// No description provided for @milkInventory.
  ///
  /// In sq, this message translates to:
  /// **'Rezerva e qumështit'**
  String get milkInventory;

  /// No description provided for @mode.
  ///
  /// In sq, this message translates to:
  /// **'Modaliteti'**
  String get mode;

  /// No description provided for @moments.
  ///
  /// In sq, this message translates to:
  /// **'Momentet'**
  String get moments;

  /// No description provided for @movement.
  ///
  /// In sq, this message translates to:
  /// **'Lëvizja'**
  String get movement;

  /// No description provided for @music.
  ///
  /// In sq, this message translates to:
  /// **'Muzika'**
  String get music;

  /// No description provided for @musicCatAll.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha'**
  String get musicCatAll;

  /// No description provided for @musicCatLullaby.
  ///
  /// In sq, this message translates to:
  /// **'Ninulla'**
  String get musicCatLullaby;

  /// No description provided for @musicCatNature.
  ///
  /// In sq, this message translates to:
  /// **'Tingujt e natyrës'**
  String get musicCatNature;

  /// No description provided for @musicCatPiano.
  ///
  /// In sq, this message translates to:
  /// **'Piano'**
  String get musicCatPiano;

  /// No description provided for @musicCatSleep.
  ///
  /// In sq, this message translates to:
  /// **'Gjumi'**
  String get musicCatSleep;

  /// No description provided for @musicErrorLoading.
  ///
  /// In sq, this message translates to:
  /// **'Nuk mund të ngarkohej muzika'**
  String get musicErrorLoading;

  /// No description provided for @musicNoMelodies.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka melodi të disponueshme'**
  String get musicNoMelodies;

  /// No description provided for @musicPremiumCollection.
  ///
  /// In sq, this message translates to:
  /// **'Koleksioni Premium'**
  String get musicPremiumCollection;

  /// No description provided for @musicRelaxingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Muzikë relaksuese'**
  String get musicRelaxingTitle;

  /// No description provided for @musicSleepTimer.
  ///
  /// In sq, this message translates to:
  /// **'Kohëmatësi i gjumit'**
  String get musicSleepTimer;

  /// No description provided for @musicTimerFinished.
  ///
  /// In sq, this message translates to:
  /// **'Koha përfundoi'**
  String get musicTimerFinished;

  /// No description provided for @musicTrack1Sub.
  ///
  /// In sq, this message translates to:
  /// **'Melodi relaksuese'**
  String get musicTrack1Sub;

  /// No description provided for @musicTrack1Title.
  ///
  /// In sq, this message translates to:
  /// **'Momente qetësie'**
  String get musicTrack1Title;

  /// No description provided for @musicTrack2Sub.
  ///
  /// In sq, this message translates to:
  /// **'Tinguj të butë'**
  String get musicTrack2Sub;

  /// No description provided for @musicTrack2Title.
  ///
  /// In sq, this message translates to:
  /// **'Ëndrra të ëmbla'**
  String get musicTrack2Title;

  /// No description provided for @musicTrack3Sub.
  ///
  /// In sq, this message translates to:
  /// **'Atmosferë natyrore'**
  String get musicTrack3Sub;

  /// No description provided for @musicTrack3Title.
  ///
  /// In sq, this message translates to:
  /// **'Tingujt e natyrës'**
  String get musicTrack3Title;

  /// No description provided for @musicTrack4Sub.
  ///
  /// In sq, this message translates to:
  /// **'Piano e butë'**
  String get musicTrack4Sub;

  /// No description provided for @musicTrack4Title.
  ///
  /// In sq, this message translates to:
  /// **'Relaksim me piano'**
  String get musicTrack4Title;

  /// No description provided for @musicTrack5Sub.
  ///
  /// In sq, this message translates to:
  /// **'Gjumë i qetë'**
  String get musicTrack5Sub;

  /// No description provided for @musicTrack5Title.
  ///
  /// In sq, this message translates to:
  /// **'Melodi për gjumë'**
  String get musicTrack5Title;

  /// No description provided for @musicTrack6Sub.
  ///
  /// In sq, this message translates to:
  /// **'Tinguj qetësues'**
  String get musicTrack6Sub;

  /// No description provided for @musicTrack6Title.
  ///
  /// In sq, this message translates to:
  /// **'Ninullë e ëmbël'**
  String get musicTrack6Title;

  /// No description provided for @namesForBoys.
  ///
  /// In sq, this message translates to:
  /// **'Emra për djem'**
  String get namesForBoys;

  /// No description provided for @namesForGirls.
  ///
  /// In sq, this message translates to:
  /// **'Emra për vajza'**
  String get namesForGirls;

  /// No description provided for @noContractionsYet.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka kontraksione të regjistruara'**
  String get noContractionsYet;

  /// No description provided for @noPregnancyPhotos.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka foto të shtatzënisë'**
  String get noPregnancyPhotos;

  /// No description provided for @noRecordsYet.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka regjistrime'**
  String get noRecordsYet;

  /// No description provided for @nutritionFoodsToAvoid.
  ///
  /// In sq, this message translates to:
  /// **'Ushqime që duhen shmangur'**
  String get nutritionFoodsToAvoid;

  /// No description provided for @nutritionFruitsVegDesc.
  ///
  /// In sq, this message translates to:
  /// **'Përfshini fruta dhe perime të ndryshme, të lara mirë.'**
  String get nutritionFruitsVegDesc;

  /// No description provided for @nutritionFruitsVegTitle.
  ///
  /// In sq, this message translates to:
  /// **'Frutat dhe perimet'**
  String get nutritionFruitsVegTitle;

  /// No description provided for @nutritionHighMercuryFishDesc.
  ///
  /// In sq, this message translates to:
  /// **'Shmangni peshqit me përmbajtje të lartë merkuri gjatë shtatzënisë.'**
  String get nutritionHighMercuryFishDesc;

  /// No description provided for @nutritionHighMercuryFishTitle.
  ///
  /// In sq, this message translates to:
  /// **'Peshq me përmbajtje të lartë merkuri'**
  String get nutritionHighMercuryFishTitle;

  /// No description provided for @nutritionProteinsDesc.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni burime të ndryshme proteinash dhe gatuajini mirë produktet shtazore.'**
  String get nutritionProteinsDesc;

  /// No description provided for @nutritionRawMeatDesc.
  ///
  /// In sq, this message translates to:
  /// **'Shmangni mishin e pagatuar ose të gatuar jo mjaftueshëm gjatë shtatzënisë.'**
  String get nutritionRawMeatDesc;

  /// No description provided for @nutritionRawMeatTitle.
  ///
  /// In sq, this message translates to:
  /// **'Mish i pagatuar ose i gatuar jo mjaftueshëm'**
  String get nutritionRawMeatTitle;

  /// No description provided for @nutritionRecommendedFoods.
  ///
  /// In sq, this message translates to:
  /// **'Ushqimet e rekomanduara'**
  String get nutritionRecommendedFoods;

  /// No description provided for @nutritionTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ushqyerja'**
  String get nutritionTitle;

  /// No description provided for @nutritionUnpasteurizedCheeseDesc.
  ///
  /// In sq, this message translates to:
  /// **'Shmangni djathin nga qumështi i papasterizuar, përveç rasteve kur është gatuar në mënyrë të sigurt.'**
  String get nutritionUnpasteurizedCheeseDesc;

  /// No description provided for @nutritionUnpasteurizedCheeseTitle.
  ///
  /// In sq, this message translates to:
  /// **'Djathë nga qumështi i papasterizuar'**
  String get nutritionUnpasteurizedCheeseTitle;

  /// No description provided for @nutritionWholeGrainsDesc.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni drithëra integrale si pjesë e një diete të ekuilibruar.'**
  String get nutritionWholeGrainsDesc;

  /// No description provided for @nutritionWholeGrainsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Drithërat integrale'**
  String get nutritionWholeGrainsTitle;

  /// No description provided for @optionalUpdateDesc.
  ///
  /// In sq, this message translates to:
  /// **'Një version i ri është i disponueshëm.'**
  String get optionalUpdateDesc;

  /// No description provided for @ovulationBestDays.
  ///
  /// In sq, this message translates to:
  /// **'Ditët më të përshtatshme'**
  String get ovulationBestDays;

  /// No description provided for @ovulationCalculate.
  ///
  /// In sq, this message translates to:
  /// **'Llogarit'**
  String get ovulationCalculate;

  /// No description provided for @ovulationCycleDetails.
  ///
  /// In sq, this message translates to:
  /// **'Detajet e ciklit'**
  String get ovulationCycleDetails;

  /// No description provided for @ovulationCycleLength.
  ///
  /// In sq, this message translates to:
  /// **'Gjatësia e ciklit'**
  String get ovulationCycleLength;

  /// No description provided for @ovulationDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Këto data janë të përafërta dhe nuk janë metodë e besueshme kontracepsioni.'**
  String get ovulationDisclaimer;

  /// No description provided for @ovulationFertileWindow.
  ///
  /// In sq, this message translates to:
  /// **'Periudhë fertile'**
  String get ovulationFertileWindow;

  /// No description provided for @ovulationLastPeriod.
  ///
  /// In sq, this message translates to:
  /// **'Menstruacionet e fundit'**
  String get ovulationLastPeriod;

  /// No description provided for @ovulationPredicted.
  ///
  /// In sq, this message translates to:
  /// **'Ovulimi i parashikuar'**
  String get ovulationPredicted;

  /// No description provided for @ovulationReset.
  ///
  /// In sq, this message translates to:
  /// **'Rivendos'**
  String get ovulationReset;

  /// No description provided for @ovulationResults.
  ///
  /// In sq, this message translates to:
  /// **'Rezultatet'**
  String get ovulationResults;

  /// No description provided for @ovulationSelectDateError.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem zgjidhni një datë.'**
  String get ovulationSelectDateError;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In sq, this message translates to:
  /// **'Emaili për rivendosjen e fjalëkalimit u dërgua'**
  String get passwordResetEmailSent;

  /// No description provided for @pastAdvice.
  ///
  /// In sq, this message translates to:
  /// **'Këshillat e mëparshme'**
  String get pastAdvice;

  /// No description provided for @photoGallery.
  ///
  /// In sq, this message translates to:
  /// **'Galeria e fotove'**
  String get photoGallery;

  /// No description provided for @photoNoteOptional.
  ///
  /// In sq, this message translates to:
  /// **'Shënim (opsional)'**
  String get photoNoteOptional;

  /// No description provided for @photos.
  ///
  /// In sq, this message translates to:
  /// **'Fotot'**
  String get photos;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem shkruani emailin.'**
  String get pleaseEnterEmail;

  /// No description provided for @postpartumHealing.
  ///
  /// In sq, this message translates to:
  /// **'Rikuperimi pas lindjes'**
  String get postpartumHealing;

  /// No description provided for @pregnancyCalculator.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësi i shtatzënisë'**
  String get pregnancyCalculator;

  /// No description provided for @pregnancyPhotosTitle.
  ///
  /// In sq, this message translates to:
  /// **'Fotot e shtatzënisë'**
  String get pregnancyPhotosTitle;

  /// No description provided for @pregnancyWeekLabel.
  ///
  /// In sq, this message translates to:
  /// **'Java e shtatzënisë'**
  String get pregnancyWeekLabel;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In sq, this message translates to:
  /// **'Lexoni politikën tonë të privatësisë për hollësi rreth trajtimit të të dhënave.'**
  String get privacyPolicyContent;

  /// No description provided for @professionalGuidance.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzime profesionale'**
  String get professionalGuidance;

  /// No description provided for @profileTitle.
  ///
  /// In sq, this message translates to:
  /// **'Profili'**
  String get profileTitle;

  /// No description provided for @readFull.
  ///
  /// In sq, this message translates to:
  /// **'Lexo më shumë'**
  String get readFull;

  /// No description provided for @readyToStart.
  ///
  /// In sq, this message translates to:
  /// **'Gati për të filluar?'**
  String get readyToStart;

  /// No description provided for @recoveryTracking.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e rikuperimit'**
  String get recoveryTracking;

  /// No description provided for @reels.
  ///
  /// In sq, this message translates to:
  /// **'Video të shkurtra'**
  String get reels;

  /// No description provided for @retryAction.
  ///
  /// In sq, this message translates to:
  /// **'Provo përsëri'**
  String get retryAction;

  /// No description provided for @saveData.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj të dhënat'**
  String get saveData;

  /// No description provided for @savingMemoryTitle.
  ///
  /// In sq, this message translates to:
  /// **'Duke ruajtur kujtimin...'**
  String get savingMemoryTitle;

  /// No description provided for @search.
  ///
  /// In sq, this message translates to:
  /// **'Kërko'**
  String get search;

  /// No description provided for @seeWhatsHappening.
  ///
  /// In sq, this message translates to:
  /// **'Shiko çfarë po ndodh'**
  String get seeWhatsHappening;

  /// No description provided for @selectDate.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidh datën'**
  String get selectDate;

  /// No description provided for @selectLmpDescription.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni ditën e parë të menstruacioneve të fundit.'**
  String get selectLmpDescription;

  /// No description provided for @sendBtn.
  ///
  /// In sq, this message translates to:
  /// **'Dërgo'**
  String get sendBtn;

  /// No description provided for @shareMemory.
  ///
  /// In sq, this message translates to:
  /// **'Ndaj kujtimin'**
  String get shareMemory;

  /// No description provided for @sleep.
  ///
  /// In sq, this message translates to:
  /// **'Gjumi'**
  String get sleep;

  /// No description provided for @socialFeed.
  ///
  /// In sq, this message translates to:
  /// **'Rrjeti social'**
  String get socialFeed;

  /// No description provided for @sourceWho.
  ///
  /// In sq, this message translates to:
  /// **'Burimi: OBSH'**
  String get sourceWho;

  /// No description provided for @specificRecommendations.
  ///
  /// In sq, this message translates to:
  /// **'Rekomandime specifike'**
  String get specificRecommendations;

  /// No description provided for @startBabyDiary.
  ///
  /// In sq, this message translates to:
  /// **'Fillo ditarin e bebit'**
  String get startBabyDiary;

  /// No description provided for @startBabyMode.
  ///
  /// In sq, this message translates to:
  /// **'Aktivizo modalitetin e bebit'**
  String get startBabyMode;

  /// No description provided for @startBabyModePrompt.
  ///
  /// In sq, this message translates to:
  /// **'Dëshironi të filloni ndjekjen e bebit pas lindjes?'**
  String get startBabyModePrompt;

  /// No description provided for @startContraction.
  ///
  /// In sq, this message translates to:
  /// **'Fillo kontraksionin'**
  String get startContraction;

  /// No description provided for @statistics.
  ///
  /// In sq, this message translates to:
  /// **'Statistikat'**
  String get statistics;

  /// No description provided for @stopContraction.
  ///
  /// In sq, this message translates to:
  /// **'Ndalo kontraksionin'**
  String get stopContraction;

  /// No description provided for @summary.
  ///
  /// In sq, this message translates to:
  /// **'Përmbledhja'**
  String get summary;

  /// No description provided for @sweetJourney.
  ///
  /// In sq, this message translates to:
  /// **'Një rrugëtim i bukur'**
  String get sweetJourney;

  /// No description provided for @symptomCheckerDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Ky mjet është informues dhe nuk zëvendëson këshillën e pediatrit.'**
  String get symptomCheckerDisclaimer;

  /// No description provided for @symptomCheckerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolli i simptomave'**
  String get symptomCheckerTitle;

  /// No description provided for @symptomCheckerWhatAilsBaby.
  ///
  /// In sq, this message translates to:
  /// **'Çfarë simptomash ka bebi juaj?'**
  String get symptomCheckerWhatAilsBaby;

  /// No description provided for @symptomCough.
  ///
  /// In sq, this message translates to:
  /// **'Kollë'**
  String get symptomCough;

  /// No description provided for @symptomCoughGuidance1.
  ///
  /// In sq, this message translates to:
  /// **'Vëzhgoni frymëmarrjen dhe hidratimin.'**
  String get symptomCoughGuidance1;

  /// No description provided for @symptomCoughGuidance2.
  ///
  /// In sq, this message translates to:
  /// **'Kontaktoni pediatrin nëse simptomat vazhdojnë ose përkeqësohen.'**
  String get symptomCoughGuidance2;

  /// No description provided for @symptomCoughGuidance3.
  ///
  /// In sq, this message translates to:
  /// **'Kërkoni ndihmë urgjente nëse bebi ka vështirësi në frymëmarrje.'**
  String get symptomCoughGuidance3;

  /// No description provided for @symptomFever.
  ///
  /// In sq, this message translates to:
  /// **'Temperaturë'**
  String get symptomFever;

  /// No description provided for @symptomFeverGuidance1.
  ///
  /// In sq, this message translates to:
  /// **'Matni temperaturën me termometër.'**
  String get symptomFeverGuidance1;

  /// No description provided for @symptomFeverGuidance2.
  ///
  /// In sq, this message translates to:
  /// **'Kontaktoni menjëherë mjekun nëse një foshnjë nën tre muaj ka temperaturë.'**
  String get symptomFeverGuidance2;

  /// No description provided for @symptomFeverGuidance3.
  ///
  /// In sq, this message translates to:
  /// **'Kërkoni ndihmë urgjente nëse bebi është shumë i përgjumur ose ka vështirësi në frymëmarrje.'**
  String get symptomFeverGuidance3;

  /// No description provided for @symptomRash.
  ///
  /// In sq, this message translates to:
  /// **'Skuqje e lëkurës'**
  String get symptomRash;

  /// No description provided for @symptomRashGuidance1.
  ///
  /// In sq, this message translates to:
  /// **'Vëzhgoni ndryshimet e skuqjes dhe simptomat e tjera.'**
  String get symptomRashGuidance1;

  /// No description provided for @symptomRashGuidance2.
  ///
  /// In sq, this message translates to:
  /// **'Kërkoni ndihmë urgjente për skuqje që nuk zbehet nga shtypja ose nëse fëmija është shumë i sëmurë.'**
  String get symptomRashGuidance2;

  /// No description provided for @symptoms.
  ///
  /// In sq, this message translates to:
  /// **'Simptomat'**
  String get symptoms;

  /// No description provided for @symptomsBackPainDesc.
  ///
  /// In sq, this message translates to:
  /// **'Dhimbja e shpinës mund të shfaqet gjatë shtatzënisë.'**
  String get symptomsBackPainDesc;

  /// No description provided for @symptomsBackPainTitle.
  ///
  /// In sq, this message translates to:
  /// **'Dhimbje shpine'**
  String get symptomsBackPainTitle;

  /// No description provided for @symptomsFatigueDesc.
  ///
  /// In sq, this message translates to:
  /// **'Lodhja është e zakonshme gjatë shtatzënisë.'**
  String get symptomsFatigueDesc;

  /// No description provided for @symptomsFatigueTitle.
  ///
  /// In sq, this message translates to:
  /// **'Lodhje'**
  String get symptomsFatigueTitle;

  /// No description provided for @symptomsNauseaDesc.
  ///
  /// In sq, this message translates to:
  /// **'Të përzierat mund të shfaqen sidomos në fillim të shtatzënisë.'**
  String get symptomsNauseaDesc;

  /// No description provided for @symptomsNauseaTitle.
  ///
  /// In sq, this message translates to:
  /// **'Të përziera'**
  String get symptomsNauseaTitle;

  /// No description provided for @symptomVomiting.
  ///
  /// In sq, this message translates to:
  /// **'Të vjella'**
  String get symptomVomiting;

  /// No description provided for @symptomVomitingGuidance1.
  ///
  /// In sq, this message translates to:
  /// **'Jepni lëngje në sasi të vogla dhe shpesh.'**
  String get symptomVomitingGuidance1;

  /// No description provided for @symptomVomitingGuidance2.
  ///
  /// In sq, this message translates to:
  /// **'Kontaktoni mjekun nëse të vjellat vazhdojnë ose shfaqen shenja dehidratimi.'**
  String get symptomVomitingGuidance2;

  /// No description provided for @symptomVomitingGuidance3.
  ///
  /// In sq, this message translates to:
  /// **'Kërkoni ndihmë urgjente nëse ka gjak në të vjella ose përgjumje të rëndë.'**
  String get symptomVomitingGuidance3;

  /// No description provided for @systolic.
  ///
  /// In sq, this message translates to:
  /// **'Sistolik'**
  String get systolic;

  /// No description provided for @tags.
  ///
  /// In sq, this message translates to:
  /// **'Etiketat'**
  String get tags;

  /// No description provided for @todayAdvice.
  ///
  /// In sq, this message translates to:
  /// **'Këshilla e sotme'**
  String get todayAdvice;

  /// No description provided for @todayInRoutine.
  ///
  /// In sq, this message translates to:
  /// **'Sot në rutinën tuaj'**
  String get todayInRoutine;

  /// No description provided for @updateNow.
  ///
  /// In sq, this message translates to:
  /// **'Përditëso tani'**
  String get updateNow;

  /// No description provided for @vaccines.
  ///
  /// In sq, this message translates to:
  /// **'Vaksinat'**
  String get vaccines;

  /// No description provided for @videoFeed.
  ///
  /// In sq, this message translates to:
  /// **'Video në rrjet'**
  String get videoFeed;

  /// No description provided for @viewAgenda.
  ///
  /// In sq, this message translates to:
  /// **'Shiko agjendën'**
  String get viewAgenda;

  /// No description provided for @weightKg.
  ///
  /// In sq, this message translates to:
  /// **'Pesha (kg)'**
  String get weightKg;

  /// No description provided for @weightProgress.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria e peshës'**
  String get weightProgress;

  /// No description provided for @weightTrackingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e peshës'**
  String get weightTrackingTitle;

  /// No description provided for @youAreCurrentlyIn.
  ///
  /// In sq, this message translates to:
  /// **'Aktualisht jeni në'**
  String get youAreCurrentlyIn;

  /// No description provided for @memorySaveError.
  ///
  /// In sq, this message translates to:
  /// **'Ruajtja e kujtimit dështoi: {error}'**
  String memorySaveError(String error);

  /// No description provided for @memoryWeekNumber.
  ///
  /// In sq, this message translates to:
  /// **'Java {week}'**
  String memoryWeekNumber(int week);

  /// No description provided for @errorUnknown.
  ///
  /// In sq, this message translates to:
  /// **'Gabim i panjohur: {code}'**
  String errorUnknown(String code);

  /// No description provided for @forumCharactersCount.
  ///
  /// In sq, this message translates to:
  /// **'{count} karaktere'**
  String forumCharactersCount(int count);

  /// No description provided for @forumUserBlocked.
  ///
  /// In sq, this message translates to:
  /// **'Përdoruesi {name} u bllokua'**
  String forumUserBlocked(String name);

  /// No description provided for @activitiesCount.
  ///
  /// In sq, this message translates to:
  /// **'{completed} nga {total} aktivitete'**
  String activitiesCount(int total, int completed);

  /// No description provided for @symptomCheckerGuidanceFor.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzime për {symptom}'**
  String symptomCheckerGuidanceFor(String symptom);

  /// No description provided for @musicClosingIn.
  ///
  /// In sq, this message translates to:
  /// **'Mbyllet pas {minutes} minutash'**
  String musicClosingIn(int minutes);

  /// No description provided for @musicMelodiesCount.
  ///
  /// In sq, this message translates to:
  /// **'{count} melodi'**
  String musicMelodiesCount(int count);

  /// No description provided for @minRead.
  ///
  /// In sq, this message translates to:
  /// **'{count} min lexim'**
  String minRead(int count);

  /// No description provided for @updatedAt.
  ///
  /// In sq, this message translates to:
  /// **'Përditësuar: {date}'**
  String updatedAt(String date);

  /// No description provided for @ageDays.
  ///
  /// In sq, this message translates to:
  /// **'{count, plural, =1{1 ditë} other{{count} ditë}}'**
  String ageDays(num count);

  /// No description provided for @ageMonthsDays.
  ///
  /// In sq, this message translates to:
  /// **'{months, plural, =1{1 muaj} other{{months} muaj}} dhe {days, plural, =1{1 ditë} other{{days} ditë}}'**
  String ageMonthsDays(num days, num months);

  /// No description provided for @ageYearsMonths.
  ///
  /// In sq, this message translates to:
  /// **'{years, plural, =1{1 vit} other{{years} vite}} dhe {months, plural, =1{1 muaj} other{{months} muaj}}'**
  String ageYearsMonths(num months, num years);

  /// No description provided for @selectBirthDate.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidh datën e lindjes'**
  String get selectBirthDate;

  /// No description provided for @birthDateRequired.
  ///
  /// In sq, this message translates to:
  /// **'Data e lindjes është e nevojshme për të aktivizuar modalitetin e bebit'**
  String get birthDateRequired;

  /// No description provided for @feedingTimer.
  ///
  /// In sq, this message translates to:
  /// **'Kohëmatësi i ushqyerjes'**
  String get feedingTimer;

  /// No description provided for @breast.
  ///
  /// In sq, this message translates to:
  /// **'Gji'**
  String get breast;

  /// No description provided for @formula.
  ///
  /// In sq, this message translates to:
  /// **'Formulë'**
  String get formula;

  /// No description provided for @left.
  ///
  /// In sq, this message translates to:
  /// **'Majtas'**
  String get left;

  /// No description provided for @right.
  ///
  /// In sq, this message translates to:
  /// **'Djathtas'**
  String get right;

  /// No description provided for @both.
  ///
  /// In sq, this message translates to:
  /// **'Të dyja'**
  String get both;

  /// No description provided for @selectSide.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidh anën'**
  String get selectSide;

  /// No description provided for @feedingHistoryEmpty.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka të dhëna për ushqyerjen'**
  String get feedingHistoryEmpty;

  /// No description provided for @addFeeding.
  ///
  /// In sq, this message translates to:
  /// **'Shto ushqyerje'**
  String get addFeeding;

  /// No description provided for @amountMl.
  ///
  /// In sq, this message translates to:
  /// **'Sasia (ml)'**
  String get amountMl;

  /// No description provided for @foodName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i ushqimit'**
  String get foodName;

  /// No description provided for @reactionNotes.
  ///
  /// In sq, this message translates to:
  /// **'Reagimi / Shënimet'**
  String get reactionNotes;

  /// No description provided for @sessionTooShort.
  ///
  /// In sq, this message translates to:
  /// **'Seanca është shumë e shkurtër për t\'u ruajtur.'**
  String get sessionTooShort;

  /// No description provided for @sessionOngoing.
  ///
  /// In sq, this message translates to:
  /// **'Seanca është në vazhdim...'**
  String get sessionOngoing;

  /// No description provided for @sessionStopped.
  ///
  /// In sq, this message translates to:
  /// **'Seanca u ndal'**
  String get sessionStopped;

  /// No description provided for @restart.
  ///
  /// In sq, this message translates to:
  /// **'Rifillo'**
  String get restart;

  /// No description provided for @timeLabel.
  ///
  /// In sq, this message translates to:
  /// **'Koha'**
  String get timeLabel;

  /// No description provided for @feedingSideLabel.
  ///
  /// In sq, this message translates to:
  /// **'{type}: {side}'**
  String feedingSideLabel(String type, String side);

  /// No description provided for @diaperHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i pelenave'**
  String get diaperHistory;

  /// No description provided for @wet.
  ///
  /// In sq, this message translates to:
  /// **'E lagur'**
  String get wet;

  /// No description provided for @dirty.
  ///
  /// In sq, this message translates to:
  /// **'E ndotur'**
  String get dirty;

  /// No description provided for @mixed.
  ///
  /// In sq, this message translates to:
  /// **'E përzier'**
  String get mixed;

  /// No description provided for @noDiaperData.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka të dhëna për pelenat'**
  String get noDiaperData;

  /// No description provided for @addDiaper.
  ///
  /// In sq, this message translates to:
  /// **'Shto ndërrim pelenash'**
  String get addDiaper;

  /// No description provided for @diaperType.
  ///
  /// In sq, this message translates to:
  /// **'Lloji'**
  String get diaperType;

  /// No description provided for @notesOptional.
  ///
  /// In sq, this message translates to:
  /// **'Shënime (opsionale)'**
  String get notesOptional;

  /// No description provided for @sleepTracker.
  ///
  /// In sq, this message translates to:
  /// **'Ndjekja e gjumit'**
  String get sleepTracker;

  /// No description provided for @sleepHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i gjumit'**
  String get sleepHistory;

  /// No description provided for @nightSleep.
  ///
  /// In sq, this message translates to:
  /// **'Gjumi i natës'**
  String get nightSleep;

  /// No description provided for @dayNap.
  ///
  /// In sq, this message translates to:
  /// **'Gjumi i ditës'**
  String get dayNap;

  /// No description provided for @todayTotal.
  ///
  /// In sq, this message translates to:
  /// **'Gjithsej sot'**
  String get todayTotal;

  /// No description provided for @sleepGoal.
  ///
  /// In sq, this message translates to:
  /// **'Synimi: 14 orë'**
  String get sleepGoal;

  /// No description provided for @noSleepData.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka të dhëna për gjumin'**
  String get noSleepData;

  /// No description provided for @addSleep.
  ///
  /// In sq, this message translates to:
  /// **'Shto gjumë'**
  String get addSleep;

  /// No description provided for @startTime.
  ///
  /// In sq, this message translates to:
  /// **'Koha e fillimit'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In sq, this message translates to:
  /// **'Koha e përfundimit'**
  String get endTime;

  /// No description provided for @wakeUps.
  ///
  /// In sq, this message translates to:
  /// **'Numri i zgjimeve'**
  String get wakeUps;

  /// No description provided for @growthTrackerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rritja e bebit'**
  String get growthTrackerTitle;

  /// No description provided for @growthHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i rritjes'**
  String get growthHistory;

  /// No description provided for @addMeasurement.
  ///
  /// In sq, this message translates to:
  /// **'Shto matje'**
  String get addMeasurement;

  /// No description provided for @saveMeasurement.
  ///
  /// In sq, this message translates to:
  /// **'Ruaj matjen'**
  String get saveMeasurement;

  /// No description provided for @noGrowthData.
  ///
  /// In sq, this message translates to:
  /// **'Ende nuk ka matje'**
  String get noGrowthData;

  /// No description provided for @heightCm.
  ///
  /// In sq, this message translates to:
  /// **'Gjatësia (cm)'**
  String get heightCm;

  /// No description provided for @monthlyMeasurement.
  ///
  /// In sq, this message translates to:
  /// **'Matja mujore'**
  String get monthlyMeasurement;

  /// No description provided for @vaccineManagerTitle.
  ///
  /// In sq, this message translates to:
  /// **'Menaxhimi i vaksinave'**
  String get vaccineManagerTitle;

  /// No description provided for @upcomingLabel.
  ///
  /// In sq, this message translates to:
  /// **'Të ardhshme'**
  String get upcomingLabel;

  /// No description provided for @completedLabel.
  ///
  /// In sq, this message translates to:
  /// **'Të përfunduara'**
  String get completedLabel;

  /// No description provided for @noUpcomingVaccines.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka vaksina të planifikuara'**
  String get noUpcomingVaccines;

  /// No description provided for @noCompletedVaccines.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka vaksina të kryera'**
  String get noCompletedVaccines;

  /// No description provided for @addVaccine.
  ///
  /// In sq, this message translates to:
  /// **'Shto vaksinë'**
  String get addVaccine;

  /// No description provided for @immunizationProgress.
  ///
  /// In sq, this message translates to:
  /// **'Ecuria e vaksinimit'**
  String get immunizationProgress;

  /// No description provided for @vaccinesCountProgress.
  ///
  /// In sq, this message translates to:
  /// **'{completed} nga {total} vaksina'**
  String vaccinesCountProgress(int completed, int total);

  /// No description provided for @scheduleVaccine.
  ///
  /// In sq, this message translates to:
  /// **'Planifiko vaksinën'**
  String get scheduleVaccine;

  /// No description provided for @vaccineName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i vaksinës'**
  String get vaccineName;

  /// No description provided for @isCompletedLabel.
  ///
  /// In sq, this message translates to:
  /// **'E përfunduar'**
  String get isCompletedLabel;

  /// No description provided for @milestonesTimelineTitle.
  ///
  /// In sq, this message translates to:
  /// **'Rrjedha kohore e arritjeve'**
  String get milestonesTimelineTitle;

  /// No description provided for @aroundMonth.
  ///
  /// In sq, this message translates to:
  /// **'Rreth muajit {count}'**
  String aroundMonth(int count);

  /// No description provided for @milestoneAchieved.
  ///
  /// In sq, this message translates to:
  /// **'ARRITJE E REALIZUAR'**
  String get milestoneAchieved;

  /// No description provided for @createPremiumStory.
  ///
  /// In sq, this message translates to:
  /// **'KRIJO HISTORI PREMIUM ✨'**
  String get createPremiumStory;

  /// No description provided for @shareAction.
  ///
  /// In sq, this message translates to:
  /// **'NDAJ'**
  String get shareAction;

  /// No description provided for @saveAction.
  ///
  /// In sq, this message translates to:
  /// **'RUAJ'**
  String get saveAction;

  /// No description provided for @markAsAchieved.
  ///
  /// In sq, this message translates to:
  /// **'Shëno si të arritur'**
  String get markAsAchieved;

  /// No description provided for @milestoneSaveSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Urime! Arritja u ruajt me sukses! 🎉'**
  String get milestoneSaveSuccess;

  /// No description provided for @viewMemoryBook.
  ///
  /// In sq, this message translates to:
  /// **'LIBRI I KUJTIMEVE'**
  String get viewMemoryBook;

  /// No description provided for @milestoneShareText.
  ///
  /// In sq, this message translates to:
  /// **'Shikoni arritjen e re të bebit {babyName}: {title}! 🎉 #ShtatzëniaIme'**
  String milestoneShareText(String babyName, String title);

  /// No description provided for @msTitleFirstSmile.
  ///
  /// In sq, this message translates to:
  /// **'Buzëqeshja e parë'**
  String get msTitleFirstSmile;

  /// No description provided for @msTipFirstSmile.
  ///
  /// In sq, this message translates to:
  /// **'Buzëqeshja sociale zakonisht fillon rreth muajit të dytë.'**
  String get msTipFirstSmile;

  /// No description provided for @msTitleHeadControl.
  ///
  /// In sq, this message translates to:
  /// **'Mbajtja e kokës'**
  String get msTitleHeadControl;

  /// No description provided for @msTipHeadControl.
  ///
  /// In sq, this message translates to:
  /// **'Kur është barkas, bebi ngre kokën dhe kraharorin.'**
  String get msTipHeadControl;

  /// No description provided for @msTitleRolling.
  ///
  /// In sq, this message translates to:
  /// **'Rrotullimi'**
  String get msTitleRolling;

  /// No description provided for @msTipRolling.
  ///
  /// In sq, this message translates to:
  /// **'Mund të rrotullohet nga barku në shpinë.'**
  String get msTipRolling;

  /// No description provided for @msTitleSitting.
  ///
  /// In sq, this message translates to:
  /// **'Qëndrimi ulur'**
  String get msTitleSitting;

  /// No description provided for @msTipSitting.
  ///
  /// In sq, this message translates to:
  /// **'Qëndron ulur pa ndihmë për periudha të shkurtra.'**
  String get msTipSitting;

  /// No description provided for @msTitleCrawling.
  ///
  /// In sq, this message translates to:
  /// **'Zvarritja'**
  String get msTitleCrawling;

  /// No description provided for @msTipCrawling.
  ///
  /// In sq, this message translates to:
  /// **'Fillon të lëvizë nëpër dhomë me duar dhe gjunjë.'**
  String get msTipCrawling;

  /// No description provided for @msTitlePincherGrasp.
  ///
  /// In sq, this message translates to:
  /// **'Kapja me dy gishta'**
  String get msTitlePincherGrasp;

  /// No description provided for @msTipPincherGrasp.
  ///
  /// In sq, this message translates to:
  /// **'Përdor gishtin e madh dhe treguesin për të kapur objekte.'**
  String get msTipPincherGrasp;

  /// No description provided for @msTitleWalkingSupport.
  ///
  /// In sq, this message translates to:
  /// **'Ecja me mbështetje'**
  String get msTitleWalkingSupport;

  /// No description provided for @msTipWalkingSupport.
  ///
  /// In sq, this message translates to:
  /// **'Qëndron në këmbë duke u mbajtur pas mobilieve.'**
  String get msTipWalkingSupport;

  /// No description provided for @msTitleFirstWords.
  ///
  /// In sq, this message translates to:
  /// **'Fjalët e para'**
  String get msTitleFirstWords;

  /// No description provided for @msTipFirstWords.
  ///
  /// In sq, this message translates to:
  /// **'Thotë «mama» ose «baba» me kuptim.'**
  String get msTipFirstWords;

  /// No description provided for @msTitleFirstSteps.
  ///
  /// In sq, this message translates to:
  /// **'Hapat e parë'**
  String get msTitleFirstSteps;

  /// No description provided for @msTipFirstSteps.
  ///
  /// In sq, this message translates to:
  /// **'Bën disa hapa pa ndihmë.'**
  String get msTipFirstSteps;

  /// No description provided for @milestoneCatSocial.
  ///
  /// In sq, this message translates to:
  /// **'Sociale'**
  String get milestoneCatSocial;

  /// No description provided for @milestoneCatMotor.
  ///
  /// In sq, this message translates to:
  /// **'Motorike'**
  String get milestoneCatMotor;

  /// No description provided for @milestoneCatLanguage.
  ///
  /// In sq, this message translates to:
  /// **'Gjuhësore'**
  String get milestoneCatLanguage;

  /// No description provided for @milestoneSavedToGallery.
  ///
  /// In sq, this message translates to:
  /// **'Arritja u ruajt me sukses në galeri! ✨'**
  String get milestoneSavedToGallery;

  /// No description provided for @milestoneSaveGalleryError.
  ///
  /// In sq, this message translates to:
  /// **'Ruajtja dështoi: Kontrolloni lejet e galerisë.'**
  String get milestoneSaveGalleryError;

  /// No description provided for @appTitle.
  ///
  /// In sq, this message translates to:
  /// **'Shtatzënia Ime'**
  String get appTitle;

  /// No description provided for @next.
  ///
  /// In sq, this message translates to:
  /// **'Tjetra'**
  String get next;

  /// No description provided for @start.
  ///
  /// In sq, this message translates to:
  /// **'Fillo'**
  String get start;

  /// No description provided for @loading.
  ///
  /// In sq, this message translates to:
  /// **'Duke ngarkuar...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In sq, this message translates to:
  /// **'Gabim'**
  String get error;

  /// No description provided for @edit.
  ///
  /// In sq, this message translates to:
  /// **'Ndrysho'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In sq, this message translates to:
  /// **'Shto'**
  String get add;

  /// No description provided for @settings.
  ///
  /// In sq, this message translates to:
  /// **'Cilësimet'**
  String get settings;

  /// No description provided for @tools.
  ///
  /// In sq, this message translates to:
  /// **'Mjetet'**
  String get tools;

  /// No description provided for @articles.
  ///
  /// In sq, this message translates to:
  /// **'Artikujt'**
  String get articles;

  /// No description provided for @notifications.
  ///
  /// In sq, this message translates to:
  /// **'Njoftimet'**
  String get notifications;

  /// No description provided for @language.
  ///
  /// In sq, this message translates to:
  /// **'Gjuha'**
  String get language;

  /// No description provided for @privacyPolicy.
  ///
  /// In sq, this message translates to:
  /// **'Politika e Privatësisë'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In sq, this message translates to:
  /// **'Kushtet e Përdorimit'**
  String get termsOfUse;

  /// No description provided for @aboutApp.
  ///
  /// In sq, this message translates to:
  /// **'Rreth Aplikacionit'**
  String get aboutApp;

  /// No description provided for @contactUs.
  ///
  /// In sq, this message translates to:
  /// **'Na Kontaktoni'**
  String get contactUs;

  /// No description provided for @logout.
  ///
  /// In sq, this message translates to:
  /// **'Shkyçu'**
  String get logout;

  /// No description provided for @noAccount.
  ///
  /// In sq, this message translates to:
  /// **'Nuk keni llogari? Regjistrohuni'**
  String get noAccount;

  /// No description provided for @invalidEmail.
  ///
  /// In sq, this message translates to:
  /// **'Email i pavlefshëm'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi duhet të ketë të paktën 6 karaktere'**
  String get invalidPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimet nuk përputhen'**
  String get passwordsDoNotMatch;

  /// No description provided for @success.
  ///
  /// In sq, this message translates to:
  /// **'Sukses'**
  String get success;

  /// No description provided for @pregnancyWeek.
  ///
  /// In sq, this message translates to:
  /// **'Java e Shtatzënisë'**
  String get pregnancyWeek;

  /// No description provided for @babySize.
  ///
  /// In sq, this message translates to:
  /// **'Madhësia e bebit'**
  String get babySize;

  /// No description provided for @kickCounter.
  ///
  /// In sq, this message translates to:
  /// **'Numëruesi i goditjeve'**
  String get kickCounter;

  /// No description provided for @contractionTimer.
  ///
  /// In sq, this message translates to:
  /// **'Kohëmatësi i kontraksioneve'**
  String get contractionTimer;

  /// No description provided for @medicineReminder.
  ///
  /// In sq, this message translates to:
  /// **'Kujtesë për medikamentet'**
  String get medicineReminder;

  /// No description provided for @doctorAppointments.
  ///
  /// In sq, this message translates to:
  /// **'Vizitat te mjeku'**
  String get doctorAppointments;

  /// No description provided for @shoppingList.
  ///
  /// In sq, this message translates to:
  /// **'Lista e blerjeve'**
  String get shoppingList;

  /// No description provided for @weeklyDevelopment.
  ///
  /// In sq, this message translates to:
  /// **'Zhvillimi Javor'**
  String get weeklyDevelopment;

  /// No description provided for @momHealth.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti i Nënës'**
  String get momHealth;

  /// No description provided for @babyHealth.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti i Bebit'**
  String get babyHealth;

  /// No description provided for @exercise.
  ///
  /// In sq, this message translates to:
  /// **'Ushtrimet'**
  String get exercise;

  /// No description provided for @commonSymptoms.
  ///
  /// In sq, this message translates to:
  /// **'Simptomat e zakonshme'**
  String get commonSymptoms;

  /// No description provided for @safetyTips.
  ///
  /// In sq, this message translates to:
  /// **'Këshilla sigurie'**
  String get safetyTips;

  /// No description provided for @shareExperience.
  ///
  /// In sq, this message translates to:
  /// **'Ndaj eksperiencën tënde'**
  String get shareExperience;

  /// No description provided for @askQuestion.
  ///
  /// In sq, this message translates to:
  /// **'Bëj një pyetje'**
  String get askQuestion;

  /// No description provided for @replies.
  ///
  /// In sq, this message translates to:
  /// **'Përgjigje'**
  String get replies;

  /// No description provided for @likes.
  ///
  /// In sq, this message translates to:
  /// **'Pëlqime'**
  String get likes;

  /// No description provided for @premium.
  ///
  /// In sq, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @goPremium.
  ///
  /// In sq, this message translates to:
  /// **'Kalo në Premium'**
  String get goPremium;

  /// No description provided for @unlockAllFeatures.
  ///
  /// In sq, this message translates to:
  /// **'Zhblloko të gjitha funksionet'**
  String get unlockAllFeatures;

  /// No description provided for @subscriptionActive.
  ///
  /// In sq, this message translates to:
  /// **'Abonimi është aktiv'**
  String get subscriptionActive;

  /// No description provided for @subscribeNow.
  ///
  /// In sq, this message translates to:
  /// **'Abonohu tani'**
  String get subscribeNow;

  /// No description provided for @freeTrial.
  ///
  /// In sq, this message translates to:
  /// **'Provë falas'**
  String get freeTrial;

  /// No description provided for @noData.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka të dhëna'**
  String get noData;

  /// No description provided for @addRecord.
  ///
  /// In sq, this message translates to:
  /// **'Shto regjistrim'**
  String get addRecord;

  /// No description provided for @viewAll.
  ///
  /// In sq, this message translates to:
  /// **'Shiko të gjitha'**
  String get viewAll;

  /// No description provided for @yesterday.
  ///
  /// In sq, this message translates to:
  /// **'Dje'**
  String get yesterday;

  /// No description provided for @last7Days.
  ///
  /// In sq, this message translates to:
  /// **'7 ditët e fundit'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In sq, this message translates to:
  /// **'30 ditët e fundit'**
  String get last30Days;

  /// No description provided for @customRange.
  ///
  /// In sq, this message translates to:
  /// **'Periudhë e personalizuar'**
  String get customRange;

  /// No description provided for @startDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e fillimit'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e përfundimit'**
  String get endDate;

  /// No description provided for @selectTime.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidh kohën'**
  String get selectTime;

  /// No description provided for @notes.
  ///
  /// In sq, this message translates to:
  /// **'Shënime'**
  String get notes;

  /// No description provided for @optional.
  ///
  /// In sq, this message translates to:
  /// **'Opsionale'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In sq, this message translates to:
  /// **'E detyrueshme'**
  String get required;

  /// No description provided for @ok.
  ///
  /// In sq, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In sq, this message translates to:
  /// **'U krye'**
  String get done;

  /// No description provided for @noResults.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u gjet asnjë rezultat'**
  String get noResults;

  /// No description provided for @loadingMore.
  ///
  /// In sq, this message translates to:
  /// **'Duke ngarkuar më shumë...'**
  String get loadingMore;

  /// No description provided for @noMoreData.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka më të dhëna'**
  String get noMoreData;

  /// No description provided for @pullToRefresh.
  ///
  /// In sq, this message translates to:
  /// **'Tërhiq për të rifreskuar'**
  String get pullToRefresh;

  /// No description provided for @releaseToRefresh.
  ///
  /// In sq, this message translates to:
  /// **'Lësho për të rifreskuar'**
  String get releaseToRefresh;

  /// No description provided for @lastUpdated.
  ///
  /// In sq, this message translates to:
  /// **'Përditësuar së fundmi'**
  String get lastUpdated;

  /// No description provided for @justNow.
  ///
  /// In sq, this message translates to:
  /// **'Tani'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} minuta më parë'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} orë më parë'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} ditë më parë'**
  String daysAgo(int count);

  /// No description provided for @weeksAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} javë më parë'**
  String weeksAgo(int count);

  /// No description provided for @monthsAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} muaj më parë'**
  String monthsAgo(int count);

  /// No description provided for @yearsAgo.
  ///
  /// In sq, this message translates to:
  /// **'{count} vite më parë'**
  String yearsAgo(int count);

  /// No description provided for @aiAssistantSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Mbështetje inteligjente gjatë gjithë rrugëtimit tuaj'**
  String get aiAssistantSubtitle;

  /// No description provided for @aiLabResultsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Analiza e Laboratorit AI'**
  String get aiLabResultsTitle;

  /// No description provided for @aiLabResultsSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Kuptoni më mirë rezultatet tuaja të analizave'**
  String get aiLabResultsSubtitle;

  /// No description provided for @aiLabResultsScanBtn.
  ///
  /// In sq, this message translates to:
  /// **'SKANO ANALIZAT'**
  String get aiLabResultsScanBtn;

  /// No description provided for @aiLabResultsEmptyTitle.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka analiza të skanuara'**
  String get aiLabResultsEmptyTitle;

  /// No description provided for @aiLabResultsEmptyDesc.
  ///
  /// In sq, this message translates to:
  /// **'Skanoni ose ngarkoni një foto të rezultateve tuaja për t\'i analizuar me AI.'**
  String get aiLabResultsEmptyDesc;

  /// No description provided for @aiLabAnalysisLoading.
  ///
  /// In sq, this message translates to:
  /// **'AI po analizon rezultatet tuaja...'**
  String get aiLabAnalysisLoading;

  /// No description provided for @aiLabAnalysisTitle.
  ///
  /// In sq, this message translates to:
  /// **'Analiza e AI'**
  String get aiLabAnalysisTitle;

  /// No description provided for @aiLabAnalysisDisclaimer.
  ///
  /// In sq, this message translates to:
  /// **'Ky raport është vetëm për qëllime informative. Konsultohuni me mjekun tuaj për diagnozë.'**
  String get aiLabAnalysisDisclaimer;

  /// No description provided for @aiLabAnalysisError.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u mundësua analiza e dokumentit. Sigurohuni që fotoja të jetë e qartë.'**
  String get aiLabAnalysisError;

  /// No description provided for @aiShoppingAssistantTitle.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti i Blerjeve AI'**
  String get aiShoppingAssistantTitle;

  /// No description provided for @aiShoppingAssistantSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Gjeni produktet më të mira për ju dhe bebin'**
  String get aiShoppingAssistantSubtitle;

  /// No description provided for @aiShoppingScanProduct.
  ///
  /// In sq, this message translates to:
  /// **'SKANO PRODUKTIN'**
  String get aiShoppingScanProduct;

  /// No description provided for @aiShoppingIngredientsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Analiza e Përbërësve'**
  String get aiShoppingIngredientsTitle;

  /// No description provided for @aiShoppingSafetyLabel.
  ///
  /// In sq, this message translates to:
  /// **'SIGURIA GJATË SHTATZËNISË'**
  String get aiShoppingSafetyLabel;

  /// No description provided for @aiShoppingSafe.
  ///
  /// In sq, this message translates to:
  /// **'I SIGURTË'**
  String get aiShoppingSafe;

  /// No description provided for @aiShoppingCaution.
  ///
  /// In sq, this message translates to:
  /// **'KUJDES'**
  String get aiShoppingCaution;

  /// No description provided for @aiShoppingAvoid.
  ///
  /// In sq, this message translates to:
  /// **'SHMANGNI'**
  String get aiShoppingAvoid;

  /// No description provided for @aiShoppingEmptyHistory.
  ///
  /// In sq, this message translates to:
  /// **'Filloni skanimin e produkteve për të parë historikun këtu.'**
  String get aiShoppingEmptyHistory;

  /// No description provided for @aiNameGeneratorTitle.
  ///
  /// In sq, this message translates to:
  /// **'Gjeneratori i Emrave AI'**
  String get aiNameGeneratorTitle;

  /// No description provided for @aiNameGeneratorSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Gjeni emrin perfekt bazuar në preferencat tuaja'**
  String get aiNameGeneratorSubtitle;

  /// No description provided for @aiNameGenerateBtn.
  ///
  /// In sq, this message translates to:
  /// **'GJENERO EMRA'**
  String get aiNameGenerateBtn;

  /// No description provided for @aiNameGenderBoy.
  ///
  /// In sq, this message translates to:
  /// **'Djalë'**
  String get aiNameGenderBoy;

  /// No description provided for @aiNameGenderGirl.
  ///
  /// In sq, this message translates to:
  /// **'Vajzë'**
  String get aiNameGenderGirl;

  /// No description provided for @aiNameGenderNeutral.
  ///
  /// In sq, this message translates to:
  /// **'Uniseks'**
  String get aiNameGenderNeutral;

  /// No description provided for @aiNameOriginLocal.
  ///
  /// In sq, this message translates to:
  /// **'Shqiptar'**
  String get aiNameOriginLocal;

  /// No description provided for @aiNameOriginGlobal.
  ///
  /// In sq, this message translates to:
  /// **'Ndërkombëtar'**
  String get aiNameOriginGlobal;

  /// No description provided for @aiNameStyleModern.
  ///
  /// In sq, this message translates to:
  /// **'Modern'**
  String get aiNameStyleModern;

  /// No description provided for @aiNameStyleTraditional.
  ///
  /// In sq, this message translates to:
  /// **'Tradicional'**
  String get aiNameStyleTraditional;

  /// No description provided for @aiNameResultsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Emrat e Sugjeruar'**
  String get aiNameResultsTitle;

  /// No description provided for @aiNameMeaningLabel.
  ///
  /// In sq, this message translates to:
  /// **'Kuptimi:'**
  String get aiNameMeaningLabel;

  /// No description provided for @vitaminsOmega3Title.
  ///
  /// In sq, this message translates to:
  /// **'Omega-3 (DHA)'**
  String get vitaminsOmega3Title;

  /// No description provided for @vitaminsOmega3Desc.
  ///
  /// In sq, this message translates to:
  /// **'Mbështet zhvillimin e trurit dhe syve të bebit.'**
  String get vitaminsOmega3Desc;

  /// No description provided for @vitaminsVitaminCTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vitamina C'**
  String get vitaminsVitaminCTitle;

  /// No description provided for @vitaminsVitaminCDesc.
  ///
  /// In sq, this message translates to:
  /// **'Ndihmon në thithjen e hekurit dhe imunitetin.'**
  String get vitaminsVitaminCDesc;

  /// No description provided for @vitaminsIodineTitle.
  ///
  /// In sq, this message translates to:
  /// **'Jodi'**
  String get vitaminsIodineTitle;

  /// No description provided for @vitaminsIodineDesc.
  ///
  /// In sq, this message translates to:
  /// **'I rëndësishëm për funksionin e tiroides.'**
  String get vitaminsIodineDesc;

  /// No description provided for @vitaminsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vitamina & Suplemente'**
  String get vitaminsTitle;

  /// No description provided for @vitaminsDesc.
  ///
  /// In sq, this message translates to:
  /// **'Përdorni suplemetet vetëm pas konsultës me mjekun tuaj.'**
  String get vitaminsDesc;

  /// No description provided for @vitaminsRecommendation.
  ///
  /// In sq, this message translates to:
  /// **'Mjeku juaj mund të përshkruajë një multivitaminë prenatale.'**
  String get vitaminsRecommendation;

  /// No description provided for @vitaminsCaution.
  ///
  /// In sq, this message translates to:
  /// **'Mos merrni doza më të larta se sa rekomandohet.'**
  String get vitaminsCaution;

  /// No description provided for @guidelinesTitle.
  ///
  /// In sq, this message translates to:
  /// **'Udhëzuesi i Shëndetit'**
  String get guidelinesTitle;

  /// No description provided for @guidelinesDesc.
  ///
  /// In sq, this message translates to:
  /// **'Rekomandime zyrtare nga OBSH për një shtatzëni të shëndetshme.'**
  String get guidelinesDesc;

  /// No description provided for @guidelinesSearch.
  ///
  /// In sq, this message translates to:
  /// **'Kërko udhëzime...'**
  String get guidelinesSearch;

  /// No description provided for @glucoseUnit.
  ///
  /// In sq, this message translates to:
  /// **'mg/dL'**
  String get glucoseUnit;

  /// No description provided for @glucoseTypeBefore.
  ///
  /// In sq, this message translates to:
  /// **'Para buke'**
  String get glucoseTypeBefore;

  /// No description provided for @glucoseTypeAfter.
  ///
  /// In sq, this message translates to:
  /// **'Pas buke'**
  String get glucoseTypeAfter;

  /// No description provided for @bpTrackingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Presioni i Gjakut'**
  String get bpTrackingTitle;

  /// No description provided for @pulse.
  ///
  /// In sq, this message translates to:
  /// **'Pulsi'**
  String get pulse;

  /// No description provided for @kickCountingTitle.
  ///
  /// In sq, this message translates to:
  /// **'Numërimi i goditjeve'**
  String get kickCountingTitle;

  /// No description provided for @kickStartBtn.
  ///
  /// In sq, this message translates to:
  /// **'FILLO NUMËRIMIN'**
  String get kickStartBtn;

  /// No description provided for @kickHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku i goditjeve'**
  String get kickHistory;

  /// No description provided for @kickSessionDuration.
  ///
  /// In sq, this message translates to:
  /// **'Kohëzgjatja: {duration} min'**
  String kickSessionDuration(Object duration);

  /// No description provided for @kickInstruction.
  ///
  /// In sq, this message translates to:
  /// **'Shtrihuni anash dhe numëroni goditjet që ndjeni.'**
  String get kickInstruction;

  /// No description provided for @kickSuccess.
  ///
  /// In sq, this message translates to:
  /// **'Ecuri e mirë! Goditjet e bebit janë brenda normave.'**
  String get kickSuccess;

  /// No description provided for @kickCaution.
  ///
  /// In sq, this message translates to:
  /// **'Nëse ndjeni më pak se 10 lëvizje në 2 orë, kontaktoni mjekun.'**
  String get kickCaution;

  /// No description provided for @contractionsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Kohëmatësi i kontraksioneve'**
  String get contractionsTitle;

  /// No description provided for @contractionStartBtn.
  ///
  /// In sq, this message translates to:
  /// **'FILLO KONTRAKSIONIN'**
  String get contractionStartBtn;

  /// No description provided for @contractionStopBtn.
  ///
  /// In sq, this message translates to:
  /// **'NDALO KONTRAKSIONIN'**
  String get contractionStopBtn;

  /// No description provided for @contractionFrequency.
  ///
  /// In sq, this message translates to:
  /// **'Frekuenca'**
  String get contractionFrequency;

  /// No description provided for @contractionDuration.
  ///
  /// In sq, this message translates to:
  /// **'Kohëzgjatja'**
  String get contractionDuration;

  /// No description provided for @contractionHistory.
  ///
  /// In sq, this message translates to:
  /// **'Historiku'**
  String get contractionHistory;

  /// No description provided for @contractionGoToHospital.
  ///
  /// In sq, this message translates to:
  /// **'Është koha për të shkuar në spital!'**
  String get contractionGoToHospital;

  /// No description provided for @contractionMonitor.
  ///
  /// In sq, this message translates to:
  /// **'Vazhdoni monitorimin.'**
  String get contractionMonitor;

  /// No description provided for @appointmentsTitle.
  ///
  /// In sq, this message translates to:
  /// **'Vizitat e rradhës'**
  String get appointmentsTitle;

  /// No description provided for @noAppointments.
  ///
  /// In sq, this message translates to:
  /// **'Nuk ka vizita të planifikuara'**
  String get noAppointments;

  /// No description provided for @addAppointment.
  ///
  /// In sq, this message translates to:
  /// **'Shto Vizitë'**
  String get addAppointment;

  /// No description provided for @drName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i mjekut'**
  String get drName;

  /// No description provided for @appointmentLocation.
  ///
  /// In sq, this message translates to:
  /// **'Vendi'**
  String get appointmentLocation;

  /// No description provided for @reminderSet.
  ///
  /// In sq, this message translates to:
  /// **'Kujtesa u vendos'**
  String get reminderSet;

  /// No description provided for @checklistTitle.
  ///
  /// In sq, this message translates to:
  /// **'Gati për Bebin'**
  String get checklistTitle;

  /// No description provided for @checklistNewborn.
  ///
  /// In sq, this message translates to:
  /// **'Për të porsalindurin'**
  String get checklistNewborn;

  /// No description provided for @checklistHomeSafe.
  ///
  /// In sq, this message translates to:
  /// **'Siguria në shtëpi'**
  String get checklistHomeSafe;

  /// No description provided for @pregnancyCalculators.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësit'**
  String get pregnancyCalculators;

  /// No description provided for @dueDateCalc.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësi i lindjes'**
  String get dueDateCalc;

  /// No description provided for @ovulationCalc.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësi i ovulimit'**
  String get ovulationCalc;

  /// No description provided for @bmiCalc.
  ///
  /// In sq, this message translates to:
  /// **'Llogaritësi BMI'**
  String get bmiCalc;

  /// No description provided for @lastPeriodDate.
  ///
  /// In sq, this message translates to:
  /// **'Data e periodave të fundit'**
  String get lastPeriodDate;

  /// No description provided for @cycleLength.
  ///
  /// In sq, this message translates to:
  /// **'Gjatësia e ciklit (ditë)'**
  String get cycleLength;

  /// No description provided for @ovulationNextPeriod.
  ///
  /// In sq, this message translates to:
  /// **'Periodat e ardhshme'**
  String get ovulationNextPeriod;

  /// No description provided for @hospitalBagAi.
  ///
  /// In sq, this message translates to:
  /// **'Çanta AI'**
  String get hospitalBagAi;

  /// No description provided for @event0101Title.
  ///
  /// In sq, this message translates to:
  /// **'Një fillim i shëndetshëm dhe i lumtur'**
  String get event0101Title;

  /// No description provided for @event0101Desc.
  ///
  /// In sq, this message translates to:
  /// **'Sot e fillojmë vitin e ri duke u përqendruar te shëndeti i nënës dhe i bebit.'**
  String get event0101Desc;

  /// No description provided for @event0101Content.
  ///
  /// In sq, this message translates to:
  /// **'Sipas OBSH-së, fillimi i shtatzënisë me peshë të shëndetshme dhe marrja e acidit folik janë ndër hapat e parë më të rëndësishëm.'**
  String get event0101Content;

  /// No description provided for @event0522Title.
  ///
  /// In sq, this message translates to:
  /// **'Rëndësia e hidratimit'**
  String get event0522Title;

  /// No description provided for @event0522Desc.
  ///
  /// In sq, this message translates to:
  /// **'Uji është jetik për qarkullimin e lëngut amniotik.'**
  String get event0522Desc;

  /// No description provided for @event0522Content.
  ///
  /// In sq, this message translates to:
  /// **'OBSH rekomandon pirjen e të paktën 2–3 litrave ujë në ditë për të parandaluar infeksionet urinare dhe për të ruajtur nivelet e duhura të lëngut amniotik.'**
  String get event0522Content;

  /// No description provided for @event0523Title.
  ///
  /// In sq, this message translates to:
  /// **'Aktiviteti fizik i moderuar'**
  String get event0523Title;

  /// No description provided for @event0523Desc.
  ///
  /// In sq, this message translates to:
  /// **'Lëvizja ndihmon në përgatitjen e trupit për lindje.'**
  String get event0523Desc;

  /// No description provided for @event0523Content.
  ///
  /// In sq, this message translates to:
  /// **'Sipas udhëzimeve të fundit të OBSH-së, ecja e lehtë për 30 minuta në ditë ul rrezikun e diabetit gestacional dhe preeklampsisë.'**
  String get event0523Content;

  /// No description provided for @event0524Title.
  ///
  /// In sq, this message translates to:
  /// **'Monitorimi i presionit të gjakut'**
  String get event0524Title;

  /// No description provided for @event0524Desc.
  ///
  /// In sq, this message translates to:
  /// **'Monitorimi i rregullt ndihmon në parandalimin e komplikimeve nga preeklampsia.'**
  String get event0524Desc;

  /// No description provided for @event0524Content.
  ///
  /// In sq, this message translates to:
  /// **'Kontrolli i presionit të gjakut në çdo vizitë para lindjes është standard i OBSH-së për sigurinë e nënës dhe të bebit.'**
  String get event0524Content;

  /// No description provided for @event1231Title.
  ///
  /// In sq, this message translates to:
  /// **'Reflektim dhe mirënjohje'**
  String get event1231Title;

  /// No description provided for @event1231Desc.
  ///
  /// In sq, this message translates to:
  /// **'Mbylleni vitin duke u kujdesur për shëndetin mendor.'**
  String get event1231Desc;

  /// No description provided for @event1231Content.
  ///
  /// In sq, this message translates to:
  /// **'Shëndeti mendor i nënës ndikon drejtpërdrejt në zhvillimin e bebit. Gjeni kohë për t\'u çlodhur dhe për të biseduar me njerëzit tuaj të dashur.'**
  String get event1231Content;

  /// No description provided for @writeSomethingAi.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem shkruani diçka më parë.'**
  String get writeSomethingAi;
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
      <String>['en', 'sq'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sq':
      return AppLocalizationsSq();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
