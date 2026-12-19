# Spa Bảo Thy — Mobile App (Flutter FE)

Ứng dụng di động quản lý vận hành & đặt lịch **Spa Bảo Thy** (5 vai trò: **Chủ Spa**, **Quản lý**, **Lễ tân**, **Kỹ thuật viên**, **Khách hàng**) được xây dựng bằng **Flutter 3.50 / Dart 3.14** theo hệ thiết kế **vàng–kem (`Be Vietnam Pro`)**.

---

## Tài liệu dự án (đọc trước khi tiếp tục phát triển)
- **[AGENTS.md](AGENTS.md)** — **Luật dự án luôn bật**: Stack Flutter 3.50, hệ thiết kế vàng–kem, quy tắc ưu tiên Word, đường dẫn SDK/Emulator local và quy trình tự cập nhật docs.
- **[.agents/skills/](.agents/skills/)** — **Bộ 12 Agent Skills** (9 skills chính chủ `flutter/skills`, `ui-ux-pro-max`, `create-spa-feature`, `android-emulator-qa`).
- **[docs/PROGRESS.md](docs/PROGRESS.md)** — **File tiến trình**: Đã hoàn thành màn nào, còn lại màn nào, map 1-1 với 70 ảnh trong `giaodien/` và việc cần làm tiếp theo.
- **[docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md)** — **Kế hoạch 6 đợt** hoàn thành toàn bộ FE.
- **[docs/BUSINESS_RULES.md](docs/BUSINESS_RULES.md)** — **File quy tắc**: Tổng hợp `QD01–QD23`, `NT01–NT53`, quy tắc ưu tiên khi ảnh cũ khác đặc tả Word và quy ước code Flutter 3.50.
- **[docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md)** — **File format & UI Kit**: Chuẩn màu vàng–kem, typography `Be Vietnam Pro`, tỷ lệ `390×844dp` và danh mục 15 widget dùng chung.
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — **Cấu trúc hiện tại**: Cây thư mục `lib/`, kiến trúc 7 lớp tách biệt, tài khoản demo và luồng liên thông dữ liệu xuyên vai trò.

## Chạy nhanh
```powershell
flutter pub get
dart analyze lib test
flutter test

# Xem trên Chrome (có khung 390x844dp & thanh DEMO FE)
flutter run -d chrome

# Hoặc chạy trên máy ảo Android
flutter emulators --launch Pixel_7
flutter run
```
