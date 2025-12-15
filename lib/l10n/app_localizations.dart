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
  /// **'Family Drug Carbinet'**
  String get appTitle;

  /// No description provided for @onboardingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Temple'**
  String get onboardingHeadline;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay mindful, track your practice, and keep your profile in sync across devices.'**
  String get onboardingDescription;

  /// No description provided for @onboardingAction.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingAction;

  /// No description provided for @onboardingSecondary.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingSecondary;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Family Drug Carbinet'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Google to keep your preferences in sync and back up your progress.'**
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

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, notifications, and privacy.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get settingsAction;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow device'**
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

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsLogout;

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

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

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

  /// No description provided for @fieldBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get fieldBio;

  /// No description provided for @onboardingResume.
  ///
  /// In en, this message translates to:
  /// **'Continue to profile'**
  String get onboardingResume;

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

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Home'**
  String get homeWelcome;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get homeTips;

  /// No description provided for @homeTipsDesc.
  ///
  /// In en, this message translates to:
  /// **'Visit temples regularly to find peace and spiritual connection.'**
  String get homeTipsDesc;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History List'**
  String get historyTitle;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Family Drug Carbinet'**
  String get onboardingWelcome;

  /// No description provided for @onboardingFeaturesHeading.
  ///
  /// In en, this message translates to:
  /// **'Key Features'**
  String get onboardingFeaturesHeading;

  /// No description provided for @onboardingFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Explore Temples'**
  String get onboardingFeature1Title;

  /// No description provided for @onboardingFeature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Discover beautiful temples nearby'**
  String get onboardingFeature1Desc;

  /// No description provided for @onboardingFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Save Favorites'**
  String get onboardingFeature2Title;

  /// No description provided for @onboardingFeature2Desc.
  ///
  /// In en, this message translates to:
  /// **'Keep track of places you love'**
  String get onboardingFeature2Desc;

  /// No description provided for @onboardingFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Share Experiences'**
  String get onboardingFeature3Title;

  /// No description provided for @onboardingFeature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Connect with other visitors'**
  String get onboardingFeature3Desc;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications to receive updates about new temples, events, and special features. You can change this anytime in Settings.'**
  String get onboardingNotificationsDesc;

  /// No description provided for @onboardingMicrophoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio Recording'**
  String get onboardingMicrophoneTitle;

  /// No description provided for @onboardingMicrophoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record audio notes and voice memos during your temple visits.'**
  String get onboardingMicrophoneDesc;

  /// No description provided for @onboardingMicrophoneButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Microphone'**
  String get onboardingMicrophoneButton;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to discover temples near you and get personalized recommendations.'**
  String get onboardingLocationDesc;

  /// No description provided for @onboardingLocationButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Location'**
  String get onboardingLocationButton;

  /// No description provided for @onboardingCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Access'**
  String get onboardingCameraTitle;

  /// No description provided for @onboardingCameraDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to capture photos and set your profile avatar.'**
  String get onboardingCameraDesc;

  /// No description provided for @onboardingCameraButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Camera'**
  String get onboardingCameraButton;

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start?'**
  String get onboardingReadyTitle;

  /// No description provided for @onboardingReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Rate the app to support development, or get started exploring temples right away!'**
  String get onboardingReadyDesc;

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
  /// **'user@temple.app'**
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
  /// **'Sync bookmarks and history on any device'**
  String get loginBulletSync;

  /// No description provided for @loginBulletPersonal.
  ///
  /// In en, this message translates to:
  /// **'Get personalized reminders and tips'**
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
  /// **'Use an email/password if you don’t want to pick a Google account.'**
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

  /// No description provided for @premiumComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Premium features will be available soon.\nBilling integration requires Google Play Console setup.'**
  String get premiumComingSoon;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get settingsShareApp;

  /// No description provided for @settingsShareAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Tell your friends about Family Drug Carbinet'**
  String get settingsShareAppDesc;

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

  /// No description provided for @premiumInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium Info'**
  String get premiumInfoLabel;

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
  /// **'Enjoy Family Drug Carbinet ad-free with all premium features!'**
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

  /// No description provided for @profileSelectDob.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get profileSelectDob;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Version info and credits'**
  String get settingsAboutDesc;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'How we protect your data'**
  String get settingsPrivacyPolicyDesc;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsOfService;

  /// No description provided for @settingsTermsOfServiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Usage conditions'**
  String get settingsTermsOfServiceDesc;

  /// No description provided for @settingsNotificationsDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled'**
  String get settingsNotificationsDisabledTitle;

  /// No description provided for @settingsNotificationsDisabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications to receive updates about temples, events and tips'**
  String get settingsNotificationsDisabledDesc;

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

  /// No description provided for @profileGenderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get profileGenderPreferNotToSay;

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

  /// No description provided for @profileAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get profileAgeLabel;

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

  /// No description provided for @aboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Carbinet - Your Spiritual Guide'**
  String get aboutAppTitle;

  /// No description provided for @aboutAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Family Drug Carbinet helps you discover, explore, and connect with temples. We hope to bring peace and spiritual value to your daily life.'**
  String get aboutAppDesc;

  /// No description provided for @aboutSupportCta.
  ///
  /// In en, this message translates to:
  /// **'If you find this app useful, please support the development team by upgrading to Premium or making a donation!'**
  String get aboutSupportCta;

  /// No description provided for @aboutQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Donation QR Code'**
  String get aboutQrTitle;

  /// No description provided for @aboutQrScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to donate'**
  String get aboutQrScan;

  /// No description provided for @aboutBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer Info'**
  String get aboutBankTitle;

  /// No description provided for @aboutBankLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank:'**
  String get aboutBankLabel;

  /// No description provided for @aboutAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account:'**
  String get aboutAccountLabel;

  /// No description provided for @aboutEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get aboutEmailLabel;

  /// No description provided for @aboutThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting the development of this app!'**
  String get aboutThankYou;

  /// No description provided for @aboutQrSaved.
  ///
  /// In en, this message translates to:
  /// **'QR code saved to gallery'**
  String get aboutQrSaved;

  /// No description provided for @aboutAccountCopied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied'**
  String get aboutAccountCopied;

  /// No description provided for @onboardingWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Discover and explore sacred temples around you'**
  String get onboardingWelcomeDesc;

  /// No description provided for @onboardingFeature1.
  ///
  /// In en, this message translates to:
  /// **'Explore temples near you'**
  String get onboardingFeature1;

  /// No description provided for @onboardingFeature2.
  ///
  /// In en, this message translates to:
  /// **'Save your favorite places'**
  String get onboardingFeature2;

  /// No description provided for @onboardingFeature3.
  ///
  /// In en, this message translates to:
  /// **'Connect with spiritual community'**
  String get onboardingFeature3;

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

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Grant permissions for the best experience'**
  String get permissionsDesc;

  /// No description provided for @permissionStorage.
  ///
  /// In en, this message translates to:
  /// **'Photos & Storage'**
  String get permissionStorage;

  /// No description provided for @permissionStorageDesc.
  ///
  /// In en, this message translates to:
  /// **'Save and access images'**
  String get permissionStorageDesc;

  /// No description provided for @permissionMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permissionMicrophone;

  /// No description provided for @permissionMicrophoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Record audio notes'**
  String get permissionMicrophoneDesc;

  /// No description provided for @permissionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permissionLocation;

  /// No description provided for @permissionLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Find temples near you'**
  String get permissionLocationDesc;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Family Drug Carbinet?'**
  String get rateTitle;

  /// No description provided for @rateDesc.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps us improve and reach more people'**
  String get rateDesc;

  /// No description provided for @rateNow.
  ///
  /// In en, this message translates to:
  /// **'Rate 5 Stars'**
  String get rateNow;

  /// No description provided for @rateSupport.
  ///
  /// In en, this message translates to:
  /// **'Your support means everything to us!'**
  String get rateSupport;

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
