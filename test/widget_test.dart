import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spa_bao_thy/app.dart';
import 'package:spa_bao_thy/core/utils/spa_booking_slot_helper.dart';
import 'package:spa_bao_thy/data/manager_ops_seed.dart';
import 'package:spa_bao_thy/data/owner_seed.dart';
import 'package:spa_bao_thy/data/spa_seed_data.dart';
import 'package:spa_bao_thy/features/customer/customer_explore_tab.dart';
import 'package:spa_bao_thy/features/manager/manager_operations_tab.dart';
import 'package:spa_bao_thy/features/manager/reports/operation_audit_log_screen.dart';
import 'package:spa_bao_thy/features/owner/owner_management_tab.dart';
import 'package:spa_bao_thy/features/receptionist/receptionist_appointments_section.dart';
import 'package:spa_bao_thy/features/receptionist/receptionist_bills_section.dart';
import 'package:spa_bao_thy/features/receptionist/receptionist_booking_tab.dart';
import 'package:spa_bao_thy/features/receptionist/shift_closing_screen.dart';
import 'package:spa_bao_thy/features/technician/technician_services_tab.dart';
import 'package:spa_bao_thy/models/customer_models.dart';
import 'package:spa_bao_thy/models/owner_models.dart';
import 'package:spa_bao_thy/models/spa_models.dart';

