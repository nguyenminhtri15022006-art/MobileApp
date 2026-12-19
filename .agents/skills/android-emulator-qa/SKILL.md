---
name: android-emulator-qa
description: >-
  Quy trình build APK debug, khởi chạy máy ảo Android (Pixel_7 / Medium_Phone_API_37.0),
  cài đặt ứng dụng Spa Bảo Thy (com.spabaothy.spa_bao_thy), chụp ảnh màn hình bằng ADB
  và kiểm tra trực quan giao diện vàng–kem, font Be Vietnam Pro và chống overflow.
---

# Android Emulator QA — Spa Bảo Thy (`com.spabaothy.spa_bao_thy`)

## 1. Thông tin môi trường máy local
- **Flutter SDK**: `D:\Download\App_data\flutter_windows_3.50.1-stable\flutter`
- **JDK 21**: `D:\Download\App_data\jdk_21`
- **Android SDK**: `C:\Users\Tri Nguyen\AppData\Local\Android\Sdk` (Android SDK 36.0.0)
- **ADB**: `C:\Users\Tri Nguyen\AppData\Local\Android\Sdk\platform-tools\adb.exe`
- **Máy ảo có sẵn**: `Pixel_7` (khuyến nghị), `Medium_Phone_API_37.0`
- **Application ID**: `com.spabaothy.spa_bao_thy` *(độc lập, không ghi đè app khác có package name khác trên máy ảo)*

---

## 2. Kiểm tra trước khi build
```powershell
dart analyze lib test
flutter test
```
Chỉ tiến hành build Android khi phân tích tĩnh **0 issues** và toàn bộ test **PASS**.

## 3. Bật máy ảo & Build cài đặt APK Debug
```powershell
# 1. Bật máy ảo Pixel_7 (nếu chưa mở)
flutter emulators --launch Pixel_7

# 2. Chờ máy ảo lên và kiểm tra thiết bị
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb devices

# 3. Build APK debug
flutter build apk --debug

# 4. Cài APK lên máy ảo (VD: emulator-5554) và mở app
& $adb install -r build\app\outputs\flutter-apk\app-debug.apk
& $adb shell monkey -p com.spabaothy.spa_bao_thy -c android.intent.category.LAUNCHER 1
```
Hoặc chạy trực tiếp chế độ debug có Hot Reload:
```powershell
flutter run -d emulator-5554
```

## 4. Chụp màn hình kiểm tra trực quan (Visual QA)
```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$shotDir = "build\qa_screenshots"
New-Item -ItemType Directory -Force -Path $shotDir | Out-Null

# Chụp màn hình hiện tại của máy ảo
cmd /c "`"$adb`" exec-out screencap -p > $shotDir\screen_01.png"
```
Sau khi chụp, mở ảnh bằng `read_file` để kiểm tra trực quan từng màn hình.

## 5. Checklist nghiệm thu trực quan trên máy ảo
- [ ] **Hệ màu vàng–kem chuẩn `Formatchinh.png`**: nền `#FFF9EF`, thẻ `#FFFCF7`, nút chính gradient `#C58A22 → #9A610F`, chữ nâu `#30231D`; **tuyệt đối không còn màu xanh lá/xanh dương cũ**.
- [ ] **Typography `Be Vietnam Pro`**: dấu tiếng Việt hiển thị sắc nét, không lỗi font/ô vuông, cỡ chữ đúng chuẩn (`20sp` tiêu đề, `16sp` mục, `13–14sp` nội dung, `10–12sp` nhãn phụ).
- [ ] **Không có sọc vàng–đen (RenderFlex overflow)**: kiểm tra cả các hàng chip lọc, bảng 4 cột `Bảng công`, thẻ ca `Xếp ca`, `Thanh đáy 5 tab`.
- [ ] **SafeArea & thanh đáy cố định**: không bị che bởi thanh trạng thái trên cùng hay thanh cử chỉ (gesture bar) dưới cùng của Android.
- [ ] **Liên thông 5 vai trò qua thanh `DEMO FE:`**: chuyển mượt giữa `Lễ tân`, `KTV`, `Quản lý`, `Chủ Spa`, `Khách hàng`, `UI Kit`, và nút `Reset` khôi phục sạch trạng thái.
