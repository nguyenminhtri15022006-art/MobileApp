import 'package:flutter/foundation.dart';
import 'reception_models.dart';

/// 5 vai trò theo đặc tả Chương 4 & Bảng 3.4
enum UserRole {
  receptionist,
  technician,
  manager,
  owner,
  customer;

  String get displayName {
    switch (this) {
      case UserRole.receptionist:
        return 'Lễ tân';
      case UserRole.technician:
        return 'Kỹ thuật viên (KTV)';
      case UserRole.manager:
        return 'Quản lý';
      case UserRole.owner:
        return 'Chủ Spa';
      case UserRole.customer:
        return 'Khách hàng';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.receptionist:
        return 'Lễ tân';
      case UserRole.technician:
        return 'KTV';
      case UserRole.manager:
        return 'Quản lý';
      case UserRole.owner:
        return 'Chủ Spa';
      case UserRole.customer:
        return 'Khách hàng';
    }
  }

  String get headerRoleLabel {
    switch (this) {
      case UserRole.receptionist:
        return 'LỄ TÂN';
      case UserRole.technician:
        return 'KỸ THUẬT VIÊN (KTV)';
      case UserRole.manager:
        return 'QUẢN LÝ';
      case UserRole.owner:
        return 'CHỦ SPA · OWNER';
      case UserRole.customer:
        return 'KHÁCH HÀNG';
    }
  }

  bool get isStaffWithSharedHome =>
      this == UserRole.receptionist ||
      this == UserRole.technician ||
      this == UserRole.manager;
}

@immutable
class BranchModel {
  const BranchModel({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    required this.phone,
    required this.openHours,
    required this.isActive,
    required this.washBeds,
    required this.massageBeds,
  });

  final String id;
  final String code;
  final String name;
  final String address;
  final String phone;
  final String openHours;
  final bool isActive;
  final int washBeds;
  final int massageBeds;

  BranchModel copyWith({
    String? name,
    String? address,
    String? phone,
    String? openHours,
    bool? isActive,
    int? washBeds,
    int? massageBeds,
  }) {
    return BranchModel(
      id: id,
      code: code,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      openHours: openHours ?? this.openHours,
      isActive: isActive ?? this.isActive,
      washBeds: washBeds ?? this.washBeds,
      massageBeds: massageBeds ?? this.massageBeds,
    );
  }
}

@immutable
class AppAccount {
  const AppAccount({
    required this.id,
    required this.employeeCode,
    required this.username,
    required this.password,
    required this.fullName,
    required this.initials,
    required this.role,
    required this.department,
    required this.position,
    required this.branchId,
    required this.phone,
    required this.email,
    required this.joinedDate,
    required this.hourlyRate,
    this.skills = const [],
    this.workStatus = 'Đang làm việc',
    this.isLocked = false,
    this.requiresPasswordChange = false,
    this.notifySchedule = true,
    this.notifyRequests = true,
    this.notifyMessages = true,
    this.notifySystem = true,
  });

  final String id;
  final String employeeCode;
  final String username;
  final String password;
  final String fullName;
  final String initials;
  final UserRole role;
  final String department;
  final String position;
  final String branchId;
  final String phone;
  final String email;
  final DateTime joinedDate;
  final int hourlyRate;
  final List<String> skills;
  final String workStatus;
  final bool isLocked;
  final bool requiresPasswordChange;
  final bool notifySchedule;
  final bool notifyRequests;
  final bool notifyMessages;
  final bool notifySystem;

  AppAccount copyWith({
    String? fullName,
    String? password,
    String? phone,
    String? email,
    UserRole? role,
    String? department,
    String? position,
    String? branchId,
    int? hourlyRate,
    List<String>? skills,
    String? workStatus,
    bool? requiresPasswordChange,
    bool? notifySchedule,
    bool? notifyRequests,
    bool? notifyMessages,
    bool? notifySystem,
  }) {
    return AppAccount(
      id: id,
      employeeCode: employeeCode,
      username: username,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      initials: initials,
      role: role ?? this.role,
      department: department ?? this.department,
      position: position ?? this.position,
      branchId: branchId ?? this.branchId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      joinedDate: joinedDate,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      skills: skills ?? this.skills,
      workStatus: workStatus ?? this.workStatus,
      isLocked: isLocked,
      requiresPasswordChange:
          requiresPasswordChange ?? this.requiresPasswordChange,
      notifySchedule: notifySchedule ?? this.notifySchedule,
      notifyRequests: notifyRequests ?? this.notifyRequests,
      notifyMessages: notifyMessages ?? this.notifyMessages,
      notifySystem: notifySystem ?? this.notifySystem,
    );
  }
}

