import 'package:flutter/foundation.dart';
import 'spa_models.dart';

/// 5 nhóm chính sách lương (QL11 / QD18) dùng chung luồng:
/// Danh sách đang áp dụng -> Tạo đề xuất -> Xem trước & gửi Chủ duyệt -> Lịch sử
enum PolicyCategory {
  roleSalary,
  penalty,
  allowance,
  holiday,
  overtimeRule;

  String get title {
    switch (this) {
      case PolicyCategory.roleSalary:
        return 'Lương theo chức vụ';
      case PolicyCategory.penalty:
        return 'Cấu hình phạt';
      case PolicyCategory.allowance:
        return 'Cấu hình phụ cấp';
      case PolicyCategory.holiday:
        return 'Hệ số lương ngày lễ';
      case PolicyCategory.overtimeRule:
        return 'Cấu hình tăng ca';
    }
  }

  String get codePrefix {
    switch (this) {
      case PolicyCategory.roleSalary:
        return 'TL';
      case PolicyCategory.penalty:
        return 'PH';
      case PolicyCategory.allowance:
        return 'PA';
      case PolicyCategory.holiday:
        return 'NL';
      case PolicyCategory.overtimeRule:
        return 'TC';
    }
  }
}

/// Mục cấu hình đang áp dụng (cho cả 5 nhóm chính sách)
@immutable
class PolicyConfigItem {
  const PolicyConfigItem({
    required this.id,
    required this.category,
    required this.groupLabel,
    required this.name,
    required this.currentValue,
    required this.unitLabel,
    required this.conditionLabel,
    required this.effectiveFrom,
    this.affectedStaffCount,
    this.isLockedToOwner = false,
    this.isConfigured = true,
    this.isEnabled = true,
    this.excludeNote,
    this.exampleFormula,
  });

  final String id;
  final PolicyCategory category;
  final String groupLabel;
  final String name;
  final String currentValue;
  final String unitLabel;
  final String conditionLabel;
  final String effectiveFrom;
  final int? affectedStaffCount;
  final bool isLockedToOwner;
  final bool isConfigured;
  final bool isEnabled;
  final String? excludeNote;
  final String? exampleFormula;
}

/// Bản ghi đề xuất chính sách lương do Quản lý gửi (dùng chung component lịch sử NT53)
@immutable
class PolicyProposalRecord {
  const PolicyProposalRecord({
    required this.id,
    required this.code,
    required this.category,
    required this.branchId,
    required this.targetName,
    required this.beforeValue,
    required this.afterValue,
    required this.unitLabel,
    required this.conditionLabel,
    required this.effectiveDateLabel,
    required this.reason,
    required this.proposerName,
    required this.createdAt,
    required this.status,
    this.affectedSummary,
    this.excludeNote,
    this.reviewerName,
    this.reviewedAt,
    this.rejectReason,
  });

  final String id;
  final String code;
  final PolicyCategory category;
  final String branchId;
  final String targetName;
  final String beforeValue;
  final String afterValue;
  final String unitLabel;
  final String conditionLabel;
  final String effectiveDateLabel;
  final String reason;
  final String proposerName;
  final DateTime createdAt;
  final RequestStatus status;
  final String? affectedSummary;
  final String? excludeNote;
  final String? reviewerName;
  final DateTime? reviewedAt;
  final String? rejectReason;

  PolicyProposalRecord copyWith({
    RequestStatus? status,
    String? reviewerName,
    DateTime? reviewedAt,
    String? rejectReason,
  }) {
    return PolicyProposalRecord(
      id: id,
      code: code,
      category: category,
      branchId: branchId,
      targetName: targetName,
      beforeValue: beforeValue,
      afterValue: afterValue,
      unitLabel: unitLabel,
      conditionLabel: conditionLabel,
      effectiveDateLabel: effectiveDateLabel,
      reason: reason,
      proposerName: proposerName,
      createdAt: createdAt,
      status: status ?? this.status,
      affectedSummary: affectedSummary,
      excludeNote: excludeNote,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rejectReason: rejectReason ?? this.rejectReason,
    );
  }
}

/// Bản ghi xác nhận tăng ca thực tế của nhân viên (tangca1.png & tangca2.png)
@immutable
class OvertimeApprovalItem {
  const OvertimeApprovalItem({
    required this.id,
    required this.attendanceId,
    required this.staffId,
    required this.staffName,
    required this.staffRole,
    required this.branchId,
    required this.date,
    required this.shiftLabel,
    required this.scheduledRange,
    required this.actualRange,
    required this.overtimeProposedMinutes,
    required this.hourlyRate,
    required this.multiplierPercent,
    required this.reason,
    required this.status,
    this.approvedMinutes = 0,
    this.adjustReason,
    this.reviewerName,
    this.reviewedAt,
  });

  final String id;
  final String attendanceId;
  final String staffId;
  final String staffName;
  final String staffRole;
  final String branchId;
  final DateTime date;
  final String shiftLabel;
  final String scheduledRange;
  final String actualRange;
  final int overtimeProposedMinutes;
  final int hourlyRate;
  final int multiplierPercent;
  final String reason;
  final RequestStatus status;
  final int approvedMinutes;
  final String? adjustReason;
  final String? reviewerName;
  final DateTime? reviewedAt;

  int estimatedPayFor(int minutes) =>
      ((minutes / 60.0) * hourlyRate * (multiplierPercent / 100.0)).round();

  OvertimeApprovalItem copyWith({
    RequestStatus? status,
    int? approvedMinutes,
    String? adjustReason,
    String? reviewerName,
    DateTime? reviewedAt,
  }) {
    return OvertimeApprovalItem(
      id: id,
      attendanceId: attendanceId,
      staffId: staffId,
      staffName: staffName,
      staffRole: staffRole,
      branchId: branchId,
      date: date,
      shiftLabel: shiftLabel,
      scheduledRange: scheduledRange,
      actualRange: actualRange,
      overtimeProposedMinutes: overtimeProposedMinutes,
      hourlyRate: hourlyRate,
      multiplierPercent: multiplierPercent,
      reason: reason,
      status: status ?? this.status,
      approvedMinutes: approvedMinutes ?? this.approvedMinutes,
      adjustReason: adjustReason ?? this.adjustReason,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}

/// Thông tin ca phát sinh (caphatsinh.jpg)
@immutable
class ExtraShiftDefinition {
  const ExtraShiftDefinition({
    required this.id,
    required this.branchId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.roleLabel,
    required this.requiredSkills,
    required this.targetCount,
    required this.reason,
    required this.staffIds,
    required this.isPublished,
    this.relatedBookingCode,
  });

  final String id;
  final String branchId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final String roleLabel;
  final List<String> requiredSkills;
  final int targetCount;
  final String reason;
  final List<String> staffIds;
  final bool isPublished;
  final String? relatedBookingCode;

  ExtraShiftDefinition copyWith({
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    String? roleLabel,
    List<String>? requiredSkills,
    int? targetCount,
    String? reason,
    List<String>? staffIds,
    bool? isPublished,
    String? relatedBookingCode,
  }) {
    return ExtraShiftDefinition(
      id: id,
      branchId: branchId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      roleLabel: roleLabel ?? this.roleLabel,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      targetCount: targetCount ?? this.targetCount,
      reason: reason ?? this.reason,
      staffIds: staffIds ?? this.staffIds,
      isPublished: isPublished ?? this.isPublished,
      relatedBookingCode: relatedBookingCode ?? this.relatedBookingCode,
    );
  }
}
