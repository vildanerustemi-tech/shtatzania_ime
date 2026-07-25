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
  /// **'Shtatzania Ime'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se erdhe'**
  String get welcome;

  /// No description provided for @selectLanguage.
  ///
  /// In sq, this message translates to:
  /// **'Zgjidhni gjuhën'**
  String get selectLanguage;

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
  /// **'Ndjekja Javore'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Desc.
  ///
  /// In sq, this message translates to:
  /// **'Ndiqni zhvillimin e foshnjës tuaj javë pas jave me informacione të detajuara dhe këshilla të vlefshme.'**
  String get onboarding1Desc;

  /// No description provided for @onboarding2Title.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti AI'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Desc.
  ///
  /// In sq, this message translates to:
  /// **'Merrni përgjigje të menjëhershme për pyetjet tuaja rreth shtatzanisë në çdo kohë të ditës.'**
  String get onboarding2Desc;

  /// No description provided for @onboarding3Title.
  ///
  /// In sq, this message translates to:
  /// **'Komuniteti'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Desc.
  ///
  /// In sq, this message translates to:
  /// **'Ndani përvojat tuaja dhe lidhuni me nëna të tjera në një ambient të sigurt dhe mbështetës.'**
  String get onboarding3Desc;

  /// No description provided for @welcomeBack.
  ///
  /// In sq, this message translates to:
  /// **'Mirësevini përsëri!'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Vazhdoni udhëtimin tuaj duke hyrë në llogari.'**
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
  /// **'Keni harruar fjalëkalimin?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In sq, this message translates to:
  /// **'Hyr'**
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
  /// **'Krijo Llogari'**
  String get createAccount;

  /// No description provided for @signupSubtitle.
  ///
  /// In sq, this message translates to:
  /// **'Filloni udhëtimin tuaj të mrekullueshëm me ne.'**
  String get signupSubtitle;

  /// No description provided for @fullName.
  ///
  /// In sq, this message translates to:
  /// **'Emri i plotë (Mami)'**
  String get fullName;

  /// No description provided for @babyNameOptional.
  ///
  /// In sq, this message translates to:
  /// **'Emri i bebit (Fakultative)'**
  String get babyNameOptional;

  /// No description provided for @confirmPassword.
  ///
  /// In sq, this message translates to:
  /// **'Konfirmo fjalëkalimin'**
  String get confirmPassword;

  /// No description provided for @haveAccount.
  ///
  /// In sq, this message translates to:
  /// **'Keni një llogari?'**
  String get haveAccount;

  /// No description provided for @loginNow.
  ///
  /// In sq, this message translates to:
  /// **'Hyr tani'**
  String get loginNow;

  /// No description provided for @myPregnancy.
  ///
  /// In sq, this message translates to:
  /// **'SHTATZANIA IME'**
  String get myPregnancy;

  /// No description provided for @helloMom.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se erdhe, {name}!'**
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
  /// **'Lindja'**
  String get dueDate;

  /// No description provided for @quickTools.
  ///
  /// In sq, this message translates to:
  /// **'Mjetet e Shpejta'**
  String get quickTools;

  /// No description provided for @all.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha'**
  String get all;

  /// No description provided for @allTools.
  ///
  /// In sq, this message translates to:
  /// **'Të gjitha mjetet'**
  String get allTools;

  /// No description provided for @discoverEverything.
  ///
  /// In sq, this message translates to:
  /// **'Zbulo çdo gjë që të duhet'**
  String get discoverEverything;

  /// No description provided for @askAi.
  ///
  /// In sq, this message translates to:
  /// **'Pyet AI'**
  String get askAi;

  /// No description provided for @aiAssistant.
  ///
  /// In sq, this message translates to:
  /// **'Asistenti juaj AI'**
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
  /// **'Zhvillimi i bebes'**
  String get babyDevelopment;

  /// No description provided for @babySizeAs.
  ///
  /// In sq, this message translates to:
  /// **'Bebi është sa një {size}'**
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
  /// **'Udhëzimet e OBSH'**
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
  /// **'Baby Mode'**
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
  /// **'Ky email është tashmë në përdorim.'**
  String get errorEmailInUse;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In sq, this message translates to:
  /// **'Email-i nuk është i vlefshëm.'**
  String get errorInvalidEmail;

  /// No description provided for @errorWeakPassword.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi është shumë i dobët.'**
  String get errorWeakPassword;

  /// No description provided for @errorUserNotFound.
  ///
  /// In sq, this message translates to:
  /// **'Nuk u gjet asnjë llogari me këtë email.'**
  String get errorUserNotFound;

  /// No description provided for @errorWrongPassword.
  ///
  /// In sq, this message translates to:
  /// **'Fjalëkalimi është i pasaktë.'**
  String get errorWrongPassword;

  /// No description provided for @errorNetwork.
  ///
  /// In sq, this message translates to:
  /// **'Kontrollo internetin.'**
  String get errorNetwork;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In sq, this message translates to:
  /// **'Shumë tentativa. Provo më vonë.'**
  String get errorTooManyRequests;

  /// No description provided for @whoOfficialGuidelines.
  ///
  /// In sq, this message translates to:
  /// **'WHO Official Style Guidelines'**
  String get whoOfficialGuidelines;

  /// No description provided for @pleaseLoginAgain.
  ///
  /// In sq, this message translates to:
  /// **'Ju lutem kyçuni përsëri'**
  String get pleaseLoginAgain;

  /// No description provided for @mom.
  ///
  /// In sq, this message translates to:
  /// **'Nënë'**
  String get mom;

  /// No description provided for @welcomeGreeting.
  ///
  /// In sq, this message translates to:
  /// **'Mirë se erdhe,'**
  String get welcomeGreeting;

  /// No description provided for @camera.
  ///
  /// In sq, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @bloodPressure.
  ///
  /// In sq, this message translates to:
  /// **'Tensioni'**
  String get bloodPressure;

  /// No description provided for @reminders.
  ///
  /// In sq, this message translates to:
  /// **'Kujtesa'**
  String get reminders;

  /// No description provided for @calculator.
  ///
  /// In sq, this message translates to:
  /// **'Kalkulator'**
  String get calculator;

  /// No description provided for @kicks.
  ///
  /// In sq, this message translates to:
  /// **'Shkelmimet'**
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
  /// **'Mirësevini!'**
  String get welcomeTitle;

  /// No description provided for @setupDescription.
  ///
  /// In sq, this message translates to:
  /// **'Për të filluar ndjekjen, ju lutem vendosni datën e fundit të menstruacioneve.'**
  String get setupDescription;

  /// No description provided for @setLmpDate.
  ///
  /// In sq, this message translates to:
  /// **'Vendos datën e LMP'**
  String get setLmpDate;

  /// No description provided for @aiKitchen.
  ///
  /// In sq, this message translates to:
  /// **'Kuzhina AI'**
  String get aiKitchen;

  /// No description provided for @wellnessAI.
  ///
  /// In sq, this message translates to:
  /// **'Mirëqenia AI'**
  String get wellnessAI;

  /// No description provided for @aiPregnancyScan.
  ///
  /// In sq, this message translates to:
  /// **'Analiza e Rezultateve AI'**
  String get aiPregnancyScan;

  /// No description provided for @babySizes.
  ///
  /// In sq, this message translates to:
  /// **'Farë susami,Farë susami,Farë susami,Farë susami,Thjerrëza,Bizele,Ullir,Mjedër,Rrush,Dredhëz,Kumbull,Lime,Kivi,Limon,Mollë,Dardhë,Karrotë,Mango,Banane,Patate,Patate,Papaja,Patëllxhan i zi,Patëllxhan i zi,Misër,Misër,Kokos,Lulelakër,Lulelakër,Lulelakër,Ananas,Ananas,Pjepër i madh,Pjepër i madh,Shalqi,Shalqi,Kungull i vogël,Kungull i vogël,Kungull,Kungull'**
  String get babySizes;

  /// No description provided for @size1.
  ///
  /// In sq, this message translates to:
  /// **'Farë susami'**
  String get size1;

  /// No description provided for @size2.
  ///
  /// In sq, this message translates to:
  /// **'Farë susami'**
  String get size2;

  /// No description provided for @size3.
  ///
  /// In sq, this message translates to:
  /// **'Farë susami'**
  String get size3;

  /// No description provided for @size4.
  ///
  /// In sq, this message translates to:
  /// **'Farë susami'**
  String get size4;

  /// No description provided for @size5.
  ///
  /// In sq, this message translates to:
  /// **'Thjerrëza'**
  String get size5;

  /// No description provided for @size6.
  ///
  /// In sq, this message translates to:
  /// **'Bizele'**
  String get size6;

  /// No description provided for @size7.
  ///
  /// In sq, this message translates to:
  /// **'Ullir'**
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
  /// **'Dredhëz'**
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
  /// **'Patate'**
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
  /// **'Patëllxhan i zi'**
  String get size23;

  /// No description provided for @size24.
  ///
  /// In sq, this message translates to:
  /// **'Patëllxhan i zi'**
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
  /// **'Pjepër i madh'**
  String get size33;

  /// No description provided for @size34.
  ///
  /// In sq, this message translates to:
  /// **'Pjepër i madh'**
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
  /// **'Kungull i vogël'**
  String get size37;

  /// No description provided for @size38.
  ///
  /// In sq, this message translates to:
  /// **'Kungull i vogël'**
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
