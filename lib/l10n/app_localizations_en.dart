// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Family Drug Cabinet';

  @override
  String get rateApp => 'Rate App';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get navHome => 'Home';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get navScan => 'Scan';

  @override
  String get scanModeMedicine => 'Medicine';

  @override
  String get scanModePrescription => 'Prescription';

  @override
  String get scanPrescriptionParsed => 'Prescription details detected';

  @override
  String get scanPrescriptionPatient => 'Patient';

  @override
  String get scanPrescriptionDoctor => 'Doctor';

  @override
  String get scanPrescriptionDate => 'Prescription Date';

  @override
  String get scanManufacturer => 'Manufacturer';

  @override
  String get scanIngredient => 'Active Ingredient';

  @override
  String get historyTitle => 'History List';

  @override
  String get onboardingWelcome => 'Welcome to\\nFamily Drug Cabinet';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingAppName => 'Family Drug Cabinet';

  @override
  String get onboardingDescription => 'Organize your family\'s medicines, track stock, and keep important health info together in one place.';

  @override
  String get onboardingFeaturesTitle => 'Key Features';

  @override
  String get onboardingFeature1Title => 'Organize Medicines';

  @override
  String get onboardingFeature1Desc => 'Sort pills, syrups, and supplies by family member';

  @override
  String get onboardingFeature2Title => 'Stock Reminders';

  @override
  String get onboardingFeature2Desc => 'Get alerts before essentials run out';

  @override
  String get onboardingFeature3Title => 'Share Notes';

  @override
  String get onboardingFeature3Desc => 'Share treatment notes with your family';

  @override
  String get onboardingNotificationsTitle => 'Notifications';

  @override
  String get onboardingNotificationsDesc => 'Allow notifications to get refill reminders and health tips. You can change this anytime in Settings.';

  @override
  String get onboardingNotificationsDefault => 'Notifications are enabled by default on this Android version.';

  @override
  String get onboardingReadyTitle => 'Ready to Start?';

  @override
  String get onboardingReadyDesc => 'Rate the app to support development, or start organizing your cabinet right away!';

  @override
  String get disclaimerMedicalTitle => 'Medical Safety Notice';

  @override
  String get onboardingDisclaimerTitle => 'Important Information';

  @override
  String get onboardingDisclaimerText => 'This app helps manage medication information and reminders ONLY. It is NOT a medical device and does NOT provide diagnosis, treatment, or medical advice. Always read medication labels and consult a doctor or pharmacist before using any medication, especially for children, pregnant women, or those with liver/kidney conditions.';

  @override
  String get onboardingDisclaimerCheckbox => 'I have read and understand the safety notice';

  @override
  String get onboardingConsentTitle => 'Health Data & Privacy';

  @override
  String get onboardingConsentText => 'To provide medication tracking, reminders, and safety alerts, you may enter sensitive health data (allergies, conditions, medication history). This data is stored LOCALLY on your device only and is NOT shared with third parties.';

  @override
  String get onboardingTermsCheckbox => 'I agree to the Terms of Service';

  @override
  String get onboardingHealthConsentCheckbox => 'I consent to the app processing my health data as described in the Privacy Policy';

  @override
  String onboardingLegalAgreement(Object privacyPolicy, Object termsOfService) {
    return 'By continuing, you agree to our $privacyPolicy and $termsOfService';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get permissionsGranted => 'Notifications enabled! You\'ll receive medication reminders.';

  @override
  String get permissionsOptional => 'Notifications are optional. You can enable them later in Settings.';

  @override
  String get permissionsEnable => 'Enable';

  @override
  String get permissionsSkip => 'Skip';

  @override
  String get commonContinue => 'Continue';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get settingsDataManagement => 'Data Management';

  @override
  String get settingsDeleteData => 'Delete All Data';

  @override
  String get settingsDeleteDataDesc => 'Permanently delete all medications, history, and settings';

  @override
  String get settingsDeleteDataTitle => 'Delete All Data?';

  @override
  String get settingsDeleteDataMessage => 'This will permanently delete all your medications, history, schedules, and settings. This action cannot be undone.';

  @override
  String get settingsDeleteDataConfirm => 'Delete Everything';

  @override
  String get settingsResetConsent => 'Reset Consent';

  @override
  String get settingsResetConsentDesc => 'Return to consent screen and start fresh';

  @override
  String get settingsResetConsentTitle => 'Reset Consent?';

  @override
  String get settingsResetConsentMessage => 'This will return you to the consent screen. Your data will be kept but you\'ll need to agree to terms again.';

  @override
  String get settingsResetConsentConfirm => 'Reset';

  @override
  String get settingsNotificationsEnabled => 'Enabled';

  @override
  String get settingsNotificationsDisabled => 'Disabled';

  @override
  String get settingsNotificationsWarning => 'Medication reminders are disabled. You may miss important doses.';

  @override
  String get settingsEnable => 'Enable';

  @override
  String get settingsPremium => 'Premium';

  @override
  String get settingsPremiumDesc => 'Remove ads and unlock features';

  @override
  String get settingsPremiumActive => 'Premium Active';

  @override
  String get settingsPremiumActiveDesc => 'Thank you for your support!';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationExpiringSoon => 'Expiring soon';

  @override
  String get notificationLowStock => 'Low stock';

  @override
  String get notificationScheduledDose => 'Scheduled dose';

  @override
  String get notificationInteraction => 'Drug interaction';

  @override
  String get premiumThankYou => 'Thank You!';

  @override
  String get premiumUnlocked => 'You\'ve unlocked Lifetime Premium';

  @override
  String get premiumEnjoy => 'Enjoy Family Drug Cabinet ad-free with all premium features!';

  @override
  String get premiumUnlock => 'Unlock Premium';

  @override
  String get premiumLifetime => 'Lifetime Premium';

  @override
  String get premiumOneTime => 'One-time payment, use forever';

  @override
  String get premiumBuyNow => 'Buy Now';

  @override
  String get premiumRestore => 'Restore Purchases';

  @override
  String get benefitNoAdsTitle => 'No Ads';

  @override
  String get benefitNoAdsDesc => 'Smooth experience without interruptions';

  @override
  String get benefitUnlimitedTitle => 'Unlimited Access';

  @override
  String get benefitUnlimitedDesc => 'Access all features without limits';

  @override
  String get benefitPriorityTitle => 'Priority Features';

  @override
  String get benefitPriorityDesc => 'Get new features first';

  @override
  String get benefitSupportTitle => 'Support Developer';

  @override
  String get benefitSupportDesc => 'Help us improve the app';

  @override
  String get chipNoAds => 'No Ads';

  @override
  String get chipUnlimited => 'Unlimited';

  @override
  String get chipFast => 'Fast';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsDesc => 'Enable app notifications';

  @override
  String get settingsNotificationsDisabledTitle => 'Notifications Disabled';

  @override
  String get settingsNotificationsDisabledDesc => 'You won\'t receive important updates and reminders.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDesc => 'Select app language';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsFamilyMembers => 'Family Members';

  @override
  String get settingsFamilyMembersDesc => 'Manage health profiles';

  @override
  String get settingsEmergencyKits => 'Emergency Kits';

  @override
  String get settingsEmergencyKitsDesc => 'Travel, car, baby kits';

  @override
  String get settingsGoPremium => 'Go Premium';

  @override
  String get settingsGoPremiumDesc => 'Remove ads and unlock all features';

  @override
  String get settingsRateApp => 'Rate App';

  @override
  String get settingsRateAppDesc => 'Leave a review on Google Play';

  @override
  String get settingsShareApp => 'Share App';

  @override
  String get settingsShareAppDesc => 'Tell your friends about Family Drug Cabinet';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutDesc => 'App information and version';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicyDesc => 'How we handle your data';

  @override
  String get settingsTermsOfService => 'Terms of Service';

  @override
  String get settingsTermsOfServiceDesc => 'Terms and conditions';

  @override
  String get footerCopyright => '© 2025 Family Drug Cabinet';

  @override
  String get footerRights => 'All rights reserved.';

  @override
  String footerVersion(String version, int build) {
    return 'Version $version ($build)';
  }

  @override
  String get shareSubject => 'Family Drug Cabinet – Your Family\'s Health';

  @override
  String shareText(String packageId) {
    return 'Check out Family Drug Cabinet – Your Family\'s Health!\\n\\nhttps://play.google.com/store/apps/details?id=$packageId';
  }

  @override
  String get shareVia => 'Share via';

  @override
  String get medicalDisclaimerTitle => 'Medical Disclaimer';

  @override
  String get medicalDisclaimer => 'Information in this app is for reference only. It does not replace diagnosis or treatment by a doctor or pharmacist. Always consult a healthcare professional before using medication.';

  @override
  String get disclaimerSource => 'Pharmaceutical data referenced from DrugBank, FDA, MIMS Vietnam.';

  @override
  String get privacyPolicyUrl => 'https://superkentbui-web.github.io/drugcarbinet_privacy/privacy_policy_en.html';

  @override
  String get termsOfServiceUrl => 'https://superkentbui-web.github.io/drugcarbinet_privacy/terms_of_use_en.html';

  @override
  String get drugInteractionWarning => 'Drug Interaction Warning';

  @override
  String get interactionHigh => 'High severity - Avoid combination';

  @override
  String get interactionModerate => 'Use with caution - Monitor';

  @override
  String get interactionLow => 'Minor interaction';

  @override
  String get homeTitle => 'Family Medicine Cabinet';

  @override
  String get homeSearch => 'Search medicine';

  @override
  String get homeAlerts => 'Alerts';

  @override
  String get homeFabHealthTwin => 'Health Twin';

  @override
  String get homeFabScanCabinet => 'Scan cabinet';

  @override
  String get homeFabAddManual => 'Add manually';

  @override
  String get homeFabClose => 'Close';

  @override
  String get homeFabAddMedicine => 'Add medicine';

  @override
  String get homeFilterAll => 'All';

  @override
  String get homeFilterExpiringSoon => '⚠ Expiring soon';

  @override
  String get homeFilterAdults => 'Adults';

  @override
  String get homeFilterChildren => 'Children';

  @override
  String get homeFilterOtc => 'OTC';

  @override
  String get homeFilterPrescription => 'Prescription';

  @override
  String get homeCabinetAll => '🏠 All cabinets';

  @override
  String get homeEmptyCabinet => 'Your cabinet is empty.\\nStart by adding your first medicine!';

  @override
  String get homeEmptyFilter => 'No matching medicine groups found.';

  @override
  String get homeAddFirstMedicine => 'Add first medicine';

  @override
  String get detailBack => 'Back';

  @override
  String get detailEdit => 'Edit';

  @override
  String get detailNotFound => 'Medicine not found';

  @override
  String get detailInventory => 'Inventory';

  @override
  String get detailTakeDose => 'Take dose';

  @override
  String get detailAddStock => 'Add';

  @override
  String get detailDrugInfo => 'Drug Information';

  @override
  String get detailViewMonograph => 'View drug monograph';

  @override
  String get detailFamilyWarnings => 'Family Warnings';

  @override
  String get detailDrugInteractions => 'Potential Drug Interactions';

  @override
  String detailInteractionWith(String medicine) {
    return 'Interaction with: $medicine';
  }

  @override
  String get detailSafetyNotes => 'Safety Notes';

  @override
  String get detailNotes => 'Notes';

  @override
  String get detailQuantity => 'Quantity';

  @override
  String get detailExpiryDate => 'Expiry date';

  @override
  String get detailActiveIngredient => 'Active ingredient';

  @override
  String get detailTherapeuticClass => 'Therapeutic class';

  @override
  String get detailIndications => 'Indications';

  @override
  String get detailSideEffects => 'Side effects';

  @override
  String get detailTagPrescription => 'Prescription';

  @override
  String get detailTagChildren => 'Children';

  @override
  String dialogTakeTitle(String medicine) {
    return 'Take $medicine';
  }

  @override
  String dialogCurrentQuantity(int qty, String unit) {
    return 'Current quantity: $qty $unit';
  }

  @override
  String get dialogUser => 'User';

  @override
  String get dialogGuest => 'Guest (No profile saved)';

  @override
  String dialogDoseAmount(String unit) {
    return 'Dose amount ($unit)';
  }

  @override
  String get dialogNotesOptional => 'Notes (optional)';

  @override
  String get dialogNotesPlaceholder => 'E.g., After meal…';

  @override
  String get dialogUnsafe => 'Unsafe';

  @override
  String get dialogConfirm => 'Confirm';

  @override
  String dialogAddTitle(String medicine) {
    return 'Add $medicine';
  }

  @override
  String dialogAddAmount(String unit) {
    return 'Amount to add ($unit)';
  }

  @override
  String get dialogAddPlaceholder => 'Enter quantity';

  @override
  String get dialogAddConfirm => 'Add';

  @override
  String get addStepGroup => 'Select medicine group';

  @override
  String get addStepMonograph => 'Select active ingredient';

  @override
  String get addStepInfo => 'Medicine information';

  @override
  String get addStepInventory => 'Inventory information';

  @override
  String get addBack => 'Back';

  @override
  String get addScan => 'Scan medicine';

  @override
  String addStepIndicator(int step) {
    return 'Step $step/3';
  }

  @override
  String get addSave => 'Save medicine';

  @override
  String get addContinue => 'Continue';

  @override
  String get addDuplicateTitle => 'Duplicate active ingredient';

  @override
  String get addDuplicateMessage => 'Your cabinet already has medicine with the same active ingredient:';

  @override
  String get addDuplicateConfirmQuestion => 'Do you still want to add this medicine?';

  @override
  String get addDuplicateContinue => 'Continue adding';

  @override
  String get addDuplicateChooseOther => 'Choose another';

  @override
  String get addSearchIngredient => 'Search active ingredient…';

  @override
  String get addManualEntry => 'Manual entry';

  @override
  String get addManualEntryDesc => 'Not selecting from drug reference';

  @override
  String get addScanBox => '📷 Scan medicine box';

  @override
  String get addNameLabel => 'Medicine name *';

  @override
  String get addBrandLabel => 'Brand name';

  @override
  String get addFormLabel => 'Dosage form *';

  @override
  String get addStrengthLabel => 'Strength (e.g., 500mg)';

  @override
  String get addPrescription => 'Prescription medicine';

  @override
  String get addForChildren => 'For children';

  @override
  String get addNotes => 'Notes';

  @override
  String get addCabinetLabel => 'Cabinet *';

  @override
  String get addQuantityLabel => 'Quantity *';

  @override
  String get addUnitLabel => 'Unit';

  @override
  String get addExpiryLabel => 'Expiry date';

  @override
  String get addSelectDate => 'Select date';

  @override
  String get addLocationLabel => 'Location (e.g., Top shelf, Left drawer)';

  @override
  String get addOwnerLabel => 'Medicine for whom? (optional)';

  @override
  String get addOwnerFamily => 'Family';

  @override
  String get dialogOk => 'OK';

  @override
  String get editTitle => 'Edit Medicine';

  @override
  String get editBack => 'Back';

  @override
  String get editDelete => 'Delete';

  @override
  String get editNotFound => 'Medicine not found';

  @override
  String get editMedicineName => 'Medicine name';

  @override
  String get editQuantity => 'Quantity';

  @override
  String get editExpiry => 'Expiry date';

  @override
  String get editLocation => 'Storage location';

  @override
  String get editLocationPlaceholder => 'Example: Top cabinet shelf';

  @override
  String get editSave => 'Save Changes';

  @override
  String get editDeleteTitle => 'Delete Medicine?';

  @override
  String editDeleteMessage(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone.';
  }

  @override
  String get editDeleteConfirm => 'Delete';

  @override
  String get scheduleTitle => 'Medication Schedules';

  @override
  String get scheduleAdd => 'Add Schedule';

  @override
  String get scheduleEmptyTitle => 'No medication schedules';

  @override
  String get scheduleEmptyDesc => 'Create a schedule to receive medication reminders on time';

  @override
  String get scheduleCreateFirst => 'Create first schedule';

  @override
  String scheduleActive(int count) {
    return 'Active ($count)';
  }

  @override
  String scheduleCompleted(int count) {
    return 'Completed ($count)';
  }

  @override
  String scheduleFor(String member) {
    return 'For: $member';
  }

  @override
  String scheduleTimesDay(int times) {
    return '$times time(s)/day';
  }

  @override
  String scheduleDayProgress(int current, int total) {
    return 'Day $current/$total';
  }

  @override
  String get scheduleMarkTaken => 'Mark as taken';

  @override
  String get scheduleStatusActive => 'Active';

  @override
  String get scheduleStatusPaused => 'Paused';

  @override
  String get scheduleStatusCompleted => 'Completed';

  @override
  String get scheduleStatusCancelled => 'Cancelled';

  @override
  String get historyExpiringSoon => 'Expiring soon';

  @override
  String get historyTopUsed => 'Frequently used';

  @override
  String get historyRecentActions => 'Recent activity';

  @override
  String get historyExpired => 'Expired';

  @override
  String get historyDaysLeft1 => '1 day left';

  @override
  String historyDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String historyExpiryDate(String date) {
    return 'Exp: $date';
  }

  @override
  String historyUsedTimes(int times) {
    return 'Used $times times';
  }

  @override
  String get historyEmptyTitle => 'No data yet';

  @override
  String get historyEmptyDesc => 'Start adding and using medicines to see statistics';

  @override
  String get memberTitle => 'Family members';

  @override
  String get memberAdd => 'Add member';

  @override
  String get memberEmpty => 'No members yet.\\nAdd members to manage medicines more effectively.';

  @override
  String memberBornYear(int year) {
    return 'Born $year';
  }

  @override
  String memberWeight(double weight) {
    return '${weight}kg';
  }

  @override
  String get memberDelete => 'Delete';

  @override
  String get memberAddTitle => 'Add member';

  @override
  String get memberEditTitle => 'Edit information';

  @override
  String get memberName => 'Member name (*)';

  @override
  String get memberBirthYear => 'Year of birth';

  @override
  String get memberWeightKg => 'Weight (kg)';

  @override
  String get memberAllergies => 'Drug allergies';

  @override
  String get memberAllergiesHint => 'Example: Penicillin, Aspirin…';

  @override
  String get memberConditions => 'Chronic conditions';

  @override
  String get memberConditionsHint => 'Example: Hypertension, Gastric…';

  @override
  String get memberNotes => 'Other notes';

  @override
  String get memberPregnant => 'Currently pregnant';

  @override
  String get memberBreastfeeding => 'Currently breastfeeding';

  @override
  String get memberSave => 'Save';

  @override
  String get healthTwinTitle => 'Cabinet Health';

  @override
  String get healthTwinBack => 'Back';

  @override
  String get healthTwinUrgent => 'Urgent - Need to Buy';

  @override
  String get healthTwinOther => 'Other Recommendations';

  @override
  String get healthTwinEmpty => 'Add family members to get personalized recommendations';

  @override
  String get healthTwinScoreTitle => 'Family Health Score';

  @override
  String get healthTwinFulfilled => 'Have';

  @override
  String get healthTwinPartial => 'Partial';

  @override
  String healthTwinMissing(int count) {
    return '$count missing';
  }

  @override
  String get healthTwinPriorityHigh => 'HIGH PRIORITY';

  @override
  String get healthTwinPriorityMedium => 'MEDIUM';

  @override
  String get healthTwinPriorityLow => 'LOW';

  @override
  String get healthTwinStatusFulfilled => 'In Stock';

  @override
  String get healthTwinStatusPartial => 'Low Stock';

  @override
  String get healthTwinStatusMissing => 'Missing';

  @override
  String get healthTwinNeedBuy => 'Need to buy:';

  @override
  String get groupTitleDefault => 'Medicine group';

  @override
  String get groupBack => 'Back';

  @override
  String get groupSort => 'Sort';

  @override
  String get groupAdd => 'Add medicine';

  @override
  String get groupSortExpiryAsc => 'Expiry (Soonest first)';

  @override
  String get groupSortExpiryDesc => 'Expiry (Latest first)';

  @override
  String get groupSortNameAsc => 'Name (A-Z)';

  @override
  String get groupSortNameDesc => 'Name (Z-A)';

  @override
  String get groupSortQtyAsc => 'Quantity (Low-High)';

  @override
  String get groupSortQtyDesc => 'Quantity (High-Low)';

  @override
  String get groupEmptyTitle => 'No medicines in group';

  @override
  String groupEmptyDesc(String group) {
    return 'Add medicine to \"$group\" to start managing';
  }

  @override
  String get groupAddFirst => 'Add first medicine';

  @override
  String get groupStatsTotal => 'Total';

  @override
  String get groupStatsExpiring => 'Expiring soon';

  @override
  String get groupStatsExpired => 'Expired';

  @override
  String get addScheduleStepMedicine => 'Select medicine';

  @override
  String get addScheduleStepDosage => 'Dosage & frequency';

  @override
  String get addScheduleStepDuration => 'Duration';

  @override
  String get addScheduleBack => 'Back';

  @override
  String addScheduleStepIndicator(int step) {
    return 'Step $step/3';
  }

  @override
  String get addScheduleNoMedicine => 'No medicine in cabinet';

  @override
  String get addScheduleAddFirst => 'Add medicine to cabinet before creating schedule';

  @override
  String addScheduleRemaining(String name, int qty, String unit) {
    return '$name • $qty $unit left';
  }

  @override
  String get addScheduleDosageLabel => 'Dose per time';

  @override
  String get addScheduleQuantity => 'Quantity';

  @override
  String get addScheduleUnit => 'Unit';

  @override
  String get addScheduleTimesDay => 'Times per day';

  @override
  String get addScheduleReminderTimes => 'Reminder times';

  @override
  String addScheduleTimeN(int n) {
    return 'Time $n';
  }

  @override
  String get addScheduleMember => 'For whom?';

  @override
  String get addScheduleFamily => 'Family';

  @override
  String get addScheduleDurationLabel => 'Medication duration';

  @override
  String get addScheduleOngoing => 'Ongoing';

  @override
  String get addScheduleLimited => 'Limited time';

  @override
  String get addScheduleDaysCount => 'Number of days';

  @override
  String addScheduleNDays(int n) {
    return '$n days';
  }

  @override
  String get addScheduleDaysInput => 'Or enter days';

  @override
  String get addScheduleSubtractTitle => 'Auto subtract from cabinet';

  @override
  String get addScheduleSubtractDesc => 'When marked as taken, medicine quantity will auto decrease';

  @override
  String get addScheduleNotes => 'Notes (optional)';

  @override
  String get addScheduleCreate => 'Create medication schedule';

  @override
  String get addScheduleContinue => 'Continue';

  @override
  String get drugRefTitle => 'Drug Reference';

  @override
  String get drugRefBack => 'Back';

  @override
  String get drugRefSearchHint => 'Search ingredients, indications…';

  @override
  String get drugRefClear => 'Clear';

  @override
  String drugRefCount(int count) {
    return '$count active ingredients';
  }

  @override
  String get drugRefNoResults => 'No results found';

  @override
  String get kitTitle => '🎒 Emergency Kits';

  @override
  String get kitBack => 'Back';

  @override
  String get kitAddNew => 'Create new kit';

  @override
  String get kitEmptyTitle => 'No emergency kits yet';

  @override
  String get kitEmptyDesc => 'Create kits for travel, car, kids…';

  @override
  String kitCreated(String date) {
    return 'Created: $date';
  }

  @override
  String kitChecked(String date) {
    return 'Checked: $date';
  }

  @override
  String get kitDelete => 'Delete kit';

  @override
  String get kitAddItem => 'Add Item';

  @override
  String get kitProgress => 'Preparation progress';

  @override
  String get kitMarkChecked => 'Mark as checked';

  @override
  String get kitEmptyItems => 'No items in this kit';

  @override
  String get kitCreateTitle => 'Create emergency kit';

  @override
  String get kitSelectType => 'Select kit type:';

  @override
  String get kitName => 'Kit name';

  @override
  String get kitCreate => 'Create';

  @override
  String get kitAddItemTitle => 'Add item';

  @override
  String get kitItemName => 'Medicine/item name';

  @override
  String get kitAdd => 'Add';

  @override
  String get kitDeleteTitle => 'Delete Kit?';

  @override
  String kitDeleteMessage(String name) {
    return 'Are you sure you want to delete $name? All items will be removed.';
  }

  @override
  String get kitDeleteConfirm => 'Delete';

  @override
  String get kitSync => 'Sync with cabinet';

  @override
  String kitSyncSuccess(int count) {
    return 'Matched $count items with cabinet inventory';
  }

  @override
  String get scanCabinetTitle => 'Cabinet Scan';

  @override
  String get scanCabinetBack => 'Back';

  @override
  String get scanCabinetPermission => 'Camera permission is required to scan';

  @override
  String get scanCabinetGrant => 'Grant Permission';

  @override
  String get scanCabinetScanning => 'Scanning for medicines...';

  @override
  String scanCabinetDetected(int count) {
    return 'Detected ($count)';
  }

  @override
  String get scanCabinetRescan => 'Rescan';

  @override
  String get scanCabinetNoResults => 'No medicines detected';

  @override
  String get scanCabinetAdd => 'Add Selected';

  @override
  String get scannerTitle => 'Scan Medicine';

  @override
  String get scannerBack => 'Back';

  @override
  String get scannerPermission => 'Camera permission required';

  @override
  String get scannerPermissionDesc => 'Please allow the app to access the camera to scan medicine boxes';

  @override
  String get scannerGrant => 'Grant permission';

  @override
  String get scannerHintBarcode => 'Position barcode in frame';

  @override
  String get scannerHintText => 'Position medicine name in frame';

  @override
  String get scannerModeText => '📝 Scan text';

  @override
  String get scannerModeBarcode => '📊 Barcode';

  @override
  String get scannerResult => 'Scan result';

  @override
  String scannerBarcodeFound(String code) {
    return 'Barcode: $code';
  }

  @override
  String scannerName(String name) {
    return 'Name: $name';
  }

  @override
  String scannerStrength(String strength) {
    return 'Strength: $strength';
  }

  @override
  String scannerForm(String form) {
    return 'Form: $form';
  }

  @override
  String get scannerRescan => 'Rescan';

  @override
  String get scannerUse => 'Use';

  @override
  String get monographDefaultTitle => 'Drug Information';

  @override
  String get monographBack => 'Back';

  @override
  String get monographNotFound => 'Drug information not found';

  @override
  String get monographIndications => 'Indications';

  @override
  String get monographSafety => 'Safety Notes';

  @override
  String get monographSideEffects => 'Side Effects';

  @override
  String get monographWarnings => 'Warnings';

  @override
  String get monographDisclaimer => 'This information is for reference only. Always consult a healthcare professional.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBack => 'Back';

  @override
  String get aboutAppName => 'Family Drug Cabinet';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescriptionTitle => 'Description';

  @override
  String get aboutDescription => 'App to manage family medicine cabinet helps you:\\n• Manage medicines and track expiry dates\\n• Remind to take medicine on time\\n• Look up safe drug information\\n• Create emergency travel kits';

  @override
  String get aboutDisclaimerTitle => 'Disclaimer';

  @override
  String get aboutDisclaimer => 'Information in this app is for reference only. Does not replace diagnosis or treatment by a doctor or pharmacist. Always consult a healthcare professional before using medication.';

  @override
  String get aboutDataSource => 'Reference data sources: DrugBank, FDA, MIMS Vietnam.';

  @override
  String get aboutFeaturesTitle => 'Key features';

  @override
  String get aboutFeatureCabinet => 'Cabinet management';

  @override
  String get aboutFeatureCabinetDesc => 'Track quantity, expiry dates';

  @override
  String get aboutFeatureReminder => 'Smart reminders';

  @override
  String get aboutFeatureReminderDesc => 'Set medication schedules';

  @override
  String get aboutFeatureReference => 'Drug reference';

  @override
  String get aboutFeatureReferenceDesc => 'Look up drug information';

  @override
  String get aboutFeatureKit => 'Emergency kit';

  @override
  String get aboutFeatureKitDesc => 'Prepare travel medicines';

  @override
  String get aboutDeveloper => 'Developed by';

  @override
  String get aboutCopyright => '© 2024 SuperKent. All rights reserved.';

  @override
  String interactionWith(String medicine) {
    return 'Interacts with: $medicine';
  }

  @override
  String get addMedicine => 'Add medicine';

  @override
  String alreadyHave(String name) {
    return 'Already have: $name';
  }

  @override
  String cabinetMedicinesCount(int count) {
    return '$count medicines';
  }

  @override
  String cabinetExpiringSoon(int count) {
    return '$count expiring soon';
  }

  @override
  String cabinetExpired(int count) {
    return '$count expired';
  }

  @override
  String get cabinetViewDetail => 'View detail';

  @override
  String get cabinetCollapse => 'Collapse';

  @override
  String get cabinetExpand => 'Expand';

  @override
  String get cabinetAdd => 'Add';

  @override
  String cabinetActiveIngredient(String ingredient) {
    return 'Active ingredient: $ingredient';
  }

  @override
  String get searchTitle => 'Search medicine';

  @override
  String get searchClose => 'Close';

  @override
  String get searchPlaceholder => 'Enter medicine name or active ingredient…';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchHint => 'Enter keyword to search';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get historyFilterWeek => '7 days';

  @override
  String get historyFilterMonth => '30 days';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyActionTookDose => 'Took dose';

  @override
  String get historyActionAddedStock => 'Added stock';

  @override
  String get historyActionRemovedExpired => 'Removed expired';

  @override
  String get historyActionEditedInfo => 'Adjusted';

  @override
  String get groupPainFever => 'Pain Relief – Fever';

  @override
  String get groupBloodPressure => 'Blood Pressure';

  @override
  String get groupDigestive => 'Digestive – Stomach';

  @override
  String get groupAllergy => 'Allergy';

  @override
  String get groupAntibiotic => 'Antibiotics';

  @override
  String get groupRespiratory => 'Cough – Respiratory';

  @override
  String get groupVitamins => 'Vitamins – Minerals';

  @override
  String get groupEmergency => 'Home Emergency';

  @override
  String get groupDermatology => 'Dermatology – Skin';

  @override
  String get groupKids => 'Children\'s Medicine';

  @override
  String get btnSaveMedicine => 'Save Medicine';

  @override
  String get btnContinue => 'Continue';

  @override
  String get cabinetMainHouse => 'Main House';

  @override
  String get cabinetFamilyCabinet => 'Family Medicine Cabinet';

  @override
  String get searchUnifiedPlaceholder => 'Search medicines, drugs...';

  @override
  String get searchUnifiedHint => 'Type to search your cabinet and drug reference';

  @override
  String searchInCabinet(int count) {
    return 'In Cabinet ($count)';
  }

  @override
  String get searchFromReference => 'From Drug Reference';

  @override
  String get kitTypeTravelTitle => 'Travel Kit';

  @override
  String get kitTypeTravelDesc => 'Basic medicines for trips';

  @override
  String get kitTypeCarTitle => 'Car Kit';

  @override
  String get kitTypeCarDesc => 'First aid in vehicle';

  @override
  String get kitTypeKidsTitle => 'Kids Kit';

  @override
  String get kitTypeKidsDesc => 'Medicines for children';

  @override
  String get kitTypeElderlyTitle => 'Elderly Kit';

  @override
  String get kitTypeElderlyDesc => 'Medicines for seniors';

  @override
  String get kitTypeCustomTitle => 'Custom Kit';

  @override
  String get kitTypeCustomDesc => 'Create your own list';

  @override
  String warningAllergy(String member, String ingredient) {
    return '⚠️ $member may be allergic to $ingredient';
  }

  @override
  String get warningPregnancy => '⚠️ This medicine requires caution during pregnancy';

  @override
  String get warningBreastfeeding => '⚠️ This medicine requires caution while breastfeeding';

  @override
  String warningLiver(String member) {
    return '⚠️ $member has liver issues - use with caution';
  }

  @override
  String warningKidney(String member) {
    return '⚠️ $member has kidney issues - use with caution';
  }

  @override
  String warningChronicCondition(String member, String condition) {
    return '⚠️ Note: $member has underlying condition \"$condition\"';
  }

  @override
  String get severityHigh => 'High severity - Avoid combination';

  @override
  String get severityModerate => 'Use with caution - Monitor';

  @override
  String get severityLow => 'Minor interaction';

  @override
  String get conditionEveryone => 'Whole family';

  @override
  String get conditionChildUnder6 => 'Has child under 6 years';

  @override
  String get conditionChildUnder12 => 'Has child under 12 years';

  @override
  String get conditionElderlyOver60 => 'Has elderly member (>60)';

  @override
  String get conditionPregnant => 'Has pregnant member';

  @override
  String get conditionBreastfeeding => 'Has breastfeeding mother';

  @override
  String get conditionLiverIssue => 'Has member with liver disease';

  @override
  String get conditionKidneyIssue => 'Has member with kidney disease';

  @override
  String conditionChronicPrefix(String condition) {
    return 'Has member with $condition';
  }

  @override
  String get formTablet => 'Tablet';

  @override
  String get formSyrup => 'Syrup';

  @override
  String get formDrops => 'Drops';

  @override
  String get formCream => 'Cream';

  @override
  String get formGel => 'Gel';

  @override
  String get formInjection => 'Injection';

  @override
  String get formPowder => 'Powder sachet';

  @override
  String get formCapsule => 'Capsule';

  @override
  String get formEffervescent => 'Effervescent tablet';

  @override
  String get formSuspension => 'Suspension';

  @override
  String get formSolution => 'Oral solution';

  @override
  String get formSuppository => 'Suppository';

  @override
  String get formPatch => 'Transdermal patch';

  @override
  String get formSpray => 'Spray/Inhaler';

  @override
  String get errorNameRequired => 'Name is required';

  @override
  String get defaultCabinetName => 'Main House';

  @override
  String get defaultCabinetDescription => 'Family Medicine Cabinet';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Use your existing account to continue.';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create one';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginSkip => 'Skip for now';

  @override
  String get loginLoading => 'Connecting to Google...';

  @override
  String get loginBulletSecure => 'Secure sign-in powered by Google';

  @override
  String get loginBulletSync => 'Sync medications and history on any device';

  @override
  String get loginBulletPersonal => 'Get personalized medication reminders';

  @override
  String get loginSignedInAs => 'Signed in as';

  @override
  String get loginPrivacyNote => 'We only use your account to authenticate and sync app content. We do not post on your behalf.';

  @override
  String get loginEmailTitle => 'Email sign-in';

  @override
  String get loginEmailSignIn => 'Sign in';

  @override
  String get loginEmailSignUp => 'Create account';

  @override
  String get loginEmailHint => 'Use an email/password if you don\'t want to pick a Google account.';

  @override
  String get loginEmailInvalid => 'Enter a valid email';

  @override
  String get loginPasswordInvalid => 'Password must be at least 6 characters';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Set up your profile and keep everything in sync.';

  @override
  String get registerButton => 'Create account';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerConfirmPassword => 'Confirm Password';

  @override
  String get registerPasswordHelper => 'Password must contain at least 8 characters.';

  @override
  String get registerEmailInvalid => 'Enter a valid email address.';

  @override
  String get registerPasswordMismatch => 'Passwords do not match.';

  @override
  String get registerPasswordShort => 'Password must be at least 8 characters.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Preview of your personal info.';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileGenderLabel => 'Gender';

  @override
  String get profileDobLabel => 'Date of birth';

  @override
  String get profileJobLabel => 'Occupation';

  @override
  String get profileJobPlaceholder => 'e.g. Designer, Engineer';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get profileGenderOther => 'Other';

  @override
  String get profileGenderPreferNotToSay => 'Prefer not to say';

  @override
  String get profileSelectDob => 'Select date';

  @override
  String get profileAgeLabel => 'Age';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldFirstName => 'First name';

  @override
  String get fieldLastName => 'Last name';

  @override
  String get fieldBio => 'Bio';

  @override
  String get fieldDay => 'Day';

  @override
  String get fieldMonth => 'Month';

  @override
  String get fieldAge => 'Age';

  @override
  String get fieldYear => 'Year';

  @override
  String get yearsOld => 'years old';

  @override
  String get onboardingTermsPrefix => 'By continuing you agree to our ';

  @override
  String get onboardingAuthTitle => 'Welcome to the app!';

  @override
  String get onboardingAuthSubtitle => 'Sign in to continue.';

  @override
  String get onboardingAuthForgot => 'Forgot password?';

  @override
  String get onboardingAuthLogin => 'Sign in';

  @override
  String get onboardingAuthDivider => 'or continue';

  @override
  String get onboardingAuthFooterPrefix => 'Don\'t have an account?';

  @override
  String get onboardingAuthFooterAction => 'Create one';

  @override
  String get onboardingAuthSavedName => 'Saved account';

  @override
  String get onboardingAuthSavedEmail => 'user@drugcabinet.app';

  @override
  String get onboardingAuthGoogle => 'Continue with Google';

  @override
  String get onboardingAuthError => 'Invalid sign-in details';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordDescription => 'Enter your email to receive a reset link.';

  @override
  String get forgotPasswordEmailLabel => 'E-mail';

  @override
  String get forgotPasswordSend => 'Send reset email';

  @override
  String get forgotPasswordEmailSent => 'Reset email sent. Check your inbox.';

  @override
  String get forgotPasswordSendFailed => 'Unable to send email. Please try again.';

  @override
  String get errorAuthUserNotFound => 'Account not found.';

  @override
  String get errorAuthInvalidPassword => 'Incorrect password. Please try again.';

  @override
  String get errorAuthUserExists => 'This email is already registered.';

  @override
  String get errorAuthGenericSignin => 'Sign-in failed. Please try again.';

  @override
  String get errorAuthGenericSignup => 'Sign-up failed. Please try again.';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonAllow => 'Allow';

  @override
  String get commonGetStarted => 'Get Started';

  @override
  String get settingsAvatarCamera => 'Camera';

  @override
  String get settingsAvatarGallery => 'Gallery';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String get settingsDeleteAccountDesc => 'Remove your account permanently';

  @override
  String get aboutAppTitle => 'Family Drug Cabinet';

  @override
  String get aboutAppDesc => 'A smart medicine management app for families. Organize your medicines, track expiry dates, set reminders, and keep your family healthy.';

  @override
  String get aboutSupportCta => 'If you find this app useful, please consider supporting the developer to help us keep improving!';

  @override
  String get aboutBankTitle => 'Bank Transfer';

  @override
  String get aboutBankLabel => 'Bank';

  @override
  String get aboutAccountLabel => 'Account';

  @override
  String get aboutAccountCopied => 'Account number copied!';

  @override
  String get aboutQrSaved => 'QR code saved to gallery!';

  @override
  String get aboutEmailLabel => 'Contact Us';

  @override
  String get aboutThankYou => 'Thank you for using Family Drug Cabinet! Your support means a lot to us.';

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String get permissionsDesc => 'We need a few permissions to provide you with the best experience.';

  @override
  String get onboardingMicrophoneTitle => 'Microphone Access';

  @override
  String get onboardingMicrophoneDesc => 'For voice features and audio notes.';

  @override
  String get onboardingLocationTitle => 'Location Access';

  @override
  String get onboardingLocationDesc => 'To find nearby pharmacies when needed.';

  @override
  String get onboardingAction => 'Continue';

  @override
  String get onboardingWelcomeDesc => 'Your family\'s health companion';

  @override
  String get onboardingFeature1 => 'Track medicines & expiry dates';

  @override
  String get onboardingFeature2 => 'Set reminders for medications';

  @override
  String get onboardingFeature3 => 'Manage family health profiles';

  @override
  String get settingsLogout => 'Logout';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageVietnamese => 'Tiếng Việt';

  @override
  String get addMedicineTitle => 'Add Medicine';

  @override
  String get addStep1Title => 'Basic Information';

  @override
  String get addStep1Desc => 'Enter medicine details';

  @override
  String get addStep2Title => 'Inventory Details';

  @override
  String get addStep2Desc => 'Stock and storage info';

  @override
  String get addStep3Title => 'Review';

  @override
  String get addStep3Desc => 'Confirm the information';

  @override
  String get addFieldName => 'Medicine Name';

  @override
  String get addFieldBrand => 'Brand Name';

  @override
  String get addFieldForm => 'Form';

  @override
  String get addFieldStrength => 'Strength';

  @override
  String get addFieldGroup => 'Category';

  @override
  String get addFieldPrescription => 'Prescription Required';

  @override
  String get addFieldForChildren => 'Suitable for Children';

  @override
  String get addFieldCabinet => 'Storage Cabinet';

  @override
  String get addFieldQuantity => 'Quantity';

  @override
  String get addFieldUnit => 'Unit';

  @override
  String get addFieldExpiry => 'Expiry Date';

  @override
  String get addFieldLocation => 'Location Note';

  @override
  String get addFieldLocationHint => 'e.g. Top shelf, left drawer';

  @override
  String get addButtonSave => 'Save Medicine';

  @override
  String get medicineDetailTitle => 'Medicine Details';

  @override
  String get medicineDetailQuantity => 'Quantity';

  @override
  String get medicineDetailExpiry => 'Expires';

  @override
  String medicineDetailDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get medicineDetailExpired => 'Expired';

  @override
  String get medicineDetailExpiringSoon => 'Expiring Soon';

  @override
  String get medicineDetailTakeDose => 'Take Dose';

  @override
  String get medicineDetailAddStock => 'Add Stock';

  @override
  String get medicineDetailEdit => 'Edit';

  @override
  String get medicineDetailDelete => 'Delete';

  @override
  String get medicineDetailDeleteConfirm => 'Delete this medicine?';

  @override
  String medicineDetailDeleteMessage(String name) {
    return 'This will remove $name from your cabinet.';
  }

  @override
  String get scheduleEmpty => 'No schedules yet';

  @override
  String get scheduleMarkComplete => 'Mark Complete';

  @override
  String get scheduleDeleteConfirm => 'Delete this schedule?';

  @override
  String get addScheduleTitle => 'New Schedule';

  @override
  String get addScheduleMedicine => 'Medicine';

  @override
  String get addScheduleFor => 'For';

  @override
  String get addScheduleFamilyAll => 'Entire Family';

  @override
  String get addScheduleDosage => 'Dosage';

  @override
  String get addScheduleFrequency => 'Frequency';

  @override
  String get addScheduleTimes => 'Reminder Times';

  @override
  String get addScheduleDuration => 'Duration';

  @override
  String get addScheduleStart => 'Start Date';

  @override
  String get addScheduleEnd => 'End Date';

  @override
  String get addScheduleSubtract => 'Auto-subtract from inventory';

  @override
  String get addScheduleSave => 'Save Schedule';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get historyEmpty => 'No history yet';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyFilterTake => 'Taken';

  @override
  String get historyFilterAdd => 'Added';

  @override
  String get historyFilterDispose => 'Disposed';

  @override
  String get historyActionTake => 'Taken';

  @override
  String get historyActionAdd => 'Added stock';

  @override
  String get historyActionDispose => 'Disposed';

  @override
  String get historyActionExpired => 'Expired';

  @override
  String get drugRefSearch => 'Search active ingredients...';

  @override
  String get drugRefEmpty => 'No drugs found';

  @override
  String get drugRefIndications => 'Indications';

  @override
  String get drugRefSafety => 'Safety Information';

  @override
  String get drugRefSideEffects => 'Side Effects';

  @override
  String get drugRefWarnings => 'Special Warnings';

  @override
  String get drugRefDosing => 'Dosing Guidelines';

  @override
  String get drugRefMaxSingle => 'Max Single Dose';

  @override
  String get drugRefMaxDaily => 'Max Daily Dose';

  @override
  String get drugRefMinInterval => 'Min Interval';

  @override
  String get drugRefChildMax => 'Child Max (per kg)';

  @override
  String get scannerBarcode => 'Scan Barcode';

  @override
  String get scannerText => 'Scan Text/Label';

  @override
  String get scannerManual => 'Add Manually';

  @override
  String get scannerCameraHint => 'Point camera at medicine barcode or label';

  @override
  String get familyTitle => 'Family Members';

  @override
  String get familyAdd => 'Add Member';

  @override
  String get familyEmpty => 'No family members added yet';

  @override
  String familyAge(int age) {
    return '$age years old';
  }

  @override
  String get emergencyTitle => 'Emergency Kits';

  @override
  String get emergencyAdd => 'Create Kit';

  @override
  String get emergencyEmpty => 'No kits yet';

  @override
  String emergencyItems(int count) {
    return '$count items';
  }

  @override
  String get scannerStartScanning => 'Start Scanning';

  @override
  String get scannerStopScanning => 'Stop Scanning';

  @override
  String get scannerComingSoon => 'Camera integration coming soon';

  @override
  String get familyAddComingSoon => 'Coming soon';

  @override
  String get familyChild => 'Child';

  @override
  String get familyElderly => 'Elderly';

  @override
  String get commonHours => 'hours';

  @override
  String get kitTravelName => 'Travel Kit';

  @override
  String get kitPresetPainRelief => 'Pain Relief';

  @override
  String get kitPresetBandages => 'Bandages';

  @override
  String get kitPresetAntiseptic => 'Antiseptic';

  @override
  String get safetyWarningTitle => 'Safety Warning';

  @override
  String get safetyWarningProceed => 'Proceed Anyway';

  @override
  String get safetyWarningCancel => 'Cancel';

  @override
  String safetyExceedsSingleDose(String max) {
    return 'Exceeds maximum single dose ($max mg)';
  }

  @override
  String safetyExceedsDailyDose(String max) {
    return 'Exceeds daily limit ($max mg)';
  }

  @override
  String safetyIntervalTooShort(String hours, String mins) {
    return 'Only ${hours}h ${mins}m since last dose';
  }

  @override
  String safetyExceedsChildDose(String weight) {
    return 'Exceeds child limit for ${weight}kg';
  }

  @override
  String safetyExceedsElderlyDose(String max) {
    return 'Approaching elderly limit ($max mg/day)';
  }

  @override
  String safetyMissingWeight(String name) {
    return 'Missing weight for $name';
  }

  @override
  String get safetyNoMonograph => 'No dosing info available for this medicine';

  @override
  String safetyAllergy(String name, String ingredient) {
    return '$name may be allergic to $ingredient';
  }

  @override
  String get safetyPregnancy => 'Pregnancy warning for this medicine';

  @override
  String get safetyBreastfeeding => 'Breastfeeding warning for this medicine';

  @override
  String safetyLiver(String name) {
    return '$name has liver issues - caution required';
  }

  @override
  String safetyKidney(String name) {
    return '$name has kidney issues - caution required';
  }

  @override
  String safetyChronic(String name, String condition) {
    return '$name has $condition - check interactions';
  }

  @override
  String healthTwinScore(int score) {
    return '$score% Ready';
  }

  @override
  String get healthTwinComplete => 'Fully stocked!';

  @override
  String get healthTwinMissingLabel => 'Missing';

  @override
  String healthTwinAlreadyHave(String items) {
    return 'Already have: $items';
  }

  @override
  String get monographDosage => 'Dosage';

  @override
  String monographMaxSingle(String dose) {
    return 'Max single dose: ${dose}mg';
  }

  @override
  String monographMaxDaily(String dose) {
    return 'Max daily dose: ${dose}mg';
  }

  @override
  String get scanCabinetScan => 'Scan';

  @override
  String get permissionCameraRequired => 'Camera permission required';

  @override
  String get permissionStorageRequired => 'Storage permission required';

  @override
  String appVersion(String version) {
    return 'Family Drug Cabinet v$version';
  }

  @override
  String get prescriptionReviewTitle => 'Review Prescription';

  @override
  String get prescriptionFromPrescription => 'From prescription';

  @override
  String get prescriptionSaveAll => 'Save All';

  @override
  String get prescriptionInfo => 'Prescription Info';

  @override
  String get cameraPreview => 'Camera Preview';

  @override
  String get selectDate => 'Select date';

  @override
  String get selectMedicine => 'Select medicine';

  @override
  String get healthTwinOtherRecommendations => 'Other Recommendations';

  @override
  String get healthTwinHighPriority => 'HIGH PRIORITY';

  @override
  String get healthTwinInStock => 'In Stock';

  @override
  String get healthTwinLowStock => 'Low Stock';

  @override
  String get healthTwinNoExpiry => 'No expiry';

  @override
  String get premiumBestValue => 'BEST VALUE';

  @override
  String get premiumNoAds => 'No Ads';

  @override
  String get takeDose => 'Take Dose';

  @override
  String get addStock => 'Add Stock';

  @override
  String get alertExpiringSoon => 'Expiring Soon';

  @override
  String get alertLowStock => 'Low Stock';

  @override
  String get editName => 'Medicine Name';

  @override
  String get editBrand => 'Brand Name';

  @override
  String get editStrength => 'Strength';

  @override
  String get editForm => 'Form';

  @override
  String get editGroup => 'Category';

  @override
  String get editNotes => 'Notes';

  @override
  String get editPrescription => 'Prescription Required';

  @override
  String get editPrescriptionHint => 'This medicine requires a doctor\'s prescription';

  @override
  String get editForChildren => 'Safe for Children';

  @override
  String get editForChildrenHint => 'This medicine is suitable for children';

  @override
  String get editSaveSuccess => 'Medicine updated successfully';

  @override
  String alertExpiresInDays(int days) {
    return 'Expires in $days days';
  }

  @override
  String alertExpiredDaysAgo(int days) {
    return 'Expired $days days ago';
  }

  @override
  String alertRemainingQty(String qty) {
    return '$qty remaining';
  }

  @override
  String get familyAddTitle => 'Add Family Member';

  @override
  String get familyEditTitle => 'Edit Family Member';

  @override
  String get familyName => 'Name';

  @override
  String get familyAgeLabel => 'Age';

  @override
  String get familyRelationship => 'Relationship';

  @override
  String get familyRelSelf => 'Self';

  @override
  String get familyRelSpouse => 'Spouse';

  @override
  String get familyRelChild => 'Child';

  @override
  String get familyRelParent => 'Parent';

  @override
  String get familyRelSibling => 'Sibling';

  @override
  String get familyRelGrandparent => 'Grandparent';

  @override
  String get familyRelOther => 'Other';

  @override
  String get familyIsChild => 'Is a child';

  @override
  String get familyIsChildHint => 'Under 12 years old, needs special dosage';

  @override
  String get familyIsElderly => 'Is elderly';

  @override
  String get familyIsElderlyHint => '65+ years old, may need dosage adjustment';

  @override
  String get familyHealthInfo => 'Health Information';

  @override
  String get familyAllergies => 'Allergies';

  @override
  String get familyAllergiesHint => 'e.g. Penicillin, Aspirin';

  @override
  String get familyConditions => 'Chronic Conditions';

  @override
  String get familyConditionsHint => 'e.g. Diabetes, Hypertension';

  @override
  String get familyNotes => 'Notes';

  @override
  String get familySave => 'Save Changes';

  @override
  String get familyAddButton => 'Add Member';

  @override
  String get familyDeleteTitle => 'Delete Member?';

  @override
  String familyDeleteMessage(String name) {
    return 'Are you sure you want to delete $name? This cannot be undone.';
  }

  @override
  String get familyDeleteConfirm => 'Delete';

  @override
  String get kitDetailTitle => 'Kit Details';

  @override
  String get kitNotFound => 'Kit not found';

  @override
  String get kitItems => 'Items';

  @override
  String get kitItemNameHint => 'Item name (e.g. Paracetamol)';

  @override
  String get kitDeleteItemTitle => 'Delete Item?';

  @override
  String kitDeleteItemMessage(String name) {
    return 'Remove $name from this kit?';
  }

  @override
  String get kitFullyPacked => 'Fully Packed!';

  @override
  String get kitPackingProgress => 'Packing Progress';

  @override
  String get kitReadyToGo => 'Ready to go';

  @override
  String kitItemsRemaining(int count) {
    return '$count items remaining';
  }

  @override
  String get emergencySelectType => 'Select Kit Type';

  @override
  String get kitCarName => 'Car Kit';

  @override
  String get kitKidsName => 'Kids Kit';

  @override
  String get kitElderlyName => 'Elderly Kit';

  @override
  String get kitCustomName => 'Custom Kit';

  @override
  String get kitPresetFeverReducer => 'Fever Reducer';

  @override
  String get familyYearOfBirth => 'Year of Birth';

  @override
  String get familyWeight => 'Weight (kg)';

  @override
  String get familyLiverIssue => 'Liver Issue';

  @override
  String get familyLiverIssueHint => 'Has liver disease or hepatic impairment';

  @override
  String get familyKidneyIssue => 'Kidney Issue';

  @override
  String get familyKidneyIssueHint => 'Has kidney disease or renal impairment';

  @override
  String get familyPregnant => 'Pregnant';

  @override
  String get familyPregnantHint => 'Currently pregnant';

  @override
  String get familyBreastfeeding => 'Breastfeeding';

  @override
  String get familyBreastfeedingHint => 'Currently breastfeeding';
}
