# DESIGN SYSTEM & UI KIT — SPA BẢO THY

> **Chuẩn hình thức duy nhất**: `giaodien/Formatchinh.png` (mục B.7 & C.1).
> **Cấm**: Không giữ màu xanh lá/xanh dương chủ đạo của các ảnh tham chiếu cũ; không dùng ảnh chụp màn hình làm nền thay cho widget Flutter thật; không phóng to chữ/thẻ chỉ để lấp khoảng trống.

---

## 1. Bảng màu (Tokens trong `lib/core/theme/spa_colors.dart`)

| Token | Mã Hex | Công dụng |
|---|---|---|
| `goldPrimary` | `#C58A22` | Vàng mật ong chủ đạo, viền active, icon nhấn |
| `goldDeep` | `#9A610F` | Vàng đậm cho nút chính, số KPI nổi bật, chữ nhấn |
| `goldSoft` | `#F6DEAB` | Vàng nhạt cho avatar, header wash, điểm nhấn nhẹ |
| `goldTint` | `#FBF0D9` | Nền badge active, nền ô icon lối vào nhanh |
| `goldBorder` | `#EBD2A4` | Viền thẻ tiêu chuẩn, viền ô nhập liệu |
| `backgroundCream` | `#FFF9EF` | Nền toàn màn hình (Scaffold background) |
| `cardSurface` | `#FFFCF7` | Nền thẻ (Card), bottom sheet, thanh điều hướng đáy |
| `surfaceWarm` | `#FDF3E1` | Nền thẻ nhấn nhẹ (KPI card, banner, segmented container) |
| `textPrimary` | `#30231D` | Chữ chính (nâu đậm) |
| `textSecondary` | `#705D50` | Chữ phụ, mô tả, nhãn trường |
| `error` / `errorBg` | `#C63D2F` / `#FDECE9` | Lỗi, thiếu giờ ra, từ chối, bill đã xóa, dưới ngưỡng |
| `warning` / `warningBg` | `#D97706` / `#FEF3E2` | Cảnh báo, sắp đến, chờ duyệt, đi muộn, bản nháp |
| `neutral` / `neutralBg` | `#6E655F` / `#F2ECE6` | Trung tính, chưa xếp, đã ra ca, chỉ xem, bị khóa |
| `active` / `activeBg` | `#9A610F` / `#F9E9C6` | Đang làm, đã duyệt, hợp lệ *(dùng vàng đồng — KHÔNG dùng xanh lá)* |

---

## 2. Typography (`lib/core/theme/spa_typography.dart`)
- **Font thống nhất**: `BeVietnamPro` (đóng gói offline 5 weight: `400`, `500`, `600`, `700`, `800` tại `assets/fonts/`).

| Style | Size | Weight | Dùng cho |
|---|---|---|---|
| `screenTitle` | `20sp` | Bold (`700`) | Tiêu đề màn hình chính |
| `sectionTitle` | `16sp` | Bold (`700`) | Tiêu đề mục / nhóm nội dung |
| `cardTitle` | `14sp` | Bold (`700`) | Tiêu đề thẻ, tên nhân viên/dịch vụ |
| `body` / `bodyMedium` | `13.5sp` | `400` / `500` | Nội dung chính |
| `bodySecondary` | `13sp` | `400` | Văn bản phụ, giá trị mô tả |
| `label` | `12sp` | SemiBold (`600`) | Nhãn trường form, chip lọc |
| `caption` | `11sp` | Medium (`500`) | Chú thích nhỏ, badge, ngày giờ |
| `micro` | `10sp` | SemiBold (`600`) | Nhãn bảng, mã nhỏ, label thanh đáy |
| `kpiValue` | `22sp` (`20sp` small) | ExtraBold (`800`) | Số liệu nổi bật, tiền tổng |

---

