# TIẾN TRÌNH DỰ ÁN FE — SPA BẢO THY

> **Cập nhật lần cuối**: 18/12/2026
> **Chất lượng kiểm chứng hiện tại**: `dart analyze lib test` = **0 issues** · `flutter test` = **14/14 PASS** (khung `390×844dp`, không lỗi overflow) · **Android APK debug build PASS** (`com.spabaothy.spa_bao_thy`).
> **Tổng tiến độ**: **HOÀN THÀNH 100% DỰ ÁN FLUTTER FE (6/6 ĐỢT)** — **70 / 70 ảnh tham chiếu (100%)** + đầy đủ toàn bộ các luồng không ảnh (`QL07`, `LT03–LT05`, `LT08`, `KH01–KH04`) + kiểm thử chéo 5 vai trò (`Quản lý`, `KTV`, `Lễ tân`, `Chủ Spa`, `Khách hàng`).

---

## 1. Bảng tiến độ theo từng phân hệ

### ĐÃ HOÀN THÀNH
- [x] **Khởi tạo Flutter & Môi trường**: Project gốc tại `Spa/` (`com.spabaothy.spa_bao_thy`), đóng gói offline 5 weight font `Be Vietnam Pro` trong `assets/fonts/`, không phụ thuộc native plugin symlink (chạy mượt Chrome / Windows / Android `Pixel_7`).
- [x] **Design System & UI Kit vàng–kem**: 14 file trong `lib/core/theme/`, `lib/core/utils/`, `lib/core/widgets/` + màn duyệt [ui_kit_showcase_screen.dart](../lib/features/ui_kit_showcase/ui_kit_showcase_screen.dart).
- [x] **Models + Dữ liệu mẫu 2 chi nhánh + In-Memory Repository**: [spa_models.dart](../lib/models/spa_models.dart), [manager_hr_policy_models.dart](../lib/models/manager_hr_policy_models.dart), [manager_ops_models.dart](../lib/models/manager_ops_models.dart), [reception_models.dart](../lib/models/reception_models.dart), [owner_models.dart](../lib/models/owner_models.dart), [customer_models.dart](../lib/models/customer_models.dart), [spa_booking_slot_helper.dart](../lib/core/utils/spa_booking_slot_helper.dart), [spa_seed_data.dart](../lib/data/spa_seed_data.dart), [manager_hr_policy_seed.dart](../lib/data/manager_hr_policy_seed.dart), [manager_ops_seed.dart](../lib/data/manager_ops_seed.dart), [reception_seed.dart](../lib/data/reception_seed.dart), [owner_seed.dart](../lib/data/owner_seed.dart), [in_memory_spa_repository.dart](../lib/data/in_memory_spa_repository.dart), [spa_app_state.dart](../lib/state/spa_app_state.dart).
- [x] **Xác thực (`TC01–TC06`) & Thanh Demo Role Switcher**: [login_screen.dart](../lib/features/auth/login_screen.dart), [auth_sub_screens.dart](../lib/features/auth/auth_sub_screens.dart), [app.dart](../lib/app.dart).
- [x] **Dùng chung nhân viên (`B01–B08` — 9 ảnh)**:
  - `Formatchinh.png` → [staff_home_tab.dart](../lib/features/shared_staff/staff_home_tab.dart)
  - `Chung/TrangChu/lichlamviec.png` → [work_schedule_screen.dart](../lib/features/shared_staff/work_schedule_screen.dart)
  - `Chung/TrangChu/chamcong.png`, `lichsuchamcong.png` → [attendance_history_screen.dart](../lib/features/shared_staff/attendance_history_screen.dart) + [staff_home_tab.dart](../lib/features/shared_staff/staff_home_tab.dart)
  - `Chung/TrangChu/kyluong.png` → [payroll_screen.dart](../lib/features/shared_staff/payroll_screen.dart)
  - `Chung/TrangChu/taoyeucau.png` → [my_requests_screen.dart](../lib/features/shared_staff/my_requests_screen.dart)
  - `Chung/TacVu/tacvu.png` → [staff_tasks_tab.dart](../lib/features/shared_staff/staff_tasks_tab.dart)
  - `Chung/TinNhan/TinNhan.png` → [staff_messages_tab.dart](../lib/features/shared_staff/staff_messages_tab.dart)
  - `Chung/CaNhan/CaNhan.png` → [staff_profile_tab.dart](../lib/features/shared_staff/staff_profile_tab.dart)