void main() {
  Future<void> scrollOpsTo(WidgetTester tester, String text) async {
    final opsScrollable = find
        .descendant(
          of: find.byType(ManagerOperationsTab),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text(text),
      260,
      scrollable: opsScrollable,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Spa Bao Thy FE boots to Login and switches roles cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    expect(find.text('Spa Bảo Thy'), findsWidgets);
    expect(find.text('Đăng nhập'), findsWidgets);

    // Đăng nhập mặc định (Lễ tân Ngọc Anh)
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();

    expect(find.text('Chấm công hôm nay'), findsOneWidget);
    expect(find.text('Lịch làm việc'), findsOneWidget);
    expect(find.text('Kỳ lương'), findsOneWidget);
    expect(find.text('Yêu cầu'), findsOneWidget);
    expect(find.text('Đặt lịch'), findsOneWidget);

    // Chuyển nhanh sang Quản lý qua Demo Toolbar -> mở Điều hành
    await tester.tap(find.text('Quản lý').first);
    await tester.pumpAndSettle();
    expect(find.text('Điều hành'), findsOneWidget);

    await tester.tap(find.text('Điều hành'));
    await tester.pumpAndSettle();

    // Kiểm tra các mục Nhân sự & ca làm (Đợt 2A)
    expect(find.text('Danh sách nhân viên'), findsOneWidget);
    expect(find.text('Xếp ca'), findsOneWidget);
    expect(find.text('Bảng công toàn spa'), findsOneWidget);

    // Mở Danh sách nhân viên (chỉ CN Quận 3, không lẫn Thu Trang CN Thủ Đức)
    await tester.tap(find.text('Danh sách nhân viên'));
    await tester.pumpAndSettle();
    expect(find.text('CN Quận 3 · Chi nhánh được phân quyền'), findsOneWidget);
    expect(find.text('Thu Trang'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Xếp ca (Ca 1, Ca 2, Ca phát sinh)
    await tester.tap(find.text('Xếp ca'));
    await tester.pumpAndSettle();
    expect(find.text('Ca 1'), findsOneWidget);
    expect(find.text('Ca 2'), findsOneWidget);
    expect(find.text('Ca phát sinh'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Bảng công toàn spa (realtime 10:00 Đang diễn ra)
    await tester.tap(find.text('Bảng công toàn spa'));
    await tester.pumpAndSettle();
    expect(find.text('10:00 · Đang diễn ra'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Cấu hình lương theo chức vụ (gửi đề xuất Chủ Spa, không lưu trực tiếp)
    await scrollOpsTo(tester, 'Cấu hình lương theo chức vụ');
    await tester.tap(find.text('Cấu hình lương theo chức vụ'));
    await tester.pumpAndSettle();
    expect(find.text('Mức đang áp dụng'), findsOneWidget);
    expect(find.text('Kỹ thuật viên'), findsOneWidget);
    expect(find.text('Chủ spa quản lý'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Cấu hình tăng ca (4 tab: Chờ, Đã duyệt, Quy định, Lịch sử)
    await scrollOpsTo(tester, 'Cấu hình tăng ca');
    await tester.tap(find.text('Cấu hình tăng ca'));
    await tester.pumpAndSettle();
    expect(find.text('Tăng ca'), findsOneWidget);
    expect(find.text('Quy định'), findsOneWidget);
  });

  testWidgets('Manager Đợt 2B full flows render cleanly on 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    // Đăng nhập & chuyển thẳng sang Quản lý -> Điều hành
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quản lý').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Điều hành'));
    await tester.pumpAndSettle();

    Future<void> openAndVerify(
      String menuText,
      Future<void> Function() verify,
    ) async {
      await scrollOpsTo(tester, menuText);
      await tester.tap(find.text(menuText));
      await tester.pumpAndSettle();
      await verify();
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
    }

    // 1. Công việc: Danh sách công việc & Giao việc tự động
    await openAndVerify('Danh sách công việc', () async {
      expect(find.text('Chụp ảnh vệ sinh phòng cuối ca'), findsOneWidget);
    });
    await openAndVerify('Giao việc tự động', () async {
      expect(find.textContaining('Lịch giao việc'), findsWidgets);
      expect(find.textContaining('Kết quả thực hiện'), findsWidgets);
    });

    // 2. Cần xử lý: Duyệt yêu cầu nhân viên & Ngoại lệ lịch do Lễ tân chuyển
    await openAndVerify('Duyệt yêu cầu nhân viên', () async {
      expect(find.text('Yêu cầu nhân viên'), findsOneWidget);
    });
    await openAndVerify('Yêu cầu đổi lịch của khách', () async {
      expect(find.textContaining('Chị Lan Phương'), findsWidgets);
    });

    // 3. Chi nhánh (chỉ xem CN Quận 3)
    await openAndVerify('Thông tin chi nhánh', () async {
      expect(find.textContaining('Quận 3'), findsWidgets);
    });

    // 4. Phục vụ: Lượt cần điều phối, Phòng/giường (quy tắc +15p dọn -> 10:30), Lịch ngày
    await openAndVerify('Lượt cần điều phối', () async {
      expect(find.textContaining('LH-031'), findsWidgets);
    });
    await openAndVerify('Tình trạng phòng / giường', () async {
      expect(find.textContaining('10:30'), findsWidgets);
    });
    await openAndVerify('Lịch phục vụ trong ngày', () async {
      expect(find.text('Lịch phục vụ trong ngày'), findsOneWidget);
    });

    // 5. Kho (3 tab Tồn kho · Đặt hàng · Lịch sử) & Kiểm kê cuối ca tách riêng
    await openAndVerify('Kho (Tồn kho · Đặt hàng · Lịch sử)', () async {
      expect(find.text('Tồn kho'), findsOneWidget);
      expect(find.text('Đặt hàng'), findsOneWidget);
      expect(find.text('Lịch sử'), findsOneWidget);
    });
    await openAndVerify('Kiểm kê cuối ca', () async {
      expect(find.text('Kiểm kê cuối ca'), findsOneWidget);
    });

    // 6. Báo cáo vận hành: Hiệu suất, Nhân sự & chấm công, Đối soát ca, Nhật ký vận hành
    await openAndVerify('Hiệu suất phục vụ', () async {
      expect(find.text('Theo KTV'), findsOneWidget);
      expect(find.text('Theo dịch vụ'), findsOneWidget);
    });
    await openAndVerify('Nhân sự & chấm công', () async {
      expect(find.text('Chấm công'), findsOneWidget);
      expect(find.text('Đổi ca & nghỉ'), findsOneWidget);
    });
    await openAndVerify('Đối soát ca', () async {
      expect(find.text('Cần kiểm tra'), findsOneWidget);
      expect(find.text('Đã cân'), findsOneWidget);
      expect(find.text('Chưa chốt'), findsOneWidget);
      // Mở chi tiết đối soát Ca 1 chênh -50.000đ
      await tester.tap(find.textContaining('Chênh -50.000đ').first);
      await tester.pumpAndSettle();
      expect(find.text('Tiền mặt dự kiến'), findsOneWidget);
      expect(find.text('Không cộng vào tiền mặt dự kiến'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
    });
    await openAndVerify('Nhật ký vận hành', () async {
      expect(find.text('Hóa đơn'), findsWidgets);
      expect(find.textContaining('HD-1025'), findsWidgets);
      // Mở chi tiết Xóa bill HD-1025 & xác nhận Quản lý kiểm tra độc lập (QD10-QD11)
      await tester.tap(find.textContaining('HD-1025').first);
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết thao tác · Xóa bill'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Xác nhận đã kiểm tra'),
        220,
        scrollable: find
            .descendant(
              of: find.byType(AuditLogDetailScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Xác nhận đã kiểm tra'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận đã kiểm tra'));
      await tester.pumpAndSettle();
      expect(find.text('Đã kiểm tra · QL Mai Anh'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
    });
  });

  test('30-minute booking grid + 15-minute cleanup locks 10:00 and opens 10:30',
      () {
    // Dịch vụ 30p đặt 09:30 -> phục vụ 09:30-10:00, dọn 10:00-10:15 -> khóa mốc 10:00, mở từ 10:30!
    final cleanupEnd = DateTime(2026, 12, 17, 10, 15);
    expect(
      SpaBookingSlotHelper.nextGridSlotFrom(cleanupEnd),
      DateTime(2026, 12, 17, 10, 30),
    );

    final rooms = ManagerOpsSeed.roomBeds();
    final techs = SpaSeedData.accounts()
        .where((a) => a.role == UserRole.technician && a.branchId == 'cn_q3')
        .toList();
    // Kiểm tra riêng P.đơn 2 · Giường 1 (rb_2 đang dọn đến 10:15)
    final slots = SpaBookingSlotHelper.generateSlots(
      date: DateTime(2026, 12, 17),
      now: DateTime(2026, 12, 17, 10, 0),
      durationMinutes: 30,
      guestCount: 1,
      roomBeds: rooms,
      existingBookings: const [],
      branchTechnicians: techs,
      preferredRoomBedId: 'rb_2',
    );
    final slot1000 = slots.firstWhere((s) => s.startTime.hour == 10 && s.startTime.minute == 0);
    final slot1030 = slots.firstWhere((s) => s.startTime.hour == 10 && s.startTime.minute == 30);
    expect(slot1000.isAvailable, isFalse);
    expect(slot1030.isAvailable, isTrue);
  });

  testWidgets('Đợt 3: KTV (no self-complete) & Lễ tân (Dịch vụ, Lịch hẹn, Bill, Chốt ca) pass on 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    // 1. Đăng nhập & chuyển sang KTV -> Lượt phục vụ
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('KTV').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lượt phục vụ'));
    await tester.pumpAndSettle();

    expect(find.text('Đang phục vụ'), findsWidgets);
    // Mở chi tiết lượt đang phục vụ -> đảm bảo KHÔNG có nút tự bấm hoàn thành (QD08)
    await tester.tap(find.text('Xem chi tiết').first);
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết lượt phục vụ'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('KTV báo Lễ tân khi làm xong'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(TechnicianTurnDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      find.textContaining('KTV báo Lễ tân khi làm xong'),
      findsOneWidget,
    );
    expect(find.text('Hoàn thành dịch vụ'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Chuyển sang tab Đã hoàn thành & Sắp tới của KTV
    await tester.tap(find.text('Đã hoàn thành').first);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 12/2026'), findsOneWidget);
    await tester.tap(find.textContaining('Sắp tới').first);
    await tester.pumpAndSettle();
    expect(find.text('Chỉ hiển thị các lượt được phân công cho bạn.'), findsOneWidget);

    // 2. Chuyển sang Lễ tân -> Đặt lịch (Dịch vụ | Lịch hẹn | Bill)
    await tester.tap(find.text('Lễ tân').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt lịch'));
    await tester.pumpAndSettle();

    expect(find.text('Dịch vụ'), findsOneWidget);
    expect(find.text('Lịch hẹn'), findsOneWidget);

    // Mở Phiếu đặt lịch Gội đầu dưỡng sinh -> kiểm tra lưới mốc 30p + 15p dọn
    await tester.tap(find.text('Gội đầu dưỡng sinh').first);
    await tester.pumpAndSettle();
    expect(find.text('Phiếu đặt lịch'), findsOneWidget);
    expect(
      find.textContaining('lưới 30 phút · đã tính +15 phút dọn phòng'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('12:30–13:15'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(CounterBookingFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('12:30–13:15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12:30–13:15'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Xem lại lịch →'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(CounterBookingFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Xem lại lịch →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem lại lịch →'));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra lịch đặt'), findsOneWidget);
    await tester.tap(find.text('Xác nhận đặt lịch'));
    await tester.pumpAndSettle();

    // Đã tự chuyển sang tab Lịch hẹn -> mở chi tiết lịch đang phục vụ (LH-029) & kiểm tra nút xác nhận hoàn thành thay KTV
    expect(find.textContaining('LH-029'), findsWidgets);
    await tester.tap(find.textContaining('LH-029').first);
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết lịch hẹn'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Xác nhận hoàn thành dịch vụ (QD08)'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(AppointmentDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Xác nhận hoàn thành dịch vụ (QD08)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Chuyển sang tab Bill -> mở HD-0128 & Phiếu chốt ca
    await tester.tap(find.textContaining('Bill').first);
    await tester.pumpAndSettle();
    expect(find.text('Phiếu chốt ca'), findsOneWidget);
    expect(find.text('HD-0128'), findsOneWidget);

    await tester.tap(find.text('HD-0128'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết hóa đơn'), findsOneWidget);
    expect(find.text('Còn phải thu'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Xóa bill'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(BillDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Xóa bill'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Phiếu chốt ca & cuộn xác nhận chốt ca
    await tester.tap(find.text('Phiếu chốt ca'));
    await tester.pumpAndSettle();
    expect(find.text('Tổng quan & kiểm tiền mặt'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Xác nhận chốt ca'),
      320,
      scrollable: find
          .descendant(
            of: find.byType(ShiftClosingScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Xác nhận chốt ca'), findsOneWidget);
  });

  test('Owner 2-way revenue matches identically and allocator handles rounding',
      () {
    // 1. Phân bổ giảm giá theo tỷ trọng khớp đến từng đồng (NT44/NT45)
    final nets = SpaRevenueAllocator.allocateNetAmounts(
      grossAmounts: const [200000, 150000, 150000],
      totalDiscount: 100000,
    );
    expect(nets.fold<int>(0, (s, v) => s + v), 400000);

    // 2. Tổng doanh thu 2 chiều (Theo chi nhánh == Theo dịch vụ == 18.400.000đ)
    final lines = OwnerSeedData.revenueLines();
    final sumByBranch = <String, int>{};
    final sumByService = <String, int>{};
    for (final l in lines) {
      sumByBranch[l.branchId] =
          (sumByBranch[l.branchId] ?? 0) + l.netAllocatedAmount;
      sumByService[l.serviceName] =
          (sumByService[l.serviceName] ?? 0) + l.netAllocatedAmount;
    }
    final totalBranch = sumByBranch.values.fold<int>(0, (s, v) => s + v);
    final totalService = sumByService.values.fold<int>(0, (s, v) => s + v);
    expect(totalBranch, 18400000);
    expect(totalService, totalBranch);
  });

  testWidgets('Đợt 4: Owner (Doanh thu, Cần duyệt, Quản lý 7 mục) pass on 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    // Đăng nhập & chuyển sang Chủ Spa (cuộn nhẹ Demo Toolbar nếu nút ở mép phải)
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Chủ Spa').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chủ Spa').first);
    await tester.pumpAndSettle();

    // 1. Tab Doanh thu (CS01)
    expect(find.text('18.400.000đ'), findsOneWidget);
    await tester.tap(find.text('Doanh thu theo chi nhánh'));
    await tester.pumpAndSettle();
    expect(find.text('CN Quận 3'), findsOneWidget);
    expect(find.text('CN Thủ Đức'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Doanh thu theo dịch vụ'));
    await tester.pumpAndSettle();
    expect(find.text('Gội đầu dưỡng sinh'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // 2. Tab Cần duyệt (CS02–CS04) -> kiểm tra Chờ duyệt, Cần kiểm tra (HD-1025 -> OK · Lý do hợp lệ) & Lịch sử
    await tester.tap(find.text('Cần duyệt'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ĐN-024'), findsWidgets);

    await tester.tap(find.textContaining('Cần kiểm tra').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('HD-1025'), findsWidgets);
    await tester.tap(find.textContaining('HD-1025').first);
    await tester.pumpAndSettle();
    expect(find.text('OK · Lý do hợp lệ'), findsOneWidget);
    await tester.tap(find.text('OK · Lý do hợp lệ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chủ Spa đã xác nhận kiểm tra'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch sử').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('HD-1025'), findsWidgets);

    // 3. Tab Quản lý toàn hệ thống (CS05–CS06: mở đủ 7 mục)
    await tester.tap(find.text('Quản lý').last);
    await tester.pumpAndSettle();

    Future<void> openOwnerHub(String title, String expectedText) async {
      final hubScroll = find
          .descendant(
            of: find.byType(OwnerManagementTab),
            matching: find.byType(Scrollable),
          )
          .first;
      final itemFinder = find.descendant(
        of: find.byType(OwnerManagementTab),
        matching: find.text(title),
      );
      await tester.scrollUntilVisible(
        itemFinder,
        220,
        scrollable: hubScroll,
      );
      await tester.ensureVisible(itemFinder);
      await tester.pumpAndSettle();
      await tester.tap(itemFinder);
      await tester.pumpAndSettle();
      expect(find.textContaining(expectedText), findsWidgets);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
    }

    await openOwnerHub('Nhân sự', 'Nhân sự toàn spa');
    await openOwnerHub('Khách hàng', 'Nguyễn Thu An');
    await openOwnerHub('Dịch vụ', 'Danh mục dịch vụ');
    await openOwnerHub('Kho & cung ứng', 'Tồn hiện tại');
    await openOwnerHub('Tài chính & thuế', 'Đối soát ca');
    await openOwnerHub('Chi nhánh', 'CN Quận 3');
    await openOwnerHub('Nhật ký quản lý', 'Tất cả chi nhánh');
  });

  test('Customer deposit 30% & 2-hour cancel refund policy (QD07/QD09)', () {
    // Giá sau giảm 180.000đ -> cọc 30% = 54.000đ
    expect(SpaDepositPolicyHelper.calculateDeposit30(180000), 54000);

    final now = DateTime(2026, 12, 17, 10, 0);
    // Hủy trước >= 2 giờ (13:00 vs 10:00 = 180p) -> hoàn 80% cọc (43.200đ)
    final (pctGe, amtGe, _) =
        SpaDepositPolicyHelper.calculateCustomerCancelRefund(
      appointmentStart: DateTime(2026, 12, 17, 13, 0),
      now: now,
      depositPaid: 54000,
    );
    expect(pctGe, 80);
    expect(amtGe, 43200);

    // Hủy trước < 2 giờ (11:30 vs 10:00 = 90p) -> giữ 100% cọc (0đ hoàn)
    final (pctLt, amtLt, _) =
        SpaDepositPolicyHelper.calculateCustomerCancelRefund(
      appointmentStart: DateTime(2026, 12, 17, 11, 30),
      now: now,
      depositPaid: 54000,
    );
    expect(pctLt, 0);
    expect(amtLt, 0);
  });

  testWidgets('Đợt 5: Customer (KH01–KH04) search, 10p/30% booking & refund pass on 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    // Đăng nhập & chuyển sang Khách hàng
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Khách hàng').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khách hàng').first);
    await tester.pumpAndSettle();

    // KH01: Tìm kiếm không dấu "goi dau" vẫn khớp "Gội đầu dưỡng sinh"
    expect(find.text('Khám phá dịch vụ'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'goi dau',
    );
    await tester.pumpAndSettle();
    expect(find.text('Gội đầu dưỡng sinh'), findsOneWidget);

    // KH02: Mở đặt dịch vụ lẻ -> chọn khung 13:00 (cách 10:00 >= 2 giờ) -> giữ chỗ 10p & cọc 30%
    await tester.tap(find.text('Đặt lịch').first);
    await tester.pumpAndSettle();
    expect(find.text('Đặt lịch online'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('13:00–13:45'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(CustomerBookingFlowScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('13:00–13:45'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13:00–13:45'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('Giữ chỗ 10 phút & cọc'),
      220,
      scrollable: find
          .descendant(
            of: find.byType(CustomerBookingFlowScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.textContaining('Giữ chỗ 10 phút & cọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Giữ chỗ 10 phút & cọc'));
    await tester.pumpAndSettle();

    expect(find.text('Thanh toán cọc 30%'), findsOneWidget);
    expect(find.textContaining('Đang giữ chỗ: 09:58'), findsOneWidget);
    await tester.tap(find.textContaining('Xác nhận thanh toán cọc'));
    await tester.pumpAndSettle();

    // KH04: Tự chuyển sang Lịch hẹn của tôi -> xem tab Hoàn tiền (HT-007)
    expect(find.text('Lịch hẹn của tôi'), findsOneWidget);
    await tester.tap(find.textContaining('Hoàn tiền').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('HT-007'), findsWidgets);
  });

  testWidgets('Post-QA Refinements: Deep-link KPIs, separated Schedule/Salary & Payslip render cleanly on 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const SpaBaoThyApp());
    await tester.pumpAndSettle();

    // Đăng nhập -> chuyển Quản lý -> bấm KPI "Nhân sự đang làm" trỏ thẳng Danh sách nhân viên
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quản lý').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nhân sự đang làm'));
    await tester.pumpAndSettle();
    expect(find.text('Danh sách nhân viên'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Yêu cầu -> Tạo yêu cầu: KHÔNG có "Đổi ca" trong danh sách gửi Quản lý
    await tester.tap(find.text('Yêu cầu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đổi ca đồng nghiệp'), findsOneWidget);
    await tester.tap(find.text('+ Tạo'));
    await tester.pumpAndSettle();
    expect(find.text('Xin nghỉ'), findsOneWidget);
    expect(find.text('Đổi ca'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Tác vụ -> kiểm tra Lịch làm việc chung (có Ca phát sinh, không có Đăng ký lịch)
    await tester.tap(find.text('Tác vụ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch làm việc chung'));
    await tester.pumpAndSettle();
    expect(find.text('Ca phát sinh'), findsOneWidget);
    expect(find.text('Đăng ký lịch'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Ứng lương -> có tab Lịch sử ứng lương (không có Thống kê lương), phương thức Tiền mặt / Chuyển khoản
    await tester.tap(find.text('Ứng lương'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lịch sử ứng lương'), findsOneWidget);
    expect(find.text('Thống kê lương'), findsNothing);
    expect(find.text('Tiền mặt'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Thống kê lương (tách riêng) -> có Biểu đồ cột + đường
    await tester.tap(find.text('Thống kê lương'));
    await tester.pumpAndSettle();
    expect(find.text('Biểu đồ biến động lương (Cột + Đường)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Mở Phiếu lương -> có bảng kê chi tiết các loại phạt
    await tester.tap(find.text('Phiếu lương'));
    await tester.pumpAndSettle();
    expect(find.text('2. Chi tiết các khoản phạt & khấu trừ'), findsOneWidget);
  });
}
