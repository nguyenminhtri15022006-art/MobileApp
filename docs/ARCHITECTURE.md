# KIẾN TRÚC HIỆN TẠI CỦA DỰ ÁN — SPA BẢO THY FE

> Tài liệu này mô tả chính xác cấu trúc mã nguồn Flutter hiện tại để bất kỳ phiên làm việc nào mở lên cũng hiểu ngay thiết kế và tiếp tục mở rộng mượt mà.

---

## 1. Kiến trúc phân tầng (7 lớp tách biệt theo mục C.4)
```
UI Screens (features/)
   ↓ đọc state & gọi action qua SpaAppScope.of(context)
App State (state/spa_app_state.dart — ChangeNotifier + InheritedNotifier)
   ↓ gọi interface trừu tượng
Repository Interface (data/spa_repository.dart)
   ├── Hiện tại: InMemorySpaRepository (data/in_memory_spa_repository.dart) + Seed (spa_seed_data.dart, manager_hr_policy_seed.dart)
   └── Sau này:  ApiSpaRepository (gắn REST API Backend mà KHÔNG sửa UI hay Domain Models)
Domain Models (models/spa_models.dart, models/manager_hr_policy_models.dart)
UI Kit & Theme (core/theme/, core/widgets/, core/utils/)
```

---

