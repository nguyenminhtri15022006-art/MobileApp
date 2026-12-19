import 'package:flutter/foundation.dart';
import 'spa_models.dart';

/// === CÔNG VIỆC & GIAO VIỆC TỰ ĐỘNG (QL14: dscv.png, giaoviectudong.png) ===
@immutable
class WorkTemplate {
  const WorkTemplate({
    required this.id,
    required this.name,
    required this.instructions,
    required this.requiredPhotos,
    required this.roles,
    required this.branchId,
    required this.deadlineBeforeShiftEndMinutes,
    required this.requiresManagerApproval,
    required this.isActive,
    this.samplePhotoLabels = const [],
  });

  final String id;
  final String name;
  final String instructions;
  final int requiredPhotos;
  final List<String> roles;
  final String branchId;
  final int deadlineBeforeShiftEndMinutes;
  final bool requiresManagerApproval;
  final bool isActive;
  final List<String> samplePhotoLabels;

  WorkTemplate copyWith({
    String? name,
    String? instructions,
    int? requiredPhotos,
    List<String>? roles,
    int? deadlineBeforeShiftEndMinutes,
    bool? requiresManagerApproval,
    bool? isActive,
    List<String>? samplePhotoLabels,
  }) {
    return WorkTemplate(
      id: id,
      name: name ?? this.name,
      instructions: instructions ?? this.instructions,
      requiredPhotos: requiredPhotos ?? this.requiredPhotos,
      roles: roles ?? this.roles,
      branchId: branchId,
      deadlineBeforeShiftEndMinutes:
          deadlineBeforeShiftEndMinutes ?? this.deadlineBeforeShiftEndMinutes,
      requiresManagerApproval:
          requiresManagerApproval ?? this.requiresManagerApproval,
      isActive: isActive ?? this.isActive,
      samplePhotoLabels: samplePhotoLabels ?? this.samplePhotoLabels,
    );
  }
}

@immutable
class WorkTemplateLog {
  const WorkTemplateLog({
    required this.id,
    required this.actionType, // 'Tạo mẫu' | 'Sửa' | 'Ngừng áp dụng' | 'Kích hoạt'
    required this.templateName,
    required this.actorName,
    required this.timestamp,
    required this.description,
    this.templateId,
  });

  final String id;
  final String actionType;
  final String templateName;
  final String actorName;
  final DateTime timestamp;
  final String description;
  final String? templateId;
}

@immutable
class AutoAssignSchedule {
  const AutoAssignSchedule({
    required this.id,
    required this.templateId,
    required this.templateName,
    required this.branchId,
    required this.rolesLabel,
    required this.assigneeCount,
    required this.frequencyLabel,
    required this.triggerBeforeEndMinutes,
    required this.isRunning,
  });

  final String id;
  final String templateId;
  final String templateName;
  final String branchId;
  final String rolesLabel;
  final int assigneeCount;
  final String frequencyLabel;
  final int triggerBeforeEndMinutes;
  final bool isRunning;