## 3. Kích thước & Bố cục (`lib/core/theme/spa_spacing.dart`)
- **Khung tham chiếu**: `390 × 844dp` (trên Web/Windows màn rộng tự đóng khung mobile giữa màn hình qua `SpaResponsiveFrame`; trên điện thoại thật tràn màn hình bằng `SafeArea`).
- **Lề ngang chuẩn**: `16dp` (`SpaSpacing.pagePadding`).
- **Thẻ Chấm công hôm nay**: chiều cao chuẩn `116–124dp`.
- **Thanh điều hướng đáy cố định**: chiều cao `68dp` (trong khoảng `64–72dp`), active dùng pill gradient vàng (`SpaColors.navActiveGradient`).
- **Thứ tự bắt buộc của Trang chủ dùng chung (`B01`)**:
  1. Header thương hiệu (`SBA / BẢO THY` + vai trò + lời chào/chi nhánh)
  2. Thẻ `Chấm công hôm nay`
  3. Hàng 4 lối vào cá nhân (`Lịch làm việc`, `Kỳ lương`, `Yêu cầu`, `Lịch sử công`)
  4. Hàng 3 thẻ KPI theo vai trò
  5. Mục `Công việc được giao` (timeline dọc + `Xem tất cả >`)
  6. Thanh đáy cố định 5 tab (mục giữa: Lễ tân = `Đặt lịch`, KTV = `Lượt phục vụ`, Quản lý = `Điều hành`).

---

## 4. Danh mục Widget UI Kit dùng chung (`lib/core/widgets/`)

| File | Widget chính | Công dụng |
|---|---|---|
| `spa_lotus_motif.dart` | `SpaLotusIcon`, `SpaBrandLogo`, `SpaWarmWaveBackground` | Họa tiết hoa sen & logo SBA vẽ thuần vector + nền sóng kem–vàng |
| `spa_card.dart` | `SpaCard` | Thẻ bo góc `16dp`, viền `#EBD2A4`, đổ bóng ấm nhẹ |
| `spa_button.dart` | `SpaButton` | 4 biến thể: `primary` (gradient vàng), `secondary`, `danger`, `ghost` (+ chế độ `compact`) |
| `spa_status_badge.dart` | `SpaStatusBadge` | Pill trạng thái 5 tone: `active`, `solidGold`, `warning`, `error`, `neutral` (tự co giãn không overflow) |
| `spa_filter_chips.dart` | `SpaFilterChips<T>`, `SpaSegmentedTabs<T>` | Chip lọc cuộn ngang có đếm số & thanh chuyển tab phân đoạn |
| `spa_text_field.dart` | `SpaTextField` | Ô nhập liệu kèm nhãn, dấu `*` bắt buộc, validate, counter ký tự, readonly |
| `spa_confirm_sheet.dart` | `showSpaBottomSheet`, `showSpaConfirmDialog` | Bottom sheet & Modal xác nhận thống nhất toàn app |
| `spa_empty_state.dart` | `SpaEmptyState`, `SpaNoticeBanner` | Trạng thái trống có CTA & hộp thông báo (`info` / `warning` / `error`) |
| `spa_date_picker.dart` | `showSpaDateSelectionSheet`, `SpaDateSelection` | Bộ chọn **Một ngày** hoặc **Khoảng ngày** dùng chung cho Nhật ký, Lịch sử, Doanh thu |
| `spa_before_after_card.dart` | `SpaBeforeAfterRow`, `SpaPolicyHistoryCard` | Dòng so sánh `Trước → Sau` & Thẻ lịch sử đề xuất dùng chung 5 loại chính sách |
| `spa_timeline_tile.dart` | `SpaTaskTimelineTile` | Dòng công việc có trục nối timeline đứng chuẩn `Formatchinh.png` |
| `spa_attendance_card.dart` | `SpaAttendanceCard` | Thẻ Chấm công hôm nay `116–124dp` |
| `spa_kpi_card.dart` | `SpaQuickShortcutTile`, `SpaKpiCard` | 4 ô lối vào nhanh & thẻ số liệu KPI |
| `spa_bottom_nav.dart` | `SpaBottomNavBar`, `SpaNavItem` | Thanh điều hướng đáy cố định 5 tab có badge đỏ |
| `spa_mobile_shell.dart` | `SpaResponsiveFrame`, `SpaSubHeader` | Khung responsive `390×844dp` & header màn con có nút quay lại |

> **Màn xem trực tiếp UI Kit trong app**: Bấm nút **`UI Kit`** trên thanh `DEMO FE:` trên cùng (file `lib/features/ui_kit_showcase/ui_kit_showcase_screen.dart`).