## 2. Cây thư mục mã nguồn hiện tại
```text
Spa/
├── assets/fonts/                         # 5 file BeVietnamPro-*.ttf đóng gói offline
├── docs/                                 # Bộ tài liệu quản trị tiến trình & quy tắc cho Agent
│   ├── PROJECT_PLAN.md                   # Kế hoạch 6 đợt hoàn thành dự án
│   ├── PROGRESS.md                       # Checklist sống: đã xong / đang làm / còn lại
│   ├── BUSINESS_RULES.md                 # Quy tắc QD01–QD23, NT01–NT53, quy ước Flutter 3.50
│   ├── DESIGN_SYSTEM.md                  # Hệ màu vàng–kem, typography & danh mục UI Kit
│   └── ARCHITECTURE.md                   # (File này) Cấu trúc hiện tại & dữ liệu demo
├── giaodien/                             # 70 ảnh tham chiếu UI theo từng vai trò
├── lib/
│   ├── main.dart                         # Entry point
│   ├── app.dart                          # SpaBaoThyApp, _RootGate, _RoleMainShell (5 vai trò), _DemoRoleToolbar
│   ├── core/
│   │   ├── theme/                        # spa_colors, spa_typography, spa_spacing, spa_theme
│   │   ├── utils/                        # spa_formatters (VND, ngày/giờ, ẩn SĐT, không dấu), spa_booking_slot_helper (lưới 30p + 15p dọn)
│   │   └── widgets/                      # 15 widget UI Kit dùng chung toàn ứng dụng
│   ├── models/
│   │   ├── spa_models.dart               # UserRole, Branch, AppAccount, AttendanceRecord, StaffRequest, Chat, Booking, Bill, Inventory, Approval, AuditLog
│   │   ├── manager_hr_policy_models.dart # PolicyCategory, PolicyConfigItem, PolicyProposalRecord, OvertimeApprovalItem, ExtraShiftDefinition
│   │   ├── manager_ops_models.dart       # WorkTemplate, AutoAssignSchedule, TaskExecutionResult, EscalatedBookingException, RoomBedResource (+15p dọn/30p slot), PurchaseOrder, GoodsReceipt, StockCheck, ShiftReconciliation
│   │   ├── reception_models.dart         # ComboComponentProgress, RescheduleRequestRecord, ShiftExpenseItem, ShiftDepositEvent, ShiftClosingSnapshot
│   │   ├── owner_models.dart             # SpaRevenueAllocator, OwnerRevenueAllocationLine, OwnerDecisionHistoryItem, CustomerProfileRecord, OwnerServiceMeta, OwnerChangeHistoryLog, TaxBusinessProfile
│   │   └── customer_models.dart          # CustomerRefundRecord, SpaDepositPolicyHelper (cọc 30% & hoàn hủy mốc 2h)
│   ├── data/
│   │   ├── spa_repository.dart           # Abstract repository contract
│   │   ├── in_memory_spa_repository.dart # Cài đặt mô phỏng trong bộ nhớ + enforce quy tắc QD
│   │   ├── spa_seed_data.dart            # Dữ liệu mẫu 2 chi nhánh (CN Quận 3, CN Thủ Đức)
│   │   ├── manager_hr_policy_seed.dart   # 11 NV CN Quận 3, 5 nhóm chính sách lương, tăng ca, ca phát sinh
│   │   ├── manager_ops_seed.dart         # Dữ liệu mẫu Công việc, Ngoại lệ lịch, Phòng/giường, Kho/Kiểm kê, Đối soát ca CN Quận 3
│   │   ├── reception_seed.dart           # Yêu cầu đổi lịch app, khoản chi trong ca, giao dịch cọc/hoàn ca Lễ tân
│   │   └── owner_seed.dart               # Dữ liệu doanh thu 2 chiều (18,4tr), khách hàng VIP/TV, dịch vụ, thuế đa chi nhánh
│   ├── state/
│   │   └── spa_app_state.dart            # Single Source of Truth + SpaAppScope InheritedNotifier
│   └── features/
│       ├── auth/                         # login_screen.dart, auth_sub_screens.dart (TC01–TC06)
│       ├── ui_kit_showcase/              # ui_kit_showcase_screen.dart
│       ├── shared_staff/                 # B01–B08 dùng chung cho Lễ tân, KTV, Quản lý
│       │   ├── staff_home_tab.dart
│       │   ├── work_schedule_screen.dart
│       │   ├── attendance_history_screen.dart
│       │   ├── payroll_screen.dart
│       │   ├── my_requests_screen.dart
│       │   ├── staff_tasks_tab.dart
│       │   ├── staff_messages_tab.dart
│       │   └── staff_profile_tab.dart
│       ├── manager/                      # Phân hệ Quản lý CN Quận 3 (HOÀN THÀNH 100%)
│       │   ├── manager_operations_tab.dart               # QL01 (Điều hành — gắn đủ 8 nhóm chức năng)
│       │   ├── hr_shifts/
│       │   │   ├── staff_directory_screen.dart           # QL02 (Hồ sơ NV)
│       │   │   ├── shift_scheduling_screen.dart          # QL03 (Xếp ca & Ca phát sinh)
│       │   │   └── branch_attendance_screen.dart         # QL04–QL05 (Bảng công & Sửa công)
│       │   ├── salary_policy/
│       │   │   ├── policy_config_screen.dart             # QL11 (Lương CV, Phụ cấp, Phạt, Lễ)
│       │   │   └── overtime_management_screen.dart       # QL11 (Tăng ca 4 tab)
│       │   ├── ops/
│       │   │   ├── work_management_screen.dart           # QL14 (Mẫu công việc & Giao việc tự động)
│       │   │   ├── pending_approvals_screen.dart         # QL06–QL07 (Duyệt YC NV & Ngoại lệ lịch)
│       │   │   ├── manager_branch_info_screen.dart       # QL13 (Thông tin chi nhánh chỉ xem)
│       │   │   ├── service_dispatch_screen.dart          # QL08 (Điều phối, Phòng/giường 30p+15p, Lịch ngày)
│       │   │   ├── inventory_management_screen.dart      # QL09 (Kho 3 tab & Phiếu nhập kho thực tế)
│       │   │   └── stock_check_screen.dart               # QL10 (Kiểm kê cuối ca tách riêng)
│       │   └── reports/
│       │       ├── service_performance_screen.dart       # QL12 (Hiệu suất phục vụ)
│       │       ├── hr_attendance_report_screen.dart      # QL12 (Nhân sự & chấm công)
│       │       ├── shift_reconciliation_screen.dart      # QL12 (Đối soát ca & chứng từ)
│       │       └── operation_audit_log_screen.dart       # QL12 (Nhật ký vận hành & kiểm tra bill xóa)
│       ├── technician/                   # Phân hệ Kỹ thuật viên (HOÀN THÀNH 100%)
│       │   └── technician_services_tab.dart              # KTV01–KTV03 (3 tab & chi tiết lượt, không tự hoàn thành)
│       ├── receptionist/                 # Phân hệ Lễ tân (HOÀN THÀNH 100%)
│       │   ├── receptionist_booking_tab.dart             # LT01–LT03 (Dịch vụ, Đặt lịch 30p+15p, Combo/Liệu trình)
│       │   ├── receptionist_appointments_section.dart    # LT04, LT05, LT08 (Lịch hẹn, Trễ/No-show, Hoàn thành thay KTV, Ngoại lệ)
│       │   ├── receptionist_bills_section.dart           # LT06 (Bill, Trừ cọc, Thu tiền, Xóa bill ngay QD10)
│       │   └── shift_closing_screen.dart                 # LT07 (Phiếu chốt ca 3 phần & bản chụp bất biến)
│       ├── owner/                        # Phân hệ Chủ Spa đa chi nhánh (HOÀN THÀNH 100%)
│       │   ├── owner_revenue_tab.dart                    # CS01 (Doanh thu 2 chiều khớp tổng & phân bổ giảm giá)
│       │   ├── owner_approvals_tab.dart                  # CS02–CS04 (Chờ duyệt Kho/Nhân sự, Cần kiểm tra bill xóa, Lịch sử)
│       │   ├── owner_management_tab.dart                 # CS05 (Hub Quản lý toàn hệ thống 7 mục)
│       │   ├── owner_people_screens.dart                 # CS05 (Nhân sự toàn spa & Khách hàng VIP/Thành viên)
│       │   ├── owner_catalog_branch_inventory_screens.dart # CS05 (Chi nhánh, Dịch vụ, Kho & Nhập kho trực tiếp)
│       │   └── owner_finance_audit_screens.dart          # CS05–CS06 (Tài chính & Thuế 3 tab, Nhật ký quản lý đa CN)
│       └── customer/                     # Phân hệ Khách hàng (HOÀN THÀNH 100%)
│           ├── customer_explore_tab.dart                 # KH01–KH03 (Khám phá không dấu, Đặt lẻ/Combo/Liệu trình, 10p/30%)
│           └── customer_bookings_tab.dart                # KH04 (Lịch của tôi, Đổi lịch, Hủy mốc 2h, Hoàn tiền)
└── test/
    ├── widget_test.dart                  # 8 bài kiểm thử giao diện & thuật toán (390×844dp, 5 vai trò)
    └── cross_role_integration_test.dart  # 4 kịch bản kiểm thử chéo liên thông 5 vai trò (QD01–QD23)
```

