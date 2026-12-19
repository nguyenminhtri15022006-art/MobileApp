import 'package:flutter_test/flutter_test.dart';
import 'package:spa_bao_thy/models/customer_models.dart';
import 'package:spa_bao_thy/models/manager_hr_policy_models.dart';
import 'package:spa_bao_thy/models/manager_ops_models.dart';
import 'package:spa_bao_thy/models/owner_models.dart';
import 'package:spa_bao_thy/models/spa_models.dart';
import 'package:spa_bao_thy/state/spa_app_state.dart';

void main() {
  group('Đợt 6 — Kiểm thử chéo liên thông 5 vai trò (QD01–QD23)', () {
    test('Kịch bản 1: Quản lý đề nghị nhập kho -> Chủ Spa duyệt (KHÔNG tăng tồn) -> Phiếu nhập thực tế tăng tồn (QD17/QD18)', () {
      final state = SpaAppState();
      state.switchDemoRole(UserRole.manager);

      final itemBefore =
          state.scopedInventory.firstWhere((i) => i.id == 'vt_1');
      final initialStock = itemBefore.stock; // 7 chai

      // 1. Quản lý gửi đề nghị nhập kho -> tồn chưa đổi
      final poErr = state.submitPurchaseOrder(
        lines: [
          PurchaseOrderLine(
            inventoryId: itemBefore.id,
            itemCode: itemBefore.code,
            itemName: itemBefore.name,
            unit: itemBefore.unit,
            stockSnapshot: itemBefore.stock,
            thresholdSnapshot: itemBefore.threshold,
            quantity: 12,
          ),
        ],
        reason: 'Nhập bổ sung dầu gội dưới ngưỡng.',
      );
      expect(poErr, isNull);
      final createdPo = state.scopedPurchaseOrders.first;
      expect(
        state.scopedInventory.firstWhere((i) => i.id == 'vt_1').stock,
        initialStock,
      );

      // 2. Chủ Spa duyệt đề nghị -> TỒN KHO VẪN KHÔNG TĂNG (QD17 / NT38)!
      state.switchDemoRole(UserRole.owner);
      final matchingProposal =
          state.proposals.firstWhere((p) => p.code == createdPo.code);
      final (hist, decideErr) = state.decideApprovalProposalByOwner(
        proposalId: matchingProposal.id,
        approve: true,
        noteOrRejectReason: 'Đồng ý đặt NCC.',
      );
      expect(decideErr, isNull);
      expect(hist?.isApproved, isTrue);
      expect(
        state.scopedInventory.firstWhere((i) => i.id == 'vt_1').stock,
        initialStock,
      );

      // 3. Quản lý lập Phiếu nhập kho thực tế -> Tồn kho tăng đúng +12!
      state.switchDemoRole(UserRole.manager);
      final grErr = state.recordGoodsReceipt(
        linkedPurchaseCode: createdPo.code,
        receivedQtyByInventoryId: {'vt_1': 12},
        voucherNote: 'Hóa đơn giao hàng NCC #999',
      );
      expect(grErr, isNull);
      expect(
        state.scopedInventory.firstWhere((i) => i.id == 'vt_1').stock,
        initialStock + 12,
      );

      // 4. Quản lý gửi đề xuất lương (QD18) -> Chủ Spa duyệt -> đồng bộ Lịch sử
      state.submitPolicyProposal(
        category: PolicyCategory.roleSalary,
        targetName: 'Lễ tân',
        beforeValue: '55.000đ/giờ',
        afterValue: '58.000đ/giờ',
        unitLabel: 'đ/giờ',
        conditionLabel: 'Áp dụng từ kỳ lương mới',
        effectiveDateLabel: '01/01/2027',
        reason: 'Điều chỉnh mặt bằng lương CN Quận 3.',
      );
      final salaryPropCode =
          state.policyProposalsByCategory(PolicyCategory.roleSalary).first.code;
      state.switchDemoRole(UserRole.owner);
      final ownerSalaryProp =
          state.proposals.firstWhere((p) => p.code == salaryPropCode);
      final (salHist, salErr) = state.decideApprovalProposalByOwner(
        proposalId: ownerSalaryProp.id,
        approve: true,
      );
      expect(salErr, isNull);
      expect(salHist?.category, 'Nhân sự');
    });

    test('Kịch bản 2: Lễ tân xóa bill ngay -> Quản lý & Chủ Spa kiểm tra độc lập + Phiếu chốt ca bất biến (QD10–QD11)', () {
      final state = SpaAppState();
      state.switchDemoRole(UserRole.receptionist);

      // 1. Lễ tân xóa bill HD-0130 ngay lập tức (không cần duyệt trước)
      final targetBill =
          state.scopedBills.firstWhere((b) => b.code == 'HD-0130');
      final delErr = state.deleteBillByReceptionist(
        billId: targetBill.id,
        reason: 'Tạo trùng hóa đơn khi khách đổi dịch vụ',
      );
      expect(delErr, isNull);

      final afterDelete =
          state.scopedBills.firstWhere((b) => b.code == 'HD-0130');
      expect(afterDelete.isDeleted, isTrue);
      expect(afterDelete.remainingToCollect, 0);
      expect(afterDelete.managerVerified, isFalse);
      expect(afterDelete.ownerVerified, isFalse);

      // 2. Quản lý kiểm tra trong Nhật ký -> độc lập với Chủ Spa
      state.switchDemoRole(UserRole.manager);
      expect(
        state.scopedAuditLogs.any((l) => l.sourceCode == 'HD-0130'),
        isTrue,
      );
      state.verifyDeletedBillByManager('HD-0130');
      final afterManagerCheck =
          state.scopedBills.firstWhere((b) => b.code == 'HD-0130');
      expect(afterManagerCheck.managerVerified, isTrue);
      expect(afterManagerCheck.ownerVerified, isFalse);

      // 3. Chủ Spa bấm OK · Lý do hợp lệ -> độc lập với Quản lý, bill vẫn Đã xóa
      state.switchDemoRole(UserRole.owner);
      final ownerHist = state.verifyDeletedBillByOwner('HD-0130');
      expect(ownerHist, isNotNull);
      final afterOwnerCheck =
          state.scopedBills.firstWhere((b) => b.code == 'HD-0130');
      expect(afterOwnerCheck.ownerVerified, isTrue);
      expect(afterOwnerCheck.isDeleted, isTrue);

      // 4. Lễ tân chốt ca -> tạo bản chụp bất biến & đồng bộ sang Đối soát ca Quản lý
      state.switchDemoRole(UserRole.receptionist);
      final snap = state.confirmShiftClosing(
        shiftName: 'Ca 1',
        openingCash: 1000000,
        countedCash: 1320000,
        cashServiceCollected: 400000,
        cashDepositRefunded: 80000,
        cashExpenses: 0,
        bankTransferCollected: 565000,
        grossCompletedValue: 900000,
        totalDiscount: 100000,
        netCompletedValue: 800000,
        handedOverCount: 1,
        handedOverAmount: 240000,
        deletedBillCount: 2,
      );
      expect(snap, isNotNull);
      expect(snap!.variance, 0);

      state.switchDemoRole(UserRole.manager);
      expect(
        state.scopedReconciliations.any((r) => r.id == 'rc_closed_${snap.id}'),
        isTrue,
      );
    });

    test('Kịch bản 3: Quản lý khóa giờ ra tương lai ca đang chạy (NT34), duyệt tăng ca -> Kỳ lương NV & cô lập CN (NT46)', () {
      final state = SpaAppState();
      state.switchDemoRole(UserRole.manager);

      // 1. Cô lập chi nhánh (NT46): Quản lý CN Quận 3 không thấy NV CN Thủ Đức (Thu Trang) và log HD-2011
      expect(
        state.staffInCurrentScope.any((s) => s.fullName == 'Thu Trang'),
        isFalse,
      );
      expect(
        state.scopedAuditLogs.any((l) => l.sourceCode == 'HD-2011'),
        isFalse,
      );

      // 2. Lúc 10:00 (trong Ca 1: 08:30-14:00), khóa nhập trước giờ ra tương lai (NT34)
      final activeShift = state.branchAttendanceRecords.firstWhere(
        (a) =>
            a.date.day == 17 &&
            a.shiftType == ShiftType.ca1 &&
            a.checkIn != null &&
            a.checkOut == null,
      );
      final futureOutErr = state.managerUpdateAttendance(
        attendanceId: activeShift.id,
        newCheckOut: DateTime(2026, 12, 17, 14, 0),
        reason: 'Thử nhập giờ ra trước khi hết ca',
      );
      expect(futureOutErr, isNotNull);

      // 3. Duyệt tăng ca -> đồng bộ ngay sang AttendanceRecord.approvedOvertimeMinutes của NV
      final pendingOt = state.scopedOvertimeApprovals
          .firstWhere((o) => o.status == RequestStatus.pending);
      final otErr = state.decideOvertime(
        overtimeId: pendingOt.id,
        approve: true,
        approvedMinutes: pendingOt.overtimeProposedMinutes,
      );
      expect(otErr, isNull);
      final syncedAtt = state.branchAttendanceRecords
          .firstWhere((a) => a.id == pendingOt.attendanceId);
      expect(
        syncedAtt.approvedOvertimeMinutes,
        pendingOt.overtimeProposedMinutes,
      );
    });

    test('Kịch bản 4: Khách đặt cọc 30% -> Lễ tân check-in & hoàn thành thay KTV -> Hủy >=2h hoàn 80% & Reset sạch (QD07–QD09)', () {
      final state = SpaAppState();
      state.switchDemoRole(UserRole.customer);

      final svc = state.services.firstWhere((s) => s.code == 'DV-021'); // 200k
      final netAfterVip = 180000;
      final deposit30 = SpaDepositPolicyHelper.calculateDeposit30(netAfterVip);
      expect(deposit30, 54000);

      final ktv = state.techniciansForBranch('cn_q3').first;

      // 1. Khách đặt lịch online lúc 13:00 (cách 10:00 >= 2h) cọc 30%
      final (created, bookErr) = state.createOnlineBookingWithDeposit(
        branchId: 'cn_q3',
        service: svc,
        guestCount: 1,
        sessionStartTimes: [DateTime(2026, 12, 17, 13, 0)],
        roomBed: 'P.đôi 1 · Giường 1',
        technician: ktv,
        netTotalPrice: netAfterVip,
        depositPaid: deposit30,
      );
      expect(bookErr, isNull);
      expect(created.length, 1);
      final bk = created.first;

      // 2. Khách gửi yêu cầu đổi lịch -> hiện ngay ở Lễ tân
      final rrErr = state.submitCustomerRescheduleRequest(
        bookingId: bk.id,
        requestedStartTime: DateTime(2026, 12, 18, 11, 0),
        reason: 'Bận họp buổi trưa',
      );
      expect(rrErr, isNull);

      state.switchDemoRole(UserRole.receptionist);
      expect(
        state.scopedRescheduleRequests.any((r) => r.bookingCode == bk.code),
        isTrue,
      );
      expect(
        state.scopedShiftDepositEvents.any((e) => e.bookingCode == bk.code),
        isTrue,
      );

      // 3. Lễ tân Check-in (tạo bill trừ sẵn cọc 54.000đ) + Ghi bắt đầu & Hoàn thành thay KTV (idempotent!)
      final draftBill = state.markBookingCustomerArrived(bk.id);
      expect(draftBill, isNotNull);
      expect(draftBill!.remainingToCollect, netAfterVip - deposit30);

      expect(state.startBookingService(bk.id), isNull);
      state.completeBookingService(bk.id);
      state.completeBookingService(bk.id); // bấm lặp không lỗi, không tăng kép

      state.switchDemoRole(UserRole.technician);
      final ktvTurn = state.scopedBookings.firstWhere((b) => b.id == bk.id);
      expect(ktvTurn.statusLabel, 'Đã hoàn thành');

      // 4. Khách đặt thêm 1 lịch 15:00 rồi hủy ngay (cách 10:00 = 5h >= 2h) -> hoàn 80% cọc ở trạng thái chờ thực chi (NT31)
      state.switchDemoRole(UserRole.customer);
      final (created2, _) = state.createOnlineBookingWithDeposit(
        branchId: 'cn_q3',
        service: svc,
        guestCount: 1,
        sessionStartTimes: [DateTime(2026, 12, 17, 15, 0)],
        roomBed: 'P.đôi 1 · Giường 2',
        technician: ktv,
        netTotalPrice: netAfterVip,
        depositPaid: deposit30,
      );
      final (refundRec, cancelErr) = state.cancelBookingByCustomer(
        bookingId: created2.first.id,
        reason: 'Đổi kế hoạch',
      );
      expect(cancelErr, isNull);
      expect(refundRec, isNotNull);
      expect(refundRec!.refundPercent, 80);
      expect(refundRec.refundAmount, 43200);
      expect(refundRec.statusLabel, 'Đã duyệt hoàn · chờ thực chi');

      // 5. Doanh thu 2 chiều Chủ Spa vẫn luôn khớp tuyệt đối
      state.switchDemoRole(UserRole.owner);
      final lines = state.ownerRevenueLines;
      final sumA = lines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);
      final allocCheck = SpaRevenueAllocator.allocateNetAmounts(
        grossAmounts: const [300000, 200000],
        totalDiscount: 77777,
      );
      expect(allocCheck.fold<int>(0, (s, v) => s + v), 500000 - 77777);
      expect(sumA, 18400000);

      // 6. Reset khôi phục dữ liệu mẫu sạch sẽ
      state.resetDemoData();
      expect(state.scopedBookings.any((b) => b.id == bk.id), isFalse);
    });

    test('Kịch bản 5: Khóa ngày đã qua, sửa/xóa ca phát sinh nhiều giờ, công bố -> Thông báo nội bộ, đổi ca ngang hàng & ứng lương < lương tháng', () {
      final state = SpaAppState();
      state.switchDemoRole(UserRole.manager);

      // 1. Khóa ngày đã qua (16/12 < 17/12): không thể xếp ca, tạo ca phát sinh hay công bố
      final pastDate = DateTime(2026, 12, 16);
      expect(state.isPastDate(pastDate), isTrue);
      expect(
        state.saveShiftRoster(
          date: pastDate,
          shiftType: ShiftType.ca1,
          staffIds: const ['acc_ktv_01'],
        ),
        isNotNull,
      );
      expect(state.publishDaySchedule(pastDate), isNotNull);

      // 2. Tạo -> Sửa -> Xóa Ca phát sinh nhiều giờ (5 giờ: 14:00–19:00) cho ngày tương lai 18/12
      final targetDate = DateTime(2026, 12, 18);
      final createExErr = state.createExtraShift(
        date: targetDate,
        startTime: DateTime(2026, 12, 18, 14, 0),
        endTime: DateTime(2026, 12, 18, 19, 0),
        roleLabel: 'KTV',
        requiredSkills: const ['Gội đầu dưỡng sinh'],
        targetCount: 1,
        reason: 'Tăng cường KTV ca chiều kéo dài 5 tiếng',
        staffIds: const ['acc_ktv_04'],
      );
      expect(createExErr, isNull);
      final createdEx = state.scopedExtraShifts.first;
      expect(createdEx.endTime.difference(createdEx.startTime).inHours, 5);

      final editExErr = state.updateExtraShift(
        extraShiftId: createdEx.id,
        date: targetDate,
        startTime: DateTime(2026, 12, 18, 14, 0),
        endTime: DateTime(2026, 12, 18, 20, 0),
        roleLabel: 'KTV',
        requiredSkills: const ['Gội đầu dưỡng sinh'],
        targetCount: 1,
        reason: 'Kéo dài thêm 1 tiếng thành 6 tiếng',
        staffIds: const ['acc_ktv_04'],
      );
      expect(editExErr, isNull);
      expect(
        state.scopedExtraShifts
            .firstWhere((e) => e.id == createdEx.id)
            .endTime
            .hour,
        20,
      );

      // 3. Công bố lịch ngày 18/12 -> tạo thông báo mới trong Thông báo nội bộ
      final noticesBefore = state.internalContents
          .where((c) => c.kind == InternalContentKind.notice)
          .length;
      expect(state.publishDaySchedule(targetDate), isNull);
      final noticesAfter = state.internalContents
          .where((c) => c.kind == InternalContentKind.notice)
          .toList();
      expect(noticesAfter.length, noticesBefore + 1);
      expect(noticesAfter.first.title, contains('18/12/2026'));
      expect(noticesAfter.first.isUnread, isTrue);

      // Xóa ca phát sinh
      expect(state.deleteExtraShift(createdEx.id), isNull);
      expect(
        state.scopedExtraShifts.any((e) => e.id == createdEx.id),
        isFalse,
      );

      // 4. Đổi ca giữa nhân viên với nhau -> KHÔNG tăng hàng chờ duyệt Quản lý
      state.switchDemoRole(UserRole.receptionist);
      final managerPendingBefore = state.branchPendingRequests.length;
      final peer = state.staffInCurrentScope
          .firstWhere((s) => s.id != state.currentUser!.id);
      final swapErr = state.createPeerShiftSwap(
        toStaff: peer,
        targetDate: DateTime(2026, 12, 17),
        fromShiftLabel: 'Ca 1 · 08:30–14:00',
        toShiftLabel: 'Ca 2 · 13:30–19:00',
        reason: 'Nhờ đồng nghiệp đổi ca giúp buổi sáng.',
      );
      expect(swapErr, isNull);
      expect(state.branchPendingRequests.length, managerPendingBefore);
      expect(state.myPeerShiftSwaps.isNotEmpty, isTrue);

      // 5. Ứng lương: chỉ cho phép < mức lương tháng hiện tại
      final monthlyCap = state.estimatedMonthlySalaryFor('Tháng 12/2026');
      final overErr = state.submitSalaryAdvance(
        amount: monthlyCap,
        reason: 'Thử ứng bằng đúng mức lương tháng',
        paymentMethod: 'Tiền mặt',
      );
      expect(overErr, isNotNull);

      final okAdvErr = state.submitSalaryAdvance(
        amount: 600000,
        reason: 'Ứng tiền mặt chi phí đột xuất',
        paymentMethod: 'Tiền mặt',
        advanceDate: DateTime(2026, 12, 17),
      );
      expect(okAdvErr, isNull);
      expect(state.mySalaryAdvances.first.paymentMethod, 'Tiền mặt');
    });
  });
}
