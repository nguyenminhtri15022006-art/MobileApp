import 'package:flutter/foundation.dart';

/// Hồ sơ theo dõi hoàn tiền cọc của Khách hàng (KH04 / QD07 / NT31)
/// Lưu ý NT31: Duyệt hoàn ≠ thực chi hoàn (chỉ ghi nhận thực chi vào ca chuyển tiền thành công).
@immutable
class CustomerRefundRecord {
  const CustomerRefundRecord({
    required this.id,
    required this.code,
    required this.bookingCode,
    required this.branchId,
    required this.customerName,
    required this.serviceName,
    required this.depositPaid,
    required this.refundAmount,
    required this.refundPercent,
    required this.policySummary,
    required this.statusLabel, // 'Đã duyệt hoàn · chờ thực chi' | 'Đã hoàn tiền'
    required this.createdAt,
  });

  final String id;
  final String code;
  final String bookingCode;
  final String branchId;
  final String customerName;
  final String serviceName;
  final int depositPaid;
  final int refundAmount;
  final int refundPercent;
  final String policySummary;
  final String statusLabel;
  final DateTime createdAt;
}

/// Bộ tính cọc 30% & hoàn hủy theo mốc 2 giờ (QD07 / QD09 / QD12)
abstract final class SpaDepositPolicyHelper {
  /// Tiền cọc 30% tổng giá sau giảm, làm tròn đồng (QD09)
  static int calculateDeposit30(int netPrice) {
    if (netPrice <= 0) return 0;
    return (netPrice * 0.30).round();
  }

  /// Tính số tiền hoàn theo mốc 2 giờ (120 phút) cho khách tự hủy (QD07)
  /// Trả về (refundPercent, refundAmount, policyText)
  static (int, int, String) calculateCustomerCancelRefund({
    required DateTime appointmentStart,
    required DateTime now,
    required int depositPaid,
  }) {
    if (depositPaid <= 0) {
      return (0, 0, 'Lịch hẹn không có tiền cọc phát sinh.');
    }
    final minutesBefore = appointmentStart.difference(now).inMinutes;
    if (minutesBefore >= 120) {
      final refund = (depositPaid * 0.80).round();
      return (
        80,
        refund,
        'Hủy trước ≥ 2 giờ: hoàn 80% tiền cọc (giữ 20% phí hủy theo QD07).',
      );
    }
    return (
      0,
      0,
      'Hủy trước < 2 giờ: giữ 100% tiền cọc theo chính sách Spa Bảo Thy (QD07).',
    );
  }
}