---

## 3. Dữ liệu Demo & Tài khoản đăng nhập sẵn
- **Mốc thời gian mô phỏng (`demoNow`)**: **Thứ Năm, `17/12/2026` lúc `10:00`** (để kiểm chứng trạng thái ca đang chạy `NT19/NT34`).
- **2 chi nhánh**: `CN Quận 3` (`cn_q3`, 11 nhân sự) và `CN Thủ Đức` (`cn_td`, có NV `Thu Trang` để kiểm chứng cô lập phạm vi Quản lý `NT46`).

| Vai trò | Tên đăng nhập | Mật khẩu | Nhân vật & Ghi chú |
|---|---|---|---|
| **Lễ tân** | `ngocanh` | `123456` | Ngọc Anh (`NV012` · CN Quận 3) |
| **KTV** | `mailinh` | `123456` | Mai Linh (`NV008` · CN Quận 3 · có Ca phát sinh `17:00–19:00`) |
| **Quản lý** | `maianh` | `123456` | Mai Anh (`NV002` · CN Quận 3 · khóa phạm vi 1 chi nhánh) |
| **Chủ Spa** | `chuspa` | `123456` | Bảo Thy (`OWN01` · Toàn bộ chi nhánh) |
| **Khách hàng** | `khachhang` | `123456` | Nguyễn Thu An (`KH0032` · Thành viên VIP) |
| **KTV (MK tạm)** | `hoanganh` | `temp123` | Hoàng Anh (`NV019` · test ép đổi MK lần đầu `TC01/TC05` & chưa chấm vào lúc 10:00) |

