# Tủ thuốc gia đình (Flutter) / Family Drug Cabinet (Flutter)

> **Bản làm dở, đã dừng phát triển và được lưu trữ.** App liên quan tới y tế nên không phát hành trên các kho ứng dụng. Bản Android đầy đủ hơn nằm ở kho [familyDrugCarbinet](https://github.com/BuiKent/familyDrugCarbinet) (Kotlin).
>
> **Unfinished, archived and no longer developed.** As a health-related app it is not published on app stores. The more complete Android version is the [familyDrugCarbinet](https://github.com/BuiKent/familyDrugCarbinet) repository (Kotlin).

## Có gì trong mã nguồn / What is here

- Tủ thuốc theo nhóm, tìm kiếm, lịch sử / Cabinet by group, search, history
- Quét thuốc và đơn thuốc bằng camera (ML Kit) / Camera scanning of medicines and prescriptions (ML Kit)
- Thành viên gia đình, túi thuốc khẩn cấp / Family members, emergency kits
- Lịch uống thuốc. **Chưa có thông báo nhắc giờ của hệ thống** / Dose schedule. **System reminders are not implemented**

## Lưu ý y tế / Medical notice

Dữ liệu thuốc và tương tác thuốc trong `assets/data` chỉ để minh họa, chưa được thẩm định; không dùng để quyết định điều trị. App không thay lời khuyên của bác sĩ, dược sĩ.

The drug and interaction data in `assets/data` is illustrative and has not been clinically validated; do not use it for treatment decisions. The app does not replace advice from a doctor or pharmacist.

## Build

Flutter với Dart 3.10.3 trở lên / Flutter with Dart 3.10.3 or later.

```bash
flutter pub get
flutter run
```

Hãy thay cấu hình Firebase và ID AdMob bằng của bạn. / Replace the Firebase configuration and AdMob IDs with your own.

## Ủng hộ / Support

App miễn phí. Nếu thấy có ích, bạn có thể mời tác giả một ly cà phê: quét mã VietQR bằng app ngân hàng, hoặc gửi qua PayPal.

App is free. If you find it useful, you can buy the author a coffee by VietQR (Vietnamese banking apps) or PayPal.

- PayPal: [drson.hmu@gmail.com](https://www.paypal.com/donate/?business=drson.hmu%40gmail.com&no_recurring=0&currency_code=USD)
- Vietcombank: 1055988074

<img src="docs/donate/vietqr.png" alt="VietQR" width="280">

## Giấy phép / License

[MIT](LICENSE)