/// Ca 1: 08:30–14:00, Ca 2: 13:30–19:00, Ca phát sinh: khung giờ riêng (QD01)
enum ShiftType {
  ca1,
  ca2,
  extra;

  String get label {
    switch (this) {
      case ShiftType.ca1:
        return 'Ca 1';
      case ShiftType.ca2:
        return 'Ca 2';
      case ShiftType.extra:
        return 'Ca phát sinh';
    }
  }
}

@immutable
class AttendanceEditLog {
  const AttendanceEditLog({
    required this.editedAt,
    required this.editorName,
    required this.fieldLabel,
    required this.beforeValue,
    required this.afterValue,
    required this.reason,
  });

  final DateTime editedAt;
  final String editorName;
  final String fieldLabel;
  final String beforeValue;
  final String afterValue;
  final String reason;
}

/// Bản ghi ca & chấm công dùng chung (Single Source of Truth - QD01/QD02)
@immutable
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.branchId,
    required this.date,
    required this.shiftType,
    required this.scheduledStart,
    required this.scheduledEnd,
    this.originalCheckIn,
    this.originalCheckOut,
    this.effectiveCheckIn,
    this.effectiveCheckOut,
    this.approvedOvertimeMinutes = 0,
    this.allowanceAmount = 0,
    this.deductionAmount = 0,
    this.hourlyRateSnapshot = 60000,
    this.isPublished = true,
    this.isConfirmed = false,
    this.editLogs = const [],
  });

  final String id;
  final String staffId;
  final String staffName;
  final String branchId;
  final DateTime date;
  final ShiftType shiftType;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final DateTime? originalCheckIn;
  final DateTime? originalCheckOut;
  final DateTime? effectiveCheckIn;
  final DateTime? effectiveCheckOut;
  final int approvedOvertimeMinutes;
  final int allowanceAmount;
  final int deductionAmount;
  final int hourlyRateSnapshot;
  final bool isPublished;
  final bool isConfirmed;
  final List<AttendanceEditLog> editLogs;

  DateTime? get checkIn => effectiveCheckIn ?? originalCheckIn;
  DateTime? get checkOut => effectiveCheckOut ?? originalCheckOut;

  int get lateMinutes {
    final ci = checkIn;
    if (ci == null) return 0;
    final diff = ci.difference(scheduledStart).inMinutes;
    return diff > 0 ? diff : 0;
  }

  int get earlyLeaveMinutes {
    final co = checkOut;
    if (co == null) return 0;
    final diff = scheduledEnd.difference(co).inMinutes;
    return diff > 0 ? diff : 0;
  }

  double get scheduledHours =>
      scheduledEnd.difference(scheduledStart).inMinutes / 60.0;

  /// Vào sớm tính công thường từ đầu ca; ra muộn chỉ tính tăng ca khi được duyệt (QD02/NT13)
  double get regularWorkedHours {
    final ci = checkIn;
    final co = checkOut;
    if (ci == null || co == null) return 0;
    final effectiveStart = ci.isBefore(scheduledStart) ? scheduledStart : ci;
    final effectiveEnd = co.isAfter(scheduledEnd) ? scheduledEnd : co;
    final mins = effectiveEnd.difference(effectiveStart).inMinutes;
    return mins > 0 ? mins / 60.0 : 0;
  }

  int get regularPay => (regularWorkedHours * hourlyRateSnapshot).round();
  int get overtimePay =>
      ((approvedOvertimeMinutes / 60.0) * hourlyRateSnapshot * 1.5).round();
  int get estimatedTotalPay =>
      regularPay + overtimePay + allowanceAmount - deductionAmount;

  /// Tính trạng thái ca theo thời gian thực (CH04 / QD02 / NT19 / NT34)
  String statusAt(DateTime now) {
    final ci = checkIn;
    final co = checkOut;
    if (ci != null && co != null) {
      if (lateMinutes > 0) return 'Đi trễ $lateMinutes phút';
      if (earlyLeaveMinutes > 0) return 'Về sớm $earlyLeaveMinutes phút';
      return 'Đủ công';
    }
    if (now.isBefore(scheduledStart)) {
      return 'Sắp vào ca';
    }
    if (!now.isAfter(scheduledEnd)) {
      // Đang trong ca: KHÔNG báo thiếu giờ ra hay đủ công!
      return ci != null ? 'Đang làm' : 'Chưa ghi nhận vào ca';
    }
    // Sau giờ kết thúc ca
    if (ci != null && co == null) {
      return 'Thiếu giờ ra · Cần kiểm tra';
    }
    return 'Chưa có mốc công';
  }

  bool isMissingCheckOutAt(DateTime now) =>
      now.isAfter(scheduledEnd) && checkIn != null && checkOut == null;

  bool isInProgressAt(DateTime now) =>
      !now.isBefore(scheduledStart) &&
      !now.isAfter(scheduledEnd) &&
      checkIn != null &&
      checkOut == null;

  AttendanceRecord copyWith({
    DateTime? originalCheckIn,
    DateTime? originalCheckOut,
    DateTime? effectiveCheckIn,
    DateTime? effectiveCheckOut,
    int? approvedOvertimeMinutes,
    int? allowanceAmount,
    bool? isPublished,
    bool? isConfirmed,
    List<AttendanceEditLog>? editLogs,
  }) {
    return AttendanceRecord(
      id: id,
      staffId: staffId,
      staffName: staffName,
      branchId: branchId,
      date: date,
      shiftType: shiftType,
      scheduledStart: scheduledStart,
      scheduledEnd: scheduledEnd,
      originalCheckIn: originalCheckIn ?? this.originalCheckIn,
      originalCheckOut: originalCheckOut ?? this.originalCheckOut,
      effectiveCheckIn: effectiveCheckIn ?? this.effectiveCheckIn,
      effectiveCheckOut: effectiveCheckOut ?? this.effectiveCheckOut,
      approvedOvertimeMinutes:
          approvedOvertimeMinutes ?? this.approvedOvertimeMinutes,
      allowanceAmount: allowanceAmount ?? this.allowanceAmount,
      deductionAmount: deductionAmount,
      hourlyRateSnapshot: hourlyRateSnapshot,
      isPublished: isPublished ?? this.isPublished,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      editLogs: editLogs ?? this.editLogs,
    );
  }
}