- [x] **Quản lý Cụm 1 (`QL01–QL05`, `QL11` — 22 ảnh)**:
  - `QuanLy/DieuHanh/dieuhanh.png` → [manager_operations_tab.dart](../lib/features/manager/manager_operations_tab.dart)
  - `HoSoNhanVien/` (`dsnv.png`, `hosonhanvien.png`, `chinhsuanv.png`) → [staff_directory_screen.dart](../lib/features/manager/hr_shifts/staff_directory_screen.dart)
  - `XepCa/` (`xepca.png`, `themnvvaoca.png`, `caphatsinh.jpg`) → [shift_scheduling_screen.dart](../lib/features/manager/hr_shifts/shift_scheduling_screen.dart)
  - `BangCongToaSpa/` (`congtoanca.png`, `congtoanca2.png`, `chitiet1cong.png`, `suacong.png`, `dasuacong.png`, `daxacnhan.png`, `yecau.png`) → [branch_attendance_screen.dart](../lib/features/manager/hr_shifts/branch_attendance_screen.dart)
  - `LuongVaChinhSach/` (`luongtheochucvu.png`, `ls-luongthoecv.png`, `cauhinhphucap.png`, `phat.png`, `le.png`, `guidexuatchochu.png`) → [policy_config_screen.dart](../lib/features/manager/salary_policy/policy_config_screen.dart)
  - `LuongVaChinhSach/tangca/` (`tangca1.png`, `tangca2.png`) → [overtime_management_screen.dart](../lib/features/manager/salary_policy/overtime_management_screen.dart)
- [x] **Quản lý Cụm 2 — Đợt 2B (`QL06–QL10`, `QL12–QL14` — 17 ảnh + `QL07`) — HOÀN TẤT 100% QUẢN LÝ**:
  - **Công việc (`QL14`)**: `CongViec/dscv.png`, `giaoviectudong.png` → [work_management_screen.dart](../lib/features/manager/ops/work_management_screen.dart)
  - **Cần xử lý (`QL06–QL07`)**: `CanXuLy/duyetnv.png` + Ngoại lệ lịch từ Lễ tân (`QL07`) → [pending_approvals_screen.dart](../lib/features/manager/ops/pending_approvals_screen.dart)
  - **Chi nhánh chỉ xem (`QL13`)**: `ChiNhanh/chinhanh.png` → [manager_branch_info_screen.dart](../lib/features/manager/ops/manager_branch_info_screen.dart)
  - **Phục vụ (`QL08`)**: `PhucVu/DieuPhoi/Cacluotdieuphoi.png`, `xacnhandieuphoi.png`, `PhucVu/LuotPhucVu/phucvutrongngay.png` + Phòng/giường (công thức +15p dọn → làm tròn mốc 30p kế tiếp) → [service_dispatch_screen.dart](../lib/features/manager/ops/service_dispatch_screen.dart)
  - **Kho & Kiểm kê (`QL09–QL10`)**: `Kho/TonKhovaDeNghi/tonkho.png` (3 tab `Tồn kho`/`Đặt hàng`/`Lịch sử` + Phiếu nhập kho thực tế mới tăng tồn) → [inventory_management_screen.dart](../lib/features/manager/ops/inventory_management_screen.dart); `Kho/kiemke/kiemke.png` (tách riêng trong Điều hành) → [stock_check_screen.dart](../lib/features/manager/ops/stock_check_screen.dart)
  - **Báo cáo vận hành & Đối soát (`QL12`)**:
    - `HieuSuatphucvu/` (`hieusuatdv.png`, `hieusuatnv.png`) → [service_performance_screen.dart](../lib/features/manager/reports/service_performance_screen.dart)
    - `NhansuvaChamCong/` (`chamcong.png`, `doica.png`, `tangca.png`) → [hr_attendance_report_screen.dart](../lib/features/manager/reports/hr_attendance_report_screen.dart)
    - `DoiSoat/doisoat.png` → [shift_reconciliation_screen.dart](../lib/features/manager/reports/shift_reconciliation_screen.dart)
    - `NhatKyVanHanh/` (`nhatkyvanhanh1.png`, `nhatkyvanhanh2.png` + nút `Xác nhận đã kiểm tra` bill đã xóa độc lập `QD10–QD11`) → [operation_audit_log_screen.dart](../lib/features/manager/reports/operation_audit_log_screen.dart)
