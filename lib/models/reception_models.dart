import 'package:flutter/foundation.dart';
import 'spa_models.dart';

/// Tiến độ từng dịch vụ thành phần trong Combo (QD13: 1 dòng giá gói trong bill, theo dõi từng thành phần khi phục vụ)
@immutable
class ComboComponentProgress {
  const ComboComponentProgress({
    required this.name,
    required this.durationMinutes,
    this.isStarted = false,
    this.isCompleted = false,
    this.completedAtLabel,
  });

  final String name;
  final int durationMinutes;
  final bool isStarted;
  final bool isCompleted;
  final String? completedAtLabel;

  ComboComponentProgress copyWith({
    bool? isStarted,
    bool? isCompleted,
    String? completedAtLabel,
  }) {
    return ComboComponentProgress(
      name: name,
      durationMinutes: durationMinutes,
      isStarted: isStarted ?? this.isStarted,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAtLabel: completedAtLabel ?? this.completedAtLabel,
    );
  }
}

/// Yêu cầu đổi lịch từ ứng dụng khách hàng (lichhen.png bước 5–6)
@immutable
class RescheduleRequestRecord {
  const RescheduleRequestRecord({
    required this.id,
    required this.bookingCode,
    required this.branchId,
    required this.customerName,
    required this.customerPhone,
    required this.serviceName,
    required this.guestCount,
    required this.oldSlotLabel,
    required this.requestedSlotLabel,
    required this.requestedStartTime,
    required this.reason,
    required this.resourceCheckOk,
    required this.resourceCheckSummary,
    required this.status,
    this.decisionReason,
  });

  final String id;
  final String bookingCode;
  final String branchId;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final int guestCount;
  final String oldSlotLabel;
  final String requestedSlotLabel;
  final DateTime requestedStartTime;
  final String reason;
  final bool resourceCheckOk;
  final String resourceCheckSummary;
  final RequestStatus status;
  final String? decisionReason;

  RescheduleRequestRecord copyWith({
    RequestStatus? status,
    String? decisionReason,
  }) {
    return RescheduleRequestRecord(
      id: id,
      bookingCode: bookingCode,
      branchId: branchId,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: serviceName,
      guestCount: guestCount,
      oldSlotLabel: oldSlotLabel,
      requestedSlotLabel: requestedSlotLabel,
      requestedStartTime: requestedStartTime,
      reason: reason,
      resourceCheckOk: resourceCheckOk,
      resourceCheckSummary: resourceCheckSummary,
      status: status ?? this.status,
      decisionReason: decisionReason ?? this.decisionReason,
    );
  }
}

/// Khoản chi tiền mặt trong ca của Lễ tân (phieuchotca.png bước 3–4)
@immutable
class ShiftExpenseItem {
  const ShiftExpenseItem({
    required this.id,
    required this.branchId,
    required this.title,
    required this.amount,
    required this.methodLabel,
    required this.actorName,
    required this.timestamp,
    required this.voucherNote,
  });

  final String id;
  final String branchId;
  final String title;
  final int amount;
  final String methodLabel;
  final String actorName;
  final DateTime timestamp;
  final String voucherNote;
}

/// Giao dịch thu cọc / hoàn cọc phát sinh trong ca (phieuchotca.png bước 2)
@immutable
class ShiftDepositEvent {
  const ShiftDepositEvent({
    required this.id,
    required this.branchId,
    required this.bookingCode,
    required this.label,
    required this.isRefund,
    required this.amount,
    required this.methodLabel,
    required this.timestamp,
  });

  final String id;
  final String branchId;
  final String bookingCode;
  final String label;
  final bool isRefund;
  final int amount;
  final String methodLabel;
  final DateTime timestamp;
}

/// Bản chụp bất biến của Phiếu chốt ca sau khi Lễ tân xác nhận (QD11 / phieuchotca.png bước 6)
@immutable
class ShiftClosingSnapshot {
  const ShiftClosingSnapshot({
    required this.id,
    required this.branchId,
    required this.date,
    required this.shiftName,
    required this.receptionistName,
    required this.closedAt,
    required this.openingCash,
    required this.cashServiceCollected,
    required this.cashDepositRefunded,
    required this.cashExpenses,
    required this.expectedCash,
    required this.countedCash,
    required this.bankTransferCollected,
    required this.grossCompletedValue,
    required this.totalDiscount,
    required this.netCompletedValue,
    required this.handedOverCount,
    required this.handedOverAmount,
    required this.deletedBillCount,
    this.note,
  });

  final String id;
  final String branchId;
  final DateTime date;
  final String shiftName;
  final String receptionistName;
  final DateTime closedAt;
  final int openingCash;
  final int cashServiceCollected;
  final int cashDepositRefunded;
  final int cashExpenses;
  final int expectedCash;
  final int countedCash;
  final int bankTransferCollected;
  final int grossCompletedValue;
  final int totalDiscount;
  final int netCompletedValue;
  final int handedOverCount;
  final int handedOverAmount;
  final int deletedBillCount;
  final String? note;

  int get variance => countedCash - expectedCash;
}