enum StaffRequestType {
  leave,
  shiftSwap,
  attendanceFix,
  overtime;

  String get label {
    switch (this) {
      case StaffRequestType.leave:
        return 'Xin nghỉ';
      case StaffRequestType.shiftSwap:
        return 'Đổi ca';
      case StaffRequestType.attendanceFix:
        return 'Bổ sung chấm công';
      case StaffRequestType.overtime:
        return 'Đề nghị tăng ca';
    }
  }
}

enum RequestStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case RequestStatus.pending:
        return 'Chờ duyệt';
      case RequestStatus.approved:
        return 'Đã duyệt';
      case RequestStatus.rejected:
        return 'Từ chối';
    }
  }
}

@immutable
class StaffRequest {
  const StaffRequest({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.branchId,
    required this.type,
    required this.targetDate,
    required this.shiftLabel,
    required this.reason,
    required this.createdAt,
    required this.status,
    this.detailNote,
    this.attachmentName,
    this.reviewerName,
    this.reviewedAt,
    this.rejectReason,
  });

  final String id;
  final String staffId;
  final String staffName;
  final String branchId;
  final StaffRequestType type;
  final DateTime targetDate;
  final String shiftLabel;
  final String reason;
  final DateTime createdAt;
  final RequestStatus status;
  final String? detailNote;
  final String? attachmentName;
  final String? reviewerName;
  final DateTime? reviewedAt;
  final String? rejectReason;

  StaffRequest copyWith({
    RequestStatus? status,
    String? reviewerName,
    DateTime? reviewedAt,
    String? rejectReason,
  }) {
    return StaffRequest(
      id: id,
      staffId: staffId,
      staffName: staffName,
      branchId: branchId,
      type: type,
      targetDate: targetDate,
      shiftLabel: shiftLabel,
      reason: reason,
      createdAt: createdAt,
      status: status ?? this.status,
      detailNote: detailNote,
      attachmentName: attachmentName,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rejectReason: rejectReason ?? this.rejectReason,
    );
  }
}

@immutable
class ShiftPreferenceSubmission {
  const ShiftPreferenceSubmission({
    required this.id,
    required this.staffId,
    required this.weekLabel,
    required this.selectedSlots,
    required this.submittedAt,
  });

  final String id;
  final String staffId;
  final String weekLabel;
  final List<String> selectedSlots;
  final DateTime submittedAt;
}

