# AGENTS.md — Quy tắc dự án Flutter FE Spa Bảo Thy (`spa_bao_thy`)

> File luật dự án **luôn bật** cho mọi phiên làm việc với kho mã nguồn `Spa/`.
> Đọc nhanh bản đồ `docs/` ở Mục 6 trước khi chỉnh sửa bất kỳ màn hình hay nghiệp vụ nào.

---

## 1. Phạm vi & Tech Stack cố định
- **Phạm vi**: Flutter Frontend (FE) tương tác hoàn chỉnh cho **5 vai trò** (`Quản lý`, `Lễ tân`, `KTV`, `Chủ Spa`, `Khách hàng`), dùng dữ liệu mẫu 2 chi nhánh (`CN Quận 3`, `CN Thủ Đức`) và `InMemorySpaRepository`. **Không kết nối Backend/API/DB/thanh toán/Wi‑Fi thật** ở giai đoạn này.
- **SDK & Môi trường local**:
  - Flutter `3.50.1` (`D:\Download\App_data\flutter_windows_3.50.1-stable\flutter`)
  - Dart `3.14.0`
  - JDK 21 (`D:\Download\App_data\jdk_21`)
  - Android SDK `36.0.0` (`C:\Users\Tri Nguyen\AppData\Local\Android\Sdk`)
  - Máy ảo Android: `Pixel_7` (khuyến nghị), `Medium_Phone_API_37.0`
  - Android Package ID: `com.spabaothy.spa_bao_thy`
- **Quy ước Dart/Flutter bắt buộc**:
  - **LUÔN dùng** `import 'package:material_ui/material_ui.dart';` (KHÔNG dùng `package:flutter/material.dart` vì bị deprecate từ Flutter 3.47).
  - **LUÔN dùng** null-aware list element `?widget` thay cho `if (widget != null) widget!`.
  - **Font `BeVietnamPro` đóng gói offline** trong `assets/fonts/` (5 weights `400..800`). **KHÔNG cài `google_fonts` hay các plugin native cần Windows Developer Mode symlink**.
  - State management: `SpaAppState` (`ChangeNotifier`) + `SpaAppScope` (`InheritedNotifier`) gọi qua interface `SpaRepository` (tách 7 lớp chuẩn sẵn cho gắn Backend sau này).

---

## 2. Hệ thiết kế bắt buộc (Chuẩn `giaodien/Formatchinh.png`)
- **Bảng màu vàng–kem (không giữ màu xanh lá/xanh dương từ ảnh cũ)**:
  - Vàng chính `#C58A22` · Vàng đậm nút chính `#9A610F` · Vàng nhạt `#F6DEAB`
  - Nền kem `#FFF9EF` · Nền thẻ `#FFFCF7` · Nền nhấn ấm `#FDF3E1`
  - Chữ chính `#30231D` · Chữ phụ `#705D50`
  - Ngữ nghĩa trạng thái: Lỗi = **đỏ** (`#C63D2F`), Cảnh báo = **cam** (`#D97706`), Trung tính = **xám** (`#6E655F`), Hoạt động/Hoàn tất = **vàng đồng** (`#9A610F`).
- **Typography (`BeVietnamPro`)**: Tiêu đề màn `~20sp` · Tiêu đề mục `16sp` · Nội dung `13–14sp` · Nhãn phụ `10–12sp` · Số KPI nổi bật `20–22sp`. Không phóng to chữ/thẻ để lấp khoảng trống.
- **Kích thước & Chống tràn (`390×844dp`)**:
  - Lề ngang chuẩn `16dp` (`SpaSpacing.pagePadding`), dùng `SafeArea`, thẻ chấm công `116–124dp`, thanh điều hướng đáy cố định `64–72dp` (`68dp`).
  - Mọi `Text` trong `Row` bắt buộc bọc `Expanded` hoặc `Flexible` kèm `maxLines` & `TextOverflow.ellipsis` để không overflow cả trên màn nhỏ lẫn font test `Ahem`.
  - Không bao giờ dùng ảnh chụp màn hình làm nền thay cho widget Flutter thật.

---

## 3. Bố cục điều hướng 5 vai trò & Trang chủ dùng chung
- **Lễ tân / KTV / Quản lý** dùng **1 bộ component Trang chủ duy nhất (`B01`)** theo đúng thứ tự:
  `Header thương hiệu` → `Thẻ chấm công` → `4 lối vào (Lịch làm việc, Kỳ lương, Yêu cầu, Lịch sử công)` → `3 KPI theo vai trò` → `Công việc được giao` + `Thanh đáy cố định 5 tab`.
  - Tab giữa thanh đáy lần lượt: Lễ tân = `Đặt lịch`, KTV = `Lượt phục vụ`, Quản lý = `Điều hành`.
- **Chủ Spa (OWNER)**: 5 tab cố định `Doanh thu` · `Cần duyệt` · `Quản lý` · `Tin nhắn` · `Cá nhân`.
- **Khách hàng**: `Khám phá` · `Lịch hẹn` · `Cá nhân` (dựng theo `KH01–KH04` trên cùng UI Kit vàng–kem).