- [x] **Đợt 3 — Kỹ thuật viên (`KTV01–KTV03`) & Lễ tân (`LT01–LT08`) — 6 ảnh + 4 luồng Word (HOÀN TẤT 100%)**:
  - **KTV (`KTV01–KTV03`)**: `KTV/LuotPhucVu/LuotVu.png`, `chitietluotphucvu.png` (3 tab `Hiện tại`/`Đã hoàn thành`/`Sắp tới`, chi tiết 3 trạng thái, nhắn Lễ tân, **không có nút tự hoàn thành** `QD08`) → [technician_services_tab.dart](../lib/features/technician/technician_services_tab.dart)
  - **Lễ tân — Đặt lịch & Dịch vụ (`LT01–LT03`)**: `LeTan/DatLich/dichvu.png` + `LT03` Combo/Liệu trình + lưới mốc 30p & công thức +15p dọn (`SpaBookingSlotHelper`) → [receptionist_booking_tab.dart](../lib/features/receptionist/receptionist_booking_tab.dart)
  - **Lễ tân — Lịch hẹn (`LT04`, `LT05`, `LT08`)**: `LeTan/DatLich/lichhen.png` (Check-in tạo bill nháp, Trễ 15p / Không đến 30p, Đổi lịch qua ĐT, Hủy lịch hoàn/giữ cọc `QD07`, Lễ tân ghi bắt đầu & hoàn thành thay KTV `QD08`, tick thành phần Combo `QD13`, Chuyển ngoại lệ Quản lý `LT08`, Duyệt yêu cầu đổi lịch app) → [receptionist_appointments_section.dart](../lib/features/receptionist/receptionist_appointments_section.dart)
  - **Lễ tân — Bill (`LT06`)**: `LeTan/DatLich/bill.png` (Trừ cọc online, Thu tiền mặt/CK, In hóa đơn, Xóa bill ngay có lý do bắt buộc `QD10` đẩy sang Quản lý & Chủ Spa) → [receptionist_bills_section.dart](../lib/features/receptionist/receptionist_bills_section.dart)
  - **Lễ tân — Phiếu chốt ca (`LT07`)**: `LeTan/DatLich/phieuchotca.png` (Đủ 3 phần cuộn, Chi trong ca + chứng từ, Lượt bàn giao Ca 2, Bill đã xóa, Xác nhận chốt ca bản chụp bất biến liên thông sang Quản lý Đối soát ca) → [shift_closing_screen.dart](../lib/features/receptionist/shift_closing_screen.dart)
- [x] **Đợt 4 — Chủ Spa (`CS01–CS06`, 16 ảnh — HOÀN TẤT 100%)**:
  - **Doanh thu 2 chiều (`CS01`)**: `ChuSpa/Doanhthu/doanhthuchinhanh.png`, `doanhthutheodichvu.png` (`SpaRevenueAllocator` chia giảm giá theo tỷ trọng + đồng lẻ khớp tổng tuyệt đối 2 chiều, drill-down về Bill phân bổ) → [owner_revenue_tab.dart](../lib/features/owner/owner_revenue_tab.dart)
  - **Cần duyệt & Cần kiểm tra (`CS02–CS04`)**: `ChuSpa/CanDuyet/duyetnhap.png`, `duyetnhansu.png`, `cankiemtra.png`, `LS.png` (Duyệt nhập kho không tăng tồn `QD17`, Duyệt chính sách hiệu lực tương lai `QD18`, Hậu kiểm bill đã xóa `OK · Lý do hợp lệ` độc lập Quản lý `QD10`, Lịch sử timeline) → [owner_approvals_tab.dart](../lib/features/owner/owner_approvals_tab.dart)
  - **Quản lý toàn hệ thống (`CS05–CS06`)**:
    - `quanly.png` → [owner_management_tab.dart](../lib/features/owner/owner_management_tab.dart)
    - `nhansu1.png`, `nhansu2.png`, `khachhang.png` → [owner_people_screens.dart](../lib/features/owner/owner_people_screens.dart)
    - `chinhanh.png`, `dv.png`, `kho.png` → [owner_catalog_branch_inventory_screens.dart](../lib/features/owner/owner_catalog_branch_inventory_screens.dart)
    - `taichinhvathue.png`, `nhatkyvanhanh1.png`, `nhatkyvanhanh2.png` → [owner_finance_audit_screens.dart](../lib/features/owner/owner_finance_audit_screens.dart)
- [x] **Đợt 5 — Ứng dụng Khách hàng (`KH01–KH04`, dựng trên UI Kit vàng–kem — HOÀN TẤT 100%)**:
  - `KH01` (Khám phá & tìm kiếm không dấu/có dấu), `KH02` (Đặt dịch vụ lẻ + lưới 30p/15p dọn + giữ chỗ 10p + cọc 30% + mô phỏng hết hạn 10p), `KH03` (Combo 1 giá gói & Liệu trình nhiều buổi ≥ 1 ngày) → [customer_explore_tab.dart](../lib/features/customer/customer_explore_tab.dart)
  - `KH04` (Lịch của tôi + Gửi yêu cầu đổi lịch lên Lễ tân giữ cọc + Hủy lịch mốc 2 giờ hoàn 80%/giữ 100% + Theo dõi hoàn tiền `NT31`) → [customer_bookings_tab.dart](../lib/features/customer/customer_bookings_tab.dart)