@immutable
class SalaryAdvanceRequest {
  const SalaryAdvanceRequest({
    required this.id,
    required this.staffId,
    required this.amount,
    required this.reason,
    required this.createdAt,
    required this.status,
    this.paymentMethod = 'Chuyển khoản',
    this.advanceDate,
    this.targetMonthLabel = 'Tháng 12/2026',
    this.branchName = 'CN Quận 3',
    this.bankNote,
  });

  final String id;
  final String staffId;
  final int amount;
  final String reason;
  final DateTime createdAt;
  final RequestStatus status;
  final String paymentMethod; // 'Tiền mặt' | 'Chuyển khoản'
  final DateTime? advanceDate;
  final String targetMonthLabel;
  final String branchName;
  final String? bankNote;

  DateTime get effectiveAdvanceDate => advanceDate ?? createdAt;
}

/// Trao đổi đổi ca trực tiếp giữa các nhân viên (không gửi duyệt Quản lý)
@immutable
class PeerShiftSwapRequest {
  const PeerShiftSwapRequest({
    required this.id,
    required this.branchId,
    required this.fromStaffId,
    required this.fromStaffName,
    required this.fromShiftLabel,
    required this.toStaffId,
    required this.toStaffName,
    required this.toShiftLabel,
    required this.targetDate,
    required this.reason,
    required this.statusLabel,
    required this.createdAt,
  });

  final String id;
  final String branchId;
  final String fromStaffId;
  final String fromStaffName;
  final String fromShiftLabel;
  final String toStaffId;
  final String toStaffName;
  final String toShiftLabel;
  final DateTime targetDate;
  final String reason;
  final String statusLabel; // 'Đã gửi đồng nghiệp' | 'Đồng nghiệp đã xác nhận'
  final DateTime createdAt;
}

@immutable
class AssignedTaskItem {
  const AssignedTaskItem({
    required this.id,
    required this.sourceCode,
    required this.role,
    required this.branchId,
    required this.timeLabel,
    required this.title,
    required this.description,
    required this.statusLabel,
    required this.isWarning,
    required this.isInProgress,
    this.assignedStaffId,
    this.isCompleted = false,
  });

  final String id;
  final String sourceCode;
  final UserRole role;
  final String branchId;
  final String timeLabel;
  final String title;
  final String description;
  final String statusLabel;
  final bool isWarning;
  final bool isInProgress;
  final String? assignedStaffId;
  final bool isCompleted;
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.sourceCardTitle,
    this.sourceCardSubtitle,
    this.sourceBranchId,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final String? sourceCardTitle;
  final String? sourceCardSubtitle;
  final String? sourceBranchId;
}

@immutable
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.initials,
    required this.isGroup,
    required this.branchId,
    required this.unreadCount,
    required this.messages,
  });

  final String id;
  final String title;
  final String subtitle;
  final String initials;
  final bool isGroup;
  final String branchId;
  final int unreadCount;
  final List<ChatMessage> messages;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  ChatConversation copyWith({
    int? unreadCount,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      id: id,
      title: title,
      subtitle: subtitle,
      initials: initials,
      isGroup: isGroup,
      branchId: branchId,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}

enum InternalContentKind { notice, news, messageFromManager, policyRule }

@immutable
class InternalContentItem {
  const InternalContentItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.summary,
    required this.body,
    required this.date,
    this.isUnread = false,
  });

  final String id;
  final InternalContentKind kind;
  final String title;
  final String summary;
  final String body;
  final DateTime date;
  final bool isUnread;

  InternalContentItem copyWith({bool? isUnread}) {
    return InternalContentItem(
      id: id,
      kind: kind,
      title: title,
      summary: summary,
      body: body,
      date: date,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

@immutable
class RecruitmentItem {
  const RecruitmentItem({
    required this.id,
    required this.title,
    required this.branchName,
    required this.salaryRange,
    required this.requirements,
    required this.isOpen,
  });

  final String id;
  final String title;
  final String branchName;
  final String salaryRange;
  final String requirements;
  final bool isOpen;
}

/// Dữ liệu tóm tắt xuyên vai trò (để kết nối giai đoạn 2: Lễ tân, KTV, Quản lý, Chủ Spa, Khách)
@immutable
class ServiceCatalogItem {
  const ServiceCatalogItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
    required this.cleanupMinutes,
    required this.isCombo,
    this.sessionsCount = 1,
  });

  final String id;
  final String code;
  final String name;
  final String category;
  final int price;
  final int durationMinutes;
  final int cleanupMinutes;
  final bool isCombo;
  final int sessionsCount;
}

