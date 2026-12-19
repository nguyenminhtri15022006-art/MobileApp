---
name: create-spa-feature
description: >-
  Quy trình chuẩn để tạo hoặc mở rộng màn hình và module nghiệp vụ trong dự án
  Flutter FE Spa Bảo Thy (spa_bao_thy). Dùng khi dựng thêm phân hệ Quản lý, Lễ tân,
  KTV, Chủ Spa hoặc Khách hàng, đảm bảo đúng hệ thiết kế vàng–kem, kiến trúc 7 lớp,
  ưu tiên quy tắc Word QD01–QD23 và không lỗi overflow trên khung 390×844dp.
---

# Quy trình tạo / mở rộng Feature cho Spa Bảo Thy (`spa_bao_thy`)

Luôn đọc nhanh `docs/PROGRESS.md`, `docs/BUSINESS_RULES.md`, `docs/DESIGN_SYSTEM.md` và `docs/ARCHITECTURE.md` trước khi viết code.

---

## Bước 1 — Đối chiếu đặc tả & Ảnh tham chiếu
1. Xác định mã luồng (`QLxx`, `LTxx`, `KTVxx`, `CSxx`, `KHxx`) trong `docs/PROJECT_PLAN.md` và `docs/PROGRESS.md`.
2. Đọc ảnh tham chiếu trong `giaodien/` để lấy **bố cục, phân chia thành phần, thứ tự thẻ/nút/bảng**.
3. Đối chiếu với `docs/BUSINESS_RULES.md`:
   - Nếu ảnh cũ có màu xanh lá/xanh dương → **bỏ hoàn toàn**, chuyển sang hệ **vàng–kem** (`SpaColors`).
   - Nếu ảnh cũ có nút lưu trực tiếp chính sách lương/phạt/lễ → **đổi sang** luồng `Đề xuất → Xem trước → Gửi Chủ Spa duyệt` (`QD18`).
   - Nếu ảnh cũ có nút chuyển chi nhánh ở vai trò Quản lý → **khóa cứng 1 chi nhánh** `CN Quận 3` (`QD19`/`NT46`).
   - Nếu ảnh cũ có giờ ca khác → dùng chuẩn `Ca 1: 08:30–14:00`, `Ca 2: 13:30–19:00`, `Ca phát sinh` ngang hàng (`QD01`).

## Bước 2 — Mở rộng tầng Dữ liệu tách lớp (Single Source of Truth)
1. Thêm hoặc mở rộng Model bất biến (`@immutable` + `copyWith`) trong `lib/models/` (tách file theo cụm nếu lớn).
2. Bổ sung dữ liệu mẫu thực tế cho **cả 2 chi nhánh** (`CN Quận 3`, `CN Thủ Đức`) trong `lib/data/*_seed*.dart`.
3. Khai báo method trong `lib/data/spa_repository.dart`, cài đặt mô phỏng kèm kiểm tra quy tắc nghiệp vụ trong `lib/data/in_memory_spa_repository.dart`, và ghi `AuditLogEntry` khi có thao tác quan trọng.
4. Expose getter/method theo đúng phạm vi vai trò & chi nhánh qua `lib/state/spa_app_state.dart` (`SpaAppScope.of(context)`). Đảm bảo thao tác từ vai trò này phản ánh ngay sang vai trò liên quan (C.4).

## Bước 3 — Dựng UI theo Design System vàng–kem & Flutter 3.50
1. Dùng `import 'package:material_ui/material_ui.dart';` (KHÔNG dùng `package:flutter/material.dart`).
2. Dùng null-aware list element (`?widget`) thay cho `if (widget != null) widget!`.
3. Tái sử dụng tối đa 15 widget chuẩn trong `lib/core/widgets/`:
   - `SpaSubHeader`, `SpaCard`, `SpaButton`, `SpaStatusBadge`, `SpaFilterChips`, `SpaSegmentedTabs`
   - `SpaTextField`, `SpaEmptyState`, `SpaNoticeBanner`, `showSpaBottomSheet`, `showSpaConfirmDialog`
   - `showSpaDateSelectionSheet` (1 ngày / khoảng ngày), `SpaBeforeAfterRow`, `SpaPolicyHistoryCard`, `SpaKpiCard`.
4. **Chống tràn màn hình (`390×844dp`)**:
   - Mọi `Text` nằm trong `Row` phải bọc `Expanded` hoặc `Flexible` kèm `maxLines` & `overflow: TextOverflow.ellipsis`.
   - Mọi trang dùng `SafeArea`, lề ngang `16dp` (`SpaSpacing.pagePadding`), nội dung dài đặt trong `ListView` hoặc `SingleChildScrollView`.
   - Dùng `SpaFormatters.normalizeSearch(...)` cho mọi ô tìm kiếm tiếng Việt (có dấu & không dấu khớp nhau).

## Bước 4 — Gắn điều hướng & Kiểm chứng bắt buộc
1. Nối màn hình mới vào Hub tương ứng (`manager_operations_tab.dart`, `app.dart`, v.v.) — không để nút chết (dead button).
2. Bổ sung test case luồng mới vào `test/widget_test.dart` trên khung `Size(390, 844)`.
3. Chạy xác minh bắt buộc:
   ```powershell
   dart analyze lib test
   flutter test
   ```
   Phải đạt **0 issues** và **100% pass**.
4. Cập nhật dấu `[x]` và map file `.dart` tương ứng trong `docs/PROGRESS.md` (và `docs/ARCHITECTURE.md` nếu thêm thư mục/file mới).
