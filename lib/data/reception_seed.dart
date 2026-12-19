import '../models/reception_models.dart';
import '../models/spa_models.dart';

/// Dữ liệu mẫu chuyên sâu cho Lễ tân & KTV (Đợt 3: LT01–LT08, KTV01–KTV03)
abstract final class ReceptionSeedData {
  static List<RescheduleRequestRecord> rescheduleRequests() => [
        RescheduleRequestRecord(
          id: 'rr_1',
          bookingCode: 'LH-028',
          branchId: 'cn_q3',
          customerName: 'Nguyễn Thu An',
          customerPhone: '0988456218',
          serviceName: 'Gội đầu dưỡng sinh',
          guestCount: 2,
          oldSlotLabel: '18/12/2026 · 10:30–11:15',
          requestedSlotLabel: '20/12/2026 · 11:00–11:45',
          requestedStartTime: DateTime(2026, 12, 20, 11, 0),
          reason: 'Khách bận việc đột xuất giờ cũ',
          resourceCheckOk: true,
          resourceCheckSummary:
              'Phòng/Giường: Trống · KTV đủ điều kiện: Có (đã tính 15 phút vệ sinh)',
          status: RequestStatus.pending,
        ),
        RescheduleRequestRecord(
          id: 'rr_2',
          bookingCode: 'LH-025',
          branchId: 'cn_q3',
          customerName: 'Trần Hải Yến',
          customerPhone: '0903112233',
          serviceName: 'Massage toàn thân tinh dầu',
          guestCount: 1,
          oldSlotLabel: '15/12/2026 · 14:00–15:00',
          requestedSlotLabel: '16/12/2026 · 15:00–16:00',
          requestedStartTime: DateTime(2026, 12, 16, 15, 0),
          reason: 'Đổi sang ngày phù hợp hơn',
          resourceCheckOk: true,
          resourceCheckSummary: 'Đã xác nhận còn phòng & KTV',
          status: RequestStatus.approved,
        ),
      ];

  static List<ShiftExpenseItem> shiftExpenses() => [
        ShiftExpenseItem(
          id: 'exp_1',
          branchId: 'cn_q3',
          title: 'Mua hoa tươi & nước suối đón khách',
          amount: 100000,
          methodLabel: 'Tiền mặt',
          actorName: 'Lễ tân Ngọc Anh',
          timestamp: DateTime(2026, 12, 17, 9, 15),
          voucherNote: 'Phiếu chi PC-013 · Đã đính kèm ảnh hóa đơn quầy',
        ),
        ShiftExpenseItem(
          id: 'exp_2',
          branchId: 'cn_q3',
          title: 'Mua trà gừng tiếp khách',
          amount: 35000,
          methodLabel: 'Tiền mặt',
          actorName: 'Lễ tân Ngọc Anh',
          timestamp: DateTime(2026, 12, 17, 9, 45),
          voucherNote: 'Phiếu chi PC-014 · Hóa đơn bán lẻ cửa hàng đối diện',
        ),
      ];

  static List<ShiftDepositEvent> shiftDepositEvents() => [
        ShiftDepositEvent(
          id: 'dep_1',
          branchId: 'cn_q3',
          bookingCode: 'LH-028',
          label: 'Thu cọc online 30% (Chị Mai)',
          isRefund: false,
          amount: 60000,
          methodLabel: 'Chuyển khoản',
          timestamp: DateTime(2026, 12, 17, 9, 10),
        ),
        ShiftDepositEvent(
          id: 'dep_2',
          branchId: 'cn_q3',
          bookingCode: 'LH-030',
          label: 'Thu cọc online 30% (Chị Minh Châu)',
          isRefund: false,
          amount: 105000,
          methodLabel: 'Chuyển khoản',
          timestamp: DateTime(2026, 12, 17, 9, 28),
        ),
        ShiftDepositEvent(
          id: 'dep_3',
          branchId: 'cn_q3',
          bookingCode: 'LH-022',
          label: 'Hoàn 80% cọc hủy trước ≥ 2 giờ',
          isRefund: true,
          amount: 80000,
          methodLabel: 'Tiền mặt',
          timestamp: DateTime(2026, 12, 17, 9, 35),
        ),
      ];
}