@immutable
class BookingRecord {
  const BookingRecord({
    required this.id,
    required this.code,
    required this.branchId,
    required this.customerName,
    required this.customerPhone,
    required this.serviceName,
    required this.startTime,
    required this.durationMinutes,
    required this.roomBed,
    required this.technicianId,
    required this.technicianName,
    required this.priceSnapshot,
    required this.depositPaid,
    required this.statusLabel,
    required this.sourceLabel,
    this.needsDispatch = false,
    this.guestCount = 1,
    this.serviceNote,
    this.customerArrivedAt,
    this.actualStartTime,
    this.actualEndTime,
    this.confirmedByReceptionist,
    this.cancelReason,
    this.cancelledBy,
    this.cancelledAt,
    this.depositPolicyResult,
    this.isCombo = false,
    this.comboComponents = const [],
    this.courseSessionIndex,
    this.courseTotalSessions,
    this.timelineEvents = const [],
  });

  final String id;
  final String code;
  final String branchId;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final DateTime startTime;
  final int durationMinutes;
  final String roomBed;
  final String technicianId;
  final String technicianName;
  final int priceSnapshot;
  final int depositPaid;
  final String statusLabel;
  final String sourceLabel;
  final bool needsDispatch;
  final int guestCount;
  final String? serviceNote;
  final DateTime? customerArrivedAt;
  final DateTime? actualStartTime;
  final DateTime? actualEndTime;
  final String? confirmedByReceptionist;
  final String? cancelReason;
  final String? cancelledBy;
  final DateTime? cancelledAt;
  final String? depositPolicyResult;
  final bool isCombo;
  final List<ComboComponentProgress> comboComponents;
  final int? courseSessionIndex;
  final int? courseTotalSessions;
  final List<String> timelineEvents;

  DateTime get expectedEndTime =>
      startTime.add(Duration(minutes: durationMinutes));

  DateTime get cleanupEndTime =>
      startTime.add(Duration(minutes: durationMinutes + 15));

  BookingRecord copyWith({
    DateTime? startTime,
    String? roomBed,
    String? technicianId,
    String? technicianName,
    String? statusLabel,
    bool? needsDispatch,
    String? serviceNote,
    DateTime? customerArrivedAt,
    DateTime? actualStartTime,
    DateTime? actualEndTime,
    String? confirmedByReceptionist,
    String? cancelReason,
    String? cancelledBy,
    DateTime? cancelledAt,
    String? depositPolicyResult,
    List<ComboComponentProgress>? comboComponents,
    List<String>? timelineEvents,
  }) {
    return BookingRecord(
      id: id,
      code: code,
      branchId: branchId,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: serviceName,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes,
      roomBed: roomBed ?? this.roomBed,
      technicianId: technicianId ?? this.technicianId,
      technicianName: technicianName ?? this.technicianName,
      priceSnapshot: priceSnapshot,
      depositPaid: depositPaid,
      statusLabel: statusLabel ?? this.statusLabel,
      sourceLabel: sourceLabel,
      needsDispatch: needsDispatch ?? this.needsDispatch,
      guestCount: guestCount,
      serviceNote: serviceNote ?? this.serviceNote,
      customerArrivedAt: customerArrivedAt ?? this.customerArrivedAt,
      actualStartTime: actualStartTime ?? this.actualStartTime,
      actualEndTime: actualEndTime ?? this.actualEndTime,
      confirmedByReceptionist:
          confirmedByReceptionist ?? this.confirmedByReceptionist,
      cancelReason: cancelReason ?? this.cancelReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      depositPolicyResult: depositPolicyResult ?? this.depositPolicyResult,
      isCombo: isCombo,
      comboComponents: comboComponents ?? this.comboComponents,
      courseSessionIndex: courseSessionIndex,
      courseTotalSessions: courseTotalSessions,
      timelineEvents: timelineEvents ?? this.timelineEvents,
    );
  }
}

@immutable
class BillRecord {
  const BillRecord({
    required this.id,
    required this.code,
    required this.branchId,
    required this.customerName,
    required this.serviceSummary,
    required this.netTotal,
    required this.paidAmount,
    required this.isPaid,
    required this.isDeleted,
    this.deleteReason,
    this.deletedBy,
    this.ownerVerified = false,
    this.managerVerified = false,
    this.bookingCode,
    this.guestCount = 1,
    this.appointmentTimeLabel,
    this.arrivedTimeLabel,
    this.completedTimeLabel,
    this.grossTotal,
    this.discountLabel,
    this.discountAmount = 0,
    this.depositAmount = 0,
    this.depositSource,
    this.depositCode,
    this.paymentMethod,
    this.paidAt,
    this.deletedAt,
  });