- [x] **Đợt 6 — Kiểm thử chéo 5 vai trò & Nghiệm thu FE (HOÀN TẤT 100%)**:
  - Suite kiểm thử chéo 5 kịch bản liên thông 5 vai trò (`QD01–QD23`, `NT01–NT53`) → [cross_role_integration_test.dart](../test/cross_role_integration_test.dart)
  - Suite kiểm thử giao diện chống tràn `390×844dp` cho cả 5 vai trò → [widget_test.dart](../test/widget_test.dart)
  - Kiểm toán sạch: `0` màn hình preview còn gắn trong `app.dart`, `0` import `package:flutter/material.dart`, `0` màu xanh lá/xanh dương cũ, `dart analyze lib test` = **0 issues**, `flutter test` = **14/14 PASS**, `flutter build apk --debug` = **PASS**.
- [x] **Tinh chỉnh sau kiểm thử máy ảo Android (`Pixel_7` Post-QA Pass)**:
  - **Xếp ca & Ca phát sinh**: hỗ trợ ca phát sinh nhiều giờ linh hoạt (`08:30–22:00`), đủ Thêm / Sửa / Xóa ca phát sinh, khóa hoàn toàn ngày đã qua (`< 17/12/2026`), công bố lịch tự động đẩy thông báo mới sang `Tác vụ > Thông báo nội bộ > Thông báo`.
  - **Danh sách công việc**: tích hợp `+ Thêm ảnh` mẫu hướng dẫn, tách mẫu `Ngừng áp dụng` sang `Lịch sử cấu hình` (không hiện ở tab `Công việc`), bấm mục trong `Lịch sử cấu hình` mở chi tiết & khôi phục áp dụng lại.
  - **Trang chủ & Yêu cầu**: bỏ `Đổi ca` khỏi tạo yêu cầu gửi Quản lý, bổ sung tab `Đổi ca đồng nghiệp` chọn ca & danh sách nhân viên thuộc ca đó để trao đổi trực tiếp; các KPI & Công việc được giao trên Trang chủ trỏ thẳng vào đúng màn hình trong `Điều hành`.
  - **Tác vụ (Lịch & Lương)**: `Lịch làm việc chung` hiển thị chức vụ + SĐT + `Ca phát sinh` bên dưới và tách riêng hoàn toàn khỏi `Đăng ký lịch làm việc`; tách `Ứng lương` (nhập số liền không dấu chấm, tab `Lịch sử ứng lương`, phương thức `Tiền mặt`/`Chuyển khoản`, chi nhánh, ngày ứng, chặn ứng `< lương tháng hiện tại`), tách riêng `Thống kê lương` với **biểu đồ cột + đường**, và nâng cấp `Phiếu lương` hiển thị chi tiết các khoản phạt theo từng loại.

---

### TRẠNG THÁI DỰ ÁN FE: SẴN SÀNG DEMO & GẮN BACKEND
- Toàn bộ 6/6 đợt FE đã hoàn tất. Khi sẵn sàng tích hợp Backend, chỉ cần cài đặt `ApiSpaRepository implements SpaRepository` (tại [spa_repository.dart](../lib/data/spa_repository.dart)) mà không cần sửa UI hay Domain Models.

---

## 2. Ghi chú cho Agent ở phiên làm việc tiếp theo
1. Đọc nhanh `AGENTS.md` (luật dự án) cùng 4 file trong `docs/`: `PROGRESS.md`, `BUSINESS_RULES.md`, `DESIGN_SYSTEM.md`, `ARCHITECTURE.md`; kích hoạt skill `create-spa-feature` khi dựng màn mới và `android-emulator-qa` khi kiểm tra trên máy ảo `Pixel_7`.
2. Toàn bộ **6/6 đợt FE đã hoàn thành 100%**. Có thể bật máy ảo `Pixel_7` theo skill `android-emulator-qa` để cài `build/app/outputs/flutter-apk/app-debug.apk`, chạy `flutter run -d chrome` để demo trực quan, hoặc bắt đầu giai đoạn gắn Backend qua `ApiSpaRepository implements SpaRepository`.
3. Sau mỗi cụm xong: cập nhật dấu `[x]` vào file `docs/PROGRESS.md` này, cập nhật `test/widget_test.dart`, chạy `dart analyze lib test` và `flutter test` bắt buộc **0 issues & 100% pass**.
4. Lưu ý trong thư mục tài liệu cũ còn file đặt nhầm `giaodien/QuanLy/DieuHanh/NhanSuVaCaLam/BangCongToaSpa/Bai_tap_nhom_Shopee_6_thanh_vien.docx` (không liên quan dự án, bỏ qua).
