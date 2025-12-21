import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet'**
  String get appTitle;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @scanModeMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get scanModeMedicine;

  /// No description provided for @scanModePrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get scanModePrescription;

  /// No description provided for @scanPrescriptionParsed.
  ///
  /// In en, this message translates to:
  /// **'Prescription details detected'**
  String get scanPrescriptionParsed;

  /// No description provided for @scanPrescriptionPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get scanPrescriptionPatient;

  /// No description provided for @scanPrescriptionDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get scanPrescriptionDoctor;

  /// No description provided for @scanPrescriptionDate.
  ///
  /// In en, this message translates to:
  /// **'Prescription Date'**
  String get scanPrescriptionDate;

  /// No description provided for @scanManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get scanManufacturer;

  /// No description provided for @scanIngredient.
  ///
  /// In en, this message translates to:
  /// **'Active Ingredient'**
  String get scanIngredient;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History List'**
  String get historyTitle;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to\\nFamily Drug Cabinet'**
  String get onboardingWelcome;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingAppName.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet'**
  String get onboardingAppName;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Organize your family\'s medicines, track stock, and keep important health info together in one place.'**
  String get onboardingDescription;

  /// No description provided for @onboardingFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Features'**
  String get onboardingFeaturesTitle;

  /// No description provided for @onboardingFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Organize Medicines'**
  String get onboardingFeature1Title;

  /// No description provided for @onboardingFeature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Sort pills, syrups, and supplies by family member'**
  String get onboardingFeature1Desc;

  /// No description provided for @onboardingFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Stock Reminders'**
  String get onboardingFeature2Title;

  /// No description provided for @onboardingFeature2Desc.
  ///
  /// In en, this message translates to:
  /// **'Get alerts before essentials run out'**
  String get onboardingFeature2Desc;

  /// No description provided for @onboardingFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Share Notes'**
  String get onboardingFeature3Title;

  /// No description provided for @onboardingFeature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Share treatment notes with your family'**
  String get onboardingFeature3Desc;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications to get refill reminders and health tips. You can change this anytime in Settings.'**
  String get onboardingNotificationsDesc;

  /// No description provided for @onboardingNotificationsDefault.
  ///
  /// In en, this message translates to:
  /// **'Notifications are enabled by default on this Android version.'**
  String get onboardingNotificationsDefault;

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start?'**
  String get onboardingReadyTitle;

  /// No description provided for @onboardingReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Rate the app to support development, or start organizing your cabinet right away!'**
  String get onboardingReadyDesc;

  /// No description provided for @disclaimerMedicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Safety Notice'**
  String get disclaimerMedicalTitle;

  /// No description provided for @onboardingDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Information'**
  String get onboardingDisclaimerTitle;

  /// No description provided for @onboardingDisclaimerText.
  ///
  /// In en, this message translates to:
  /// **'This app helps manage medication information and reminders ONLY. It is NOT a medical device and does NOT provide diagnosis, treatment, or medical advice. Always read medication labels and consult a doctor or pharmacist before using any medication, especially for children, pregnant women, or those with liver/kidney conditions.'**
  String get onboardingDisclaimerText;

  /// No description provided for @onboardingDisclaimerCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and understand the safety notice'**
  String get onboardingDisclaimerCheckbox;

  /// No description provided for @onboardingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Data & Privacy'**
  String get onboardingConsentTitle;

  /// No description provided for @onboardingConsentText.
  ///
  /// In en, this message translates to:
  /// **'To provide medication tracking, reminders, and safety alerts, you may enter sensitive health data (allergies, conditions, medication history). This data is stored LOCALLY on your device only and is NOT shared with third parties.'**
  String get onboardingConsentText;

  /// No description provided for @onboardingTermsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service'**
  String get onboardingTermsCheckbox;

  /// No description provided for @onboardingHealthConsentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I consent to the app processing my health data as described in the Privacy Policy'**
  String get onboardingHealthConsentCheckbox;

  /// No description provided for @onboardingLegalAgreement.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our {privacyPolicy} and {termsOfService}'**
  String onboardingLegalAgreement(Object privacyPolicy, Object termsOfService);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @permissionsGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled! You\'ll receive medication reminders.'**
  String get permissionsGranted;

  /// No description provided for @permissionsOptional.
  ///
  /// In en, this message translates to:
  /// **'Notifications are optional. You can enable them later in Settings.'**
  String get permissionsOptional;

  /// No description provided for @permissionsEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get permissionsEnable;

  /// No description provided for @permissionsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get permissionsSkip;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @settingsDataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get settingsDataManagement;

  /// No description provided for @settingsDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete All Data'**
  String get settingsDeleteData;

  /// No description provided for @settingsDeleteDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete all medications, history, and settings'**
  String get settingsDeleteDataDesc;

  /// No description provided for @settingsDeleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete All Data?'**
  String get settingsDeleteDataTitle;

  /// No description provided for @settingsDeleteDataMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all your medications, history, schedules, and settings. This action cannot be undone.'**
  String get settingsDeleteDataMessage;

  /// No description provided for @settingsDeleteDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Everything'**
  String get settingsDeleteDataConfirm;

  /// No description provided for @settingsResetConsent.
  ///
  /// In en, this message translates to:
  /// **'Reset Consent'**
  String get settingsResetConsent;

  /// No description provided for @settingsResetConsentDesc.
  ///
  /// In en, this message translates to:
  /// **'Return to consent screen and start fresh'**
  String get settingsResetConsentDesc;

  /// No description provided for @settingsResetConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Consent?'**
  String get settingsResetConsentTitle;

  /// No description provided for @settingsResetConsentMessage.
  ///
  /// In en, this message translates to:
  /// **'This will return you to the consent screen. Your data will be kept but you\'ll need to agree to terms again.'**
  String get settingsResetConsentMessage;

  /// No description provided for @settingsResetConsentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsResetConsentConfirm;

  /// No description provided for @settingsNotificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get settingsNotificationsEnabled;

  /// No description provided for @settingsNotificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsNotificationsDisabled;

  /// No description provided for @settingsNotificationsWarning.
  ///
  /// In en, this message translates to:
  /// **'Medication reminders are disabled. You may miss important doses.'**
  String get settingsNotificationsWarning;

  /// No description provided for @settingsEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get settingsEnable;

  /// No description provided for @settingsPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get settingsPremium;

  /// No description provided for @settingsPremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove ads and unlock features'**
  String get settingsPremiumDesc;

  /// No description provided for @settingsPremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium Active'**
  String get settingsPremiumActive;

  /// No description provided for @settingsPremiumActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your support!'**
  String get settingsPremiumActiveDesc;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get notificationExpiringSoon;

  /// No description provided for @notificationLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get notificationLowStock;

  /// No description provided for @notificationScheduledDose.
  ///
  /// In en, this message translates to:
  /// **'Scheduled dose'**
  String get notificationScheduledDose;

  /// No description provided for @notificationInteraction.
  ///
  /// In en, this message translates to:
  /// **'Drug interaction'**
  String get notificationInteraction;

  /// No description provided for @premiumThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank You!'**
  String get premiumThankYou;

  /// No description provided for @premiumUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You\'ve unlocked Lifetime Premium'**
  String get premiumUnlocked;

  /// No description provided for @premiumEnjoy.
  ///
  /// In en, this message translates to:
  /// **'Enjoy Family Drug Cabinet ad-free with all premium features!'**
  String get premiumEnjoy;

  /// No description provided for @premiumUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium'**
  String get premiumUnlock;

  /// No description provided for @premiumLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Premium'**
  String get premiumLifetime;

  /// No description provided for @premiumOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time payment, use forever'**
  String get premiumOneTime;

  /// No description provided for @premiumBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get premiumBuyNow;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get premiumRestore;

  /// No description provided for @benefitNoAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Ads'**
  String get benefitNoAdsTitle;

  /// No description provided for @benefitNoAdsDesc.
  ///
  /// In en, this message translates to:
  /// **'Smooth experience without interruptions'**
  String get benefitNoAdsDesc;

  /// No description provided for @benefitUnlimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Access'**
  String get benefitUnlimitedTitle;

  /// No description provided for @benefitUnlimitedDesc.
  ///
  /// In en, this message translates to:
  /// **'Access all features without limits'**
  String get benefitUnlimitedDesc;

  /// No description provided for @benefitPriorityTitle.
  ///
  /// In en, this message translates to:
  /// **'Priority Features'**
  String get benefitPriorityTitle;

  /// No description provided for @benefitPriorityDesc.
  ///
  /// In en, this message translates to:
  /// **'Get new features first'**
  String get benefitPriorityDesc;

  /// No description provided for @benefitSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Developer'**
  String get benefitSupportTitle;

  /// No description provided for @benefitSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Help us improve the app'**
  String get benefitSupportDesc;

  /// No description provided for @chipNoAds.
  ///
  /// In en, this message translates to:
  /// **'No Ads'**
  String get chipNoAds;

  /// No description provided for @chipUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get chipUnlimited;

  /// No description provided for @chipFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get chipFast;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable app notifications'**
  String get settingsNotificationsDesc;

  /// No description provided for @settingsNotificationsDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications Disabled'**
  String get settingsNotificationsDisabledTitle;

  /// No description provided for @settingsNotificationsDisabledDesc.
  ///
  /// In en, this message translates to:
  /// **'You won\'t receive important updates and reminders.'**
  String get settingsNotificationsDisabledDesc;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Select app language'**
  String get settingsLanguageDesc;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsFamilyMembers.
  ///
  /// In en, this message translates to:
  /// **'Family Members'**
  String get settingsFamilyMembers;

  /// No description provided for @settingsFamilyMembersDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage health profiles'**
  String get settingsFamilyMembersDesc;

  /// No description provided for @settingsEmergencyKits.
  ///
  /// In en, this message translates to:
  /// **'Emergency Kits'**
  String get settingsEmergencyKits;

  /// No description provided for @settingsEmergencyKitsDesc.
  ///
  /// In en, this message translates to:
  /// **'Travel, car, baby kits'**
  String get settingsEmergencyKitsDesc;

  /// No description provided for @settingsGoPremium.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get settingsGoPremium;

  /// No description provided for @settingsGoPremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove ads and unlock all features'**
  String get settingsGoPremiumDesc;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Leave a review on Google Play'**
  String get settingsRateAppDesc;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get settingsShareApp;

  /// No description provided for @settingsShareAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Tell your friends about Family Drug Cabinet'**
  String get settingsShareAppDesc;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'App information and version'**
  String get settingsAboutDesc;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get settingsPrivacyPolicyDesc;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsOfService;

  /// No description provided for @settingsTermsOfServiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get settingsTermsOfServiceDesc;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2025 Family Drug Cabinet'**
  String get footerCopyright;

  /// No description provided for @footerRights.
  ///
  /// In en, this message translates to:
  /// **'All rights reserved.'**
  String get footerRights;

  /// No description provided for @footerVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String footerVersion(String version, int build);

  /// No description provided for @shareSubject.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet – Your Family\'s Health'**
  String get shareSubject;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Check out Family Drug Cabinet – Your Family\'s Health!\\n\\nhttps://play.google.com/store/apps/details?id={packageId}'**
  String shareText(String packageId);

  /// No description provided for @shareVia.
  ///
  /// In en, this message translates to:
  /// **'Share via'**
  String get shareVia;

  /// No description provided for @medicalDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Disclaimer'**
  String get medicalDisclaimerTitle;

  /// No description provided for @medicalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Information in this app is for reference only. It does not replace diagnosis or treatment by a doctor or pharmacist. Always consult a healthcare professional before using medication.'**
  String get medicalDisclaimer;

  /// No description provided for @disclaimerSource.
  ///
  /// In en, this message translates to:
  /// **'Pharmaceutical data referenced from DrugBank, FDA, MIMS Vietnam.'**
  String get disclaimerSource;

  /// No description provided for @privacyPolicyUrl.
  ///
  /// In en, this message translates to:
  /// **'https://superkentbui-web.github.io/drugcarbinet_privacy/privacy_policy_en.html'**
  String get privacyPolicyUrl;

  /// No description provided for @termsOfServiceUrl.
  ///
  /// In en, this message translates to:
  /// **'https://superkentbui-web.github.io/drugcarbinet_privacy/terms_of_use_en.html'**
  String get termsOfServiceUrl;

  /// No description provided for @drugInteractionWarning.
  ///
  /// In en, this message translates to:
  /// **'Drug Interaction Warning'**
  String get drugInteractionWarning;

  /// No description provided for @interactionHigh.
  ///
  /// In en, this message translates to:
  /// **'High severity - Avoid combination'**
  String get interactionHigh;

  /// No description provided for @interactionModerate.
  ///
  /// In en, this message translates to:
  /// **'Use with caution - Monitor'**
  String get interactionModerate;

  /// No description provided for @interactionLow.
  ///
  /// In en, this message translates to:
  /// **'Minor interaction'**
  String get interactionLow;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Medicine Cabinet'**
  String get homeTitle;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search medicine'**
  String get homeSearch;

  /// No description provided for @homeAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get homeAlerts;

  /// No description provided for @homeFabHealthTwin.
  ///
  /// In en, this message translates to:
  /// **'Health Twin'**
  String get homeFabHealthTwin;

  /// No description provided for @homeFabScanCabinet.
  ///
  /// In en, this message translates to:
  /// **'Scan cabinet'**
  String get homeFabScanCabinet;

  /// No description provided for @homeFabAddManual.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get homeFabAddManual;

  /// No description provided for @homeFabClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get homeFabClose;

  /// No description provided for @homeFabAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get homeFabAddMedicine;

  /// No description provided for @homeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAll;

  /// No description provided for @homeFilterExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'⚠ Expiring soon'**
  String get homeFilterExpiringSoon;

  /// No description provided for @homeFilterAdults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get homeFilterAdults;

  /// No description provided for @homeFilterChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get homeFilterChildren;

  /// No description provided for @homeFilterOtc.
  ///
  /// In en, this message translates to:
  /// **'OTC'**
  String get homeFilterOtc;

  /// No description provided for @homeFilterPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get homeFilterPrescription;

  /// No description provided for @homeCabinetAll.
  ///
  /// In en, this message translates to:
  /// **'🏠 All cabinets'**
  String get homeCabinetAll;

  /// No description provided for @homeEmptyCabinet.
  ///
  /// In en, this message translates to:
  /// **'Your cabinet is empty.\\nStart by adding your first medicine!'**
  String get homeEmptyCabinet;

  /// No description provided for @homeEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No matching medicine groups found.'**
  String get homeEmptyFilter;

  /// No description provided for @homeAddFirstMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add first medicine'**
  String get homeAddFirstMedicine;

  /// No description provided for @detailBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get detailBack;

  /// No description provided for @detailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get detailEdit;

  /// No description provided for @detailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Medicine not found'**
  String get detailNotFound;

  /// No description provided for @detailInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get detailInventory;

  /// No description provided for @detailTakeDose.
  ///
  /// In en, this message translates to:
  /// **'Take dose'**
  String get detailTakeDose;

  /// No description provided for @detailAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get detailAddStock;

  /// No description provided for @detailDrugInfo.
  ///
  /// In en, this message translates to:
  /// **'Drug Information'**
  String get detailDrugInfo;

  /// No description provided for @detailViewMonograph.
  ///
  /// In en, this message translates to:
  /// **'View drug monograph'**
  String get detailViewMonograph;

  /// No description provided for @detailFamilyWarnings.
  ///
  /// In en, this message translates to:
  /// **'Family Warnings'**
  String get detailFamilyWarnings;

  /// No description provided for @detailDrugInteractions.
  ///
  /// In en, this message translates to:
  /// **'Potential Drug Interactions'**
  String get detailDrugInteractions;

  /// No description provided for @detailInteractionWith.
  ///
  /// In en, this message translates to:
  /// **'Interaction with: {medicine}'**
  String detailInteractionWith(String medicine);

  /// No description provided for @detailSafetyNotes.
  ///
  /// In en, this message translates to:
  /// **'Safety Notes'**
  String get detailSafetyNotes;

  /// No description provided for @detailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get detailNotes;

  /// No description provided for @detailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get detailQuantity;

  /// No description provided for @detailExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get detailExpiryDate;

  /// No description provided for @detailActiveIngredient.
  ///
  /// In en, this message translates to:
  /// **'Active ingredient'**
  String get detailActiveIngredient;

  /// No description provided for @detailTherapeuticClass.
  ///
  /// In en, this message translates to:
  /// **'Therapeutic class'**
  String get detailTherapeuticClass;

  /// No description provided for @detailIndications.
  ///
  /// In en, this message translates to:
  /// **'Indications'**
  String get detailIndications;

  /// No description provided for @detailSideEffects.
  ///
  /// In en, this message translates to:
  /// **'Side effects'**
  String get detailSideEffects;

  /// No description provided for @detailTagPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get detailTagPrescription;

  /// No description provided for @detailTagChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get detailTagChildren;

  /// No description provided for @dialogTakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Take {medicine}'**
  String dialogTakeTitle(String medicine);

  /// No description provided for @dialogCurrentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Current quantity: {qty} {unit}'**
  String dialogCurrentQuantity(int qty, String unit);

  /// No description provided for @dialogUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get dialogUser;

  /// No description provided for @dialogGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest (No profile saved)'**
  String get dialogGuest;

  /// No description provided for @dialogDoseAmount.
  ///
  /// In en, this message translates to:
  /// **'Dose amount ({unit})'**
  String dialogDoseAmount(String unit);

  /// No description provided for @dialogNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get dialogNotesOptional;

  /// No description provided for @dialogNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'E.g., After meal…'**
  String get dialogNotesPlaceholder;

  /// No description provided for @dialogUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe'**
  String get dialogUnsafe;

  /// No description provided for @dialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get dialogConfirm;

  /// No description provided for @dialogAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {medicine}'**
  String dialogAddTitle(String medicine);

  /// No description provided for @dialogAddAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to add ({unit})'**
  String dialogAddAmount(String unit);

  /// No description provided for @dialogAddPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get dialogAddPlaceholder;

  /// No description provided for @dialogAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dialogAddConfirm;

  /// No description provided for @addStepGroup.
  ///
  /// In en, this message translates to:
  /// **'Select medicine group'**
  String get addStepGroup;

  /// No description provided for @addStepMonograph.
  ///
  /// In en, this message translates to:
  /// **'Select active ingredient'**
  String get addStepMonograph;

  /// No description provided for @addStepInfo.
  ///
  /// In en, this message translates to:
  /// **'Medicine information'**
  String get addStepInfo;

  /// No description provided for @addStepInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory information'**
  String get addStepInventory;

  /// No description provided for @addBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get addBack;

  /// No description provided for @addScan.
  ///
  /// In en, this message translates to:
  /// **'Scan medicine'**
  String get addScan;

  /// No description provided for @addStepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Step {step}/3'**
  String addStepIndicator(int step);

  /// No description provided for @addSave.
  ///
  /// In en, this message translates to:
  /// **'Save medicine'**
  String get addSave;

  /// No description provided for @addContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get addContinue;

  /// No description provided for @addDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate active ingredient'**
  String get addDuplicateTitle;

  /// No description provided for @addDuplicateMessage.
  ///
  /// In en, this message translates to:
  /// **'Your cabinet already has medicine with the same active ingredient:'**
  String get addDuplicateMessage;

  /// No description provided for @addDuplicateConfirmQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you still want to add this medicine?'**
  String get addDuplicateConfirmQuestion;

  /// No description provided for @addDuplicateContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue adding'**
  String get addDuplicateContinue;

  /// No description provided for @addDuplicateChooseOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get addDuplicateChooseOther;

  /// No description provided for @addSearchIngredient.
  ///
  /// In en, this message translates to:
  /// **'Search active ingredient…'**
  String get addSearchIngredient;

  /// No description provided for @addManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get addManualEntry;

  /// No description provided for @addManualEntryDesc.
  ///
  /// In en, this message translates to:
  /// **'Not selecting from drug reference'**
  String get addManualEntryDesc;

  /// No description provided for @addScanBox.
  ///
  /// In en, this message translates to:
  /// **'📷 Scan medicine box'**
  String get addScanBox;

  /// No description provided for @addNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine name *'**
  String get addNameLabel;

  /// No description provided for @addBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get addBrandLabel;

  /// No description provided for @addFormLabel.
  ///
  /// In en, this message translates to:
  /// **'Dosage form *'**
  String get addFormLabel;

  /// No description provided for @addStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength (e.g., 500mg)'**
  String get addStrengthLabel;

  /// No description provided for @addPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription medicine'**
  String get addPrescription;

  /// No description provided for @addForChildren.
  ///
  /// In en, this message translates to:
  /// **'For children'**
  String get addForChildren;

  /// No description provided for @addNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get addNotes;

  /// No description provided for @addCabinetLabel.
  ///
  /// In en, this message translates to:
  /// **'Cabinet *'**
  String get addCabinetLabel;

  /// No description provided for @addQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity *'**
  String get addQuantityLabel;

  /// No description provided for @addUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get addUnitLabel;

  /// No description provided for @addExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get addExpiryLabel;

  /// No description provided for @addSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get addSelectDate;

  /// No description provided for @addLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location (e.g., Top shelf, Left drawer)'**
  String get addLocationLabel;

  /// No description provided for @addOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine for whom? (optional)'**
  String get addOwnerLabel;

  /// No description provided for @addOwnerFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get addOwnerFamily;

  /// No description provided for @dialogOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dialogOk;

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Medicine'**
  String get editTitle;

  /// No description provided for @editBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get editBack;

  /// No description provided for @editDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editDelete;

  /// No description provided for @editNotFound.
  ///
  /// In en, this message translates to:
  /// **'Medicine not found'**
  String get editNotFound;

  /// No description provided for @editMedicineName.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get editMedicineName;

  /// No description provided for @editQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get editQuantity;

  /// No description provided for @editExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get editExpiry;

  /// No description provided for @editLocation.
  ///
  /// In en, this message translates to:
  /// **'Storage location'**
  String get editLocation;

  /// No description provided for @editLocationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Example: Top cabinet shelf'**
  String get editLocationPlaceholder;

  /// No description provided for @editSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editSave;

  /// No description provided for @editDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Medicine?'**
  String get editDeleteTitle;

  /// No description provided for @editDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone.'**
  String editDeleteMessage(String name);

  /// No description provided for @editDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editDeleteConfirm;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication Schedules'**
  String get scheduleTitle;

  /// No description provided for @scheduleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Schedule'**
  String get scheduleAdd;

  /// No description provided for @scheduleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No medication schedules'**
  String get scheduleEmptyTitle;

  /// No description provided for @scheduleEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a schedule to receive medication reminders on time'**
  String get scheduleEmptyDesc;

  /// No description provided for @scheduleCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create first schedule'**
  String get scheduleCreateFirst;

  /// No description provided for @scheduleActive.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String scheduleActive(int count);

  /// No description provided for @scheduleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String scheduleCompleted(int count);

  /// No description provided for @scheduleFor.
  ///
  /// In en, this message translates to:
  /// **'For: {member}'**
  String scheduleFor(String member);

  /// No description provided for @scheduleTimesDay.
  ///
  /// In en, this message translates to:
  /// **'{times} time(s)/day'**
  String scheduleTimesDay(int times);

  /// No description provided for @scheduleDayProgress.
  ///
  /// In en, this message translates to:
  /// **'Day {current}/{total}'**
  String scheduleDayProgress(int current, int total);

  /// No description provided for @scheduleMarkTaken.
  ///
  /// In en, this message translates to:
  /// **'Mark as taken'**
  String get scheduleMarkTaken;

  /// No description provided for @scheduleStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scheduleStatusActive;

  /// No description provided for @scheduleStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get scheduleStatusPaused;

  /// No description provided for @scheduleStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get scheduleStatusCompleted;

  /// No description provided for @scheduleStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get scheduleStatusCancelled;

  /// No description provided for @historyExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get historyExpiringSoon;

  /// No description provided for @historyTopUsed.
  ///
  /// In en, this message translates to:
  /// **'Frequently used'**
  String get historyTopUsed;

  /// No description provided for @historyRecentActions.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get historyRecentActions;

  /// No description provided for @historyExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get historyExpired;

  /// No description provided for @historyDaysLeft1.
  ///
  /// In en, this message translates to:
  /// **'1 day left'**
  String get historyDaysLeft1;

  /// No description provided for @historyDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String historyDaysLeft(int days);

  /// No description provided for @historyExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Exp: {date}'**
  String historyExpiryDate(String date);

  /// No description provided for @historyUsedTimes.
  ///
  /// In en, this message translates to:
  /// **'Used {times} times'**
  String historyUsedTimes(int times);

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Start adding and using medicines to see statistics'**
  String get historyEmptyDesc;

  /// No description provided for @memberTitle.
  ///
  /// In en, this message translates to:
  /// **'Family members'**
  String get memberTitle;

  /// No description provided for @memberAdd.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get memberAdd;

  /// No description provided for @memberEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet.\\nAdd members to manage medicines more effectively.'**
  String get memberEmpty;

  /// No description provided for @memberBornYear.
  ///
  /// In en, this message translates to:
  /// **'Born {year}'**
  String memberBornYear(int year);

  /// No description provided for @memberWeight.
  ///
  /// In en, this message translates to:
  /// **'{weight}kg'**
  String memberWeight(double weight);

  /// No description provided for @memberDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get memberDelete;

  /// No description provided for @memberAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get memberAddTitle;

  /// No description provided for @memberEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit information'**
  String get memberEditTitle;

  /// No description provided for @memberName.
  ///
  /// In en, this message translates to:
  /// **'Member name (*)'**
  String get memberName;

  /// No description provided for @memberBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get memberBirthYear;

  /// No description provided for @memberWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get memberWeightKg;

  /// No description provided for @memberAllergies.
  ///
  /// In en, this message translates to:
  /// **'Drug allergies'**
  String get memberAllergies;

  /// No description provided for @memberAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Penicillin, Aspirin…'**
  String get memberAllergiesHint;

  /// No description provided for @memberConditions.
  ///
  /// In en, this message translates to:
  /// **'Chronic conditions'**
  String get memberConditions;

  /// No description provided for @memberConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Hypertension, Gastric…'**
  String get memberConditionsHint;

  /// No description provided for @memberNotes.
  ///
  /// In en, this message translates to:
  /// **'Other notes'**
  String get memberNotes;

  /// No description provided for @memberPregnant.
  ///
  /// In en, this message translates to:
  /// **'Currently pregnant'**
  String get memberPregnant;

  /// No description provided for @memberBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'Currently breastfeeding'**
  String get memberBreastfeeding;

  /// No description provided for @memberSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get memberSave;

  /// No description provided for @healthTwinTitle.
  ///
  /// In en, this message translates to:
  /// **'Cabinet Health'**
  String get healthTwinTitle;

  /// No description provided for @healthTwinBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get healthTwinBack;

  /// No description provided for @healthTwinUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent - Need to Buy'**
  String get healthTwinUrgent;

  /// No description provided for @healthTwinOther.
  ///
  /// In en, this message translates to:
  /// **'Other Recommendations'**
  String get healthTwinOther;

  /// No description provided for @healthTwinEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add family members to get personalized recommendations'**
  String get healthTwinEmpty;

  /// No description provided for @healthTwinScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Health Score'**
  String get healthTwinScoreTitle;

  /// No description provided for @healthTwinFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Have'**
  String get healthTwinFulfilled;

  /// No description provided for @healthTwinPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get healthTwinPartial;

  /// No description provided for @healthTwinMissing.
  ///
  /// In en, this message translates to:
  /// **'{count} missing'**
  String healthTwinMissing(int count);

  /// No description provided for @healthTwinPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'HIGH PRIORITY'**
  String get healthTwinPriorityHigh;

  /// No description provided for @healthTwinPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get healthTwinPriorityMedium;

  /// No description provided for @healthTwinPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get healthTwinPriorityLow;

  /// No description provided for @healthTwinStatusFulfilled.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get healthTwinStatusFulfilled;

  /// No description provided for @healthTwinStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get healthTwinStatusPartial;

  /// No description provided for @healthTwinStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get healthTwinStatusMissing;

  /// No description provided for @healthTwinNeedBuy.
  ///
  /// In en, this message translates to:
  /// **'Need to buy:'**
  String get healthTwinNeedBuy;

  /// No description provided for @groupTitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Medicine group'**
  String get groupTitleDefault;

  /// No description provided for @groupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get groupBack;

  /// No description provided for @groupSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get groupSort;

  /// No description provided for @groupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get groupAdd;

  /// No description provided for @groupSortExpiryAsc.
  ///
  /// In en, this message translates to:
  /// **'Expiry (Soonest first)'**
  String get groupSortExpiryAsc;

  /// No description provided for @groupSortExpiryDesc.
  ///
  /// In en, this message translates to:
  /// **'Expiry (Latest first)'**
  String get groupSortExpiryDesc;

  /// No description provided for @groupSortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A-Z)'**
  String get groupSortNameAsc;

  /// No description provided for @groupSortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name (Z-A)'**
  String get groupSortNameDesc;

  /// No description provided for @groupSortQtyAsc.
  ///
  /// In en, this message translates to:
  /// **'Quantity (Low-High)'**
  String get groupSortQtyAsc;

  /// No description provided for @groupSortQtyDesc.
  ///
  /// In en, this message translates to:
  /// **'Quantity (High-Low)'**
  String get groupSortQtyDesc;

  /// No description provided for @groupEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No medicines in group'**
  String get groupEmptyTitle;

  /// No description provided for @groupEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add medicine to \"{group}\" to start managing'**
  String groupEmptyDesc(String group);

  /// No description provided for @groupAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add first medicine'**
  String get groupAddFirst;

  /// No description provided for @groupStatsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get groupStatsTotal;

  /// No description provided for @groupStatsExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get groupStatsExpiring;

  /// No description provided for @groupStatsExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get groupStatsExpired;

  /// No description provided for @addScheduleStepMedicine.
  ///
  /// In en, this message translates to:
  /// **'Select medicine'**
  String get addScheduleStepMedicine;

  /// No description provided for @addScheduleStepDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage & frequency'**
  String get addScheduleStepDosage;

  /// No description provided for @addScheduleStepDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get addScheduleStepDuration;

  /// No description provided for @addScheduleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get addScheduleBack;

  /// No description provided for @addScheduleStepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Step {step}/3'**
  String addScheduleStepIndicator(int step);

  /// No description provided for @addScheduleNoMedicine.
  ///
  /// In en, this message translates to:
  /// **'No medicine in cabinet'**
  String get addScheduleNoMedicine;

  /// No description provided for @addScheduleAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add medicine to cabinet before creating schedule'**
  String get addScheduleAddFirst;

  /// No description provided for @addScheduleRemaining.
  ///
  /// In en, this message translates to:
  /// **'{name} • {qty} {unit} left'**
  String addScheduleRemaining(String name, int qty, String unit);

  /// No description provided for @addScheduleDosageLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose per time'**
  String get addScheduleDosageLabel;

  /// No description provided for @addScheduleQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get addScheduleQuantity;

  /// No description provided for @addScheduleUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get addScheduleUnit;

  /// No description provided for @addScheduleTimesDay.
  ///
  /// In en, this message translates to:
  /// **'Times per day'**
  String get addScheduleTimesDay;

  /// No description provided for @addScheduleReminderTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder times'**
  String get addScheduleReminderTimes;

  /// No description provided for @addScheduleTimeN.
  ///
  /// In en, this message translates to:
  /// **'Time {n}'**
  String addScheduleTimeN(int n);

  /// No description provided for @addScheduleMember.
  ///
  /// In en, this message translates to:
  /// **'For whom?'**
  String get addScheduleMember;

  /// No description provided for @addScheduleFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get addScheduleFamily;

  /// No description provided for @addScheduleDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Medication duration'**
  String get addScheduleDurationLabel;

  /// No description provided for @addScheduleOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get addScheduleOngoing;

  /// No description provided for @addScheduleLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited time'**
  String get addScheduleLimited;

  /// No description provided for @addScheduleDaysCount.
  ///
  /// In en, this message translates to:
  /// **'Number of days'**
  String get addScheduleDaysCount;

  /// No description provided for @addScheduleNDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String addScheduleNDays(int n);

  /// No description provided for @addScheduleDaysInput.
  ///
  /// In en, this message translates to:
  /// **'Or enter days'**
  String get addScheduleDaysInput;

  /// No description provided for @addScheduleSubtractTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto subtract from cabinet'**
  String get addScheduleSubtractTitle;

  /// No description provided for @addScheduleSubtractDesc.
  ///
  /// In en, this message translates to:
  /// **'When marked as taken, medicine quantity will auto decrease'**
  String get addScheduleSubtractDesc;

  /// No description provided for @addScheduleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get addScheduleNotes;

  /// No description provided for @addScheduleCreate.
  ///
  /// In en, this message translates to:
  /// **'Create medication schedule'**
  String get addScheduleCreate;

  /// No description provided for @addScheduleContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get addScheduleContinue;

  /// No description provided for @drugRefTitle.
  ///
  /// In en, this message translates to:
  /// **'Drug Reference'**
  String get drugRefTitle;

  /// No description provided for @drugRefBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get drugRefBack;

  /// No description provided for @drugRefSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search ingredients, indications…'**
  String get drugRefSearchHint;

  /// No description provided for @drugRefClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get drugRefClear;

  /// No description provided for @drugRefCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active ingredients'**
  String drugRefCount(int count);

  /// No description provided for @drugRefNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get drugRefNoResults;

  /// No description provided for @kitTitle.
  ///
  /// In en, this message translates to:
  /// **'🎒 Emergency Kits'**
  String get kitTitle;

  /// No description provided for @kitBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get kitBack;

  /// No description provided for @kitAddNew.
  ///
  /// In en, this message translates to:
  /// **'Create new kit'**
  String get kitAddNew;

  /// No description provided for @kitEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No emergency kits yet'**
  String get kitEmptyTitle;

  /// No description provided for @kitEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Create kits for travel, car, kids…'**
  String get kitEmptyDesc;

  /// No description provided for @kitCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String kitCreated(String date);

  /// No description provided for @kitChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked: {date}'**
  String kitChecked(String date);

  /// No description provided for @kitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete kit'**
  String get kitDelete;

  /// No description provided for @kitAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get kitAddItem;

  /// No description provided for @kitProgress.
  ///
  /// In en, this message translates to:
  /// **'Preparation progress'**
  String get kitProgress;

  /// No description provided for @kitMarkChecked.
  ///
  /// In en, this message translates to:
  /// **'Mark as checked'**
  String get kitMarkChecked;

  /// No description provided for @kitEmptyItems.
  ///
  /// In en, this message translates to:
  /// **'No items in this kit'**
  String get kitEmptyItems;

  /// No description provided for @kitCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create emergency kit'**
  String get kitCreateTitle;

  /// No description provided for @kitSelectType.
  ///
  /// In en, this message translates to:
  /// **'Select kit type:'**
  String get kitSelectType;

  /// No description provided for @kitName.
  ///
  /// In en, this message translates to:
  /// **'Kit name'**
  String get kitName;

  /// No description provided for @kitCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get kitCreate;

  /// No description provided for @kitAddItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get kitAddItemTitle;

  /// No description provided for @kitItemName.
  ///
  /// In en, this message translates to:
  /// **'Medicine/item name'**
  String get kitItemName;

  /// No description provided for @kitAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get kitAdd;

  /// No description provided for @kitDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Kit?'**
  String get kitDeleteTitle;

  /// No description provided for @kitDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? All items will be removed.'**
  String kitDeleteMessage(String name);

  /// No description provided for @kitDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get kitDeleteConfirm;

  /// No description provided for @kitSync.
  ///
  /// In en, this message translates to:
  /// **'Sync with cabinet'**
  String get kitSync;

  /// No description provided for @kitSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Matched {count} items with cabinet inventory'**
  String kitSyncSuccess(int count);

  /// No description provided for @scanCabinetTitle.
  ///
  /// In en, this message translates to:
  /// **'Cabinet Scan'**
  String get scanCabinetTitle;

  /// No description provided for @scanCabinetBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get scanCabinetBack;

  /// No description provided for @scanCabinetPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan'**
  String get scanCabinetPermission;

  /// No description provided for @scanCabinetGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get scanCabinetGrant;

  /// No description provided for @scanCabinetScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning for medicines...'**
  String get scanCabinetScanning;

  /// No description provided for @scanCabinetDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected ({count})'**
  String scanCabinetDetected(int count);

  /// No description provided for @scanCabinetRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get scanCabinetRescan;

  /// No description provided for @scanCabinetNoResults.
  ///
  /// In en, this message translates to:
  /// **'No medicines detected'**
  String get scanCabinetNoResults;

  /// No description provided for @scanCabinetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Selected'**
  String get scanCabinetAdd;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Medicine'**
  String get scannerTitle;

  /// No description provided for @scannerBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get scannerBack;

  /// No description provided for @scannerPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get scannerPermission;

  /// No description provided for @scannerPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Please allow the app to access the camera to scan medicine boxes'**
  String get scannerPermissionDesc;

  /// No description provided for @scannerGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant permission'**
  String get scannerGrant;

  /// No description provided for @scannerHintBarcode.
  ///
  /// In en, this message translates to:
  /// **'Position barcode in frame'**
  String get scannerHintBarcode;

  /// No description provided for @scannerHintText.
  ///
  /// In en, this message translates to:
  /// **'Position medicine name in frame'**
  String get scannerHintText;

  /// No description provided for @scannerModeText.
  ///
  /// In en, this message translates to:
  /// **'📝 Scan text'**
  String get scannerModeText;

  /// No description provided for @scannerModeBarcode.
  ///
  /// In en, this message translates to:
  /// **'📊 Barcode'**
  String get scannerModeBarcode;

  /// No description provided for @scannerResult.
  ///
  /// In en, this message translates to:
  /// **'Scan result'**
  String get scannerResult;

  /// No description provided for @scannerBarcodeFound.
  ///
  /// In en, this message translates to:
  /// **'Barcode: {code}'**
  String scannerBarcodeFound(String code);

  /// No description provided for @scannerName.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String scannerName(String name);

  /// No description provided for @scannerStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength: {strength}'**
  String scannerStrength(String strength);

  /// No description provided for @scannerForm.
  ///
  /// In en, this message translates to:
  /// **'Form: {form}'**
  String scannerForm(String form);

  /// No description provided for @scannerRescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get scannerRescan;

  /// No description provided for @scannerUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get scannerUse;

  /// No description provided for @monographDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Drug Information'**
  String get monographDefaultTitle;

  /// No description provided for @monographBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get monographBack;

  /// No description provided for @monographNotFound.
  ///
  /// In en, this message translates to:
  /// **'Drug information not found'**
  String get monographNotFound;

  /// No description provided for @monographIndications.
  ///
  /// In en, this message translates to:
  /// **'Indications'**
  String get monographIndications;

  /// No description provided for @monographSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety Notes'**
  String get monographSafety;

  /// No description provided for @monographSideEffects.
  ///
  /// In en, this message translates to:
  /// **'Side Effects'**
  String get monographSideEffects;

  /// No description provided for @monographWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get monographWarnings;

  /// No description provided for @monographDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This information is for reference only. Always consult a healthcare professional.'**
  String get monographDisclaimer;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get aboutBack;

  /// No description provided for @aboutAppName.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet'**
  String get aboutAppName;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get aboutDescriptionTitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'App to manage family medicine cabinet helps you:\\n• Manage medicines and track expiry dates\\n• Remind to take medicine on time\\n• Look up safe drug information\\n• Create emergency travel kits'**
  String get aboutDescription;

  /// No description provided for @aboutDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get aboutDisclaimerTitle;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Information in this app is for reference only. Does not replace diagnosis or treatment by a doctor or pharmacist. Always consult a healthcare professional before using medication.'**
  String get aboutDisclaimer;

  /// No description provided for @aboutDataSource.
  ///
  /// In en, this message translates to:
  /// **'Reference data sources: DrugBank, FDA, MIMS Vietnam.'**
  String get aboutDataSource;

  /// No description provided for @aboutFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Key features'**
  String get aboutFeaturesTitle;

  /// No description provided for @aboutFeatureCabinet.
  ///
  /// In en, this message translates to:
  /// **'Cabinet management'**
  String get aboutFeatureCabinet;

  /// No description provided for @aboutFeatureCabinetDesc.
  ///
  /// In en, this message translates to:
  /// **'Track quantity, expiry dates'**
  String get aboutFeatureCabinetDesc;

  /// No description provided for @aboutFeatureReminder.
  ///
  /// In en, this message translates to:
  /// **'Smart reminders'**
  String get aboutFeatureReminder;

  /// No description provided for @aboutFeatureReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Set medication schedules'**
  String get aboutFeatureReminderDesc;

  /// No description provided for @aboutFeatureReference.
  ///
  /// In en, this message translates to:
  /// **'Drug reference'**
  String get aboutFeatureReference;

  /// No description provided for @aboutFeatureReferenceDesc.
  ///
  /// In en, this message translates to:
  /// **'Look up drug information'**
  String get aboutFeatureReferenceDesc;

  /// No description provided for @aboutFeatureKit.
  ///
  /// In en, this message translates to:
  /// **'Emergency kit'**
  String get aboutFeatureKit;

  /// No description provided for @aboutFeatureKitDesc.
  ///
  /// In en, this message translates to:
  /// **'Prepare travel medicines'**
  String get aboutFeatureKitDesc;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developed by'**
  String get aboutDeveloper;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2024 SuperKent. All rights reserved.'**
  String get aboutCopyright;

  /// No description provided for @interactionWith.
  ///
  /// In en, this message translates to:
  /// **'Interacts with: {medicine}'**
  String interactionWith(String medicine);

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @alreadyHave.
  ///
  /// In en, this message translates to:
  /// **'Already have: {name}'**
  String alreadyHave(String name);

  /// No description provided for @cabinetMedicinesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} medicines'**
  String cabinetMedicinesCount(int count);

  /// No description provided for @cabinetExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'{count} expiring soon'**
  String cabinetExpiringSoon(int count);

  /// No description provided for @cabinetExpired.
  ///
  /// In en, this message translates to:
  /// **'{count} expired'**
  String cabinetExpired(int count);

  /// No description provided for @cabinetViewDetail.
  ///
  /// In en, this message translates to:
  /// **'View detail'**
  String get cabinetViewDetail;

  /// No description provided for @cabinetCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get cabinetCollapse;

  /// No description provided for @cabinetExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get cabinetExpand;

  /// No description provided for @cabinetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cabinetAdd;

  /// No description provided for @cabinetActiveIngredient.
  ///
  /// In en, this message translates to:
  /// **'Active ingredient: {ingredient}'**
  String cabinetActiveIngredient(String ingredient);

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search medicine'**
  String get searchTitle;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get searchClose;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter medicine name or active ingredient…'**
  String get searchPlaceholder;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Enter keyword to search'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @historyFilterWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get historyFilterWeek;

  /// No description provided for @historyFilterMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get historyFilterMonth;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyActionTookDose.
  ///
  /// In en, this message translates to:
  /// **'Took dose'**
  String get historyActionTookDose;

  /// No description provided for @historyActionAddedStock.
  ///
  /// In en, this message translates to:
  /// **'Added stock'**
  String get historyActionAddedStock;

  /// No description provided for @historyActionRemovedExpired.
  ///
  /// In en, this message translates to:
  /// **'Removed expired'**
  String get historyActionRemovedExpired;

  /// No description provided for @historyActionEditedInfo.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get historyActionEditedInfo;

  /// No description provided for @groupPainFever.
  ///
  /// In en, this message translates to:
  /// **'Pain Relief – Fever'**
  String get groupPainFever;

  /// No description provided for @groupBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get groupBloodPressure;

  /// No description provided for @groupDigestive.
  ///
  /// In en, this message translates to:
  /// **'Digestive – Stomach'**
  String get groupDigestive;

  /// No description provided for @groupAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergy'**
  String get groupAllergy;

  /// No description provided for @groupAntibiotic.
  ///
  /// In en, this message translates to:
  /// **'Antibiotics'**
  String get groupAntibiotic;

  /// No description provided for @groupRespiratory.
  ///
  /// In en, this message translates to:
  /// **'Cough – Respiratory'**
  String get groupRespiratory;

  /// No description provided for @groupVitamins.
  ///
  /// In en, this message translates to:
  /// **'Vitamins – Minerals'**
  String get groupVitamins;

  /// No description provided for @groupEmergency.
  ///
  /// In en, this message translates to:
  /// **'Home Emergency'**
  String get groupEmergency;

  /// No description provided for @groupDermatology.
  ///
  /// In en, this message translates to:
  /// **'Dermatology – Skin'**
  String get groupDermatology;

  /// No description provided for @groupKids.
  ///
  /// In en, this message translates to:
  /// **'Children\'s Medicine'**
  String get groupKids;

  /// No description provided for @btnSaveMedicine.
  ///
  /// In en, this message translates to:
  /// **'Save Medicine'**
  String get btnSaveMedicine;

  /// No description provided for @btnContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get btnContinue;

  /// No description provided for @cabinetMainHouse.
  ///
  /// In en, this message translates to:
  /// **'Main House'**
  String get cabinetMainHouse;

  /// No description provided for @cabinetFamilyCabinet.
  ///
  /// In en, this message translates to:
  /// **'Family Medicine Cabinet'**
  String get cabinetFamilyCabinet;

  /// No description provided for @searchUnifiedPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search medicines, drugs...'**
  String get searchUnifiedPlaceholder;

  /// No description provided for @searchUnifiedHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search your cabinet and drug reference'**
  String get searchUnifiedHint;

  /// No description provided for @searchInCabinet.
  ///
  /// In en, this message translates to:
  /// **'In Cabinet ({count})'**
  String searchInCabinet(int count);

  /// No description provided for @searchFromReference.
  ///
  /// In en, this message translates to:
  /// **'From Drug Reference'**
  String get searchFromReference;

  /// No description provided for @kitTypeTravelTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel Kit'**
  String get kitTypeTravelTitle;

  /// No description provided for @kitTypeTravelDesc.
  ///
  /// In en, this message translates to:
  /// **'Basic medicines for trips'**
  String get kitTypeTravelDesc;

  /// No description provided for @kitTypeCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Car Kit'**
  String get kitTypeCarTitle;

  /// No description provided for @kitTypeCarDesc.
  ///
  /// In en, this message translates to:
  /// **'First aid in vehicle'**
  String get kitTypeCarDesc;

  /// No description provided for @kitTypeKidsTitle.
  ///
  /// In en, this message translates to:
  /// **'Kids Kit'**
  String get kitTypeKidsTitle;

  /// No description provided for @kitTypeKidsDesc.
  ///
  /// In en, this message translates to:
  /// **'Medicines for children'**
  String get kitTypeKidsDesc;

  /// No description provided for @kitTypeElderlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Elderly Kit'**
  String get kitTypeElderlyTitle;

  /// No description provided for @kitTypeElderlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Medicines for seniors'**
  String get kitTypeElderlyDesc;

  /// No description provided for @kitTypeCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Kit'**
  String get kitTypeCustomTitle;

  /// No description provided for @kitTypeCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Create your own list'**
  String get kitTypeCustomDesc;

  /// No description provided for @warningAllergy.
  ///
  /// In en, this message translates to:
  /// **'⚠️ {member} may be allergic to {ingredient}'**
  String warningAllergy(String member, String ingredient);

  /// No description provided for @warningPregnancy.
  ///
  /// In en, this message translates to:
  /// **'⚠️ This medicine requires caution during pregnancy'**
  String get warningPregnancy;

  /// No description provided for @warningBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'⚠️ This medicine requires caution while breastfeeding'**
  String get warningBreastfeeding;

  /// No description provided for @warningLiver.
  ///
  /// In en, this message translates to:
  /// **'⚠️ {member} has liver issues - use with caution'**
  String warningLiver(String member);

  /// No description provided for @warningKidney.
  ///
  /// In en, this message translates to:
  /// **'⚠️ {member} has kidney issues - use with caution'**
  String warningKidney(String member);

  /// No description provided for @warningChronicCondition.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Note: {member} has underlying condition \"{condition}\"'**
  String warningChronicCondition(String member, String condition);

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'High severity - Avoid combination'**
  String get severityHigh;

  /// No description provided for @severityModerate.
  ///
  /// In en, this message translates to:
  /// **'Use with caution - Monitor'**
  String get severityModerate;

  /// No description provided for @severityLow.
  ///
  /// In en, this message translates to:
  /// **'Minor interaction'**
  String get severityLow;

  /// No description provided for @conditionEveryone.
  ///
  /// In en, this message translates to:
  /// **'Whole family'**
  String get conditionEveryone;

  /// No description provided for @conditionChildUnder6.
  ///
  /// In en, this message translates to:
  /// **'Has child under 6 years'**
  String get conditionChildUnder6;

  /// No description provided for @conditionChildUnder12.
  ///
  /// In en, this message translates to:
  /// **'Has child under 12 years'**
  String get conditionChildUnder12;

  /// No description provided for @conditionElderlyOver60.
  ///
  /// In en, this message translates to:
  /// **'Has elderly member (>60)'**
  String get conditionElderlyOver60;

  /// No description provided for @conditionPregnant.
  ///
  /// In en, this message translates to:
  /// **'Has pregnant member'**
  String get conditionPregnant;

  /// No description provided for @conditionBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'Has breastfeeding mother'**
  String get conditionBreastfeeding;

  /// No description provided for @conditionLiverIssue.
  ///
  /// In en, this message translates to:
  /// **'Has member with liver disease'**
  String get conditionLiverIssue;

  /// No description provided for @conditionKidneyIssue.
  ///
  /// In en, this message translates to:
  /// **'Has member with kidney disease'**
  String get conditionKidneyIssue;

  /// No description provided for @conditionChronicPrefix.
  ///
  /// In en, this message translates to:
  /// **'Has member with {condition}'**
  String conditionChronicPrefix(String condition);

  /// No description provided for @formTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get formTablet;

  /// No description provided for @formSyrup.
  ///
  /// In en, this message translates to:
  /// **'Syrup'**
  String get formSyrup;

  /// No description provided for @formDrops.
  ///
  /// In en, this message translates to:
  /// **'Drops'**
  String get formDrops;

  /// No description provided for @formCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get formCream;

  /// No description provided for @formGel.
  ///
  /// In en, this message translates to:
  /// **'Gel'**
  String get formGel;

  /// No description provided for @formInjection.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get formInjection;

  /// No description provided for @formPowder.
  ///
  /// In en, this message translates to:
  /// **'Powder sachet'**
  String get formPowder;

  /// No description provided for @formCapsule.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get formCapsule;

  /// No description provided for @formEffervescent.
  ///
  /// In en, this message translates to:
  /// **'Effervescent tablet'**
  String get formEffervescent;

  /// No description provided for @formSuspension.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get formSuspension;

  /// No description provided for @formSolution.
  ///
  /// In en, this message translates to:
  /// **'Oral solution'**
  String get formSolution;

  /// No description provided for @formSuppository.
  ///
  /// In en, this message translates to:
  /// **'Suppository'**
  String get formSuppository;

  /// No description provided for @formPatch.
  ///
  /// In en, this message translates to:
  /// **'Transdermal patch'**
  String get formPatch;

  /// No description provided for @formSpray.
  ///
  /// In en, this message translates to:
  /// **'Spray/Inhaler'**
  String get formSpray;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get errorNameRequired;

  /// No description provided for @defaultCabinetName.
  ///
  /// In en, this message translates to:
  /// **'Main House'**
  String get defaultCabinetName;

  /// No description provided for @defaultCabinetDescription.
  ///
  /// In en, this message translates to:
  /// **'Family Medicine Cabinet'**
  String get defaultCabinetDescription;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your existing account to continue.'**
  String get loginSubtitle;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get loginCreateAccount;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get loginSkip;

  /// No description provided for @loginLoading.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Google...'**
  String get loginLoading;

  /// No description provided for @loginBulletSecure.
  ///
  /// In en, this message translates to:
  /// **'Secure sign-in powered by Google'**
  String get loginBulletSecure;

  /// No description provided for @loginBulletSync.
  ///
  /// In en, this message translates to:
  /// **'Sync medications and history on any device'**
  String get loginBulletSync;

  /// No description provided for @loginBulletPersonal.
  ///
  /// In en, this message translates to:
  /// **'Get personalized medication reminders'**
  String get loginBulletPersonal;

  /// No description provided for @loginSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get loginSignedInAs;

  /// No description provided for @loginPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'We only use your account to authenticate and sync app content. We do not post on your behalf.'**
  String get loginPrivacyNote;

  /// No description provided for @loginEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email sign-in'**
  String get loginEmailTitle;

  /// No description provided for @loginEmailSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginEmailSignIn;

  /// No description provided for @loginEmailSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginEmailSignUp;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Use an email/password if you don\'t want to pick a Google account.'**
  String get loginEmailHint;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get loginEmailInvalid;

  /// No description provided for @loginPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get loginPasswordInvalid;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile and keep everything in sync.'**
  String get registerSubtitle;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @registerPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPassword;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get registerConfirmPassword;

  /// No description provided for @registerPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 8 characters.'**
  String get registerPasswordHelper;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get registerEmailInvalid;

  /// No description provided for @registerPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get registerPasswordMismatch;

  /// No description provided for @registerPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get registerPasswordShort;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preview of your personal info.'**
  String get profileSubtitle;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profileGenderLabel;

  /// No description provided for @profileDobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDobLabel;

  /// No description provided for @profileJobLabel.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get profileJobLabel;

  /// No description provided for @profileJobPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Designer, Engineer'**
  String get profileJobPlaceholder;

  /// No description provided for @profileGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profileGenderMale;

  /// No description provided for @profileGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profileGenderFemale;

  /// No description provided for @profileGenderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get profileGenderOther;

  /// No description provided for @profileGenderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get profileGenderPreferNotToSay;

  /// No description provided for @profileSelectDob.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get profileSelectDob;

  /// No description provided for @profileAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get profileAgeLabel;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get fieldFirstName;

  /// No description provided for @fieldLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get fieldLastName;

  /// No description provided for @fieldBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get fieldBio;

  /// No description provided for @fieldDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get fieldDay;

  /// No description provided for @fieldMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get fieldMonth;

  /// No description provided for @fieldAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get fieldAge;

  /// No description provided for @fieldYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get fieldYear;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'years old'**
  String get yearsOld;

  /// No description provided for @onboardingTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our '**
  String get onboardingTermsPrefix;

  /// No description provided for @onboardingAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the app!'**
  String get onboardingAuthTitle;

  /// No description provided for @onboardingAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue.'**
  String get onboardingAuthSubtitle;

  /// No description provided for @onboardingAuthForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get onboardingAuthForgot;

  /// No description provided for @onboardingAuthLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get onboardingAuthLogin;

  /// No description provided for @onboardingAuthDivider.
  ///
  /// In en, this message translates to:
  /// **'or continue'**
  String get onboardingAuthDivider;

  /// No description provided for @onboardingAuthFooterPrefix.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get onboardingAuthFooterPrefix;

  /// No description provided for @onboardingAuthFooterAction.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get onboardingAuthFooterAction;

  /// No description provided for @onboardingAuthSavedName.
  ///
  /// In en, this message translates to:
  /// **'Saved account'**
  String get onboardingAuthSavedName;

  /// No description provided for @onboardingAuthSavedEmail.
  ///
  /// In en, this message translates to:
  /// **'user@drugcabinet.app'**
  String get onboardingAuthSavedEmail;

  /// No description provided for @onboardingAuthGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get onboardingAuthGoogle;

  /// No description provided for @onboardingAuthError.
  ///
  /// In en, this message translates to:
  /// **'Invalid sign-in details'**
  String get onboardingAuthError;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a reset link.'**
  String get forgotPasswordDescription;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In en, this message translates to:
  /// **'Send reset email'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Reset email sent. Check your inbox.'**
  String get forgotPasswordEmailSent;

  /// No description provided for @forgotPasswordSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to send email. Please try again.'**
  String get forgotPasswordSendFailed;

  /// No description provided for @errorAuthUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get errorAuthUserNotFound;

  /// No description provided for @errorAuthInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get errorAuthInvalidPassword;

  /// No description provided for @errorAuthUserExists.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errorAuthUserExists;

  /// No description provided for @errorAuthGenericSignin.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get errorAuthGenericSignin;

  /// No description provided for @errorAuthGenericSignup.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed. Please try again.'**
  String get errorAuthGenericSignup;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get commonAllow;

  /// No description provided for @commonGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get commonGetStarted;

  /// No description provided for @settingsAvatarCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get settingsAvatarCamera;

  /// No description provided for @settingsAvatarGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get settingsAvatarGallery;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove your account permanently'**
  String get settingsDeleteAccountDesc;

  /// No description provided for @aboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet'**
  String get aboutAppTitle;

  /// No description provided for @aboutAppDesc.
  ///
  /// In en, this message translates to:
  /// **'A smart medicine management app for families. Organize your medicines, track expiry dates, set reminders, and keep your family healthy.'**
  String get aboutAppDesc;

  /// No description provided for @aboutSupportCta.
  ///
  /// In en, this message translates to:
  /// **'If you find this app useful, please consider supporting the developer to help us keep improving!'**
  String get aboutSupportCta;

  /// No description provided for @aboutBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get aboutBankTitle;

  /// No description provided for @aboutBankLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get aboutBankLabel;

  /// No description provided for @aboutAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get aboutAccountLabel;

  /// No description provided for @aboutAccountCopied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied!'**
  String get aboutAccountCopied;

  /// No description provided for @aboutQrSaved.
  ///
  /// In en, this message translates to:
  /// **'QR code saved to gallery!'**
  String get aboutQrSaved;

  /// No description provided for @aboutEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get aboutEmailLabel;

  /// No description provided for @aboutThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using Family Drug Cabinet! Your support means a lot to us.'**
  String get aboutThankYou;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'We need a few permissions to provide you with the best experience.'**
  String get permissionsDesc;

  /// No description provided for @onboardingMicrophoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone Access'**
  String get onboardingMicrophoneTitle;

  /// No description provided for @onboardingMicrophoneDesc.
  ///
  /// In en, this message translates to:
  /// **'For voice features and audio notes.'**
  String get onboardingMicrophoneDesc;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'To find nearby pharmacies when needed.'**
  String get onboardingLocationDesc;

  /// No description provided for @onboardingAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingAction;

  /// No description provided for @onboardingWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Your family\'s health companion'**
  String get onboardingWelcomeDesc;

  /// No description provided for @onboardingFeature1.
  ///
  /// In en, this message translates to:
  /// **'Track medicines & expiry dates'**
  String get onboardingFeature1;

  /// No description provided for @onboardingFeature2.
  ///
  /// In en, this message translates to:
  /// **'Set reminders for medications'**
  String get onboardingFeature2;

  /// No description provided for @onboardingFeature3.
  ///
  /// In en, this message translates to:
  /// **'Manage family health profiles'**
  String get onboardingFeature3;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get settingsLogout;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVietnamese;

  /// No description provided for @addMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Medicine'**
  String get addMedicineTitle;

  /// No description provided for @addStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get addStep1Title;

  /// No description provided for @addStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Enter medicine details'**
  String get addStep1Desc;

  /// No description provided for @addStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Inventory Details'**
  String get addStep2Title;

  /// No description provided for @addStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Stock and storage info'**
  String get addStep2Desc;

  /// No description provided for @addStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get addStep3Title;

  /// No description provided for @addStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Confirm the information'**
  String get addStep3Desc;

  /// No description provided for @addFieldName.
  ///
  /// In en, this message translates to:
  /// **'Medicine Name'**
  String get addFieldName;

  /// No description provided for @addFieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand Name'**
  String get addFieldBrand;

  /// No description provided for @addFieldForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get addFieldForm;

  /// No description provided for @addFieldStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get addFieldStrength;

  /// No description provided for @addFieldGroup.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get addFieldGroup;

  /// No description provided for @addFieldPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription Required'**
  String get addFieldPrescription;

  /// No description provided for @addFieldForChildren.
  ///
  /// In en, this message translates to:
  /// **'Suitable for Children'**
  String get addFieldForChildren;

  /// No description provided for @addFieldCabinet.
  ///
  /// In en, this message translates to:
  /// **'Storage Cabinet'**
  String get addFieldCabinet;

  /// No description provided for @addFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get addFieldQuantity;

  /// No description provided for @addFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get addFieldUnit;

  /// No description provided for @addFieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get addFieldExpiry;

  /// No description provided for @addFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Location Note'**
  String get addFieldLocation;

  /// No description provided for @addFieldLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Top shelf, left drawer'**
  String get addFieldLocationHint;

  /// No description provided for @addButtonSave.
  ///
  /// In en, this message translates to:
  /// **'Save Medicine'**
  String get addButtonSave;

  /// No description provided for @medicineDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Details'**
  String get medicineDetailTitle;

  /// No description provided for @medicineDetailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get medicineDetailQuantity;

  /// No description provided for @medicineDetailExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get medicineDetailExpiry;

  /// No description provided for @medicineDetailDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String medicineDetailDaysLeft(int days);

  /// No description provided for @medicineDetailExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get medicineDetailExpired;

  /// No description provided for @medicineDetailExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get medicineDetailExpiringSoon;

  /// No description provided for @medicineDetailTakeDose.
  ///
  /// In en, this message translates to:
  /// **'Take Dose'**
  String get medicineDetailTakeDose;

  /// No description provided for @medicineDetailAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add Stock'**
  String get medicineDetailAddStock;

  /// No description provided for @medicineDetailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get medicineDetailEdit;

  /// No description provided for @medicineDetailDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get medicineDetailDelete;

  /// No description provided for @medicineDetailDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this medicine?'**
  String get medicineDetailDeleteConfirm;

  /// No description provided for @medicineDetailDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove {name} from your cabinet.'**
  String medicineDetailDeleteMessage(String name);

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No schedules yet'**
  String get scheduleEmpty;

  /// No description provided for @scheduleMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete'**
  String get scheduleMarkComplete;

  /// No description provided for @scheduleDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this schedule?'**
  String get scheduleDeleteConfirm;

  /// No description provided for @addScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'New Schedule'**
  String get addScheduleTitle;

  /// No description provided for @addScheduleMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get addScheduleMedicine;

  /// No description provided for @addScheduleFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get addScheduleFor;

  /// No description provided for @addScheduleFamilyAll.
  ///
  /// In en, this message translates to:
  /// **'Entire Family'**
  String get addScheduleFamilyAll;

  /// No description provided for @addScheduleDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get addScheduleDosage;

  /// No description provided for @addScheduleFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get addScheduleFrequency;

  /// No description provided for @addScheduleTimes.
  ///
  /// In en, this message translates to:
  /// **'Reminder Times'**
  String get addScheduleTimes;

  /// No description provided for @addScheduleDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get addScheduleDuration;

  /// No description provided for @addScheduleStart.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get addScheduleStart;

  /// No description provided for @addScheduleEnd.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get addScheduleEnd;

  /// No description provided for @addScheduleSubtract.
  ///
  /// In en, this message translates to:
  /// **'Auto-subtract from inventory'**
  String get addScheduleSubtract;

  /// No description provided for @addScheduleSave.
  ///
  /// In en, this message translates to:
  /// **'Save Schedule'**
  String get addScheduleSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get historyEmpty;

  /// No description provided for @historyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// No description provided for @historyYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// No description provided for @historyFilterTake.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get historyFilterTake;

  /// No description provided for @historyFilterAdd.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get historyFilterAdd;

  /// No description provided for @historyFilterDispose.
  ///
  /// In en, this message translates to:
  /// **'Disposed'**
  String get historyFilterDispose;

  /// No description provided for @historyActionTake.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get historyActionTake;

  /// No description provided for @historyActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Added stock'**
  String get historyActionAdd;

  /// No description provided for @historyActionDispose.
  ///
  /// In en, this message translates to:
  /// **'Disposed'**
  String get historyActionDispose;

  /// No description provided for @historyActionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get historyActionExpired;

  /// No description provided for @drugRefSearch.
  ///
  /// In en, this message translates to:
  /// **'Search active ingredients...'**
  String get drugRefSearch;

  /// No description provided for @drugRefEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drugs found'**
  String get drugRefEmpty;

  /// No description provided for @drugRefIndications.
  ///
  /// In en, this message translates to:
  /// **'Indications'**
  String get drugRefIndications;

  /// No description provided for @drugRefSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety Information'**
  String get drugRefSafety;

  /// No description provided for @drugRefSideEffects.
  ///
  /// In en, this message translates to:
  /// **'Side Effects'**
  String get drugRefSideEffects;

  /// No description provided for @drugRefWarnings.
  ///
  /// In en, this message translates to:
  /// **'Special Warnings'**
  String get drugRefWarnings;

  /// No description provided for @drugRefDosing.
  ///
  /// In en, this message translates to:
  /// **'Dosing Guidelines'**
  String get drugRefDosing;

  /// No description provided for @drugRefMaxSingle.
  ///
  /// In en, this message translates to:
  /// **'Max Single Dose'**
  String get drugRefMaxSingle;

  /// No description provided for @drugRefMaxDaily.
  ///
  /// In en, this message translates to:
  /// **'Max Daily Dose'**
  String get drugRefMaxDaily;

  /// No description provided for @drugRefMinInterval.
  ///
  /// In en, this message translates to:
  /// **'Min Interval'**
  String get drugRefMinInterval;

  /// No description provided for @drugRefChildMax.
  ///
  /// In en, this message translates to:
  /// **'Child Max (per kg)'**
  String get drugRefChildMax;

  /// No description provided for @scannerBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scannerBarcode;

  /// No description provided for @scannerText.
  ///
  /// In en, this message translates to:
  /// **'Scan Text/Label'**
  String get scannerText;

  /// No description provided for @scannerManual.
  ///
  /// In en, this message translates to:
  /// **'Add Manually'**
  String get scannerManual;

  /// No description provided for @scannerCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Point camera at medicine barcode or label'**
  String get scannerCameraHint;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Members'**
  String get familyTitle;

  /// No description provided for @familyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get familyAdd;

  /// No description provided for @familyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No family members added yet'**
  String get familyEmpty;

  /// No description provided for @familyAge.
  ///
  /// In en, this message translates to:
  /// **'{age} years old'**
  String familyAge(int age);

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Kits'**
  String get emergencyTitle;

  /// No description provided for @emergencyAdd.
  ///
  /// In en, this message translates to:
  /// **'Create Kit'**
  String get emergencyAdd;

  /// No description provided for @emergencyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No kits yet'**
  String get emergencyEmpty;

  /// No description provided for @emergencyItems.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String emergencyItems(int count);

  /// No description provided for @scannerStartScanning.
  ///
  /// In en, this message translates to:
  /// **'Start Scanning'**
  String get scannerStartScanning;

  /// No description provided for @scannerStopScanning.
  ///
  /// In en, this message translates to:
  /// **'Stop Scanning'**
  String get scannerStopScanning;

  /// No description provided for @scannerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Camera integration coming soon'**
  String get scannerComingSoon;

  /// No description provided for @familyAddComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get familyAddComingSoon;

  /// No description provided for @familyChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get familyChild;

  /// No description provided for @familyElderly.
  ///
  /// In en, this message translates to:
  /// **'Elderly'**
  String get familyElderly;

  /// No description provided for @commonHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get commonHours;

  /// No description provided for @kitTravelName.
  ///
  /// In en, this message translates to:
  /// **'Travel Kit'**
  String get kitTravelName;

  /// No description provided for @kitPresetPainRelief.
  ///
  /// In en, this message translates to:
  /// **'Pain Relief'**
  String get kitPresetPainRelief;

  /// No description provided for @kitPresetBandages.
  ///
  /// In en, this message translates to:
  /// **'Bandages'**
  String get kitPresetBandages;

  /// No description provided for @kitPresetAntiseptic.
  ///
  /// In en, this message translates to:
  /// **'Antiseptic'**
  String get kitPresetAntiseptic;

  /// No description provided for @safetyWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Warning'**
  String get safetyWarningTitle;

  /// No description provided for @safetyWarningProceed.
  ///
  /// In en, this message translates to:
  /// **'Proceed Anyway'**
  String get safetyWarningProceed;

  /// No description provided for @safetyWarningCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get safetyWarningCancel;

  /// No description provided for @safetyExceedsSingleDose.
  ///
  /// In en, this message translates to:
  /// **'Exceeds maximum single dose ({max} mg)'**
  String safetyExceedsSingleDose(String max);

  /// No description provided for @safetyExceedsDailyDose.
  ///
  /// In en, this message translates to:
  /// **'Exceeds daily limit ({max} mg)'**
  String safetyExceedsDailyDose(String max);

  /// No description provided for @safetyIntervalTooShort.
  ///
  /// In en, this message translates to:
  /// **'Only {hours}h {mins}m since last dose'**
  String safetyIntervalTooShort(String hours, String mins);

  /// No description provided for @safetyExceedsChildDose.
  ///
  /// In en, this message translates to:
  /// **'Exceeds child limit for {weight}kg'**
  String safetyExceedsChildDose(String weight);

  /// No description provided for @safetyExceedsElderlyDose.
  ///
  /// In en, this message translates to:
  /// **'Approaching elderly limit ({max} mg/day)'**
  String safetyExceedsElderlyDose(String max);

  /// No description provided for @safetyMissingWeight.
  ///
  /// In en, this message translates to:
  /// **'Missing weight for {name}'**
  String safetyMissingWeight(String name);

  /// No description provided for @safetyNoMonograph.
  ///
  /// In en, this message translates to:
  /// **'No dosing info available for this medicine'**
  String get safetyNoMonograph;

  /// No description provided for @safetyAllergy.
  ///
  /// In en, this message translates to:
  /// **'{name} may be allergic to {ingredient}'**
  String safetyAllergy(String name, String ingredient);

  /// No description provided for @safetyPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy warning for this medicine'**
  String get safetyPregnancy;

  /// No description provided for @safetyBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'Breastfeeding warning for this medicine'**
  String get safetyBreastfeeding;

  /// No description provided for @safetyLiver.
  ///
  /// In en, this message translates to:
  /// **'{name} has liver issues - caution required'**
  String safetyLiver(String name);

  /// No description provided for @safetyKidney.
  ///
  /// In en, this message translates to:
  /// **'{name} has kidney issues - caution required'**
  String safetyKidney(String name);

  /// No description provided for @safetyChronic.
  ///
  /// In en, this message translates to:
  /// **'{name} has {condition} - check interactions'**
  String safetyChronic(String name, String condition);

  /// No description provided for @healthTwinScore.
  ///
  /// In en, this message translates to:
  /// **'{score}% Ready'**
  String healthTwinScore(int score);

  /// No description provided for @healthTwinComplete.
  ///
  /// In en, this message translates to:
  /// **'Fully stocked!'**
  String get healthTwinComplete;

  /// No description provided for @healthTwinMissingLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get healthTwinMissingLabel;

  /// No description provided for @healthTwinAlreadyHave.
  ///
  /// In en, this message translates to:
  /// **'Already have: {items}'**
  String healthTwinAlreadyHave(String items);

  /// No description provided for @monographDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get monographDosage;

  /// No description provided for @monographMaxSingle.
  ///
  /// In en, this message translates to:
  /// **'Max single dose: {dose}mg'**
  String monographMaxSingle(String dose);

  /// No description provided for @monographMaxDaily.
  ///
  /// In en, this message translates to:
  /// **'Max daily dose: {dose}mg'**
  String monographMaxDaily(String dose);

  /// No description provided for @scanCabinetScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanCabinetScan;

  /// No description provided for @permissionCameraRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get permissionCameraRequired;

  /// No description provided for @permissionStorageRequired.
  ///
  /// In en, this message translates to:
  /// **'Storage permission required'**
  String get permissionStorageRequired;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Cabinet v{version}'**
  String appVersion(String version);

  /// No description provided for @prescriptionReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Prescription'**
  String get prescriptionReviewTitle;

  /// No description provided for @prescriptionFromPrescription.
  ///
  /// In en, this message translates to:
  /// **'From prescription'**
  String get prescriptionFromPrescription;

  /// No description provided for @prescriptionSaveAll.
  ///
  /// In en, this message translates to:
  /// **'Save All'**
  String get prescriptionSaveAll;

  /// No description provided for @prescriptionInfo.
  ///
  /// In en, this message translates to:
  /// **'Prescription Info'**
  String get prescriptionInfo;

  /// No description provided for @cameraPreview.
  ///
  /// In en, this message translates to:
  /// **'Camera Preview'**
  String get cameraPreview;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @selectMedicine.
  ///
  /// In en, this message translates to:
  /// **'Select medicine'**
  String get selectMedicine;

  /// No description provided for @healthTwinOtherRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Other Recommendations'**
  String get healthTwinOtherRecommendations;

  /// No description provided for @healthTwinHighPriority.
  ///
  /// In en, this message translates to:
  /// **'HIGH PRIORITY'**
  String get healthTwinHighPriority;

  /// No description provided for @healthTwinInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get healthTwinInStock;

  /// No description provided for @healthTwinLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get healthTwinLowStock;

  /// No description provided for @healthTwinNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get healthTwinNoExpiry;

  /// No description provided for @premiumBestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get premiumBestValue;

  /// No description provided for @premiumNoAds.
  ///
  /// In en, this message translates to:
  /// **'No Ads'**
  String get premiumNoAds;

  /// No description provided for @takeDose.
  ///
  /// In en, this message translates to:
  /// **'Take Dose'**
  String get takeDose;

  /// No description provided for @addStock.
  ///
  /// In en, this message translates to:
  /// **'Add Stock'**
  String get addStock;

  /// No description provided for @alertExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get alertExpiringSoon;

  /// No description provided for @alertLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get alertLowStock;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Medicine Name'**
  String get editName;

  /// No description provided for @editBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand Name'**
  String get editBrand;

  /// No description provided for @editStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get editStrength;

  /// No description provided for @editForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get editForm;

  /// No description provided for @editGroup.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get editGroup;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get editNotes;

  /// No description provided for @editPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription Required'**
  String get editPrescription;

  /// No description provided for @editPrescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'This medicine requires a doctor\'s prescription'**
  String get editPrescriptionHint;

  /// No description provided for @editForChildren.
  ///
  /// In en, this message translates to:
  /// **'Safe for Children'**
  String get editForChildren;

  /// No description provided for @editForChildrenHint.
  ///
  /// In en, this message translates to:
  /// **'This medicine is suitable for children'**
  String get editForChildrenHint;

  /// No description provided for @editSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Medicine updated successfully'**
  String get editSaveSuccess;

  /// No description provided for @alertExpiresInDays.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} days'**
  String alertExpiresInDays(int days);

  /// No description provided for @alertExpiredDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Expired {days} days ago'**
  String alertExpiredDaysAgo(int days);

  /// No description provided for @alertRemainingQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} remaining'**
  String alertRemainingQty(String qty);

  /// No description provided for @familyAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Family Member'**
  String get familyAddTitle;

  /// No description provided for @familyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Family Member'**
  String get familyEditTitle;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get familyName;

  /// No description provided for @familyAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get familyAgeLabel;

  /// No description provided for @familyRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get familyRelationship;

  /// No description provided for @familyRelSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get familyRelSelf;

  /// No description provided for @familyRelSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get familyRelSpouse;

  /// No description provided for @familyRelChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get familyRelChild;

  /// No description provided for @familyRelParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get familyRelParent;

  /// No description provided for @familyRelSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get familyRelSibling;

  /// No description provided for @familyRelGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get familyRelGrandparent;

  /// No description provided for @familyRelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get familyRelOther;

  /// No description provided for @familyIsChild.
  ///
  /// In en, this message translates to:
  /// **'Is a child'**
  String get familyIsChild;

  /// No description provided for @familyIsChildHint.
  ///
  /// In en, this message translates to:
  /// **'Under 12 years old, needs special dosage'**
  String get familyIsChildHint;

  /// No description provided for @familyIsElderly.
  ///
  /// In en, this message translates to:
  /// **'Is elderly'**
  String get familyIsElderly;

  /// No description provided for @familyIsElderlyHint.
  ///
  /// In en, this message translates to:
  /// **'65+ years old, may need dosage adjustment'**
  String get familyIsElderlyHint;

  /// No description provided for @familyHealthInfo.
  ///
  /// In en, this message translates to:
  /// **'Health Information'**
  String get familyHealthInfo;

  /// No description provided for @familyAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get familyAllergies;

  /// No description provided for @familyAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Penicillin, Aspirin'**
  String get familyAllergiesHint;

  /// No description provided for @familyConditions.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions'**
  String get familyConditions;

  /// No description provided for @familyConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Diabetes, Hypertension'**
  String get familyConditionsHint;

  /// No description provided for @familyNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get familyNotes;

  /// No description provided for @familySave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get familySave;

  /// No description provided for @familyAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get familyAddButton;

  /// No description provided for @familyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Member?'**
  String get familyDeleteTitle;

  /// No description provided for @familyDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This cannot be undone.'**
  String familyDeleteMessage(String name);

  /// No description provided for @familyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get familyDeleteConfirm;

  /// No description provided for @kitDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Kit Details'**
  String get kitDetailTitle;

  /// No description provided for @kitNotFound.
  ///
  /// In en, this message translates to:
  /// **'Kit not found'**
  String get kitNotFound;

  /// No description provided for @kitItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get kitItems;

  /// No description provided for @kitItemNameHint.
  ///
  /// In en, this message translates to:
  /// **'Item name (e.g. Paracetamol)'**
  String get kitItemNameHint;

  /// No description provided for @kitDeleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Item?'**
  String get kitDeleteItemTitle;

  /// No description provided for @kitDeleteItemMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this kit?'**
  String kitDeleteItemMessage(String name);

  /// No description provided for @kitFullyPacked.
  ///
  /// In en, this message translates to:
  /// **'Fully Packed!'**
  String get kitFullyPacked;

  /// No description provided for @kitPackingProgress.
  ///
  /// In en, this message translates to:
  /// **'Packing Progress'**
  String get kitPackingProgress;

  /// No description provided for @kitReadyToGo.
  ///
  /// In en, this message translates to:
  /// **'Ready to go'**
  String get kitReadyToGo;

  /// No description provided for @kitItemsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} items remaining'**
  String kitItemsRemaining(int count);

  /// No description provided for @emergencySelectType.
  ///
  /// In en, this message translates to:
  /// **'Select Kit Type'**
  String get emergencySelectType;

  /// No description provided for @kitCarName.
  ///
  /// In en, this message translates to:
  /// **'Car Kit'**
  String get kitCarName;

  /// No description provided for @kitKidsName.
  ///
  /// In en, this message translates to:
  /// **'Kids Kit'**
  String get kitKidsName;

  /// No description provided for @kitElderlyName.
  ///
  /// In en, this message translates to:
  /// **'Elderly Kit'**
  String get kitElderlyName;

  /// No description provided for @kitCustomName.
  ///
  /// In en, this message translates to:
  /// **'Custom Kit'**
  String get kitCustomName;

  /// No description provided for @kitPresetFeverReducer.
  ///
  /// In en, this message translates to:
  /// **'Fever Reducer'**
  String get kitPresetFeverReducer;

  /// No description provided for @familyYearOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Year of Birth'**
  String get familyYearOfBirth;

  /// No description provided for @familyWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get familyWeight;

  /// No description provided for @familyLiverIssue.
  ///
  /// In en, this message translates to:
  /// **'Liver Issue'**
  String get familyLiverIssue;

  /// No description provided for @familyLiverIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Has liver disease or hepatic impairment'**
  String get familyLiverIssueHint;

  /// No description provided for @familyKidneyIssue.
  ///
  /// In en, this message translates to:
  /// **'Kidney Issue'**
  String get familyKidneyIssue;

  /// No description provided for @familyKidneyIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Has kidney disease or renal impairment'**
  String get familyKidneyIssueHint;

  /// No description provided for @familyPregnant.
  ///
  /// In en, this message translates to:
  /// **'Pregnant'**
  String get familyPregnant;

  /// No description provided for @familyPregnantHint.
  ///
  /// In en, this message translates to:
  /// **'Currently pregnant'**
  String get familyPregnantHint;

  /// No description provided for @familyBreastfeeding.
  ///
  /// In en, this message translates to:
  /// **'Breastfeeding'**
  String get familyBreastfeeding;

  /// No description provided for @familyBreastfeedingHint.
  ///
  /// In en, this message translates to:
  /// **'Currently breastfeeding'**
  String get familyBreastfeedingHint;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'vi': return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