  final String id;
  final String code;
  final String branchId;
  final String customerName;
  final String serviceSummary;
  final int netTotal;
  final int paidAmount;
  final bool isPaid;
  final bool isDeleted;
  final String? deleteReason;
  final String? deletedBy;
  final bool ownerVerified;
  final bool managerVerified;
  final String? bookingCode;
  final int guestCount;
  final String? appointmentTimeLabel;
  final String? arrivedTimeLabel;
  final String? completedTimeLabel;
  final int? grossTotal;
  final String? discountLabel;
  final int discountAmount;
  final int depositAmount;
  final String? depositSource;
  final String? depositCode;
  final String? paymentMethod;
  final DateTime? paidAt;
  final DateTime? deletedAt;

  int get remainingToCollect =>
      isDeleted || isPaid ? 0 : (netTotal - paidAmount).clamp(0, netTotal);

  BillRecord copyWith({
    int? paidAmount,
    bool? isPaid,
    bool? isDeleted,
    String? deleteReason,
    String? deletedBy,
    bool? ownerVerified,
    bool? managerVerified,
    String? paymentMethod,
    DateTime? paidAt,
    DateTime? deletedAt,
    String? completedTimeLabel,
  }) {
    return BillRecord(
      id: id,
      code: code,
      branchId: branchId,
      customerName: customerName,
      serviceSummary: serviceSummary,
      netTotal: netTotal,
      paidAmount: paidAmount ?? this.paidAmount,
      isPaid: isPaid ?? this.isPaid,
      isDeleted: isDeleted ?? this.isDeleted,
      deleteReason: deleteReason ?? this.deleteReason,
      deletedBy: deletedBy ?? this.deletedBy,
      ownerVerified: ownerVerified ?? this.ownerVerified,
      managerVerified: managerVerified ?? this.managerVerified,
      bookingCode: bookingCode,
      guestCount: guestCount,
      appointmentTimeLabel: appointmentTimeLabel,
      arrivedTimeLabel: arrivedTimeLabel,
      completedTimeLabel: completedTimeLabel ?? this.completedTimeLabel,
      grossTotal: grossTotal,
      discountLabel: discountLabel,
      discountAmount: discountAmount,
      depositAmount: depositAmount,
      depositSource: depositSource,
      depositCode: depositCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidAt: paidAt ?? this.paidAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

@immutable
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.code,
    required this.branchId,
    required this.name,
    required this.unit,
    required this.stock,
    required this.threshold,
  });

  final String id;
  final String code;
  final String branchId;
  final String name;
  final String unit;
  final int stock;
  final int threshold;

  bool get isBelowThreshold => stock < threshold;

  InventoryItem copyWith({int? stock}) {
    return InventoryItem(
      id: id,
      code: code,
      branchId: branchId,
      name: name,
      unit: unit,
      stock: stock ?? this.stock,
      threshold: threshold,
    );
  }
}

@immutable
class ApprovalProposal {
  const ApprovalProposal({
    required this.id,
    required this.code,
    required this.branchId,
    required this.category,
    required this.title,
    required this.beforeValue,
    required this.afterValue,
    required this.proposerName,
    required this.reason,
    required this.effectiveDateLabel,
    required this.status,
  });

  final String id;
  final String code;
  final String branchId;
  final String category; // 'Kho' | 'Nhân sự'
  final String title;
  final String beforeValue;
  final String afterValue;
  final String proposerName;
  final String reason;
  final String effectiveDateLabel;
  final RequestStatus status;

  ApprovalProposal copyWith({RequestStatus? status}) {
    return ApprovalProposal(
      id: id,
      code: code,
      branchId: branchId,
      category: category,
      title: title,
      beforeValue: beforeValue,
      afterValue: afterValue,
      proposerName: proposerName,
      reason: reason,
      effectiveDateLabel: effectiveDateLabel,
      status: status ?? this.status,
    );
  }
}

@immutable
class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.branchId,
    required this.category,
    required this.actorName,
    required this.actorRole,
    required this.actionTitle,
    required this.detail,
    required this.timestamp,
    this.sourceCode,
  });

  final String id;
  final String branchId;
  final String category;
  final String actorName;
  final String actorRole;
  final String actionTitle;
  final String detail;
  final DateTime timestamp;
  final String? sourceCode;
}