---

## 4. Liên thông dữ liệu xuyên vai trò đã hoạt động
- **Quản lý → Nhân viên**: Xếp ca & công bố lịch (`QL03`), sửa chấm công (`QL05`), duyệt phút tăng ca (`QL11`) → cập nhật ngay sang `Lịch làm việc (B02)`, `Lịch sử công (B03)`, `Kỳ lương (B04)` của nhân viên và `Nhật ký`.
- **Quản lý → Chủ Spa**: Gửi đề xuất lương/phụ cấp/phạt/ngày lễ/quy định tăng ca (`QL11`) → tự động xuất hiện ngay trong tab **`Cần duyệt`** của Chủ Spa và `Nhật ký`.
- **Nhân viên → Quản lý**: Nhân viên chấm vào/ra ca (`B01`), gửi yêu cầu mới (`B05`) → cập nhật ngay lên `Bảng công (QL04)` & bộ đếm `Việc cần xử lý` của Quản lý.
- **Lễ tân → KTV & Quản lý & Chủ Spa (`Đợt 3`)**: Lễ tân tạo lịch tại quầy (lưới 30p + 15p dọn), ghi bắt đầu & xác nhận hoàn thành thay KTV (`LT05`/`QD08`) → cập nhật tức thì sang `Lượt phục vụ (KTV)`; Lễ tân chuyển ngoại lệ (`LT08`) → hiện ngay ở `Cần xử lý (QL07)`; Lễ tân xóa bill (`LT06`/`QD10`) → đẩy 1 sự kiện sang `Nhật ký (Quản lý)` & `Cần kiểm tra (Chủ Spa)`; Lễ tân chốt ca (`LT07`/`QD11`) → đồng bộ sang `Đối soát ca (Quản lý)`.
- **Chủ Spa → Quản lý & Toàn hệ thống (`Đợt 4`)**: Chủ Spa duyệt đề nghị nhập kho (`CS02`/`QD17`) → mở trạng thái cho Quản lý lập Phiếu nhập thực tế (KHÔNG tự tăng tồn); Chủ Spa duyệt chính sách lương (`CS02`/`QD18`) → cập nhật lịch sử dùng chung với Quản lý; Chủ Spa hậu kiểm bill xóa `OK · Lý do hợp lệ` (`CS03`/`QD10`) → đồng bộ Lịch sử & Nhật ký độc lập với Quản lý; Doanh thu 2 chiều (`CS01`) khớp tổng tuyệt đối nhờ `SpaRevenueAllocator`.
- **Khách hàng → Lễ tân & KTV & Quản lý (`Đợt 5`)**: Khách hàng đặt lịch online cọc 30% (`KH02–KH03`) → ghi nhận ngay ở `Lịch hẹn (Lễ tân)`, `Lượt phục vụ (KTV)` và dòng thu cọc trên `Phiếu chốt ca`; Khách gửi yêu cầu đổi lịch (`KH04`) → hiện ngay trong `Yêu cầu đổi lịch (Lễ tân)`; Khách hủy trước ≥ 2 giờ → tạo hồ sơ hoàn 80% cọc (`Đã duyệt hoàn · chờ thực chi`).

---

## 5. Lệnh chạy nhanh
```powershell
# Kiểm tra phân tích tĩnh & test tự động
dart analyze lib test
flutter test

# Chạy trên Chrome (tự đóng khung 390×844dp)
flutter run -d chrome

# Chạy trên máy ảo Android (không ảnh hưởng app khác vì packageId riêng com.spabaothy.spa_bao_thy)
flutter emulators --launch Pixel_7
flutter run
```
