// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Tủ Thuốc Gia Đình';

  @override
  String get rateApp => 'Đánh giá ứng dụng';

  @override
  String get back => 'Quay lại';

  @override
  String get next => 'Tiếp theo';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navSchedule => 'Lịch uống';

  @override
  String get navHistory => 'Lịch sử';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get navScan => 'Quét';

  @override
  String get scanModeMedicine => 'Thuốc';

  @override
  String get scanModePrescription => 'Đơn thuốc';

  @override
  String get scanPrescriptionParsed => 'Thông tin đơn thuốc';

  @override
  String get scanPrescriptionPatient => 'Bệnh nhân';

  @override
  String get scanPrescriptionDoctor => 'Bác sĩ';

  @override
  String get scanPrescriptionDate => 'Ngày đơn';

  @override
  String get scanManufacturer => 'Nhà sản xuất';

  @override
  String get scanIngredient => 'Dược chất';

  @override
  String get historyTitle => 'Danh sách lịch sử';

  @override
  String get onboardingWelcome => 'Chào mừng đến với\\nTủ Thuốc Gia Đình';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

  @override
  String get onboardingAppName => 'Tủ Thuốc Gia Đình';

  @override
  String get onboardingDescription => 'Sắp xếp thuốc cho cả nhà, theo dõi tồn kho và lưu thông tin sức khỏe quan trọng ở một nơi.';

  @override
  String get onboardingFeaturesTitle => 'Tính năng chính';

  @override
  String get onboardingFeature1Title => 'Sắp xếp thuốc';

  @override
  String get onboardingFeature1Desc => 'Phân loại viên, siro, vật tư theo từng thành viên';

  @override
  String get onboardingFeature2Title => 'Nhắc hết thuốc';

  @override
  String get onboardingFeature2Desc => 'Báo trước khi các loại thiết yếu sắp hết';

  @override
  String get onboardingFeature3Title => 'Chia sẻ ghi chú';

  @override
  String get onboardingFeature3Desc => 'Chia sẻ hướng dẫn dùng thuốc cho cả nhà';

  @override
  String get onboardingNotificationsTitle => 'Thông báo';

  @override
  String get onboardingNotificationsDesc => 'Bật thông báo để nhận nhắc nhở bổ sung thuốc và mẹo sức khoẻ. Bạn có thể đổi bất cứ lúc nào trong Cài đặt.';

  @override
  String get onboardingNotificationsDefault => 'Thông báo được bật sẵn trên phiên bản Android này.';

  @override
  String get onboardingReadyTitle => 'Sẵn sàng bắt đầu?';

  @override
  String get onboardingReadyDesc => 'Đánh giá ứng dụng để ủng hộ, hoặc bắt đầu sắp xếp tủ thuốc ngay bây giờ!';

  @override
  String get disclaimerMedicalTitle => 'Lưu ý An toàn Y tế';

  @override
  String get onboardingDisclaimerTitle => 'Thông tin quan trọng';

  @override
  String get onboardingDisclaimerText => 'Ứng dụng này CHỈ hỗ trợ quản lý thông tin thuốc và nhắc lịch. KHÔNG PHẢI thiết bị y tế, KHÔNG chẩn đoán, điều trị hay tư vấn y khoa. Luôn đọc nhãn thuốc và hỏi bác sĩ/dược sĩ trước khi dùng thuốc, đặc biệt với trẻ em, phụ nữ mang thai, người bệnh gan/thận.';

  @override
  String get onboardingDisclaimerCheckbox => 'Tôi đã đọc và hiểu lưu ý an toàn';

  @override
  String get onboardingConsentTitle => 'Dữ liệu sức khỏe & Quyền riêng tư';

  @override
  String get onboardingConsentText => 'Để cung cấp tính năng quản lý thuốc, nhắc lịch và cảnh báo an toàn, bạn có thể nhập dữ liệu nhạy cảm (dị ứng, tình trạng sức khỏe, lịch sử dùng thuốc). Dữ liệu được lưu TẠI CHỖ trên thiết bị và KHÔNG chia sẻ với bên thứ ba.';

  @override
  String get onboardingTermsCheckbox => 'Tôi đồng ý Điều khoản sử dụng';

  @override
  String get onboardingHealthConsentCheckbox => 'Tôi đồng ý cho ứng dụng xử lý dữ liệu sức khỏe theo mô tả trong Chính sách riêng tư';

  @override
  String onboardingLegalAgreement(Object privacyPolicy, Object termsOfService) {
    return 'Bằng cách tiếp tục, bạn đồng ý với $privacyPolicy và $termsOfService';
  }

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get termsOfService => 'Điều khoản dịch vụ';

  @override
  String get permissionsGranted => 'Đã bật thông báo! Bạn sẽ nhận được nhắc nhở uống thuốc.';

  @override
  String get permissionsOptional => 'Thông báo là tùy chọn. Bạn có thể bật sau trong Cài đặt.';

  @override
  String get permissionsEnable => 'Bật';

  @override
  String get permissionsSkip => 'Bỏ qua';

  @override
  String get commonContinue => 'Tiếp tục';

  @override
  String get dialogCancel => 'Hủy';

  @override
  String get settingsDataManagement => 'Quản lý dữ liệu';

  @override
  String get settingsDeleteData => 'Xóa toàn bộ dữ liệu';

  @override
  String get settingsDeleteDataDesc => 'Xóa vĩnh viễn tất cả thuốc, lịch sử và cài đặt';

  @override
  String get settingsDeleteDataTitle => 'Xóa toàn bộ dữ liệu?';

  @override
  String get settingsDeleteDataMessage => 'Thao tác này sẽ xóa vĩnh viễn tất cả thuốc, lịch sử, lịch nhắc và cài đặt. Không thể hoàn tác.';

  @override
  String get settingsDeleteDataConfirm => 'Xóa tất cả';

  @override
  String get settingsResetConsent => 'Đặt lại đồng ý';

  @override
  String get settingsResetConsentDesc => 'Quay về màn hình đồng ý và bắt đầu lại';

  @override
  String get settingsResetConsentTitle => 'Đặt lại đồng ý?';

  @override
  String get settingsResetConsentMessage => 'Thao tác này sẽ đưa bạn về màn hình đồng ý. Dữ liệu vẫn được giữ nhưng bạn cần đồng ý điều khoản lại.';

  @override
  String get settingsResetConsentConfirm => 'Đặt lại';

  @override
  String get settingsNotificationsEnabled => 'Đã bật';

  @override
  String get settingsNotificationsDisabled => 'Đã tắt';

  @override
  String get settingsNotificationsWarning => 'Nhắc nhở uống thuốc đã tắt. Bạn có thể bỏ lỡ liều quan trọng.';

  @override
  String get settingsEnable => 'Bật';

  @override
  String get settingsPremium => 'Premium';

  @override
  String get settingsPremiumDesc => 'Bỏ quảng cáo và mở khóa tính năng';

  @override
  String get settingsPremiumActive => 'Premium đang hoạt động';

  @override
  String get settingsPremiumActiveDesc => 'Cảm ơn bạn đã ủng hộ!';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsEmpty => 'Không có thông báo';

  @override
  String get notificationsMarkAllRead => 'Đọc tất cả';

  @override
  String get notificationExpiringSoon => 'Sắp hết hạn';

  @override
  String get notificationLowStock => 'Sắp hết';

  @override
  String get notificationScheduledDose => 'Lịch uống thuốc';

  @override
  String get notificationInteraction => 'Tương tác thuốc';

  @override
  String get premiumThankYou => 'Cảm ơn bạn!';

  @override
  String get premiumUnlocked => 'Bạn đã mở khóa Premium trọn đời';

  @override
  String get premiumEnjoy => 'Tận hưởng Tủ Thuốc Gia Đình không quảng cáo với mọi tính năng cao cấp!';

  @override
  String get premiumUnlock => 'Mở khóa Premium';

  @override
  String get premiumLifetime => 'Premium trọn đời';

  @override
  String get premiumOneTime => 'Thanh toán một lần, dùng mãi';

  @override
  String get premiumBuyNow => 'Mua ngay';

  @override
  String get premiumRestore => 'Khôi phục mua hàng';

  @override
  String get benefitNoAdsTitle => 'Không quảng cáo';

  @override
  String get benefitNoAdsDesc => 'Trải nghiệm mượt mà, không bị gián đoạn';

  @override
  String get benefitUnlimitedTitle => 'Truy cập không giới hạn';

  @override
  String get benefitUnlimitedDesc => 'Dùng mọi tính năng mà không bị hạn chế';

  @override
  String get benefitPriorityTitle => 'Tính năng ưu tiên';

  @override
  String get benefitPriorityDesc => 'Nhận các tính năng mới sớm nhất';

  @override
  String get benefitSupportTitle => 'Hỗ trợ nhà phát triển';

  @override
  String get benefitSupportDesc => 'Giúp chúng tôi cải thiện ứng dụng';

  @override
  String get chipNoAds => 'Không QC';

  @override
  String get chipUnlimited => 'Không giới hạn';

  @override
  String get chipFast => 'Nhanh';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsNotificationsDesc => 'Bật thông báo của ứng dụng';

  @override
  String get settingsNotificationsDisabledTitle => 'Thông báo đã tắt';

  @override
  String get settingsNotificationsDisabledDesc => 'Bạn sẽ bỏ lỡ các cập nhật và nhắc nhở quan trọng.';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageDesc => 'Chọn ngôn ngữ ứng dụng';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsFamilyMembers => 'Thành viên gia đình';

  @override
  String get settingsFamilyMembersDesc => 'Quản lý hồ sơ sức khỏe';

  @override
  String get settingsEmergencyKits => 'Túi cấp cứu';

  @override
  String get settingsEmergencyKitsDesc => 'Kit du lịch, xe hơi, trẻ nhỏ';

  @override
  String get settingsGoPremium => 'Nâng cấp Premium';

  @override
  String get settingsGoPremiumDesc => 'Gỡ quảng cáo và mở khóa mọi tính năng';

  @override
  String get settingsRateApp => 'Đánh giá ứng dụng';

  @override
  String get settingsRateAppDesc => 'Để lại đánh giá trên Google Play';

  @override
  String get settingsShareApp => 'Chia sẻ ứng dụng';

  @override
  String get settingsShareAppDesc => 'Giới thiệu Tủ Thuốc Gia Đình tới bạn bè';

  @override
  String get settingsAbout => 'Giới thiệu';

  @override
  String get settingsAboutDesc => 'Thông tin ứng dụng và phiên bản';

  @override
  String get settingsPrivacyPolicy => 'Chính sách bảo mật';

  @override
  String get settingsPrivacyPolicyDesc => 'Cách chúng tôi xử lý dữ liệu của bạn';

  @override
  String get settingsTermsOfService => 'Điều khoản dịch vụ';

  @override
  String get settingsTermsOfServiceDesc => 'Điều khoản và điều kiện';

  @override
  String get footerCopyright => '© 2025 Tủ Thuốc Gia Đình';

  @override
  String get footerRights => 'Bản quyền đã được bảo lưu.';

  @override
  String footerVersion(String version, int build) {
    return 'Phiên bản $version ($build)';
  }

  @override
  String get shareSubject => 'Tủ Thuốc Gia Đình – Sức khoẻ cả nhà';

  @override
  String shareText(String packageId) {
    return 'Xem thử Tủ Thuốc Gia Đình – Sức khoẻ cả nhà!\\n\\nhttps://play.google.com/store/apps/details?id=$packageId';
  }

  @override
  String get shareVia => 'Chia sẻ qua';

  @override
  String get medicalDisclaimerTitle => 'Tuyên bố từ chối trách nhiệm y tế';

  @override
  String get medicalDisclaimer => 'Thông tin trong ứng dụng chỉ mang tính chất tham khảo. Không thay thế chẩn đoán, điều trị của bác sĩ hoặc dược sĩ. Luôn tham vấn chuyên gia y tế trước khi sử dụng thuốc.';

  @override
  String get disclaimerSource => 'Dữ liệu dược phẩm tham khảo từ DrugBank, FDA, MIMS Vietnam.';

  @override
  String get privacyPolicyUrl => 'https://superkentbui-web.github.io/drugcarbinet_privacy/privacy_policy_vi.html';

  @override
  String get termsOfServiceUrl => 'https://superkentbui-web.github.io/drugcarbinet_privacy/terms_of_use_vi.html';

  @override
  String get drugInteractionWarning => 'Cảnh báo tương tác thuốc';

  @override
  String get interactionHigh => 'Mức độ cao - Tránh phối hợp';

  @override
  String get interactionModerate => 'Cần thận trọng - Theo dõi';

  @override
  String get interactionLow => 'Tương tác nhẹ';

  @override
  String get homeTitle => 'Tủ thuốc gia đình';

  @override
  String get homeSearch => 'Tìm thuốc';

  @override
  String get homeAlerts => 'Cảnh báo';

  @override
  String get homeFabHealthTwin => 'Health Twin';

  @override
  String get homeFabScanCabinet => 'Quét tủ thuốc';

  @override
  String get homeFabAddManual => 'Thêm thủ công';

  @override
  String get homeFabClose => 'Đóng';

  @override
  String get homeFabAddMedicine => 'Thêm thuốc';

  @override
  String get homeFilterAll => 'Tất cả';

  @override
  String get homeFilterExpiringSoon => '⚠ Sắp hết hạn';

  @override
  String get homeFilterAdults => 'Người lớn';

  @override
  String get homeFilterChildren => 'Trẻ em';

  @override
  String get homeFilterOtc => 'OTC';

  @override
  String get homeFilterPrescription => 'Kê đơn';

  @override
  String get homeCabinetAll => '🏠 Tất cả tủ';

  @override
  String get homeEmptyCabinet => 'Tủ thuốc đang trống.\\nBắt đầu bằng việc thêm thuốc đầu tiên!';

  @override
  String get homeEmptyFilter => 'Không tìm thấy nhóm thuốc phù hợp.';

  @override
  String get homeAddFirstMedicine => 'Thêm thuốc đầu tiên';

  @override
  String get detailBack => 'Quay lại';

  @override
  String get detailEdit => 'Chỉnh sửa';

  @override
  String get detailNotFound => 'Không tìm thấy thuốc';

  @override
  String get detailInventory => 'Tồn kho';

  @override
  String get detailTakeDose => 'Dùng thuốc';

  @override
  String get detailAddStock => 'Thêm';

  @override
  String get detailDrugInfo => 'Thông tin thuốc';

  @override
  String get detailViewMonograph => 'Xem chi tiết dược thư';

  @override
  String get detailFamilyWarnings => 'Cảnh báo cho gia đình';

  @override
  String get detailDrugInteractions => 'Tương tác thuốc tiềm ẩn';

  @override
  String detailInteractionWith(String medicine) {
    return 'Tương tác với: $medicine';
  }

  @override
  String get detailSafetyNotes => 'Lưu ý an toàn';

  @override
  String get detailNotes => 'Ghi chú';

  @override
  String get detailQuantity => 'Số lượng';

  @override
  String get detailExpiryDate => 'Hạn sử dụng';

  @override
  String get detailActiveIngredient => 'Hoạt chất';

  @override
  String get detailTherapeuticClass => 'Nhóm dược lý';

  @override
  String get detailIndications => 'Chỉ định';

  @override
  String get detailSideEffects => 'Tác dụng phụ';

  @override
  String get detailTagPrescription => 'Kê đơn';

  @override
  String get detailTagChildren => 'Trẻ em';

  @override
  String dialogTakeTitle(String medicine) {
    return 'Dùng $medicine';
  }

  @override
  String dialogCurrentQuantity(int qty, String unit) {
    return 'Số lượng hiện tại: $qty $unit';
  }

  @override
  String get dialogUser => 'Người dùng';

  @override
  String get dialogGuest => 'Khách (Không lưu hồ sơ)';

  @override
  String dialogDoseAmount(String unit) {
    return 'Số lượng dùng ($unit)';
  }

  @override
  String get dialogNotesOptional => 'Ghi chú (tùy chọn)';

  @override
  String get dialogNotesPlaceholder => 'VD: Sau ăn…';

  @override
  String get dialogUnsafe => 'Không an toàn';

  @override
  String get dialogConfirm => 'Xác nhận';

  @override
  String dialogAddTitle(String medicine) {
    return 'Thêm $medicine';
  }

  @override
  String dialogAddAmount(String unit) {
    return 'Số lượng thêm ($unit)';
  }

  @override
  String get dialogAddPlaceholder => 'Nhập số lượng';

  @override
  String get dialogAddConfirm => 'Thêm';

  @override
  String get addStepGroup => 'Chọn nhóm thuốc';

  @override
  String get addStepMonograph => 'Chọn hoạt chất';

  @override
  String get addStepInfo => 'Thông tin thuốc';

  @override
  String get addStepInventory => 'Thông tin tồn kho';

  @override
  String get addBack => 'Quay lại';

  @override
  String get addScan => 'Quét mã/tên thuốc';

  @override
  String addStepIndicator(int step) {
    return 'Bước $step/3';
  }

  @override
  String get addSave => 'Lưu thuốc';

  @override
  String get addContinue => 'Tiếp tục';

  @override
  String get addDuplicateTitle => 'Thuốc cùng hoạt chất đã có';

  @override
  String get addDuplicateMessage => 'Trong tủ thuốc đã có thuốc cùng hoạt chất:';

  @override
  String get addDuplicateConfirmQuestion => 'Bạn vẫn muốn tiếp tục thêm thuốc này?';

  @override
  String get addDuplicateContinue => 'Tiếp tục thêm';

  @override
  String get addDuplicateChooseOther => 'Chọn thuốc khác';

  @override
  String get addSearchIngredient => 'Tìm hoạt chất…';

  @override
  String get addManualEntry => 'Nhập thủ công';

  @override
  String get addManualEntryDesc => 'Không chọn từ dược thư';

  @override
  String get addScanBox => '📷 Quét hộp thuốc';

  @override
  String get addNameLabel => 'Tên thuốc *';

  @override
  String get addBrandLabel => 'Tên thương mại';

  @override
  String get addFormLabel => 'Dạng bào chế *';

  @override
  String get addStrengthLabel => 'Hàm lượng (vd: 500mg)';

  @override
  String get addPrescription => 'Thuốc kê đơn';

  @override
  String get addForChildren => 'Cho trẻ em';

  @override
  String get addNotes => 'Ghi chú';

  @override
  String get addCabinetLabel => 'Tủ thuốc *';

  @override
  String get addQuantityLabel => 'Số lượng *';

  @override
  String get addUnitLabel => 'Đơn vị';

  @override
  String get addExpiryLabel => 'Hạn sử dụng';

  @override
  String get addSelectDate => 'Chọn ngày';

  @override
  String get addLocationLabel => 'Vị trí (vd: Ngăn trên, Hộc trái)';

  @override
  String get addOwnerLabel => 'Thuốc của ai? (không bắt buộc)';

  @override
  String get addOwnerFamily => 'Cả nhà';

  @override
  String get dialogOk => 'OK';

  @override
  String get editTitle => 'Chỉnh sửa thuốc';

  @override
  String get editBack => 'Quay lại';

  @override
  String get editDelete => 'Xóa';

  @override
  String get editNotFound => 'Không tìm thấy thuốc';

  @override
  String get editMedicineName => 'Tên thuốc';

  @override
  String get editQuantity => 'Số lượng';

  @override
  String get editExpiry => 'Hạn sử dụng';

  @override
  String get editLocation => 'Vị trí lưu trữ';

  @override
  String get editLocationPlaceholder => 'Ví dụ: Ngăn tủ phía trên';

  @override
  String get editSave => 'Lưu thay đổi';

  @override
  String get editDeleteTitle => 'Xóa thuốc?';

  @override
  String editDeleteMessage(String name) {
    return 'Bạn có chắc muốn xóa $name? Thao tác này không thể hoàn tác.';
  }

  @override
  String get editDeleteConfirm => 'Xóa';

  @override
  String get scheduleTitle => 'Lịch uống thuốc';

  @override
  String get scheduleAdd => 'Thêm lịch';

  @override
  String get scheduleEmptyTitle => 'Chưa có lịch dùng thuốc';

  @override
  String get scheduleEmptyDesc => 'Tạo lịch để nhận nhắc nhở uống thuốc đúng giờ';

  @override
  String get scheduleCreateFirst => 'Tạo lịch đầu tiên';

  @override
  String scheduleActive(int count) {
    return 'Đang dùng ($count)';
  }

  @override
  String scheduleCompleted(int count) {
    return 'Hoàn thành ($count)';
  }

  @override
  String scheduleFor(String member) {
    return 'Cho: $member';
  }

  @override
  String scheduleTimesDay(int times) {
    return '$times lần/ngày';
  }

  @override
  String scheduleDayProgress(int current, int total) {
    return 'Ngày $current/$total';
  }

  @override
  String get scheduleMarkTaken => 'Đã uống thuốc';

  @override
  String get scheduleStatusActive => 'Đang dùng';

  @override
  String get scheduleStatusPaused => 'Tạm dừng';

  @override
  String get scheduleStatusCompleted => 'Hoàn thành';

  @override
  String get scheduleStatusCancelled => 'Đã hủy';

  @override
  String get historyExpiringSoon => 'Sắp hết hạn';

  @override
  String get historyTopUsed => 'Thuốc hay dùng';

  @override
  String get historyRecentActions => 'Hoạt động gần đây';

  @override
  String get historyExpired => 'Đã hết hạn';

  @override
  String get historyDaysLeft1 => 'Còn 1 ngày';

  @override
  String historyDaysLeft(int days) {
    return 'Còn $days ngày';
  }

  @override
  String historyExpiryDate(String date) {
    return 'HSD: $date';
  }

  @override
  String historyUsedTimes(int times) {
    return 'Đã dùng $times lần';
  }

  @override
  String get historyEmptyTitle => 'Chưa có dữ liệu';

  @override
  String get historyEmptyDesc => 'Bắt đầu thêm và sử dụng thuốc để xem thống kê';

  @override
  String get memberTitle => 'Thành viên gia đình';

  @override
  String get memberAdd => 'Thêm thành viên';

  @override
  String get memberEmpty => 'Chưa có thành viên nào.\\nHãy thêm thành viên để quản lý thuốc hiệu quả hơn.';

  @override
  String memberBornYear(int year) {
    return 'Sinh năm $year';
  }

  @override
  String memberWeight(double weight) {
    return '${weight}kg';
  }

  @override
  String get memberDelete => 'Xóa';

  @override
  String get memberAddTitle => 'Thêm thành viên';

  @override
  String get memberEditTitle => 'Chỉnh sửa thông tin';

  @override
  String get memberName => 'Tên thành viên (*)';

  @override
  String get memberBirthYear => 'Năm sinh';

  @override
  String get memberWeightKg => 'Cân nặng (kg)';

  @override
  String get memberAllergies => 'Dị ứng thuốc';

  @override
  String get memberAllergiesHint => 'Ví dụ: Penicillin, Aspirin…';

  @override
  String get memberConditions => 'Bệnh lý mạn tính';

  @override
  String get memberConditionsHint => 'Ví dụ: Cao huyết áp, Dạ dày…';

  @override
  String get memberNotes => 'Ghi chú khác';

  @override
  String get memberPregnant => 'Đang mang thai';

  @override
  String get memberBreastfeeding => 'Đang cho con bú';

  @override
  String get memberSave => 'Lưu';

  @override
  String get healthTwinTitle => 'Sức khỏe Tủ thuốc';

  @override
  String get healthTwinBack => 'Quay lại';

  @override
  String get healthTwinUrgent => '⚠️ Cần mua ngay';

  @override
  String get healthTwinOther => '📋 Gợi ý khác';

  @override
  String get healthTwinEmpty => 'Thêm thành viên gia đình để nhận gợi ý thuốc phù hợp';

  @override
  String get healthTwinScoreTitle => 'Điểm sức khỏe tủ thuốc';

  @override
  String get healthTwinFulfilled => 'Đã có';

  @override
  String get healthTwinPartial => 'Một phần';

  @override
  String healthTwinMissing(int count) {
    return 'Thiếu $count mục';
  }

  @override
  String get healthTwinPriorityHigh => '🔴 Quan trọng';

  @override
  String get healthTwinPriorityMedium => '🟡 Nên có';

  @override
  String get healthTwinPriorityLow => '🟢 Tùy chọn';

  @override
  String get healthTwinStatusFulfilled => '✓ Đã có';

  @override
  String get healthTwinStatusPartial => '◐ Một phần';

  @override
  String get healthTwinStatusMissing => '✗ Cần mua';

  @override
  String get healthTwinNeedBuy => 'Cần mua:';

  @override
  String get groupTitleDefault => 'Nhóm thuốc';

  @override
  String get groupBack => 'Quay lại';

  @override
  String get groupSort => 'Sắp xếp';

  @override
  String get groupAdd => 'Thêm thuốc';

  @override
  String get groupSortExpiryAsc => 'Sắp hết hạn trước';

  @override
  String get groupSortExpiryDesc => 'Còn hạn lâu trước';

  @override
  String get groupSortNameAsc => 'Tên A-Z';

  @override
  String get groupSortNameDesc => 'Tên Z-A';

  @override
  String get groupSortQtyAsc => 'Số lượng ít nhất';

  @override
  String get groupSortQtyDesc => 'Số lượng nhiều nhất';

  @override
  String get groupEmptyTitle => 'Chưa có thuốc trong nhóm';

  @override
  String groupEmptyDesc(String group) {
    return 'Thêm thuốc vào \"$group\" để bắt đầu quản lý';
  }

  @override
  String get groupAddFirst => 'Thêm thuốc đầu tiên';

  @override
  String get groupStatsTotal => 'Tổng số';

  @override
  String get groupStatsExpiring => 'Sắp hết hạn';

  @override
  String get groupStatsExpired => 'Đã hết hạn';

  @override
  String get addScheduleStepMedicine => 'Chọn thuốc';

  @override
  String get addScheduleStepDosage => 'Liều lượng & tần suất';

  @override
  String get addScheduleStepDuration => 'Thời gian dùng';

  @override
  String get addScheduleBack => 'Quay lại';

  @override
  String addScheduleStepIndicator(int step) {
    return 'Bước $step/3';
  }

  @override
  String get addScheduleNoMedicine => 'Chưa có thuốc trong tủ';

  @override
  String get addScheduleAddFirst => 'Thêm thuốc vào tủ trước khi tạo lịch';

  @override
  String addScheduleRemaining(String name, int qty, String unit) {
    return '$name • $qty $unit còn';
  }

  @override
  String get addScheduleDosageLabel => 'Liều mỗi lần';

  @override
  String get addScheduleQuantity => 'Số lượng';

  @override
  String get addScheduleUnit => 'Đơn vị';

  @override
  String get addScheduleTimesDay => 'Số lần mỗi ngày';

  @override
  String get addScheduleReminderTimes => 'Giờ nhắc nhở';

  @override
  String addScheduleTimeN(int n) {
    return 'Lần $n';
  }

  @override
  String get addScheduleMember => 'Cho ai?';

  @override
  String get addScheduleFamily => 'Cả nhà';

  @override
  String get addScheduleDurationLabel => 'Thời gian dùng thuốc';

  @override
  String get addScheduleOngoing => 'Liên tục';

  @override
  String get addScheduleLimited => 'Có thời hạn';

  @override
  String get addScheduleDaysCount => 'Số ngày dùng';

  @override
  String addScheduleNDays(int n) {
    return '$n ngày';
  }

  @override
  String get addScheduleDaysInput => 'Hoặc nhập số ngày';

  @override
  String get addScheduleSubtractTitle => 'Tự động trừ số lượng trong tủ';

  @override
  String get addScheduleSubtractDesc => 'Khi đánh dấu đã uống, số lượng thuốc sẽ tự động giảm';

  @override
  String get addScheduleNotes => 'Ghi chú (không bắt buộc)';

  @override
  String get addScheduleCreate => 'Tạo lịch uống thuốc';

  @override
  String get addScheduleContinue => 'Tiếp tục';

  @override
  String get drugRefTitle => 'Tra cứu Thuốc';

  @override
  String get drugRefBack => 'Quay lại';

  @override
  String get drugRefSearchHint => 'Tìm hoạt chất, chỉ định…';

  @override
  String get drugRefClear => 'Xóa';

  @override
  String drugRefCount(int count) {
    return '$count hoạt chất';
  }

  @override
  String get drugRefNoResults => 'Không tìm thấy kết quả';

  @override
  String get kitTitle => '🎒 Túi cấp cứu';

  @override
  String get kitBack => 'Quay lại';

  @override
  String get kitAddNew => 'Tạo kit mới';

  @override
  String get kitEmptyTitle => 'Chưa có túi cấp cứu nào';

  @override
  String get kitEmptyDesc => 'Tạo kit cho du lịch, xe hơi, trẻ nhỏ…';

  @override
  String kitCreated(String date) {
    return 'Tạo: $date';
  }

  @override
  String kitChecked(String date) {
    return 'Kiểm tra: $date';
  }

  @override
  String get kitDelete => 'Xóa kit';

  @override
  String get kitAddItem => 'Thêm vật phẩm';

  @override
  String get kitProgress => 'Tiến độ chuẩn bị';

  @override
  String get kitMarkChecked => 'Đánh dấu đã kiểm tra';

  @override
  String get kitEmptyItems => 'Chưa có vật phẩm';

  @override
  String get kitCreateTitle => 'Tạo túi cấp cứu';

  @override
  String get kitSelectType => 'Chọn loại kit:';

  @override
  String get kitName => 'Tên kit';

  @override
  String get kitCreate => 'Tạo';

  @override
  String get kitAddItemTitle => 'Thêm item';

  @override
  String get kitItemName => 'Tên thuốc/vật dụng';

  @override
  String get kitAdd => 'Thêm';

  @override
  String get kitDeleteTitle => 'Xóa kit?';

  @override
  String kitDeleteMessage(String name) {
    return 'Bạn có chắc muốn xóa $name? Tất cả vật phẩm sẽ bị xóa.';
  }

  @override
  String get kitDeleteConfirm => 'Xóa';

  @override
  String get kitSync => 'Đồng bộ từ tủ';

  @override
  String kitSyncSuccess(int count) {
    return 'Đã tìm thấy $count thuốc tương ứng trong tủ';
  }

  @override
  String get scanCabinetTitle => '📷 Quét tủ thuốc';

  @override
  String get scanCabinetBack => 'Quay lại';

  @override
  String get scanCabinetPermission => 'Cần quyền truy cập camera';

  @override
  String get scanCabinetGrant => 'Cấp quyền';

  @override
  String get scanCabinetScanning => 'Đang quét tủ thuốc…';

  @override
  String scanCabinetDetected(int count) {
    return 'Phát hiện ($count)';
  }

  @override
  String get scanCabinetRescan => 'Quét lại';

  @override
  String get scanCabinetNoResults => 'Không phát hiện tên thuốc nào';

  @override
  String get scanCabinetAdd => 'Thêm vào tủ';

  @override
  String get scannerTitle => 'Quét Thuốc';

  @override
  String get scannerBack => 'Quay lại';

  @override
  String get scannerPermission => 'Cần quyền truy cập camera';

  @override
  String get scannerPermissionDesc => 'Cho phép ứng dụng truy cập camera để quét hộp thuốc';

  @override
  String get scannerGrant => 'Cấp quyền';

  @override
  String get scannerHintBarcode => 'Đưa mã vạch vào khung';

  @override
  String get scannerHintText => 'Đưa tên thuốc vào khung';

  @override
  String get scannerModeText => '📝 Quét chữ';

  @override
  String get scannerModeBarcode => '📊 Mã vạch';

  @override
  String get scannerResult => 'Kết quả quét';

  @override
  String scannerBarcodeFound(String code) {
    return 'Mã vạch: $code';
  }

  @override
  String scannerName(String name) {
    return 'Tên: $name';
  }

  @override
  String scannerStrength(String strength) {
    return 'Hàm lượng: $strength';
  }

  @override
  String scannerForm(String form) {
    return 'Dạng: $form';
  }

  @override
  String get scannerRescan => 'Quét lại';

  @override
  String get scannerUse => 'Sử dụng';

  @override
  String get monographDefaultTitle => 'Chi tiết thuốc';

  @override
  String get monographBack => 'Quay lại';

  @override
  String get monographNotFound => 'Không tìm thấy thông tin';

  @override
  String get monographIndications => 'Chỉ định';

  @override
  String get monographSafety => 'Lưu ý chung';

  @override
  String get monographSideEffects => 'Tác dụng phụ thường gặp';

  @override
  String get monographWarnings => 'Cảnh báo đặc biệt';

  @override
  String get monographDisclaimer => 'Thông tin này chỉ mang tính chất tham khảo. Luôn tham khảo ý kiến bác sĩ hoặc dược sĩ trước khi sử dụng thuốc.';

  @override
  String get aboutTitle => 'Về ứng dụng';

  @override
  String get aboutBack => 'Quay lại';

  @override
  String get aboutAppName => 'Tủ Thuốc Gia Đình';

  @override
  String aboutVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get aboutDescriptionTitle => 'Mô tả';

  @override
  String get aboutDescription => 'Ứng dụng quản lý tủ thuốc gia đình giúp bạn:\\n• Quản lý thuốc và theo dõi hạn sử dụng\\n• Nhắc nhở uống thuốc đúng giờ\\n• Tra cứu thông tin thuốc an toàn\\n• Tạo bộ kit cấp cứu du lịch';

  @override
  String get aboutDisclaimerTitle => 'Tuyên bố miễn trừ trách nhiệm';

  @override
  String get aboutDisclaimer => 'Thông tin trong ứng dụng chỉ mang tính chất tham khảo. Không thay thế chẩn đoán, điều trị của bác sĩ hoặc dược sĩ. Luôn tham vấn chuyên gia y tế trước khi sử dụng thuốc.';

  @override
  String get aboutDataSource => 'Nguồn dữ liệu tham khảo: DrugBank, FDA, MIMS Vietnam.';

  @override
  String get aboutFeaturesTitle => 'Tính năng chính';

  @override
  String get aboutFeatureCabinet => 'Quản lý tủ thuốc';

  @override
  String get aboutFeatureCabinetDesc => 'Theo dõi số lượng, hạn dùng';

  @override
  String get aboutFeatureReminder => 'Nhắc nhở thông minh';

  @override
  String get aboutFeatureReminderDesc => 'Đặt lịch uống thuốc';

  @override
  String get aboutFeatureReference => 'Dược thư';

  @override
  String get aboutFeatureReferenceDesc => 'Tra cứu thông tin thuốc';

  @override
  String get aboutFeatureKit => 'Kit cấp cứu';

  @override
  String get aboutFeatureKitDesc => 'Chuẩn bị thuốc du lịch';

  @override
  String get aboutDeveloper => 'Phát triển bởi';

  @override
  String get aboutCopyright => '© 2024 SuperKent. All rights reserved.';

  @override
  String interactionWith(String medicine) {
    return 'Tương tác với: $medicine';
  }

  @override
  String get addMedicine => 'Thêm thuốc';

  @override
  String alreadyHave(String name) {
    return 'Đã có: $name';
  }

  @override
  String cabinetMedicinesCount(int count) {
    return '$count thuốc';
  }

  @override
  String cabinetExpiringSoon(int count) {
    return '$count sắp hết';
  }

  @override
  String cabinetExpired(int count) {
    return '$count hết hạn';
  }

  @override
  String get cabinetViewDetail => 'Xem chi tiết';

  @override
  String get cabinetCollapse => 'Thu gọn';

  @override
  String get cabinetExpand => 'Mở rộng';

  @override
  String get cabinetAdd => 'Thêm';

  @override
  String cabinetActiveIngredient(String ingredient) {
    return 'Hoạt chất: $ingredient';
  }

  @override
  String get searchTitle => 'Tìm kiếm thuốc';

  @override
  String get searchClose => 'Đóng';

  @override
  String get searchPlaceholder => 'Nhập tên thuốc/hoạt chất';

  @override
  String get searchClear => 'Xóa';

  @override
  String get searchHint => 'Nhập từ khóa để tìm kiếm';

  @override
  String get searchNoResults => 'Không tìm thấy kết quả';

  @override
  String get historyFilterWeek => '7 ngày';

  @override
  String get historyFilterMonth => '30 ngày';

  @override
  String get historyFilterAll => 'Tất cả';

  @override
  String get historyActionTookDose => 'Dùng thuốc';

  @override
  String get historyActionAddedStock => 'Thêm vào';

  @override
  String get historyActionRemovedExpired => 'Bỏ đi';

  @override
  String get historyActionEditedInfo => 'Điều chỉnh';

  @override
  String get groupPainFever => 'Hạ sốt – Giảm đau';

  @override
  String get groupBloodPressure => 'Thuốc hạ huyết áp';

  @override
  String get groupDigestive => 'Tiêu hoá – Dạ dày';

  @override
  String get groupAllergy => 'Kháng dị ứng';

  @override
  String get groupAntibiotic => 'Kháng sinh thường dùng';

  @override
  String get groupRespiratory => 'Ho – Hô hấp';

  @override
  String get groupVitamins => 'Vitamin – Khoáng';

  @override
  String get groupEmergency => 'Cấp cứu tại nhà';

  @override
  String get groupDermatology => 'Da liễu – Ngoài da';

  @override
  String get groupKids => 'Thuốc cho trẻ em';

  @override
  String get btnSaveMedicine => 'Lưu thuốc';

  @override
  String get btnContinue => 'Tiếp tục';

  @override
  String get cabinetMainHouse => 'Nhà chính';

  @override
  String get cabinetFamilyCabinet => 'Tủ thuốc gia đình';

  @override
  String get searchUnifiedPlaceholder => 'Tìm tên thuốc hoặc hoạt chất…';

  @override
  String get searchUnifiedHint => 'Tìm thuốc trong tủ hoặc tra cứu dược thư';

  @override
  String searchInCabinet(int count) {
    return 'Trong tủ của bạn ($count)';
  }

  @override
  String get searchFromReference => 'Tra cứu từ Dược thư';

  @override
  String get kitTypeTravelTitle => 'Kit du lịch';

  @override
  String get kitTypeTravelDesc => 'Thuốc cơ bản cho chuyến đi';

  @override
  String get kitTypeCarTitle => 'Kit xe hơi';

  @override
  String get kitTypeCarDesc => 'Sơ cứu trên xe';

  @override
  String get kitTypeKidsTitle => 'Kit trẻ nhỏ';

  @override
  String get kitTypeKidsDesc => 'Thuốc cho bé';

  @override
  String get kitTypeElderlyTitle => 'Kit người lớn tuổi';

  @override
  String get kitTypeElderlyDesc => 'Thuốc cho người cao tuổi';

  @override
  String get kitTypeCustomTitle => 'Kit tùy chỉnh';

  @override
  String get kitTypeCustomDesc => 'Tự tạo danh sách';

  @override
  String warningAllergy(String member, String ingredient) {
    return '⚠️ $member có thể dị ứng với $ingredient';
  }

  @override
  String get warningPregnancy => '⚠️ Thuốc này cần thận trọng khi mang thai';

  @override
  String get warningBreastfeeding => '⚠️ Thuốc này cần thận trọng khi cho con bú';

  @override
  String warningLiver(String member) {
    return '⚠️ $member có vấn đề về gan - cần thận trọng';
  }

  @override
  String warningKidney(String member) {
    return '⚠️ $member có vấn đề về thận - cần thận trọng';
  }

  @override
  String warningChronicCondition(String member, String condition) {
    return '⚠️ Lưu ý: $member có bệnh nền \"$condition\"';
  }

  @override
  String get severityHigh => 'Mức độ cao - Tránh phối hợp';

  @override
  String get severityModerate => 'Cần thận trọng - Theo dõi';

  @override
  String get severityLow => 'Tương tác nhẹ';

  @override
  String get conditionEveryone => 'Tất cả gia đình';

  @override
  String get conditionChildUnder6 => 'Có trẻ dưới 6 tuổi';

  @override
  String get conditionChildUnder12 => 'Có trẻ dưới 12 tuổi';

  @override
  String get conditionElderlyOver60 => 'Có người cao tuổi (>60)';

  @override
  String get conditionPregnant => 'Có người mang thai';

  @override
  String get conditionBreastfeeding => 'Có mẹ cho con bú';

  @override
  String get conditionLiverIssue => 'Có người bệnh gan';

  @override
  String get conditionKidneyIssue => 'Có người bệnh thận';

  @override
  String conditionChronicPrefix(String condition) {
    return 'Có người bị $condition';
  }

  @override
  String get formTablet => 'Viên nén';

  @override
  String get formSyrup => 'Siro';

  @override
  String get formDrops => 'Nhỏ giọt';

  @override
  String get formCream => 'Kem bôi';

  @override
  String get formGel => 'Gel';

  @override
  String get formInjection => 'Ống tiêm';

  @override
  String get formPowder => 'Gói bột';

  @override
  String get formCapsule => 'Viên nang';

  @override
  String get formEffervescent => 'Viên sủi';

  @override
  String get formSuspension => 'Hỗn dịch';

  @override
  String get formSolution => 'Dung dịch uống';

  @override
  String get formSuppository => 'Thuốc đặt';

  @override
  String get formPatch => 'Miếng dán';

  @override
  String get formSpray => 'Xịt/Hít';

  @override
  String get errorNameRequired => 'Tên không được để trống';

  @override
  String get defaultCabinetName => 'Nhà chính';

  @override
  String get defaultCabinetDescription => 'Tủ thuốc gia đình';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginSubtitle => 'Dùng tài khoản hiện có để tiếp tục.';

  @override
  String get loginNoAccount => 'Chưa có tài khoản?';

  @override
  String get loginCreateAccount => 'Tạo ngay';

  @override
  String get loginButton => 'Đăng nhập';

  @override
  String get loginSkip => 'Bỏ qua';

  @override
  String get loginLoading => 'Đang kết nối Google...';

  @override
  String get loginBulletSecure => 'Đăng nhập an toàn qua Google';

  @override
  String get loginBulletSync => 'Đồng bộ thuốc và lịch sử trên mọi thiết bị';

  @override
  String get loginBulletPersonal => 'Nhận nhắc nhở uống thuốc cá nhân hóa';

  @override
  String get loginSignedInAs => 'Đăng nhập bằng';

  @override
  String get loginPrivacyNote => 'Chúng tôi chỉ dùng tài khoản để xác thực và đồng bộ, không đăng thay bạn.';

  @override
  String get loginEmailTitle => 'Email';

  @override
  String get loginEmailSignIn => 'Đăng nhập';

  @override
  String get loginEmailSignUp => 'Tạo tài khoản';

  @override
  String get loginEmailHint => 'Dùng email/mật khẩu nếu không muốn chọn Google.';

  @override
  String get loginEmailInvalid => 'Nhập email hợp lệ';

  @override
  String get loginPasswordInvalid => 'Mật khẩu tối thiểu 6 ký tự';

  @override
  String get loginForgotPassword => 'Quên mật khẩu?';

  @override
  String get registerTitle => 'Tạo tài khoản';

  @override
  String get registerSubtitle => 'Thiết lập hồ sơ và đồng bộ dữ liệu.';

  @override
  String get registerButton => 'Tạo tài khoản';

  @override
  String get registerPassword => 'Mật khẩu';

  @override
  String get registerConfirmPassword => 'Nhập lại mật khẩu';

  @override
  String get registerPasswordHelper => 'Mật khẩu tối thiểu 8 ký tự.';

  @override
  String get registerEmailInvalid => 'Nhập email hợp lệ.';

  @override
  String get registerPasswordMismatch => 'Mật khẩu không khớp.';

  @override
  String get registerPasswordShort => 'Mật khẩu tối thiểu 8 ký tự.';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String get profileSubtitle => 'Xem nhanh thông tin cá nhân.';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileGenderLabel => 'Giới tính';

  @override
  String get profileDobLabel => 'Ngày sinh';

  @override
  String get profileJobLabel => 'Nghề nghiệp';

  @override
  String get profileJobPlaceholder => 'Ví dụ: Designer, Engineer';

  @override
  String get profileGenderMale => 'Nam';

  @override
  String get profileGenderFemale => 'Nữ';

  @override
  String get profileGenderOther => 'Khác';

  @override
  String get profileGenderPreferNotToSay => 'Không muốn tiết lộ';

  @override
  String get profileSelectDob => 'Chọn ngày';

  @override
  String get profileAgeLabel => 'Tuổi';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Mật khẩu';

  @override
  String get fieldName => 'Họ tên';

  @override
  String get fieldFirstName => 'Họ';

  @override
  String get fieldLastName => 'Tên';

  @override
  String get fieldBio => 'Giới thiệu';

  @override
  String get fieldDay => 'Ngày';

  @override
  String get fieldMonth => 'Tháng';

  @override
  String get fieldAge => 'Tuổi';

  @override
  String get fieldYear => 'Năm';

  @override
  String get yearsOld => 'tuổi';

  @override
  String get onboardingTermsPrefix => 'Khi tiếp tục, bạn đồng ý với ';

  @override
  String get onboardingAuthTitle => 'Chào mừng bạn!';

  @override
  String get onboardingAuthSubtitle => 'Đăng nhập để tiếp tục.';

  @override
  String get onboardingAuthForgot => 'Quên mật khẩu?';

  @override
  String get onboardingAuthLogin => 'Đăng nhập';

  @override
  String get onboardingAuthDivider => 'hoặc tiếp tục';

  @override
  String get onboardingAuthFooterPrefix => 'Chưa có tài khoản?';

  @override
  String get onboardingAuthFooterAction => 'Tạo mới';

  @override
  String get onboardingAuthSavedName => 'Tài khoản đã lưu';

  @override
  String get onboardingAuthSavedEmail => 'user@drugcabinet.app';

  @override
  String get onboardingAuthGoogle => 'Tiếp tục với Google';

  @override
  String get onboardingAuthError => 'Thông tin đăng nhập chưa đúng';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu';

  @override
  String get forgotPasswordDescription => 'Nhập email để nhận liên kết đặt lại.';

  @override
  String get forgotPasswordEmailLabel => 'E-mail';

  @override
  String get forgotPasswordSend => 'Gửi email đặt lại';

  @override
  String get forgotPasswordEmailSent => 'Đã gửi email. Kiểm tra hộp thư.';

  @override
  String get forgotPasswordSendFailed => 'Không gửi được email. Vui lòng thử lại.';

  @override
  String get errorAuthUserNotFound => 'Không tìm thấy tài khoản.';

  @override
  String get errorAuthInvalidPassword => 'Mật khẩu không đúng. Thử lại.';

  @override
  String get errorAuthUserExists => 'Email này đã được đăng ký.';

  @override
  String get errorAuthGenericSignin => 'Đăng nhập thất bại. Vui lòng thử lại.';

  @override
  String get errorAuthGenericSignup => 'Đăng ký thất bại. Vui lòng thử lại.';

  @override
  String get commonNext => 'Tiếp tục';

  @override
  String get commonSkip => 'Bỏ qua';

  @override
  String get commonAllow => 'Cho phép';

  @override
  String get commonGetStarted => 'Bắt đầu';

  @override
  String get settingsAvatarCamera => 'Máy ảnh';

  @override
  String get settingsAvatarGallery => 'Thư viện';

  @override
  String get settingsDeleteAccount => 'Xóa tài khoản';

  @override
  String get settingsDeleteAccountDesc => 'Xóa tài khoản vĩnh viễn';

  @override
  String get aboutAppTitle => 'Tủ Thuốc Gia Đình';

  @override
  String get aboutAppDesc => 'Ứng dụng quản lý thuốc thông minh cho gia đình. Sắp xếp thuốc, theo dõi hạn sử dụng, đặt nhắc nhở và giữ cho gia đình bạn khỏe mạnh.';

  @override
  String get aboutSupportCta => 'Nếu bạn thấy ứng dụng hữu ích, hãy cân nhắc hỗ trợ nhà phát triển để giúp chúng tôi tiếp tục cải thiện!';

  @override
  String get aboutBankTitle => 'Chuyển khoản Ngân hàng';

  @override
  String get aboutBankLabel => 'Ngân hàng';

  @override
  String get aboutAccountLabel => 'Số tài khoản';

  @override
  String get aboutAccountCopied => 'Đã sao chép số tài khoản!';

  @override
  String get aboutQrSaved => 'Đã lưu mã QR vào thư viện!';

  @override
  String get aboutEmailLabel => 'Liên hệ';

  @override
  String get aboutThankYou => 'Cảm ơn bạn đã sử dụng Tủ Thuốc Gia Đình! Sự hỗ trợ của bạn rất có ý nghĩa với chúng tôi.';

  @override
  String get permissionsTitle => 'Quyền truy cập';

  @override
  String get permissionsDesc => 'Chúng tôi cần một số quyền để mang đến trải nghiệm tốt nhất cho bạn.';

  @override
  String get onboardingMicrophoneTitle => 'Truy cập Microphone';

  @override
  String get onboardingMicrophoneDesc => 'Để sử dụng tính năng ghi âm và ghi chú bằng giọng nói.';

  @override
  String get onboardingLocationTitle => 'Truy cập Vị trí';

  @override
  String get onboardingLocationDesc => 'Để tìm nhà thuốc gần bạn khi cần.';

  @override
  String get onboardingAction => 'Tiếp tục';

  @override
  String get onboardingWelcomeDesc => 'Người bạn đồng hành sức khỏe gia đình';

  @override
  String get onboardingFeature1 => 'Theo dõi thuốc & hạn sử dụng';

  @override
  String get onboardingFeature2 => 'Đặt nhắc nhở uống thuốc';

  @override
  String get onboardingFeature3 => 'Quản lý hồ sơ sức khỏe gia đình';

  @override
  String get settingsLogout => 'Đăng xuất';

  @override
  String get settingsLanguageSystem => 'Hệ thống';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageVietnamese => 'Tiếng Việt';

  @override
  String get addMedicineTitle => 'Thêm Thuốc';

  @override
  String get addStep1Title => 'Thông tin cơ bản';

  @override
  String get addStep1Desc => 'Nhập thông tin thuốc';

  @override
  String get addStep2Title => 'Chi tiết tồn kho';

  @override
  String get addStep2Desc => 'Số lượng và vị trí lưu trữ';

  @override
  String get addStep3Title => 'Xem lại';

  @override
  String get addStep3Desc => 'Xác nhận thông tin';

  @override
  String get addFieldName => 'Tên thuốc';

  @override
  String get addFieldBrand => 'Tên thương hiệu';

  @override
  String get addFieldForm => 'Dạng bào chế';

  @override
  String get addFieldStrength => 'Hàm lượng';

  @override
  String get addFieldGroup => 'Danh mục';

  @override
  String get addFieldPrescription => 'Cần kê đơn';

  @override
  String get addFieldForChildren => 'Phù hợp cho trẻ em';

  @override
  String get addFieldCabinet => 'Tủ lưu trữ';

  @override
  String get addFieldQuantity => 'Số lượng';

  @override
  String get addFieldUnit => 'Đơn vị';

  @override
  String get addFieldExpiry => 'Ngày hết hạn';

  @override
  String get addFieldLocation => 'Ghi chú vị trí';

  @override
  String get addFieldLocationHint => 'VD: Ngăn trên, hộc trái';

  @override
  String get addButtonSave => 'Lưu thuốc';

  @override
  String get medicineDetailTitle => 'Chi tiết Thuốc';

  @override
  String get medicineDetailQuantity => 'Số lượng';

  @override
  String get medicineDetailExpiry => 'Hết hạn';

  @override
  String medicineDetailDaysLeft(int days) {
    return 'Còn $days ngày';
  }

  @override
  String get medicineDetailExpired => 'Đã hết hạn';

  @override
  String get medicineDetailExpiringSoon => 'Sắp hết hạn';

  @override
  String get medicineDetailTakeDose => 'Uống thuốc';

  @override
  String get medicineDetailAddStock => 'Thêm số lượng';

  @override
  String get medicineDetailEdit => 'Sửa';

  @override
  String get medicineDetailDelete => 'Xóa';

  @override
  String get medicineDetailDeleteConfirm => 'Xóa thuốc này?';

  @override
  String medicineDetailDeleteMessage(String name) {
    return 'Thuốc $name sẽ bị xóa khỏi tủ thuốc của bạn.';
  }

  @override
  String get scheduleEmpty => 'Chưa có lịch nào';

  @override
  String get scheduleMarkComplete => 'Đánh dấu hoàn thành';

  @override
  String get scheduleDeleteConfirm => 'Xóa lịch này?';

  @override
  String get addScheduleTitle => 'Lịch mới';

  @override
  String get addScheduleMedicine => 'Thuốc';

  @override
  String get addScheduleFor => 'Cho';

  @override
  String get addScheduleFamilyAll => 'Cả gia đình';

  @override
  String get addScheduleDosage => 'Liều lượng';

  @override
  String get addScheduleFrequency => 'Tần suất';

  @override
  String get addScheduleTimes => 'Thời gian nhắc';

  @override
  String get addScheduleDuration => 'Thời gian';

  @override
  String get addScheduleStart => 'Ngày bắt đầu';

  @override
  String get addScheduleEnd => 'Ngày kết thúc';

  @override
  String get addScheduleSubtract => 'Tự động trừ khỏi tồn kho';

  @override
  String get addScheduleSave => 'Lưu lịch';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonDelete => 'Xóa';

  @override
  String get historyEmpty => 'Chưa có lịch sử';

  @override
  String get historyToday => 'Hôm nay';

  @override
  String get historyYesterday => 'Hôm qua';

  @override
  String get historyFilterTake => 'Đã uống';

  @override
  String get historyFilterAdd => 'Đã thêm';

  @override
  String get historyFilterDispose => 'Đã bỏ';

  @override
  String get historyActionTake => 'Đã uống';

  @override
  String get historyActionAdd => 'Đã bổ sung';

  @override
  String get historyActionDispose => 'Đã bỏ';

  @override
  String get historyActionExpired => 'Hết hạn';

  @override
  String get drugRefSearch => 'Tìm hoạt chất...';

  @override
  String get drugRefEmpty => 'Không tìm thấy thuốc';

  @override
  String get drugRefIndications => 'Chỉ định';

  @override
  String get drugRefSafety => 'Thông tin an toàn';

  @override
  String get drugRefSideEffects => 'Tác dụng phụ';

  @override
  String get drugRefWarnings => 'Cảnh báo đặc biệt';

  @override
  String get drugRefDosing => 'Hướng dẫn liều dùng';

  @override
  String get drugRefMaxSingle => 'Liều tối đa 1 lần';

  @override
  String get drugRefMaxDaily => 'Liều tối đa/ngày';

  @override
  String get drugRefMinInterval => 'Khoảng cách tối thiểu';

  @override
  String get drugRefChildMax => 'Max trẻ em (theo kg)';

  @override
  String get scannerBarcode => 'Quét mã vạch';

  @override
  String get scannerText => 'Quét nhãn/văn bản';

  @override
  String get scannerManual => 'Thêm thủ công';

  @override
  String get scannerCameraHint => 'Hướng camera vào mã vạch hoặc nhãn thuốc';

  @override
  String get familyTitle => 'Thành viên gia đình';

  @override
  String get familyAdd => 'Thêm thành viên';

  @override
  String get familyEmpty => 'Chưa có thành viên nào';

  @override
  String familyAge(int age) {
    return '$age tuổi';
  }

  @override
  String get emergencyTitle => 'Bộ dụng cụ Cấp cứu';

  @override
  String get emergencyAdd => 'Tạo bộ mới';

  @override
  String get emergencyEmpty => 'Chưa có bộ dụng cụ';

  @override
  String emergencyItems(int count) {
    return '$count mục';
  }

  @override
  String get scannerStartScanning => 'Bắt đầu quét';

  @override
  String get scannerStopScanning => 'Dừng quét';

  @override
  String get scannerComingSoon => 'Tính năng camera sẽ sớm có';

  @override
  String get familyAddComingSoon => 'Sắp ra mắt';

  @override
  String get familyChild => 'Trẻ em';

  @override
  String get familyElderly => 'Người cao tuổi';

  @override
  String get commonHours => 'giờ';

  @override
  String get kitTravelName => 'Kit du lịch';

  @override
  String get kitPresetPainRelief => 'Giảm đau';

  @override
  String get kitPresetBandages => 'Băng gạc';

  @override
  String get kitPresetAntiseptic => 'Sát trùng';

  @override
  String get safetyWarningTitle => 'Cảnh báo An toàn';

  @override
  String get safetyWarningProceed => 'Vẫn tiếp tục';

  @override
  String get safetyWarningCancel => 'Hủy';

  @override
  String safetyExceedsSingleDose(String max) {
    return 'Vượt liều tối đa một lần ($max mg)';
  }

  @override
  String safetyExceedsDailyDose(String max) {
    return 'Vượt giới hạn ngày ($max mg)';
  }

  @override
  String safetyIntervalTooShort(String hours, String mins) {
    return 'Chỉ ${hours}h ${mins}p kể từ liều trước';
  }

  @override
  String safetyExceedsChildDose(String weight) {
    return 'Vượt giới hạn trẻ em cho ${weight}kg';
  }

  @override
  String safetyExceedsElderlyDose(String max) {
    return 'Gần giới hạn người cao tuổi ($max mg/ngày)';
  }

  @override
  String safetyMissingWeight(String name) {
    return 'Thiếu cân nặng cho $name';
  }

  @override
  String get safetyNoMonograph => 'Không có thông tin liều dùng cho thuốc này';

  @override
  String safetyAllergy(String name, String ingredient) {
    return '$name có thể dị ứng với $ingredient';
  }

  @override
  String get safetyPregnancy => 'Cảnh báo cho phụ nữ mang thai';

  @override
  String get safetyBreastfeeding => 'Cảnh báo cho phụ nữ cho con bú';

  @override
  String safetyLiver(String name) {
    return '$name có vấn đề về gan - cần thận trọng';
  }

  @override
  String safetyKidney(String name) {
    return '$name có vấn đề về thận - cần thận trọng';
  }

  @override
  String safetyChronic(String name, String condition) {
    return '$name có $condition - kiểm tra tương tác';
  }

  @override
  String healthTwinScore(int score) {
    return '$score% Sẵn sàng';
  }

  @override
  String get healthTwinComplete => 'Đầy đủ!';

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
  String get permissionCameraRequired => 'Cần quyền truy cập camera';

  @override
  String get permissionStorageRequired => 'Cần quyền truy cập bộ nhớ';

  @override
  String appVersion(String version) {
    return 'Tủ Thuốc Gia Đình v$version';
  }

  @override
  String get prescriptionReviewTitle => 'Xem đơn thuốc';

  @override
  String get prescriptionFromPrescription => 'Từ đơn thuốc';

  @override
  String get prescriptionSaveAll => 'Lưu tất cả';

  @override
  String get prescriptionInfo => 'Thông tin đơn thuốc';

  @override
  String get cameraPreview => 'Xem trước Camera';

  @override
  String get selectDate => 'Chọn ngày';

  @override
  String get selectMedicine => 'Chọn thuốc';

  @override
  String get healthTwinOtherRecommendations => 'Gợi ý khác';

  @override
  String get healthTwinHighPriority => 'ƯU TIÊN CAO';

  @override
  String get healthTwinInStock => 'Có sẵn';

  @override
  String get healthTwinLowStock => 'Sắp hết';

  @override
  String get healthTwinNoExpiry => 'Không có hạn sử dụng';

  @override
  String get premiumBestValue => 'GIÁ TỐT NHẤT';

  @override
  String get premiumNoAds => 'Không quảng cáo';

  @override
  String get takeDose => 'Uống thuốc';

  @override
  String get addStock => 'Thêm tồn kho';

  @override
  String get alertExpiringSoon => 'Sắp hết hạn';

  @override
  String get alertLowStock => 'Sắp hết';

  @override
  String get editName => 'Tên thuốc';

  @override
  String get editBrand => 'Tên thương hiệu';

  @override
  String get editStrength => 'Hàm lượng';

  @override
  String get editForm => 'Dạng bào chế';

  @override
  String get editGroup => 'Nhóm thuốc';

  @override
  String get editNotes => 'Ghi chú';

  @override
  String get editPrescription => 'Cần đơn thuốc';

  @override
  String get editPrescriptionHint => 'Thuốc này cần đơn của bác sĩ';

  @override
  String get editForChildren => 'An toàn cho trẻ em';

  @override
  String get editForChildrenHint => 'Thuốc này phù hợp với trẻ em';

  @override
  String get editSaveSuccess => 'Đã cập nhật thuốc';

  @override
  String alertExpiresInDays(int days) {
    return 'Hết hạn sau $days ngày';
  }

  @override
  String alertExpiredDaysAgo(int days) {
    return 'Đã hết hạn $days ngày';
  }

  @override
  String alertRemainingQty(String qty) {
    return 'Còn $qty';
  }

  @override
  String get familyAddTitle => 'Thêm thành viên';

  @override
  String get familyEditTitle => 'Chỉnh sửa thành viên';

  @override
  String get familyName => 'Tên';

  @override
  String get familyAgeLabel => 'Tuổi';

  @override
  String get familyRelationship => 'Quan hệ';

  @override
  String get familyRelSelf => 'Bản thân';

  @override
  String get familyRelSpouse => 'Vợ/Chồng';

  @override
  String get familyRelChild => 'Con';

  @override
  String get familyRelParent => 'Cha/Mẹ';

  @override
  String get familyRelSibling => 'Anh/Chị/Em';

  @override
  String get familyRelGrandparent => 'Ông/Bà';

  @override
  String get familyRelOther => 'Khác';

  @override
  String get familyIsChild => 'Là trẻ em';

  @override
  String get familyIsChildHint => 'Dưới 12 tuổi, cần liều lượng đặc biệt';

  @override
  String get familyIsElderly => 'Là người cao tuổi';

  @override
  String get familyIsElderlyHint => 'Từ 65 tuổi, có thể cần điều chỉnh liều';

  @override
  String get familyHealthInfo => 'Thông tin sức khỏe';

  @override
  String get familyAllergies => 'Dị ứng';

  @override
  String get familyAllergiesHint => 'VD: Penicillin, Aspirin';

  @override
  String get familyConditions => 'Bệnh mãn tính';

  @override
  String get familyConditionsHint => 'VD: Tiểu đường, Cao huyết áp';

  @override
  String get familyNotes => 'Ghi chú';

  @override
  String get familySave => 'Lưu thay đổi';

  @override
  String get familyAddButton => 'Thêm thành viên';

  @override
  String get familyDeleteTitle => 'Xóa thành viên?';

  @override
  String familyDeleteMessage(String name) {
    return 'Bạn có chắc muốn xóa $name? Thao tác này không thể hoàn tác.';
  }

  @override
  String get familyDeleteConfirm => 'Xóa';

  @override
  String get kitDetailTitle => 'Chi tiết bộ kit';

  @override
  String get kitNotFound => 'Không tìm thấy kit';

  @override
  String get kitItems => 'Danh sách';

  @override
  String get kitItemNameHint => 'Tên vật phẩm (VD: Paracetamol)';

  @override
  String get kitDeleteItemTitle => 'Xóa vật phẩm?';

  @override
  String kitDeleteItemMessage(String name) {
    return 'Xóa $name khỏi kit?';
  }

  @override
  String get kitFullyPacked => 'Đã đóng gói!';

  @override
  String get kitPackingProgress => 'Tiến độ đóng gói';

  @override
  String get kitReadyToGo => 'Sẵn sàng lên đường';

  @override
  String kitItemsRemaining(int count) {
    return 'Còn $count vật phẩm';
  }

  @override
  String get emergencySelectType => 'Chọn loại kit';

  @override
  String get kitCarName => 'Kit ô tô';

  @override
  String get kitKidsName => 'Kit trẻ em';

  @override
  String get kitElderlyName => 'Kit người cao tuổi';

  @override
  String get kitCustomName => 'Kit tùy chỉnh';

  @override
  String get kitPresetFeverReducer => 'Hạ sốt';

  @override
  String get familyYearOfBirth => 'Năm sinh';

  @override
  String get familyWeight => 'Cân nặng (kg)';

  @override
  String get familyLiverIssue => 'Vấn đề gan';

  @override
  String get familyLiverIssueHint => 'Có bệnh gan hoặc suy gan';

  @override
  String get familyKidneyIssue => 'Vấn đề thận';

  @override
  String get familyKidneyIssueHint => 'Có bệnh thận hoặc suy thận';

  @override
  String get familyPregnant => 'Đang mang thai';

  @override
  String get familyPregnantHint => 'Hiện đang mang thai';

  @override
  String get familyBreastfeeding => 'Đang cho con bú';

  @override
  String get familyBreastfeedingHint => 'Hiện đang cho con bú';
}