---

## 4. Quy tắc nghiệp vụ cốt lõi (Ưu tiên Word hơn ảnh cũ — `C.1`)
1. **Ca làm & Chấm công (`QD01–QD03`)**: `Ca 1: 08:30–14:00`, `Ca 2: 13:30–19:00`, `Ca phát sinh` ngang hàng. Gợi ý `9 người` **không khóa trần**; ca trống chỉ hiện `+ Xếp ca`, ca có người hiện cả `Xếp ca` & `Chỉnh sửa ca`. Trong ca đang chạy (`10:00`): đã vào chưa ra là `Đang làm` (không báo thiếu giờ ra, khóa nhập giờ ra tương lai). Sửa công giữ mốc gốc & lý do bắt buộc.
2. **Lịch hẹn & KTV (`QD04–QD08`, `QD12–QD14`)**:
   - **Lưới mốc 30p & công thức 15p dọn**: Các mốc giờ hiển thị khi đặt cách nhau **30 phút** (`08:30, 09:00, 09:30, 10:00, 10:30...`). Tổng thời gian chiếm phòng/giường của 1 lượt = **`thời lượng dịch vụ + 15 phút dọn`**. Mốc tiếp theo cho cùng phòng/giường phải **`≥ thời điểm dọn xong`** và làm tròn lên mốc 30p kế tiếp (VD: dịch vụ `30p` đặt `09:30` → làm xong `10:00`, dọn xong `10:15` → **ẩn/khóa mốc `10:00`**, chỉ hiển thị từ **`10:30`** cho tài nguyên đó; chỉ hiện `10:00` nếu còn phòng/giường + KTV khác hoàn toàn rảnh).
   - Online giữ chỗ 10p / cọc 30%, nhắc trễ 15p / Không đến từ phút 30, hủy ≥ 2h hoàn 80%. **KTV không tự bấm hoàn thành** — Lễ tân ghi bắt đầu/hoàn thành thay KTV.
3. **Bill đã xóa (`QD10–QD11`, `QD20`)**: Lễ tân xóa ngay kèm lý do → `0đ` doanh thu, tiền đã thu nằm dòng `Bill đã xóa – chờ đối soát`, vào `Cần kiểm tra` (Chủ) & `Nhật ký` (Quản lý) để xác nhận độc lập — **không có duyệt/từ chối xóa**. Phiếu chốt ca bất biến.
4. **Kho & Kiểm kê (`QD17`)**: Kho 3 tab (`Tồn kho`, `Đặt hàng`, `Lịch sử`); `Kiểm kê cuối ca` tách riêng trong Điều hành. Chủ duyệt đề nghị **không tăng tồn**; chỉ **Phiếu nhập thực tế** mới tăng tồn.
5. **Lương & Chính sách (`QD18`)**: Quản lý **không lưu trực tiếp** mức áp dụng (kể cả Phạt & Ngày lễ) — mọi loại đi qua `Tạo đề xuất → Xem trước → Gửi Chủ Spa duyệt → Lịch sử dùng chung`.
6. **Phạm vi chi nhánh (`QD19`, `NT46`)**: Quản lý khóa cứng 1 chi nhánh (`CN Quận 3`), không có `Tất cả chi nhánh` hay `Chuyển chi nhánh`.

---

## 5. Chuẩn tiếng Việt & Kiểm chứng bắt buộc
- Tất cả nhãn UI, thông báo lỗi, trạng thái và dữ liệu mẫu viết bằng **tiếng Việt có dấu chuẩn**; mọi ô tìm kiếm hỗ trợ khớp cả có dấu và không dấu qua `SpaFormatters.normalizeSearch`.
- Trước khi kết thúc bất kỳ thay đổi code nào, **bắt buộc chạy**:
  ```powershell
  dart analyze lib test
  flutter test
  ```
  Phải đạt **`No issues found!`** và **`All tests passed!`**.

---

## 6. Bản đồ tài liệu `docs/` & Skills `.agents/skills/`
- `docs/PROGRESS.md` — **Tiến trình sống**: danh sách ảnh đã hoàn thành vs còn lại (phải cập nhật ngay sau khi xong mỗi module!).
- `docs/PROJECT_PLAN.md` — Kế hoạch 6 đợt hoàn thành toàn bộ FE.
- `docs/BUSINESS_RULES.md` — Tổng hợp chi tiết `QD01–QD23`, `NT01–NT53` và quy ước kỹ thuật.
- `docs/DESIGN_SYSTEM.md` — Bảng màu, typography, kích thước và danh mục 15 widget UI Kit.
- `docs/ARCHITECTURE.md` — Cây thư mục `lib/`, kiến trúc 7 lớp, tài khoản demo và luồng liên thông dữ liệu.
- `.agents/skills/` — Bộ **12 skills** gồm 9 skills chính chủ `flutter/skills`, `ui-ux-pro-max`, `create-spa-feature` và `android-emulator-qa`.