  AutoAssignSchedule copyWith({bool? isRunning}) {
    return AutoAssignSchedule(
      id: id,
      templateId: templateId,
      templateName: templateName,
      branchId: branchId,
      rolesLabel: rolesLabel,
      assigneeCount: assigneeCount,
      frequencyLabel: frequencyLabel,
      triggerBeforeEndMinutes: triggerBeforeEndMinutes,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

enum TaskExecStatus {
  pendingReview,
  approved,
  notDone,
  redoRequested;

  String get label {
    switch (this) {
      case TaskExecStatus.pendingReview:
        return 'Chờ duyệt';
      case TaskExecStatus.approved:
        return 'Đã duyệt';
      case TaskExecStatus.notDone:
        return 'Chưa làm';
      case TaskExecStatus.redoRequested:
        return 'Yêu cầu làm lại';
    }
  }
}

@immutable
class TaskExecutionResult {
  const TaskExecutionResult({
    required this.id,
    required this.branchId,
    required this.templateName,
    required this.staffName,
    required this.staffRole,
    required this.shiftLabel,
    required this.date,
    required this.submittedAtLabel,
    required this.photoCount,
    required this.status,
    this.redoReason,
  });

  final String id;
  final String branchId;
  final String templateName;
  final String staffName;
  final String staffRole;
  final String shiftLabel;
  final DateTime date;
  final String? submittedAtLabel;
  final int photoCount;
  final TaskExecStatus status;
  final String? redoReason;

  TaskExecutionResult copyWith({
    TaskExecStatus? status,
    String? redoReason,
  }) {
    return TaskExecutionResult(
      id: id,
      branchId: branchId,
      templateName: templateName,
      staffName: staffName,
      staffRole: staffRole,
      shiftLabel: shiftLabel,
      date: date,
      submittedAtLabel: submittedAtLabel,
      photoCount: photoCount,
      status: status ?? this.status,
      redoReason: redoReason ?? this.redoReason,
    );
  }
}

/// === NGOẠI LỆ LỊCH DO LỄ TÂN CHUYỂN (QL07 / DH04) ===
@immutable
class EscalatedBookingException {
  const EscalatedBookingException({
    required this.id,
    required this.bookingCode,
    required this.branchId,
    required this.customerName,
    required this.serviceName,
    required this.originalSlotLabel,
    required this.requestedSlotLabel,
    required this.exceptionType,
    required this.checkedResourcesSummary,
    required this.receptionistName,
    required this.reason,
    required this.createdAt,
    required this.isResolved,
    this.resolutionNote,
  });

  final String id;
  final String bookingCode;
  final String branchId;
  final String customerName;
  final String serviceName;
  final String originalSlotLabel;
  final String requestedSlotLabel;
  final String exceptionType;
  final String checkedResourcesSummary;
  final String receptionistName;
  final String reason;
  final DateTime createdAt;
  final bool isResolved;
  final String? resolutionNote;

  EscalatedBookingException copyWith({
    bool? isResolved,
    String? resolutionNote,
  }) {
    return EscalatedBookingException(
      id: id,
      bookingCode: bookingCode,
      branchId: branchId,
      customerName: customerName,
      serviceName: serviceName,
      originalSlotLabel: originalSlotLabel,
      requestedSlotLabel: requestedSlotLabel,
      exceptionType: exceptionType,
      checkedResourcesSummary: checkedResourcesSummary,
      receptionistName: receptionistName,
      reason: reason,
      createdAt: createdAt,
      isResolved: isResolved ?? this.isResolved,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}

/// === PHÒNG / GIƯỜNG & CÔNG THỨC 30P + 15P DỌN (QL08 / NT47) ===
enum RoomBedState {
  available,
  serving,
  cleaning,
  maintenance;

  String get label {
    switch (this) {
      case RoomBedState.available:
        return 'Trống';
      case RoomBedState.serving:
        return 'Đang phục vụ';
      case RoomBedState.cleaning:
        return 'Đang dọn (15p)';
      case RoomBedState.maintenance:
        return 'Bảo trì';
    }
  }
}

@immutable
class RoomBedResource {
  const RoomBedResource({
    required this.id,
    required this.branchId,
    required this.name,
    required this.typeLabel,
    required this.state,
    this.currentBookingCode,
    this.currentServiceName,
    this.serviceEndTime,
    this.cleanupEndTime,
    this.note,
  });

  final String id;
  final String branchId;
  final String name;
  final String typeLabel;
  final RoomBedState state;
  final String? currentBookingCode;
  final String? currentServiceName;
  final DateTime? serviceEndTime;
  final DateTime? cleanupEndTime;
  final String? note;

  /// Mốc 30 phút kế tiếp >= thời điểm dọn xong (làm tròn lên bội số 30p!)
  DateTime? get nextAvailable30MinSlot {
    final end = cleanupEndTime;
    if (end == null) return null;
    final rem = end.minute % 30;
    if (rem == 0) return end;
    return end.add(Duration(minutes: 30 - rem));
  }

  RoomBedResource copyWith({
    RoomBedState? state,
    String? currentBookingCode,
    String? currentServiceName,
    DateTime? serviceEndTime,
    DateTime? cleanupEndTime,
    String? note,
  }) {
    return RoomBedResource(
      id: id,
      branchId: branchId,
      name: name,
      typeLabel: typeLabel,
      state: state ?? this.state,
      currentBookingCode: currentBookingCode ?? this.currentBookingCode,
      currentServiceName: currentServiceName ?? this.currentServiceName,
      serviceEndTime: serviceEndTime ?? this.serviceEndTime,
      cleanupEndTime: cleanupEndTime ?? this.cleanupEndTime,
      note: note ?? this.note,
    );
  }
}

/// === KHO, ĐỀ NGHỊ NHẬP, PHIẾU NHẬP & KIỂM KÊ CUỐI CA (QL09–QL10 / QD17) ===
@immutable
class PurchaseOrderLine {
  const PurchaseOrderLine({
    required this.inventoryId,
    required this.itemCode,
    required this.itemName,
    required this.unit,
    required this.stockSnapshot,
    required this.thresholdSnapshot,
    required this.quantity,
  });

  final String inventoryId;
  final String itemCode;
  final String itemName;
  final String unit;
  final int stockSnapshot;
  final int thresholdSnapshot;
  final int quantity;
}

@immutable
class PurchaseOrderRecord {
  const PurchaseOrderRecord({
    required this.id,
    required this.code,
    required this.branchId,
    required this.proposerName,
    required this.createdAt,
    required this.reason,
    required this.lines,
    required this.status,
    this.rejectReason,
    this.receiptRecorded = false,
  });

  final String id;
  final String code;
  final String branchId;
  final String proposerName;
  final DateTime createdAt;
  final String reason;
  final List<PurchaseOrderLine> lines;
  final RequestStatus status;
  final String? rejectReason;
  final bool receiptRecorded;

  int get totalQuantity => lines.fold<int>(0, (s, l) => s + l.quantity);

  PurchaseOrderRecord copyWith({
    RequestStatus? status,
    String? rejectReason,
    bool? receiptRecorded,
  }) {
    return PurchaseOrderRecord(
      id: id,
      code: code,
      branchId: branchId,
      proposerName: proposerName,
      createdAt: createdAt,
      reason: reason,
      lines: lines,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
      receiptRecorded: receiptRecorded ?? this.receiptRecorded,
    );
  }
}

@immutable
class GoodsReceiptLine {
  const GoodsReceiptLine({
    required this.inventoryId,
    required this.itemName,
    required this.unit,
    required this.beforeStock,
    required this.receivedQty,
    required this.afterStock,
  });

  final String inventoryId;
  final String itemName;
  final String unit;
  final int beforeStock;
  final int receivedQty;
  final int afterStock;
}

@immutable
class GoodsReceiptRecord {
  const GoodsReceiptRecord({
    required this.id,
    required this.code,
    required this.branchId,
    required this.actorName,
    required this.timestamp,
    required this.lines,
    this.linkedPurchaseCode,
    this.voucherNote,
  });

  final String id;
  final String code;
  final String branchId;
  final String actorName;
  final DateTime timestamp;
  final List<GoodsReceiptLine> lines;
  final String? linkedPurchaseCode;
  final String? voucherNote;
}

@immutable
class StockCheckLine {
  const StockCheckLine({
    required this.inventoryId,
    required this.itemCode,
    required this.itemName,
    required this.unit,
    required this.systemStock,
    required this.countedStock,
    required this.threshold,
  });

  final String inventoryId;
  final String itemCode;
  final String itemName;
  final String unit;
  final int systemStock;
  final int countedStock;
  final int threshold;

  int get variance => countedStock - systemStock;
  bool get isBelowAfterCount => countedStock < threshold;
}

@immutable
class StockCheckRecord {
  const StockCheckRecord({
    required this.id,
    required this.code,
    required this.branchId,
    required this.shiftLabel,
    required this.checkerName,
    required this.confirmedAt,
    required this.reason,
    required this.lines,
  });

  final String id;
  final String code;
  final String branchId;
  final String shiftLabel;
  final String checkerName;
  final DateTime confirmedAt;
  final String reason;
  final List<StockCheckLine> lines;
}

/// === ĐỐI SOÁT CA (QL12: doisoat.png) ===
enum ReconciliationStatus {
  variance,
  balanced,
  unclosed;

  String get label {
    switch (this) {
      case ReconciliationStatus.variance:
        return 'Cần kiểm tra';
      case ReconciliationStatus.balanced:
        return 'Khớp tiền';
      case ReconciliationStatus.unclosed:
        return 'Chưa chốt ca';
    }
  }
}

@immutable
class ShiftReconciliationRecord {
  const ShiftReconciliationRecord({
    required this.id,
    required this.branchId,
    required this.date,
    required this.shiftName,
    required this.shiftHours,
    required this.receptionistName,
    required this.status,
    required this.openingCash,
    required this.cashCollected,
    required this.cashRefunded,
    required this.cashExpenses,
    required this.countedCash,
    required this.bankTransferCollected,
    required this.voucherDiscount,
    required this.handedOverUnpaidAmount,
    required this.deletedBillPendingAmount,
    this.handedOverBillCode,
    this.deletedBillCode,
    this.expenseVoucherCode,
    this.expenseNote,
  });

  final String id;
  final String branchId;
  final DateTime date;
  final String shiftName;
  final String shiftHours;
  final String receptionistName;
  final ReconciliationStatus status;
  final int openingCash;
  final int cashCollected;
  final int cashRefunded;
  final int cashExpenses;
  final int countedCash;
  final int bankTransferCollected;
  final int voucherDiscount;
  final int handedOverUnpaidAmount;
  final int deletedBillPendingAmount;
  final String? handedOverBillCode;
  final String? deletedBillCode;
  final String? expenseVoucherCode;
  final String? expenseNote;

  int get expectedCash =>
      openingCash + cashCollected - cashRefunded - cashExpenses;
  int get variance => countedCash - expectedCash;
}
