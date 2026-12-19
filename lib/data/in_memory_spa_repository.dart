import '../models/customer_models.dart';
import '../models/manager_hr_policy_models.dart';
import '../models/manager_ops_models.dart';
import '../models/owner_models.dart';
import '../models/reception_models.dart';
import '../models/spa_models.dart';
import 'manager_hr_policy_seed.dart';
import 'manager_ops_seed.dart';
import 'owner_seed.dart';
import 'reception_seed.dart';
import 'spa_repository.dart';
import 'spa_seed_data.dart';

class InMemorySpaRepository implements SpaRepository {
  InMemorySpaRepository() {
    resetAll();
  }

  late DateTime _demoNow;
  late List<BranchModel> _branches;
  late List<AppAccount> _accounts;
  late List<AttendanceRecord> _attendance;
  late List<StaffRequest> _requests;
  late List<PeerShiftSwapRequest> _peerShiftSwaps;
  late List<SalaryAdvanceRequest> _advances;
  late List<ShiftPreferenceSubmission> _preferences;
  late List<AssignedTaskItem> _tasks;
  late List<ChatConversation> _conversations;
  late List<InternalContentItem> _internalContents;
  late List<RecruitmentItem> _recruitments;
  late List<ServiceCatalogItem> _services;
  late List<BookingRecord> _bookings;
  late List<BillRecord> _bills;
  late List<InventoryItem> _inventory;
  late List<ApprovalProposal> _proposals;
  late List<AuditLogEntry> _auditLogs;
  late List<ExtraShiftDefinition> _extraShifts;
  late List<PolicyConfigItem> _policyConfigs;
  late List<PolicyProposalRecord> _policyProposals;
  late List<OvertimeApprovalItem> _overtimeApprovals;
  late List<WorkTemplate> _workTemplates;
  late List<WorkTemplateLog> _workTemplateLogs;
  late List<AutoAssignSchedule> _autoAssignSchedules;
  late List<TaskExecutionResult> _taskExecResults;
  late List<EscalatedBookingException> _escalatedExceptions;
  late List<RoomBedResource> _roomBeds;
  late List<PurchaseOrderRecord> _purchaseOrders;
  late List<GoodsReceiptRecord> _goodsReceipts;
  late List<StockCheckRecord> _stockChecks;
  late List<ShiftReconciliationRecord> _reconciliations;
  late Set<String> _readAuditLogIds;
  late List<RescheduleRequestRecord> _rescheduleRequests;
  late List<ShiftExpenseItem> _shiftExpenses;
  late List<ShiftDepositEvent> _shiftDepositEvents;
  late List<ShiftClosingSnapshot> _shiftClosings;
  late List<OwnerRevenueAllocationLine> _ownerRevenueLines;
  late List<OwnerDecisionHistoryItem> _ownerDecisionHistory;
  late List<CustomerProfileRecord> _customers;
  late List<OwnerServiceMeta> _ownerServiceMetas;
  late List<OwnerChangeHistoryLog> _ownerChangeLogs;
  late TaxBusinessProfile _taxProfile;
  late List<CustomerRefundRecord> _customerRefunds;

  @override
  void resetAll() {
    _demoNow = SpaSeedData.demoNow;
    _branches = List<BranchModel>.from(SpaSeedData.branches());
    _accounts = List<AppAccount>.from(SpaSeedData.accounts());
    _attendance = List<AttendanceRecord>.from(SpaSeedData.attendanceRecords());
    _requests = List<StaffRequest>.from(SpaSeedData.staffRequests());
    _peerShiftSwaps =
        List<PeerShiftSwapRequest>.from(SpaSeedData.peerShiftSwaps());
    _advances = List<SalaryAdvanceRequest>.from(SpaSeedData.salaryAdvances());
    _preferences = [];
    _tasks = List<AssignedTaskItem>.from(SpaSeedData.assignedTasks());
    _conversations = List<ChatConversation>.from(SpaSeedData.conversations());
    _internalContents =
        List<InternalContentItem>.from(SpaSeedData.internalContents());
    _recruitments = List<RecruitmentItem>.from(SpaSeedData.recruitments());
    _services = List<ServiceCatalogItem>.from(SpaSeedData.services());
    _bookings = List<BookingRecord>.from(SpaSeedData.bookings());
    _bills = List<BillRecord>.from(SpaSeedData.bills());
    _inventory = List<InventoryItem>.from(SpaSeedData.inventory());
    _proposals = List<ApprovalProposal>.from(SpaSeedData.proposals());
    _auditLogs = List<AuditLogEntry>.from(SpaSeedData.auditLogs());
    _extraShifts =
        List<ExtraShiftDefinition>.from(ManagerHrPolicySeed.extraShifts());
    _policyConfigs =
        List<PolicyConfigItem>.from(ManagerHrPolicySeed.policyConfigs());
    _policyProposals =
        List<PolicyProposalRecord>.from(ManagerHrPolicySeed.policyProposals());
    _overtimeApprovals = List<OvertimeApprovalItem>.from(
      ManagerHrPolicySeed.overtimeApprovals(),
    );
    _workTemplates = List<WorkTemplate>.from(ManagerOpsSeed.workTemplates());
    _workTemplateLogs =
        List<WorkTemplateLog>.from(ManagerOpsSeed.workTemplateLogs());
    _autoAssignSchedules = List<AutoAssignSchedule>.from(
      ManagerOpsSeed.autoAssignSchedules(),
    );
    _taskExecResults = List<TaskExecutionResult>.from(
      ManagerOpsSeed.taskExecutionResults(),
    );
    _escalatedExceptions = List<EscalatedBookingException>.from(
      ManagerOpsSeed.escalatedExceptions(),
    );
    _roomBeds = List<RoomBedResource>.from(ManagerOpsSeed.roomBeds());
    _purchaseOrders =
        List<PurchaseOrderRecord>.from(ManagerOpsSeed.purchaseOrders());
    _rescheduleRequests = List<RescheduleRequestRecord>.from(
      ReceptionSeedData.rescheduleRequests(),
    );
    _shiftExpenses = List<ShiftExpenseItem>.from(
      ReceptionSeedData.shiftExpenses(),
    );
    _shiftDepositEvents = List<ShiftDepositEvent>.from(
      ReceptionSeedData.shiftDepositEvents(),
    );
    _shiftClosings = [];
    _ownerRevenueLines = List<OwnerRevenueAllocationLine>.from(
      OwnerSeedData.revenueLines(),
    );
    _ownerDecisionHistory = List<OwnerDecisionHistoryItem>.from(
      OwnerSeedData.decisionHistory(),
    );
    _customers = List<CustomerProfileRecord>.from(OwnerSeedData.customers());
    _ownerServiceMetas = List<OwnerServiceMeta>.from(
      OwnerSeedData.serviceMetas(_services),
    );
    _ownerChangeLogs = List<OwnerChangeHistoryLog>.from(
      OwnerSeedData.changeHistoryLogs(),
    );
    _taxProfile = OwnerSeedData.taxProfile();
    _customerRefunds = [
      CustomerRefundRecord(
        id: 'crf_1',
        code: 'HT-007',
        bookingCode: 'LH-022',
        branchId: 'cn_q3',
        customerName: 'Nguyễn Thu An',
        serviceName: 'Massage toàn thân tinh dầu',
        depositPaid: 100000,
        refundAmount: 80000,
        refundPercent: 80,
        policySummary: 'Hủy trước ≥ 2 giờ: hoàn 80% tiền cọc (QD07).',
        statusLabel: 'Đã hoàn tiền',
        createdAt: DateTime(2026, 12, 15, 11, 20),
      ),
    ];
    _goodsReceipts =
        List<GoodsReceiptRecord>.from(ManagerOpsSeed.goodsReceipts());
    _stockChecks = List<StockCheckRecord>.from(ManagerOpsSeed.stockChecks());
    _reconciliations = List<ShiftReconciliationRecord>.from(
      ManagerOpsSeed.shiftReconciliations(),
    );
    _readAuditLogIds = {'log_4'};
  }

  @override
  DateTime get demoNow => _demoNow;

  @override
  List<BranchModel> getBranches() => List.unmodifiable(_branches);

  @override
  List<AppAccount> getAccounts() => List.unmodifiable(_accounts);

  @override
  List<AttendanceRecord> getAttendanceRecords() =>
      List.unmodifiable(_attendance);

  @override
  List<StaffRequest> getStaffRequests() => List.unmodifiable(_requests);

  @override
  List<PeerShiftSwapRequest> getPeerShiftSwaps() =>
      List.unmodifiable(_peerShiftSwaps);

  @override
  List<SalaryAdvanceRequest> getSalaryAdvances() =>
      List.unmodifiable(_advances);

  @override
  List<ShiftPreferenceSubmission> getShiftPreferences() =>
      List.unmodifiable(_preferences);

  @override
  List<AssignedTaskItem> getAssignedTasks() => List.unmodifiable(_tasks);

  @override
  List<ChatConversation> getConversations() =>
      List.unmodifiable(_conversations);

  @override
  List<InternalContentItem> getInternalContents() =>
      List.unmodifiable(_internalContents);

  @override
  List<RecruitmentItem> getRecruitments() => List.unmodifiable(_recruitments);

  @override
  List<ServiceCatalogItem> getServices() => List.unmodifiable(_services);

  @override
  List<BookingRecord> getBookings() => List.unmodifiable(_bookings);

  @override
  List<BillRecord> getBills() => List.unmodifiable(_bills);

  @override
  List<InventoryItem> getInventory() => List.unmodifiable(_inventory);

  @override
  List<ApprovalProposal> getProposals() => List.unmodifiable(_proposals);

  @override
  List<AuditLogEntry> getAuditLogs() => List.unmodifiable(_auditLogs);

  @override
  AppAccount? authenticate(String username, String password) {
    final normalized = username.trim().toLowerCase();
    for (final acc in _accounts) {
      if (acc.username.toLowerCase() == normalized &&
          acc.password == password) {
        return acc;
      }
    }
    return null;
  }

  @override
  AppAccount registerCustomer({
    required String fullName,
    required String username,
    required String phone,
    required String email,
    required String password,
  }) {
    final normalized = username.trim().toLowerCase();
    final exists = _accounts.any((a) => a.username.toLowerCase() == normalized);
    if (exists) {
      throw StateError('Tên đăng nhập đã được sử dụng.');
    }
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts[parts.length - 2][0]}${parts.last[0]}'.toUpperCase()
        : fullName.trim().substring(0, fullName.trim().length >= 2 ? 2 : 1).toUpperCase();
    final created = AppAccount(
      id: 'acc_kh_${_accounts.length + 1}',
      employeeCode: 'KH${(100 + _accounts.length).toString().padLeft(4, '0')}',
      username: normalized,
      password: password,
      fullName: fullName.trim(),
      initials: initials,
      role: UserRole.customer,
      department: 'Khách hàng mới',
      position: 'Khách hàng',
      branchId: 'cn_q3',
      phone: phone.trim(),
      email: email.trim(),
      joinedDate: _demoNow,
      hourlyRate: 0,
    );
    _accounts.add(created);
    return created;
  }

  @override
  void updateAccount(AppAccount updated) {
    final idx = _accounts.indexWhere((a) => a.id == updated.id);
    if (idx >= 0) {
      _accounts[idx] = updated;
    }
  }

  @override
  AttendanceRecord checkInShift({
    required String attendanceId,
    required DateTime checkInTime,
  }) {
    final idx = _attendance.indexWhere((e) => e.id == attendanceId);
    if (idx < 0) throw StateError('Không tìm thấy ca làm.');
    final current = _attendance[idx];
    if (current.checkIn != null) {
      return current; // Chống bấm lặp (NS02)
    }
    final updated = current.copyWith(originalCheckIn: checkInTime);
    _attendance[idx] = updated;
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: current.branchId,
        category: 'Nhân sự & lương',
        actorName: current.staffName,
        actorRole: 'Nhân viên',
        actionTitle: 'Chấm công vào ${current.shiftType.label}',
        detail:
            'Ghi nhận giờ vào ${checkInTime.hour.toString().padLeft(2, '0')}:${checkInTime.minute.toString().padLeft(2, '0')} qua Wi‑Fi Spa (mô phỏng).',
        timestamp: _demoNow,
        sourceCode: current.id,
      ),
    );
    return updated;
  }

  @override
  AttendanceRecord checkOutShift({
    required String attendanceId,
    required DateTime checkOutTime,
  }) {
    final idx = _attendance.indexWhere((e) => e.id == attendanceId);
    if (idx < 0) throw StateError('Không tìm thấy ca làm.');
    final current = _attendance[idx];
    if (current.checkOut != null) {
      return current; // Chống bấm lặp
    }
    final updated = current.copyWith(originalCheckOut: checkOutTime);
    _attendance[idx] = updated;
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: current.branchId,
        category: 'Nhân sự & lương',
        actorName: current.staffName,
        actorRole: 'Nhân viên',
        actionTitle: 'Chấm công ra ${current.shiftType.label}',
        detail:
            'Ghi nhận giờ ra ${checkOutTime.hour.toString().padLeft(2, '0')}:${checkOutTime.minute.toString().padLeft(2, '0')} qua Wi‑Fi Spa (mô phỏng).',
        timestamp: _demoNow,
        sourceCode: current.id,
      ),
    );
    return updated;
  }

  @override
  StaffRequest createStaffRequest({
    required AppAccount staff,
    required StaffRequestType type,
    required DateTime targetDate,
    required String shiftLabel,
    required String reason,
    String? detailNote,
    String? attachmentName,
  }) {
    // Chặn gửi lặp cùng loại/ngày/ca khi hồ sơ trước còn mở (B05)
    final duplicate = _requests.any(
      (r) =>
          r.staffId == staff.id &&
          r.type == type &&
          r.status == RequestStatus.pending &&
          r.targetDate.year == targetDate.year &&
          r.targetDate.month == targetDate.month &&
          r.targetDate.day == targetDate.day &&
          r.shiftLabel == shiftLabel,
    );
    if (duplicate) {
      throw StateError(
        'Bạn đã có yêu cầu ${type.label} đang chờ duyệt cho ca này.',
      );
    }

    final req = StaffRequest(
      id: 'YC-NV-${(_requests.length + 1).toString().padLeft(3, '0')}',
      staffId: staff.id,
      staffName: staff.fullName,
      branchId: staff.branchId,
      type: type,
      targetDate: targetDate,
      shiftLabel: shiftLabel,
      reason: reason.trim(),
      createdAt: _demoNow,
      status: RequestStatus.pending,
      detailNote: detailNote?.trim(),
      attachmentName: attachmentName,
    );
    _requests.insert(0, req);
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: staff.branchId,
        category: 'Nhân sự & lương',
        actorName: staff.fullName,
        actorRole: staff.role.shortLabel,
        actionTitle: 'Tạo yêu cầu ${type.label} (${req.id})',
        detail: '$shiftLabel · ${reason.trim()}',
        timestamp: _demoNow,
        sourceCode: req.id,
      ),
    );
    return req;
  }

  @override
  PeerShiftSwapRequest createPeerShiftSwap({
    required AppAccount fromStaff,
    required AppAccount toStaff,
    required DateTime targetDate,
    required String fromShiftLabel,
    required String toShiftLabel,
    required String reason,
  }) {
    if (fromStaff.id == toStaff.id) {
      throw StateError('Không thể đổi ca với chính mình.');
    }
    if (reason.trim().length < 4) {
      throw StateError('Vui lòng nhập lý do trao đổi ca.');
    }
    final item = PeerShiftSwapRequest(
      id: 'DC-${(_peerShiftSwaps.length + 1).toString().padLeft(3, '0')}',
      branchId: fromStaff.branchId,
      fromStaffId: fromStaff.id,
      fromStaffName: fromStaff.fullName,
      fromShiftLabel: fromShiftLabel,
      toStaffId: toStaff.id,
      toStaffName: toStaff.fullName,
      toShiftLabel: toShiftLabel,
      targetDate: DateTime(targetDate.year, targetDate.month, targetDate.day),
      reason: reason.trim(),
      statusLabel: 'Đã gửi đồng nghiệp',
      createdAt: _demoNow,
    );
    _peerShiftSwaps.insert(0, item);

    // Gửi tin nhắn trực tiếp tới đồng nghiệp trong Tin nhắn nội bộ (không gửi Quản lý)
    final conv = startOrOpenDirectChat(current: fromStaff, peer: toStaff);
    sendChatMessage(
      conversationId: conv.id,
      sender: fromStaff,
      text:
          '[Đề nghị đổi ca ${item.id}] Ngày ${targetDate.day}/${targetDate.month}/${targetDate.year}: '
          'mình muốn đổi $fromShiftLabel sang $toShiftLabel của bạn. Lý do: ${reason.trim()}',
    );
    return item;
  }

  @override
  SalaryAdvanceRequest createSalaryAdvance({
    required AppAccount staff,
    required int amount,
    required String reason,
    String paymentMethod = 'Chuyển khoản',
    DateTime? advanceDate,
    String targetMonthLabel = 'Tháng 12/2026',
    String branchName = 'CN Quận 3',
    String? bankNote,
    int? monthlySalaryCap,
  }) {
    if (amount <= 0) {
      throw StateError('Số tiền ứng lương phải lớn hơn 0.');
    }
    if (monthlySalaryCap != null) {
      final alreadyAdvanced = _advances
          .where(
            (a) =>
                a.staffId == staff.id &&
                a.targetMonthLabel == targetMonthLabel &&
                a.status != RequestStatus.rejected,
          )
          .fold<int>(0, (s, a) => s + a.amount);
      if (alreadyAdvanced + amount >= monthlySalaryCap) {
        throw StateError(
          'Tổng tiền ứng trong $targetMonthLabel phải nhỏ hơn mức lương tháng hiện tại.',
        );
      }
    }
    final item = SalaryAdvanceRequest(
      id: 'UL-${(_advances.length + 1).toString().padLeft(3, '0')}',
      staffId: staff.id,
      amount: amount,
      reason: reason.trim(),
      createdAt: _demoNow,
      advanceDate: advanceDate ?? _demoNow,
      paymentMethod: paymentMethod,
      targetMonthLabel: targetMonthLabel,
      branchName: branchName,
      bankNote: bankNote?.trim().isEmpty ?? true ? null : bankNote!.trim(),
      status: RequestStatus.pending,
    );
    _advances.insert(0, item);
    return item;
  }

  @override
  ShiftPreferenceSubmission submitShiftPreference({
    required AppAccount staff,
    required String weekLabel,
    required List<String> selectedSlots,
  }) {
    final item = ShiftPreferenceSubmission(
      id: 'DKL-${_preferences.length + 1}',
      staffId: staff.id,
      weekLabel: weekLabel,
      selectedSlots: List.unmodifiable(selectedSlots),
      submittedAt: _demoNow,
    );
    _preferences.insert(0, item);
    return item;
  }

  @override
  void sendChatMessage({
    required String conversationId,
    required AppAccount sender,
    required String text,
  }) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx < 0) return;
    final conv = _conversations[idx];
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
      senderId: sender.id,
      senderName: sender.fullName,
      text: text.trim(),
      sentAt: _demoNow,
    );
    _conversations[idx] = conv.copyWith(
      unreadCount: 0,
      messages: [...conv.messages, msg],
    );
  }

  @override
  ChatConversation startOrOpenDirectChat({
    required AppAccount current,
    required AppAccount peer,
  }) {
    final existing = _conversations.where(
      (c) => !c.isGroup && c.title.contains(peer.fullName),
    );
    if (existing.isNotEmpty) return existing.first;
    final created = ChatConversation(
      id: 'chat_direct_${peer.id}',
      title: peer.fullName,
      subtitle: '${peer.position} · ${peer.branchId == 'cn_q3' ? 'CN Quận 3' : 'CN Thủ Đức'}',
      initials: peer.initials,
      isGroup: false,
      branchId: peer.branchId,
      unreadCount: 0,
      messages: const [],
    );
    _conversations.insert(0, created);
    return created;
  }

  @override
  void markConversationRead(String conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx >= 0) {
      _conversations[idx] = _conversations[idx].copyWith(unreadCount: 0);
    }
  }

  @override
  void markInternalContentRead(String contentId) {
    final idx = _internalContents.indexWhere((c) => c.id == contentId);
    if (idx >= 0) {
      _internalContents[idx] = _internalContents[idx].copyWith(isUnread: false);
    }
  }

  @override
  List<ExtraShiftDefinition> getExtraShifts() =>
      List.unmodifiable(_extraShifts);

  @override
  List<PolicyConfigItem> getPolicyConfigs() =>
      List.unmodifiable(_policyConfigs);

  @override
  List<PolicyProposalRecord> getPolicyProposals() =>
      List.unmodifiable(_policyProposals);

  @override
  List<OvertimeApprovalItem> getOvertimeApprovals() =>
      List.unmodifiable(_overtimeApprovals);

  @override
  void updateStaffByManager({
    required AppAccount manager,
    required AppAccount updatedStaff,
  }) {
    if (manager.role == UserRole.manager &&
        updatedStaff.branchId != manager.branchId) {
      throw StateError('Không thể chỉnh sửa nhân viên thuộc chi nhánh khác.');
    }
    updateAccount(updatedStaff);
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: updatedStaff.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Cập nhật hồ sơ ${updatedStaff.fullName}',
        detail:
            'Chức vụ: ${updatedStaff.position} · Trạng thái: ${updatedStaff.workStatus}.',
        timestamp: _demoNow,
        sourceCode: updatedStaff.employeeCode,
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isPastDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(_demoNow.year, _demoNow.month, _demoNow.day);
    return d.isBefore(today);
  }

  bool _overlaps(DateTime s1, DateTime e1, DateTime s2, DateTime e2) =>
      s1.isBefore(e2) && s2.isBefore(e1);

  void _addSchedulePublishedNotice({
    required AppAccount manager,
    required DateTime date,
  }) {
    final branchName = _branches
            .where((b) => b.id == manager.branchId)
            .map((b) => b.name)
            .firstOrNull ??
        manager.branchId;
    final dayRecords = _attendance
        .where((a) => a.branchId == manager.branchId && _isSameDay(a.date, date))
        .toList();
    final ca1Count =
        dayRecords.where((a) => a.shiftType == ShiftType.ca1).length;
    final ca2Count =
        dayRecords.where((a) => a.shiftType == ShiftType.ca2).length;
    final extraList = _extraShifts
        .where((e) => e.branchId == manager.branchId && _isSameDay(e.date, date))
        .toList();
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

    _internalContents.insert(
      0,
      InternalContentItem(
        id: 'ic_pub_${_internalContents.length + 1}_${date.day}${date.month}',
        kind: InternalContentKind.notice,
        title: 'Công bố lịch làm việc ngày $dateStr ($branchName)',
        summary:
            'QL ${manager.fullName} vừa công bố lịch ngày $dateStr: Ca 1 ($ca1Count người), Ca 2 ($ca2Count người), ${extraList.length} ca phát sinh.',
        body:
            'Quản lý ${manager.fullName} đã công bố lịch làm việc ngày $dateStr tại $branchName.\n'
            '• Ca 1 (08:30–14:00): $ca1Count nhân sự\n'
            '• Ca 2 (13:30–19:00): $ca2Count nhân sự\n'
            '• Ca phát sinh: ${extraList.length} ca\n\n'
            'Nhân viên vui lòng kiểm tra mục Lịch làm việc để chủ động nhận ca đúng giờ.',
        date: _demoNow,
        isUnread: true,
      ),
    );
  }

  @override
  void saveShiftRoster({
    required AppAccount manager,
    required DateTime date,
    required ShiftType shiftType,
    required List<String> staffIds,
    required bool publish,
  }) {
    if (_isPastDate(date)) {
      throw StateError(
        'Đã qua ngày mới, không thể xếp ca hoặc chỉnh sửa lịch ngày đã qua.',
      );
    }
    final start = shiftType == ShiftType.ca1
        ? DateTime(date.year, date.month, date.day, 8, 30)
        : DateTime(date.year, date.month, date.day, 13, 30);
    final end = shiftType == ShiftType.ca1
        ? DateTime(date.year, date.month, date.day, 14, 0)
        : DateTime(date.year, date.month, date.day, 19, 0);

    // Kiểm tra trùng giờ với ca khác cùng ngày (QD01 / NT18)
    for (final sid in staffIds) {
      final conflict = _attendance.any(
        (a) =>
            a.staffId == sid &&
            _isSameDay(a.date, date) &&
            a.shiftType != shiftType &&
            _overlaps(a.scheduledStart, a.scheduledEnd, start, end),
      );
      if (conflict) {
        final staff = _accounts.firstWhere((u) => u.id == sid);
        throw StateError(
          '${staff.fullName} đã có ca trùng giờ trong ngày này.',
        );
      }
    }

    // Xóa các bản ghi của ca này thuộc chi nhánh nếu không còn trong danh sách
    _attendance.removeWhere(
      (a) =>
          a.branchId == manager.branchId &&
          _isSameDay(a.date, date) &&
          a.shiftType == shiftType &&
          !staffIds.contains(a.staffId) &&
          a.checkIn == null,
    );

    // Thêm nhân viên mới vào ca (không khóa trần 9 người - NT32)
    for (final sid in staffIds) {
      final existingIdx = _attendance.indexWhere(
        (a) =>
            a.staffId == sid &&
            _isSameDay(a.date, date) &&
            a.shiftType == shiftType,
      );
      if (existingIdx >= 0) {
        if (publish) {
          _attendance[existingIdx] =
              _attendance[existingIdx].copyWith(isPublished: true);
        }
      } else {
        final staff = _accounts.firstWhere((u) => u.id == sid);
        _attendance.add(
          AttendanceRecord(
            id: 'att_${sid}_${date.day}_${shiftType.name}',
            staffId: staff.id,
            staffName: staff.fullName,
            branchId: manager.branchId,
            date: DateTime(date.year, date.month, date.day),
            shiftType: shiftType,
            scheduledStart: start,
            scheduledEnd: end,
            hourlyRateSnapshot: staff.hourlyRate,
            isPublished: publish,
          ),
        );
      }
    }

    if (publish) {
      _addSchedulePublishedNotice(manager: manager, date: date);
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle:
            '${publish ? 'Công bố' : 'Lưu nháp'} ${shiftType.label} (${date.day}/${date.month})',
        detail: 'Đã xếp ${staffIds.length} nhân viên.',
        timestamp: _demoNow,
        sourceCode: 'XC-${date.day}${date.month}',
      ),
    );
  }

  @override
  void publishDaySchedule({
    required AppAccount manager,
    required DateTime date,
  }) {
    if (_isPastDate(date)) {
      throw StateError(
        'Đã qua ngày mới, không thể công bố lại lịch của ngày đã qua.',
      );
    }
    for (var i = 0; i < _attendance.length; i++) {
      final a = _attendance[i];
      if (a.branchId == manager.branchId && _isSameDay(a.date, date)) {
        _attendance[i] = a.copyWith(isPublished: true);
      }
    }
    for (var i = 0; i < _extraShifts.length; i++) {
      final e = _extraShifts[i];
      if (e.branchId == manager.branchId && _isSameDay(e.date, date)) {
        _extraShifts[i] = e.copyWith(isPublished: true);
      }
    }
    _addSchedulePublishedNotice(manager: manager, date: date);
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Công bố lịch làm việc ngày ${date.day}/${date.month}/${date.year}',
        detail: 'Lịch đã đồng bộ sang lịch cá nhân, bảng công và Thông báo nội bộ.',
        timestamp: _demoNow,
        sourceCode: 'XC-${date.day}${date.month}',
      ),
    );
  }

  @override
  ExtraShiftDefinition createExtraShift({
    required AppAccount manager,
    required DateTime date,
    required DateTime startTime,
    required DateTime endTime,
    required String roleLabel,
    required List<String> requiredSkills,
    required int targetCount,
    required String reason,
    required List<String> staffIds,
    String? relatedBookingCode,
  }) {
    if (_isPastDate(date)) {
      throw StateError(
        'Đã qua ngày mới, không thể thêm ca phát sinh cho ngày đã qua.',
      );
    }
    if (!endTime.isAfter(startTime)) {
      throw StateError('Giờ kết thúc phải sau giờ bắt đầu.');
    }
    for (final sid in staffIds) {
      final conflict = _attendance.any(
        (a) =>
            a.staffId == sid &&
            _isSameDay(a.date, date) &&
            _overlaps(a.scheduledStart, a.scheduledEnd, startTime, endTime),
      );
      if (conflict) {
        final staff = _accounts.firstWhere((u) => u.id == sid);
        throw StateError(
          '${staff.fullName} đang có ca trùng khung giờ này (NT33).',
        );
      }
    }

    final def = ExtraShiftDefinition(
      id: 'CPS-${(_extraShifts.length + 1).toString().padLeft(3, '0')}',
      branchId: manager.branchId,
      date: DateTime(date.year, date.month, date.day),
      startTime: startTime,
      endTime: endTime,
      roleLabel: roleLabel,
      requiredSkills: List.unmodifiable(requiredSkills),
      targetCount: targetCount,
      reason: reason.trim(),
      staffIds: List.unmodifiable(staffIds),
      isPublished: false,
      relatedBookingCode: relatedBookingCode?.trim(),
    );
    _extraShifts.insert(0, def);

    for (final sid in staffIds) {
      final staff = _accounts.firstWhere((u) => u.id == sid);
      _attendance.add(
        AttendanceRecord(
          id: 'att_ex_${def.id}_$sid',
          staffId: staff.id,
          staffName: staff.fullName,
          branchId: manager.branchId,
          date: def.date,
          shiftType: ShiftType.extra,
          scheduledStart: startTime,
          scheduledEnd: endTime,
          hourlyRateSnapshot: staff.hourlyRate,
          isPublished: false,
        ),
      );
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Tạo ca phát sinh ${def.id}',
        detail:
            '${date.day}/${date.month} · ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}–${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')} · ${staffIds.length} nhân sự.',
        timestamp: _demoNow,
        sourceCode: def.id,
      ),
    );
    return def;
  }

  @override
  ExtraShiftDefinition updateExtraShift({
    required AppAccount manager,
    required String extraShiftId,
    required DateTime date,
    required DateTime startTime,
    required DateTime endTime,
    required String roleLabel,
    required List<String> requiredSkills,
    required int targetCount,
    required String reason,
    required List<String> staffIds,
    String? relatedBookingCode,
  }) {
    final idx = _extraShifts.indexWhere((e) => e.id == extraShiftId);
    if (idx < 0) throw StateError('Không tìm thấy ca phát sinh.');
    final existing = _extraShifts[idx];
    if (_isPastDate(existing.date) || _isPastDate(date)) {
      throw StateError(
        'Đã qua ngày mới, không thể chỉnh sửa ca phát sinh của ngày đã qua.',
      );
    }
    if (!endTime.isAfter(startTime)) {
      throw StateError('Giờ kết thúc phải sau giờ bắt đầu.');
    }
    final prefix = 'att_ex_${existing.id}_';
    for (final sid in staffIds) {
      final conflict = _attendance.any(
        (a) =>
            !a.id.startsWith(prefix) &&
            a.staffId == sid &&
            _isSameDay(a.date, date) &&
            _overlaps(a.scheduledStart, a.scheduledEnd, startTime, endTime),
      );
      if (conflict) {
        final staff = _accounts.firstWhere((u) => u.id == sid);
        throw StateError(
          '${staff.fullName} đang có ca trùng khung giờ này (NT33).',
        );
      }
    }

    final updated = existing.copyWith(
      date: DateTime(date.year, date.month, date.day),
      startTime: startTime,
      endTime: endTime,
      roleLabel: roleLabel,
      requiredSkills: List.unmodifiable(requiredSkills),
      targetCount: targetCount,
      reason: reason.trim(),
      staffIds: List.unmodifiable(staffIds),
      relatedBookingCode: relatedBookingCode?.trim(),
      isPublished: false,
    );
    _extraShifts[idx] = updated;

    // Đồng bộ lại các bản ghi công liên kết ca phát sinh này (nếu chưa chấm công vào)
    _attendance.removeWhere(
      (a) => a.id.startsWith(prefix) && a.checkIn == null,
    );
    for (final sid in staffIds) {
      final already = _attendance.any((a) => a.id == '$prefix$sid');
      if (already) continue;
      final staff = _accounts.firstWhere((u) => u.id == sid);
      _attendance.add(
        AttendanceRecord(
          id: '$prefix$sid',
          staffId: staff.id,
          staffName: staff.fullName,
          branchId: manager.branchId,
          date: updated.date,
          shiftType: ShiftType.extra,
          scheduledStart: startTime,
          scheduledEnd: endTime,
          hourlyRateSnapshot: staff.hourlyRate,
          isPublished: false,
        ),
      );
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Chỉnh sửa ca phát sinh ${updated.id}',
        detail:
            '${date.day}/${date.month} · ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}–${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')} · ${staffIds.length} nhân sự.',
        timestamp: _demoNow,
        sourceCode: updated.id,
      ),
    );
    return updated;
  }

  @override
  void deleteExtraShift({
    required AppAccount manager,
    required String extraShiftId,
  }) {
    final idx = _extraShifts.indexWhere((e) => e.id == extraShiftId);
    if (idx < 0) throw StateError('Không tìm thấy ca phát sinh.');
    final existing = _extraShifts[idx];
    if (_isPastDate(existing.date)) {
      throw StateError(
        'Đã qua ngày mới, không thể xóa ca phát sinh của ngày đã qua.',
      );
    }
    final prefix = 'att_ex_${existing.id}_';
    final hasCheckedIn =
        _attendance.any((a) => a.id.startsWith(prefix) && a.checkIn != null);
    if (hasCheckedIn) {
      throw StateError('Ca phát sinh đã có nhân viên chấm công, không thể xóa.');
    }
    _extraShifts.removeAt(idx);
    _attendance.removeWhere((a) => a.id.startsWith(prefix));

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Xóa ca phát sinh ${existing.id}',
        detail:
            'Đã xóa ca phát sinh ngày ${existing.date.day}/${existing.date.month} (${existing.roleLabel}).',
        timestamp: _demoNow,
        sourceCode: existing.id,
      ),
    );
  }

  @override
  AttendanceRecord managerUpdateAttendance({
    required AppAccount manager,
    required String attendanceId,
    DateTime? newCheckIn,
    DateTime? newCheckOut,
    required String reason,
  }) {
    final idx = _attendance.indexWhere((a) => a.id == attendanceId);
    if (idx < 0) throw StateError('Không tìm thấy bản ghi công.');
    final rec = _attendance[idx];
    if (manager.role == UserRole.manager && rec.branchId != manager.branchId) {
      throw StateError('Không được sửa công nhân viên chi nhánh khác.');
    }
    if (reason.trim().length < 4) {
      throw StateError('Lý do điều chỉnh là bắt buộc.');
    }

    // QD01 / NT34: Không nhập trước giờ ra tương lai khi ca đang diễn ra
    if (newCheckOut != null && _demoNow.isBefore(rec.scheduledEnd)) {
      throw StateError(
        'Ca đang diễn ra — chỉ được bổ sung/sửa giờ ra sau khi có mốc ra thực tế hoặc ca đã kết thúc.',
      );
    }

    final finalIn = newCheckIn ?? rec.checkIn;
    final finalOut = newCheckOut ?? rec.checkOut;
    if (finalOut != null && finalIn == null) {
      throw StateError('Chỉ được nhập giờ ra khi đã có giờ vào.');
    }
    if (finalIn != null && finalOut != null && !finalOut.isAfter(finalIn)) {
      throw StateError('Giờ ra phải sau giờ vào.');
    }

    String fmt(DateTime? dt) => dt == null
        ? 'Chưa có'
        : '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    final logs = List<AttendanceEditLog>.from(rec.editLogs);
    if (newCheckIn != null && newCheckIn != rec.checkIn) {
      logs.insert(
        0,
        AttendanceEditLog(
          editedAt: _demoNow,
          editorName: 'QL ${manager.fullName}',
          fieldLabel: 'Giờ vào',
          beforeValue: fmt(rec.checkIn),
          afterValue: fmt(newCheckIn),
          reason: reason.trim(),
        ),
      );
    }
    if (newCheckOut != null && newCheckOut != rec.checkOut) {
      logs.insert(
        0,
        AttendanceEditLog(
          editedAt: _demoNow,
          editorName: 'QL ${manager.fullName}',
          fieldLabel: 'Giờ ra',
          beforeValue: fmt(rec.checkOut),
          afterValue: fmt(newCheckOut),
          reason: reason.trim(),
        ),
      );
    }

    final updated = rec.copyWith(
      effectiveCheckIn: newCheckIn ?? rec.effectiveCheckIn,
      effectiveCheckOut: newCheckOut ?? rec.effectiveCheckOut,
      isConfirmed: finalIn != null && finalOut != null,
      editLogs: logs,
    );
    _attendance[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: rec.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Điều chỉnh chấm công ${rec.staffName}',
        detail:
            '${rec.shiftType.label} (${rec.date.day}/${rec.date.month}): Vào ${fmt(updated.checkIn)} · Ra ${fmt(updated.checkOut)} · Lý do: ${reason.trim()}',
        timestamp: _demoNow,
        sourceCode: rec.id,
      ),
    );
    return updated;
  }

  @override
  PolicyProposalRecord submitPolicyProposal({
    required AppAccount manager,
    required PolicyCategory category,
    required String targetName,
    required String beforeValue,
    required String afterValue,
    required String unitLabel,
    required String conditionLabel,
    required String effectiveDateLabel,
    required String reason,
    String? affectedSummary,
    String? excludeNote,
  }) {
    final code =
        '${category.codePrefix}-${(_policyProposals.length + 10).toString().padLeft(3, '0')}';
    final record = PolicyProposalRecord(
      id: 'pp_${_policyProposals.length + 1}',
      code: code,
      category: category,
      branchId: manager.branchId,
      targetName: targetName,
      beforeValue: beforeValue,
      afterValue: afterValue,
      unitLabel: unitLabel,
      conditionLabel: conditionLabel,
      effectiveDateLabel: effectiveDateLabel,
      reason: reason.trim(),
      proposerName: 'QL ${manager.fullName}',
      createdAt: _demoNow,
      status: RequestStatus.pending,
      affectedSummary: affectedSummary,
      excludeNote: excludeNote,
    );
    _policyProposals.insert(0, record);

    // Liên thông trực tiếp sang tab Cần duyệt của Chủ Spa (C.4)!
    _proposals.insert(
      0,
      ApprovalProposal(
        id: 'prop_${record.id}',
        code: code,
        branchId: manager.branchId,
        category: 'Nhân sự',
        title: '${category.title} · $targetName',
        beforeValue: beforeValue,
        afterValue: afterValue,
        proposerName: 'QL ${manager.fullName}',
        reason: reason.trim(),
        effectiveDateLabel: effectiveDateLabel,
        status: RequestStatus.pending,
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Gửi đề xuất ${category.title} ($code)',
        detail:
            '$targetName: $beforeValue → $afterValue · Hiệu lực $effectiveDateLabel.',
        timestamp: _demoNow,
        sourceCode: code,
      ),
    );
    return record;
  }

  @override
  OvertimeApprovalItem decideOvertime({
    required AppAccount manager,
    required String overtimeId,
    required bool approve,
    required int approvedMinutes,
    String? adjustReason,
  }) {
    final idx = _overtimeApprovals.indexWhere((o) => o.id == overtimeId);
    if (idx < 0) throw StateError('Không tìm thấy đề nghị tăng ca.');
    final item = _overtimeApprovals[idx];
    if (item.status != RequestStatus.pending) {
      throw StateError('Đề nghị tăng ca này đã được xử lý.');
    }

    final updated = item.copyWith(
      status: approve ? RequestStatus.approved : RequestStatus.rejected,
      approvedMinutes: approve ? approvedMinutes : 0,
      adjustReason: adjustReason?.trim(),
      reviewerName: 'QL ${manager.fullName}',
      reviewedAt: _demoNow,
    );
    _overtimeApprovals[idx] = updated;

    // Đồng bộ số phút tăng ca được duyệt vào AttendanceRecord -> Kỳ lương NV cập nhật!
    if (approve) {
      final attIdx = _attendance.indexWhere((a) => a.id == item.attendanceId);
      if (attIdx >= 0) {
        _attendance[attIdx] = _attendance[attIdx].copyWith(
          approvedOvertimeMinutes: approvedMinutes,
        );
      }
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: item.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle:
            '${approve ? 'Duyệt' : 'Từ chối'} tăng ca ${item.staffName} (${item.id})',
        detail: approve
            ? 'Duyệt $approvedMinutes phút (${item.estimatedPayFor(approvedMinutes)}đ tạm tính).'
            : 'Từ chối · Lý do: ${adjustReason ?? 'Không đạt điều kiện tăng ca'}',
        timestamp: _demoNow,
        sourceCode: item.id,
      ),
    );
    return updated;
  }

  // === ĐỢT 2B IMPLEMENTATIONS ===
  @override
  List<WorkTemplate> getWorkTemplates() => List.unmodifiable(_workTemplates);

  @override
  List<WorkTemplateLog> getWorkTemplateLogs() =>
      List.unmodifiable(_workTemplateLogs);

  @override
  List<AutoAssignSchedule> getAutoAssignSchedules() =>
      List.unmodifiable(_autoAssignSchedules);

  @override
  List<TaskExecutionResult> getTaskExecutionResults() =>
      List.unmodifiable(_taskExecResults);

  @override
  List<EscalatedBookingException> getEscalatedExceptions() =>
      List.unmodifiable(_escalatedExceptions);

  @override
  List<RoomBedResource> getRoomBeds() => List.unmodifiable(_roomBeds);

  @override
  List<PurchaseOrderRecord> getPurchaseOrders() =>
      List.unmodifiable(_purchaseOrders);

  @override
  List<GoodsReceiptRecord> getGoodsReceipts() =>
      List.unmodifiable(_goodsReceipts);

  @override
  List<StockCheckRecord> getStockChecks() => List.unmodifiable(_stockChecks);

  @override
  List<ShiftReconciliationRecord> getShiftReconciliations() =>
      List.unmodifiable(_reconciliations);

  @override
  Set<String> getReadAuditLogIds() => Set.unmodifiable(_readAuditLogIds);

  @override
  WorkTemplate saveWorkTemplate({
    required AppAccount manager,
    WorkTemplate? existing,
    required String name,
    required String instructions,
    required int requiredPhotos,
    required List<String> roles,
    required int deadlineBeforeShiftEndMinutes,
    required bool requiresManagerApproval,
    List<String> samplePhotoLabels = const [],
  }) {
    if (existing != null) {
      final idx = _workTemplates.indexWhere((t) => t.id == existing.id);
      final updated = existing.copyWith(
        name: name.trim(),
        instructions: instructions.trim(),
        requiredPhotos: requiredPhotos,
        roles: List.unmodifiable(roles),
        deadlineBeforeShiftEndMinutes: deadlineBeforeShiftEndMinutes,
        requiresManagerApproval: requiresManagerApproval,
        samplePhotoLabels: List.unmodifiable(samplePhotoLabels),
      );
      if (idx >= 0) _workTemplates[idx] = updated;
      _workTemplateLogs.insert(
        0,
        WorkTemplateLog(
          id: 'wtl_${_workTemplateLogs.length + 1}',
          templateId: updated.id,
          actionType: 'Sửa',
          templateName: updated.name,
          actorName: 'QL ${manager.fullName}',
          timestamp: _demoNow,
          description:
              'Cập nhật $requiredPhotos ảnh bằng chứng (${samplePhotoLabels.length} ảnh mẫu) · Hạn trước hết ca ${deadlineBeforeShiftEndMinutes}p.',
        ),
      );
      return updated;
    }

    final created = WorkTemplate(
      id: 'wt_${_workTemplates.length + 1}',
      name: name.trim(),
      instructions: instructions.trim(),
      requiredPhotos: requiredPhotos,
      roles: List.unmodifiable(roles),
      branchId: manager.branchId,
      deadlineBeforeShiftEndMinutes: deadlineBeforeShiftEndMinutes,
      requiresManagerApproval: requiresManagerApproval,
      isActive: true,
      samplePhotoLabels: List.unmodifiable(samplePhotoLabels),
    );
    _workTemplates.insert(0, created);
    _workTemplateLogs.insert(
      0,
      WorkTemplateLog(
        id: 'wtl_${_workTemplateLogs.length + 1}',
        templateId: created.id,
        actionType: 'Tạo mẫu',
        templateName: created.name,
        actorName: 'QL ${manager.fullName}',
        timestamp: _demoNow,
        description:
            'Áp dụng ${roles.join(' · ')} · Yêu cầu $requiredPhotos ảnh (${samplePhotoLabels.length} ảnh mẫu).',
      ),
    );
    return created;
  }

  @override
  void toggleWorkTemplateStatus({
    required AppAccount manager,
    required String templateId,
  }) {
    final idx = _workTemplates.indexWhere((t) => t.id == templateId);
    if (idx < 0) return;
    final curr = _workTemplates[idx];
    final nextActive = !curr.isActive;
    _workTemplates[idx] = curr.copyWith(isActive: nextActive);
    _workTemplateLogs.insert(
      0,
      WorkTemplateLog(
        id: 'wtl_${_workTemplateLogs.length + 1}',
        templateId: curr.id,
        actionType: nextActive ? 'Kích hoạt' : 'Ngừng áp dụng',
        templateName: curr.name,
        actorName: 'QL ${manager.fullName}',
        timestamp: _demoNow,
        description: nextActive
            ? 'Áp dụng lại mẫu công việc tại chi nhánh.'
            : 'Đã ngừng áp dụng mẫu công việc này (chuyển sang Lịch sử cấu hình).',
      ),
    );
  }

  @override
  AutoAssignSchedule createAutoAssignSchedule({
    required AppAccount manager,
    required WorkTemplate template,
    required String rolesLabel,
    required int assigneeCount,
    required String frequencyLabel,
  }) {
    final created = AutoAssignSchedule(
      id: 'aas_${_autoAssignSchedules.length + 1}',
      templateId: template.id,
      templateName: template.name,
      branchId: manager.branchId,
      rolesLabel: rolesLabel,
      assigneeCount: assigneeCount,
      frequencyLabel: frequencyLabel,
      triggerBeforeEndMinutes: template.deadlineBeforeShiftEndMinutes,
      isRunning: true,
    );
    _autoAssignSchedules.insert(0, created);
    return created;
  }

  @override
  void toggleAutoAssignSchedule({required String scheduleId}) {
    final idx = _autoAssignSchedules.indexWhere((s) => s.id == scheduleId);
    if (idx < 0) return;
    _autoAssignSchedules[idx] = _autoAssignSchedules[idx].copyWith(
      isRunning: !_autoAssignSchedules[idx].isRunning,
    );
  }

  @override
  void reviewTaskExecution({
    required AppAccount manager,
    required String resultId,
    required bool approve,
    String? redoReason,
  }) {
    final idx = _taskExecResults.indexWhere((r) => r.id == resultId);
    if (idx < 0) return;
    final curr = _taskExecResults[idx];
    _taskExecResults[idx] = curr.copyWith(
      status:
          approve ? TaskExecStatus.approved : TaskExecStatus.redoRequested,
      redoReason: approve ? null : redoReason?.trim(),
    );
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Công việc',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle:
            '${approve ? 'Duyệt' : 'Yêu cầu làm lại'} công việc ${curr.staffName}',
        detail: approve
            ? '${curr.templateName} (${curr.shiftLabel}) đạt yêu cầu.'
            : '${curr.templateName} · Lý do: ${redoReason?.trim() ?? ''}',
        timestamp: _demoNow,
        sourceCode: curr.id,
      ),
    );
  }

  @override
  StaffRequest decideStaffRequest({
    required AppAccount manager,
    required String requestId,
    required bool approve,
    String? rejectReason,
  }) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx < 0) throw StateError('Không tìm thấy yêu cầu nhân viên.');
    final curr = _requests[idx];
    if (curr.status != RequestStatus.pending) {
      throw StateError('Yêu cầu này đã được xử lý trước đó.');
    }
    if (!approve && (rejectReason == null || rejectReason.trim().length < 4)) {
      throw StateError('Từ chối yêu cầu phải nhập lý do bắt buộc.');
    }
    final updated = curr.copyWith(
      status: approve ? RequestStatus.approved : RequestStatus.rejected,
      reviewerName: 'QL ${manager.fullName}',
      reviewedAt: _demoNow,
      rejectReason: approve ? null : rejectReason?.trim(),
    );
    _requests[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Nhân sự & lương',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle:
            '${approve ? 'Duyệt' : 'Từ chối'} ${curr.type.label} (${curr.id})',
        detail: approve
            ? '${curr.staffName} · ${curr.shiftLabel} · Đã gửi thông báo nhân viên.'
            : '${curr.staffName} · Lý do từ chối: ${rejectReason?.trim()}',
        timestamp: _demoNow,
        sourceCode: curr.id,
      ),
    );
    return updated;
  }

  @override
  void resolveEscalatedException({
    required AppAccount manager,
    required String exceptionId,
    required String resolutionNote,
  }) {
    final idx = _escalatedExceptions.indexWhere((e) => e.id == exceptionId);
    if (idx < 0) return;
    final curr = _escalatedExceptions[idx];
    _escalatedExceptions[idx] = curr.copyWith(
      isResolved: true,
      resolutionNote: resolutionNote.trim(),
    );
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Xử lý ngoại lệ lịch ${curr.bookingCode}',
        detail: resolutionNote.trim(),
        timestamp: _demoNow,
        sourceCode: curr.bookingCode,
      ),
    );
  }

  @override
  void reassignBookingDispatch({
    required AppAccount manager,
    required String bookingId,
    required String newRoomBed,
    required String newTechnicianId,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lượt phục vụ.');
    final curr = _bookings[idx];
    final tech = _accounts.firstWhere((a) => a.id == newTechnicianId);

    final updated = curr.copyWith(
      roomBed: newRoomBed,
      technicianId: tech.id,
      technicianName: tech.fullName,
      statusLabel: 'Sắp tới',
      needsDispatch: false,
    );
    _bookings[idx] = updated;

    // Cập nhật phòng mới được gán (không giữ đồng thời phòng bảo trì cũ - NT47)
    final roomIdx = _roomBeds.indexWhere((r) => r.name == newRoomBed);
    if (roomIdx >= 0) {
      final serviceEnd =
          curr.startTime.add(Duration(minutes: curr.durationMinutes));
      _roomBeds[roomIdx] = _roomBeds[roomIdx].copyWith(
        state: RoomBedState.serving,
        currentBookingCode: curr.code,
        currentServiceName: curr.serviceName,
        serviceEndTime: serviceEnd,
        cleanupEndTime: serviceEnd.add(const Duration(minutes: 15)),
        note: 'Điều phối từ ${curr.roomBed} · KTV ${tech.fullName}',
      );
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Điều phối lượt ${curr.code}',
        detail:
            '${curr.roomBed} → $newRoomBed; KTV ${curr.technicianName} → ${tech.fullName} · Lý do: ${reason.trim()}',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
  }

  @override
  PurchaseOrderRecord submitPurchaseOrder({
    required AppAccount manager,
    required List<PurchaseOrderLine> lines,
    required String reason,
  }) {
    if (lines.isEmpty) {
      throw StateError('Vui lòng chọn ít nhất 1 mặt hàng cần đặt.');
    }
    final code =
        'ĐN-${(_purchaseOrders.length + 25).toString().padLeft(3, '0')}';
    final po = PurchaseOrderRecord(
      id: 'po_${_purchaseOrders.length + 1}',
      code: code,
      branchId: manager.branchId,
      proposerName: 'QL ${manager.fullName}',
      createdAt: _demoNow,
      reason: reason.trim(),
      lines: List.unmodifiable(lines),
      status: RequestStatus.pending,
    );
    _purchaseOrders.insert(0, po);

    // Liên thông sang tab Cần duyệt của Chủ Spa — KHÔNG tăng tồn (QD17 / NT38)!
    _proposals.insert(
      0,
      ApprovalProposal(
        id: 'prop_${po.id}',
        code: code,
        branchId: manager.branchId,
        category: 'Kho',
        title: 'Đề nghị nhập ${lines.length} mặt hàng (${po.totalQuantity} ĐVT)',
        beforeValue: lines
            .map((l) => '${l.itemName}: ${l.stockSnapshot}/${l.thresholdSnapshot}')
            .join(', '),
        afterValue: 'Đề nghị nhập ${po.totalQuantity} ${lines.first.unit}',
        proposerName: 'QL ${manager.fullName}',
        reason: reason.trim(),
        effectiveDateLabel: 'Chờ chủ duyệt',
        status: RequestStatus.pending,
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Kho',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Gửi đề nghị nhập kho $code',
        detail:
            '${lines.length} mặt hàng (${po.totalQuantity} ĐVT) · Lý do: ${reason.trim()} (Chưa tăng tồn).',
        timestamp: _demoNow,
        sourceCode: code,
      ),
    );
    return po;
  }

  @override
  GoodsReceiptRecord recordGoodsReceipt({
    required AppAccount manager,
    required String linkedPurchaseCode,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  }) {
    final poIdx =
        _purchaseOrders.indexWhere((p) => p.code == linkedPurchaseCode);
    if (poIdx < 0) throw StateError('Không tìm thấy đề nghị $linkedPurchaseCode.');
    final po = _purchaseOrders[poIdx];
    if (po.status != RequestStatus.approved) {
      throw StateError('Chỉ được ghi phiếu nhập cho đề nghị đã được Chủ Spa duyệt.');
    }
    if (po.receiptRecorded) {
      throw StateError('Đề nghị $linkedPurchaseCode đã được ghi phiếu nhập trước đó.');
    }

    final receiptLines = <GoodsReceiptLine>[];
    for (final line in po.lines) {
      final qty = receivedQtyByInventoryId[line.inventoryId] ?? line.quantity;
      if (qty <= 0) continue;
      final invIdx = _inventory.indexWhere((i) => i.id == line.inventoryId);
      if (invIdx >= 0) {
        final before = _inventory[invIdx].stock;
        final after = before + qty;
        _inventory[invIdx] = _inventory[invIdx].copyWith(stock: after);
        receiptLines.add(
          GoodsReceiptLine(
            inventoryId: line.inventoryId,
            itemName: line.itemName,
            unit: line.unit,
            beforeStock: before,
            receivedQty: qty,
            afterStock: after,
          ),
        );
      }
    }

    _purchaseOrders[poIdx] = po.copyWith(receiptRecorded: true);
    final code =
        'PN-${(_goodsReceipts.length + 16).toString().padLeft(3, '0')}';
    final receipt = GoodsReceiptRecord(
      id: 'gr_${_goodsReceipts.length + 1}',
      code: code,
      branchId: manager.branchId,
      actorName: 'QL ${manager.fullName}',
      timestamp: _demoNow,
      lines: List.unmodifiable(receiptLines),
      linkedPurchaseCode: linkedPurchaseCode,
      voucherNote: voucherNote.trim(),
    );
    _goodsReceipts.insert(0, receipt);

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Kho',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Ghi phiếu nhập kho thực tế $code',
        detail:
            'Theo $linkedPurchaseCode: ${receiptLines.map((l) => '${l.itemName} (${l.beforeStock}+${l.receivedQty}=${l.afterStock})').join(', ')}.',
        timestamp: _demoNow,
        sourceCode: code,
      ),
    );
    return receipt;
  }

  @override
  StockCheckRecord confirmStockCheck({
    required AppAccount manager,
    required String shiftLabel,
    required List<StockCheckLine> lines,
    required String reason,
  }) {
    // Chỉ Xác nhận kiểm kê mới điều chỉnh tồn về số thực đếm (biến động kiểm kê - QD17/NT39)
    for (final line in lines) {
      final invIdx = _inventory.indexWhere((i) => i.id == line.inventoryId);
      if (invIdx >= 0) {
        _inventory[invIdx] =
            _inventory[invIdx].copyWith(stock: line.countedStock);
      }
    }
    final code =
        'KK-${(_stockChecks.length + 25).toString().padLeft(3, '0')}';
    final record = StockCheckRecord(
      id: 'sc_${_stockChecks.length + 1}',
      code: code,
      branchId: manager.branchId,
      shiftLabel: shiftLabel,
      checkerName: '${manager.fullName} (Quản lý)',
      confirmedAt: _demoNow,
      reason: reason.trim(),
      lines: List.unmodifiable(lines),
    );
    _stockChecks.insert(0, record);

    final diffs = lines.where((l) => l.variance != 0).toList();
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: manager.branchId,
        category: 'Kho',
        actorName: manager.fullName,
        actorRole: manager.role.shortLabel,
        actionTitle: 'Xác nhận kiểm kê cuối ca $code',
        detail:
            '${diffs.length} mặt hàng chênh lệch · Lý do: ${reason.trim()} (Biến động kiểm kê, không phải nhập kho).',
        timestamp: _demoNow,
        sourceCode: code,
      ),
    );
    return record;
  }

  @override
  void markAuditLogRead(String logId) {
    _readAuditLogIds.add(logId);
  }

  @override
  void verifyDeletedBillByManager({
    required AppAccount manager,
    required String billCode,
  }) {
    final idx = _bills.indexWhere((b) => b.code == billCode);
    if (idx < 0) return;
    if (_bills[idx].managerVerified) return; // Chống bấm lặp (NT42)
    _bills[idx] = _bills[idx].copyWith(managerVerified: true);
  }

  // === ĐỢT 3 IMPLEMENTATIONS (KTV & LỄ TÂN) ===
  @override
  List<RescheduleRequestRecord> getRescheduleRequests() =>
      List.unmodifiable(_rescheduleRequests);

  @override
  List<ShiftExpenseItem> getShiftExpenses() =>
      List.unmodifiable(_shiftExpenses);

  @override
  List<ShiftDepositEvent> getShiftDepositEvents() =>
      List.unmodifiable(_shiftDepositEvents);

  @override
  List<ShiftClosingSnapshot> getShiftClosingSnapshots() =>
      List.unmodifiable(_shiftClosings);

  String _fmtHm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  List<BookingRecord> createCounterBooking({
    required AppAccount receptionist,
    required ServiceCatalogItem service,
    required String customerName,
    required String customerPhone,
    required int guestCount,
    required List<DateTime> sessionStartTimes,
    required String roomBed,
    required AppAccount technician,
    String? serviceNote,
  }) {
    if (customerName.trim().isEmpty) {
      throw StateError('Vui lòng nhập tên khách hàng.');
    }
    if (sessionStartTimes.isEmpty) {
      throw StateError('Vui lòng chọn ít nhất 1 khung giờ phục vụ.');
    }
    final created = <BookingRecord>[];
    final totalSessions = sessionStartTimes.length;

    for (var i = 0; i < totalSessions; i++) {
      final start = sessionStartTimes[i];
      final code =
          'LH-${(_bookings.length + 35).toString().padLeft(3, '0')}';
      final components = service.isCombo
          ? const [
              ComboComponentProgress(
                name: 'Gội đầu dưỡng sinh (45p)',
                durationMinutes: 45,
              ),
              ComboComponentProgress(
                name: 'Massage cổ vai gáy (45p)',
                durationMinutes: 45,
              ),
            ]
          : const <ComboComponentProgress>[];
      final rec = BookingRecord(
        id: 'bk_${_bookings.length + 1}',
        code: code,
        branchId: receptionist.branchId,
        customerName: customerName.trim(),
        customerPhone: customerPhone.trim(),
        serviceName: service.name,
        startTime: start,
        durationMinutes: service.durationMinutes,
        roomBed: roomBed,
        technicianId: technician.id,
        technicianName: technician.fullName,
        priceSnapshot: service.price * guestCount,
        depositPaid: 0,
        statusLabel: 'Sắp đến',
        sourceLabel: 'Đặt tại quầy',
        guestCount: guestCount,
        serviceNote: serviceNote?.trim().isEmpty == true
            ? null
            : serviceNote?.trim(),
        isCombo: service.isCombo,
        comboComponents: components,
        courseSessionIndex: totalSessions > 1 ? i + 1 : null,
        courseTotalSessions: totalSessions > 1 ? totalSessions : null,
        timelineEvents: [
          '${_fmtHm(_demoNow)} · Lễ tân ${receptionist.fullName} tạo lịch tại quầy',
        ],
      );
      _bookings.insert(0, rec);
      created.add(rec);
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: receptionist.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle:
            'Đặt lịch tại quầy ${created.first.code}${totalSessions > 1 ? ' ($totalSessions buổi)' : ''}',
        detail:
            '${customerName.trim()} · ${service.name} ($guestCount khách) · $roomBed · KTV ${technician.fullName}.',
        timestamp: _demoNow,
        sourceCode: created.first.code,
      ),
    );
    return created;
  }

  @override
  BillRecord markBookingCustomerArrived({
    required AppAccount receptionist,
    required String bookingId,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];
    final arrivedAt = curr.customerArrivedAt ?? _demoNow;
    final events = List<String>.from(curr.timelineEvents);
    if (curr.customerArrivedAt == null) {
      events.add(
        '${_fmtHm(arrivedAt)} · Lễ tân ${receptionist.fullName} xác nhận khách đến',
      );
    }
    _bookings[idx] = curr.copyWith(
      customerArrivedAt: arrivedAt,
      statusLabel: curr.statusLabel == 'Sắp đến' ? 'Khách đã đến' : curr.statusLabel,
      timelineEvents: events,
    );

    // Tự động tạo Bill nháp (Chờ thanh toán) nếu chưa có (lichhen.png bước 2)
    final existingIdx = _bills.indexWhere(
      (b) => b.bookingCode == curr.code && !b.isDeleted,
    );
    if (existingIdx >= 0) return _bills[existingIdx];

    final billCode =
        'HD-${(_bills.length + 131).toString().padLeft(4, '0')}';
    final bill = BillRecord(
      id: 'bill_${_bills.length + 1}',
      code: billCode,
      branchId: curr.branchId,
      customerName: curr.customerName,
      serviceSummary: '${curr.serviceName} · ${curr.guestCount} khách',
      netTotal: curr.priceSnapshot,
      paidAmount: curr.depositPaid,
      isPaid: false,
      isDeleted: false,
      bookingCode: curr.code,
      guestCount: curr.guestCount,
      appointmentTimeLabel:
          '${curr.startTime.day.toString().padLeft(2, '0')}/${curr.startTime.month.toString().padLeft(2, '0')}/${curr.startTime.year} · ${_fmtHm(curr.startTime)}',
      arrivedTimeLabel: _fmtHm(arrivedAt),
      completedTimeLabel: 'Chưa hoàn thành',
      grossTotal: curr.priceSnapshot,
      depositAmount: curr.depositPaid,
      depositSource: curr.depositPaid > 0 ? curr.sourceLabel : null,
      depositCode: curr.depositPaid > 0 ? 'DP-${curr.code}' : null,
    );
    _bills.insert(0, bill);
    return bill;
  }

  @override
  BookingRecord startBookingService({
    required AppAccount receptionist,
    required String bookingId,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];
    if (curr.statusLabel == 'Đã hoàn thành') {
      throw StateError('Lượt phục vụ này đã hoàn thành.');
    }
    final arrivedAt = curr.customerArrivedAt ?? _demoNow;
    final startAt = curr.actualStartTime ?? _demoNow;
    final events = List<String>.from(curr.timelineEvents);
    if (curr.actualStartTime == null) {
      events.add(
        '${_fmtHm(startAt)} · Lễ tân ${receptionist.fullName} ghi bắt đầu phục vụ',
      );
    }
    final updated = curr.copyWith(
      customerArrivedAt: arrivedAt,
      actualStartTime: startAt,
      statusLabel: 'Đang phục vụ',
      confirmedByReceptionist: 'Lễ tân ${receptionist.fullName}',
      timelineEvents: events,
    );
    _bookings[idx] = updated;
    // Đảm bảo có bill nháp song song
    markBookingCustomerArrived(receptionist: receptionist, bookingId: bookingId);
    return _bookings[idx];
  }

  @override
  BookingRecord toggleComboComponentCompleted({
    required AppAccount receptionist,
    required String bookingId,
    required int componentIndex,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];
    if (componentIndex < 0 || componentIndex >= curr.comboComponents.length) {
      return curr;
    }
    final list = List<ComboComponentProgress>.from(curr.comboComponents);
    final item = list[componentIndex];
    final nextDone = !item.isCompleted;
    list[componentIndex] = item.copyWith(
      isStarted: true,
      isCompleted: nextDone,
      completedAtLabel: nextDone ? _fmtHm(_demoNow) : null,
    );
    final updated = curr.copyWith(comboComponents: list);
    _bookings[idx] = updated;
    return updated;
  }

  @override
  BookingRecord completeBookingService({
    required AppAccount receptionist,
    required String bookingId,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];
    // Chống bấm lặp tăng lượt/buổi (QD08 / NT28)
    if (curr.statusLabel == 'Đã hoàn thành') return curr;

    final startAt = curr.actualStartTime ?? curr.startTime;
    final endAt = _demoNow;
    final events = List<String>.from(curr.timelineEvents)
      ..add(
        '${_fmtHm(endAt)} · Lễ tân ${receptionist.fullName} xác nhận hoàn thành',
      );
    final doneComponents = curr.comboComponents
        .map(
          (c) => c.copyWith(
            isStarted: true,
            isCompleted: true,
            completedAtLabel: c.completedAtLabel ?? _fmtHm(endAt),
          ),
        )
        .toList();

    final updated = curr.copyWith(
      actualStartTime: startAt,
      actualEndTime: endAt,
      statusLabel: 'Đã hoàn thành',
      confirmedByReceptionist: 'Lễ tân ${receptionist.fullName}',
      comboComponents: doneComponents,
      timelineEvents: events,
    );
    _bookings[idx] = updated;

    // Cập nhật giờ hoàn thành trên Bill tương ứng
    final bIdx =
        _bills.indexWhere((b) => b.bookingCode == curr.code && !b.isDeleted);
    if (bIdx >= 0) {
      _bills[bIdx] = _bills[bIdx].copyWith(completedTimeLabel: _fmtHm(endAt));
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Xác nhận hoàn thành lượt ${curr.code}',
        detail:
            '${curr.serviceName} · Khách ${curr.customerName} · KTV ${curr.technicianName} (Lễ tân xác nhận theo QD08).',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return updated;
  }

  @override
  BookingRecord rescheduleBookingByPhone({
    required AppAccount receptionist,
    required String bookingId,
    required DateTime newStartTime,
    required String newRoomBed,
    required AppAccount newTechnician,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    if (reason.trim().length < 3) {
      throw StateError('Vui lòng chọn hoặc nhập lý do đổi lịch.');
    }
    final curr = _bookings[idx];
    final events = List<String>.from(curr.timelineEvents)
      ..add(
        '${_fmtHm(_demoNow)} · Lễ tân ${receptionist.fullName} đổi lịch sang ${newStartTime.day}/${newStartTime.month} ${_fmtHm(newStartTime)} ($reason)',
      );
    final updated = curr.copyWith(
      startTime: newStartTime,
      roomBed: newRoomBed,
      technicianId: newTechnician.id,
      technicianName: newTechnician.fullName,
      needsDispatch: false,
      statusLabel: 'Sắp đến',
      timelineEvents: events,
    );
    _bookings[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Đổi lịch ${curr.code}',
        detail:
            '${_fmtHm(curr.startTime)} → ${newStartTime.day}/${newStartTime.month} ${_fmtHm(newStartTime)} · $newRoomBed · KTV ${newTechnician.fullName} · Lý do: ${reason.trim()} (giữ nguyên cọc).',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return updated;
  }

  @override
  BookingRecord cancelBooking({
    required AppAccount receptionist,
    required String bookingId,
    required String cancelType,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];

    String policyResult;
    if (curr.depositPaid <= 0) {
      policyResult = 'Không có tiền cọc phát sinh.';
    } else if (cancelType == 'no_show') {
      policyResult =
          'Không đến (No-show từ phút 30): giữ 100% cọc (${curr.depositPaid}đ) theo QD07.';
    } else if (cancelType == 'spa') {
      policyResult =
          'Spa chủ động hủy: hoàn 100% cọc (${curr.depositPaid}đ) chờ thực chi theo QD07.';
    } else {
      final minsBefore = curr.startTime.difference(_demoNow).inMinutes;
      if (minsBefore >= 120) {
        final refund = (curr.depositPaid * 0.8).round();
        policyResult =
            'Hủy trước ≥ 2 giờ: hoàn 80% cọc ($refundđ), giữ 20% theo QD07.';
      } else {
        policyResult =
            'Hủy trước < 2 giờ: giữ 100% cọc (${curr.depositPaid}đ) theo QD07.';
      }
    }

    final updated = curr.copyWith(
      statusLabel: cancelType == 'no_show' ? 'Không đến' : 'Đã hủy',
      cancelReason: reason.trim(),
      cancelledBy: 'Lễ tân ${receptionist.fullName}',
      cancelledAt: _demoNow,
      depositPolicyResult: policyResult,
      needsDispatch: false,
    );
    _bookings[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle:
            '${cancelType == 'no_show' ? 'Ghi Không đến' : 'Hủy lịch'} ${curr.code}',
        detail: '${curr.customerName} · Lý do: ${reason.trim()} · $policyResult',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return updated;
  }

  @override
  RescheduleRequestRecord decideRescheduleRequest({
    required AppAccount receptionist,
    required String requestId,
    required bool approve,
    String? rejectReason,
  }) {
    final idx = _rescheduleRequests.indexWhere((r) => r.id == requestId);
    if (idx < 0) throw StateError('Không tìm thấy yêu cầu đổi lịch.');
    final curr = _rescheduleRequests[idx];
    if (!approve && (rejectReason == null || rejectReason.trim().length < 4)) {
      throw StateError('Vui lòng nhập lý do từ chối.');
    }
    final updated = curr.copyWith(
      status: approve ? RequestStatus.approved : RequestStatus.rejected,
      decisionReason: approve ? 'Đã cập nhật lịch mới, giữ nguyên cọc' : rejectReason?.trim(),
    );
    _rescheduleRequests[idx] = updated;

    if (approve) {
      final bIdx = _bookings.indexWhere((b) => b.code == curr.bookingCode);
      if (bIdx >= 0) {
        _bookings[bIdx] = _bookings[bIdx].copyWith(
          startTime: curr.requestedStartTime,
        );
      }
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle:
            '${approve ? 'Chấp nhận' : 'Từ chối'} yêu cầu đổi lịch ${curr.bookingCode}',
        detail: approve
            ? '${curr.customerName}: ${curr.oldSlotLabel} → ${curr.requestedSlotLabel} (giữ nguyên cọc).'
            : '${curr.customerName} · Lý do từ chối: ${rejectReason?.trim()}',
        timestamp: _demoNow,
        sourceCode: curr.bookingCode,
      ),
    );
    return updated;
  }

  @override
  EscalatedBookingException escalateBookingExceptionToManager({
    required AppAccount receptionist,
    required String bookingId,
    required String exceptionType,
    required String requestedSlotLabel,
    required String checkedResourcesSummary,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    if (reason.trim().length < 4) {
      throw StateError('Vui lòng nhập lý do chuyển ngoại lệ cho Quản lý.');
    }
    final curr = _bookings[idx];
    final ex = EscalatedBookingException(
      id: 'NL-EX-${(_escalatedExceptions.length + 2).toString().padLeft(3, '0')}',
      bookingCode: curr.code,
      branchId: curr.branchId,
      customerName: curr.customerName,
      serviceName: '${curr.serviceName} (${curr.durationMinutes} phút)',
      originalSlotLabel:
          '${curr.startTime.day}/${curr.startTime.month} · ${_fmtHm(curr.startTime)}–${_fmtHm(curr.expectedEndTime)}',
      requestedSlotLabel: requestedSlotLabel.trim(),
      exceptionType: exceptionType.trim(),
      checkedResourcesSummary: checkedResourcesSummary.trim(),
      receptionistName: '${receptionist.fullName} (Lễ tân)',
      reason: reason.trim(),
      createdAt: _demoNow,
      isResolved: false,
    );
    _escalatedExceptions.insert(0, ex);
    _bookings[idx] = curr.copyWith(
      needsDispatch: true,
      statusLabel: 'Cần điều phối',
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Chuyển ngoại lệ ${curr.code} lên Quản lý',
        detail: '${ex.exceptionType} · ${reason.trim()}',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return ex;
  }

  @override
  BillRecord collectBillPayment({
    required AppAccount receptionist,
    required String billId,
    required String paymentMethod,
  }) {
    final idx = _bills.indexWhere((b) => b.id == billId);
    if (idx < 0) throw StateError('Không tìm thấy hóa đơn.');
    final curr = _bills[idx];
    if (curr.isDeleted) {
      throw StateError('Hóa đơn đã xóa không thể thanh toán.');
    }
    if (curr.isPaid) return curr;

    final collectedNow = curr.remainingToCollect;
    final updated = curr.copyWith(
      paidAmount: curr.netTotal,
      isPaid: true,
      paymentMethod: paymentMethod,
      paidAt: _demoNow,
    );
    _bills[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Hóa đơn',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Thu tiền hóa đơn ${curr.code}',
        detail:
            'Thu thêm $collectedNowđ ($paymentMethod) · Đã trừ cọc ${curr.depositAmount}đ · Hoàn tất thanh toán.',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return updated;
  }

  @override
  BillRecord deleteBillByReceptionist({
    required AppAccount receptionist,
    required String billId,
    required String reason,
  }) {
    final idx = _bills.indexWhere((b) => b.id == billId);
    if (idx < 0) throw StateError('Không tìm thấy hóa đơn.');
    if (reason.trim().length < 4) {
      throw StateError('Vui lòng chọn hoặc nhập lý do xóa bill (bắt buộc).');
    }
    final curr = _bills[idx];
    if (curr.isDeleted) return curr;

    // QD10: Có hiệu lực ngay không cần duyệt trước; 0đ doanh thu; đẩy 1 sự kiện cho Quản lý & Chủ Spa kiểm tra độc lập!
    final updated = curr.copyWith(
      isDeleted: true,
      deleteReason: reason.trim(),
      deletedBy: '${receptionist.fullName} (Lễ tân)',
      deletedAt: _demoNow,
      ownerVerified: false,
      managerVerified: false,
    );
    _bills[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Hóa đơn',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Xóa hóa đơn nội bộ ${curr.code}',
        detail:
            '${curr.netTotal}đ · Lý do: ${reason.trim()} · 0đ doanh thu, chờ Quản lý & Chủ Spa kiểm tra độc lập.',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return updated;
  }

  @override
  ShiftExpenseItem addShiftExpense({
    required AppAccount receptionist,
    required String title,
    required int amount,
    required String voucherNote,
  }) {
    if (title.trim().isEmpty || amount <= 0) {
      throw StateError('Nhập nội dung chi và số tiền hợp lệ.');
    }
    final item = ShiftExpenseItem(
      id: 'exp_${_shiftExpenses.length + 1}',
      branchId: receptionist.branchId,
      title: title.trim(),
      amount: amount,
      methodLabel: 'Tiền mặt',
      actorName: 'Lễ tân ${receptionist.fullName}',
      timestamp: _demoNow,
      voucherNote: voucherNote.trim().isEmpty
          ? 'Phiếu chi quầy (đã lưu vết)'
          : voucherNote.trim(),
    );
    _shiftExpenses.insert(0, item);
    return item;
  }

  @override
  ShiftClosingSnapshot confirmShiftClosing({
    required AppAccount receptionist,
    required String shiftName,
    required int openingCash,
    required int countedCash,
    required int cashServiceCollected,
    required int cashDepositRefunded,
    required int cashExpenses,
    required int bankTransferCollected,
    required int grossCompletedValue,
    required int totalDiscount,
    required int netCompletedValue,
    required int handedOverCount,
    required int handedOverAmount,
    required int deletedBillCount,
    String? note,
  }) {
    final expectedCash =
        openingCash + cashServiceCollected - cashDepositRefunded - cashExpenses;
    final snap = ShiftClosingSnapshot(
      id: 'PCC-${(_shiftClosings.length + 101).toString().padLeft(3, '0')}',
      branchId: receptionist.branchId,
      date: DateTime(_demoNow.year, _demoNow.month, _demoNow.day),
      shiftName: shiftName,
      receptionistName: receptionist.fullName,
      closedAt: _demoNow,
      openingCash: openingCash,
      cashServiceCollected: cashServiceCollected,
      cashDepositRefunded: cashDepositRefunded,
      cashExpenses: cashExpenses,
      expectedCash: expectedCash,
      countedCash: countedCash,
      bankTransferCollected: bankTransferCollected,
      grossCompletedValue: grossCompletedValue,
      totalDiscount: totalDiscount,
      netCompletedValue: netCompletedValue,
      handedOverCount: handedOverCount,
      handedOverAmount: handedOverAmount,
      deletedBillCount: deletedBillCount,
      note: note?.trim(),
    );
    _shiftClosings.insert(0, snap);

    // Liên thông trực tiếp sang màn Đối soát ca của Quản lý!
    final reconStatus = snap.variance == 0
        ? ReconciliationStatus.balanced
        : ReconciliationStatus.variance;
    final deletedPendingAmount = _bills
        .where((b) => b.branchId == receptionist.branchId && b.isDeleted)
        .fold<int>(0, (s, b) => s + b.paidAmount);
    final newRecon = ShiftReconciliationRecord(
      id: 'rc_closed_${snap.id}',
      branchId: receptionist.branchId,
      date: snap.date,
      shiftName: shiftName,
      shiftHours: shiftName == 'Ca 1' ? '08:30–14:00' : '13:30–19:00',
      receptionistName: receptionist.fullName,
      status: reconStatus,
      openingCash: openingCash,
      cashCollected: cashServiceCollected,
      cashRefunded: cashDepositRefunded,
      cashExpenses: cashExpenses,
      countedCash: countedCash,
      bankTransferCollected: bankTransferCollected,
      voucherDiscount: totalDiscount,
      handedOverUnpaidAmount: handedOverAmount,
      deletedBillPendingAmount: deletedPendingAmount,
      handedOverBillCode: handedOverCount > 0 ? 'HD-0128' : null,
      deletedBillCode: deletedBillCount > 0 ? 'HD-1025' : null,
      expenseVoucherCode: _shiftExpenses.isNotEmpty ? 'PC-013' : null,
      expenseNote: _shiftExpenses.isNotEmpty ? _shiftExpenses.first.title : null,
    );
    final todayIdx = _reconciliations.indexWhere(
      (r) =>
          r.branchId == receptionist.branchId &&
          r.date.year == snap.date.year &&
          r.date.month == snap.date.month &&
          r.date.day == snap.date.day &&
          r.shiftName == shiftName,
    );
    if (todayIdx >= 0) {
      _reconciliations[todayIdx] = newRecon;
    } else {
      _reconciliations.insert(0, newRecon);
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: receptionist.branchId,
        category: 'Hóa đơn',
        actorName: receptionist.fullName,
        actorRole: receptionist.role.shortLabel,
        actionTitle: 'Xác nhận phiếu chốt ca $shiftName (${snap.id})',
        detail:
            'Tiền mặt thực đếm $countedCashđ / dự kiến $expectedCashđ (chênh ${snap.variance}đ) · Bàn giao $handedOverCount lượt · $deletedBillCount bill xóa.',
        timestamp: _demoNow,
        sourceCode: snap.id,
      ),
    );
    return snap;
  }

  // === ĐỢT 4 IMPLEMENTATIONS (CHỦ SPA — OWNER) ===
  @override
  List<OwnerRevenueAllocationLine> getOwnerRevenueLines() =>
      List.unmodifiable(_ownerRevenueLines);

  @override
  List<OwnerDecisionHistoryItem> getOwnerDecisionHistory() =>
      List.unmodifiable(_ownerDecisionHistory);

  @override
  List<CustomerProfileRecord> getCustomers() => List.unmodifiable(_customers);

  @override
  List<OwnerServiceMeta> getOwnerServiceMetas() =>
      List.unmodifiable(_ownerServiceMetas);

  @override
  List<OwnerChangeHistoryLog> getOwnerChangeLogs() =>
      List.unmodifiable(_ownerChangeLogs);

  @override
  TaxBusinessProfile getTaxBusinessProfile() => _taxProfile;

  @override
  OwnerDecisionHistoryItem decideApprovalProposalByOwner({
    required AppAccount owner,
    required String proposalId,
    required bool approve,
    String? noteOrRejectReason,
  }) {
    final idx = _proposals.indexWhere((p) => p.id == proposalId);
    if (idx < 0) throw StateError('Không tìm thấy đề nghị chờ duyệt.');
    final prop = _proposals[idx];
    if (prop.status != RequestStatus.pending) {
      throw StateError('Đề nghị ${prop.code} đã được xử lý trước đó.');
    }
    if (!approve &&
        (noteOrRejectReason == null || noteOrRejectReason.trim().length < 4)) {
      throw StateError('Từ chối đề nghị bắt buộc nhập lý do.');
    }

    final nextStatus =
        approve ? RequestStatus.approved : RequestStatus.rejected;
    _proposals[idx] = prop.copyWith(status: nextStatus);

    // Liên thông về kho hoặc chính sách lương của Quản lý!
    if (prop.category == 'Kho') {
      final poIdx = _purchaseOrders.indexWhere((p) => p.code == prop.code);
      if (poIdx >= 0) {
        // QD17 / NT38: Chủ duyệt đề nghị KHÔNG làm tăng tồn kho; chỉ mở để Quản lý ghi Phiếu nhập thực tế!
        _purchaseOrders[poIdx] = _purchaseOrders[poIdx].copyWith(
          status: nextStatus,
          rejectReason: approve ? null : noteOrRejectReason?.trim(),
        );
      }
    } else {
      final ppIdx = _policyProposals.indexWhere((p) => p.code == prop.code);
      if (ppIdx >= 0) {
        _policyProposals[ppIdx] = _policyProposals[ppIdx].copyWith(
          status: nextStatus,
          reviewerName: 'Chủ Spa ${owner.fullName}',
          reviewedAt: _demoNow,
          rejectReason: approve ? null : noteOrRejectReason?.trim(),
        );
      }
    }

    final hist = OwnerDecisionHistoryItem(
      id: 'dh_${_ownerDecisionHistory.length + 1}',
      code: prop.code,
      branchId: prop.branchId,
      category: prop.category == 'Kho' ? 'Nhập hàng' : 'Nhân sự',
      title: prop.title,
      proposerLabel: prop.proposerName,
      resultLabel: approve ? 'Đã duyệt' : 'Đã từ chối',
      isApproved: approve,
      decidedAt: _demoNow,
      summaryDetail: prop.category == 'Kho'
          ? (approve
              ? 'Đã duyệt nhu cầu mua (${prop.afterValue}). Chưa tăng tồn kho — chờ lập Phiếu nhập thực tế.'
              : 'Đã từ chối đề nghị nhập hàng (tồn kho chưa đổi). Lý do: ${noteOrRejectReason?.trim()}')
          : (approve
              ? '${prop.beforeValue} → ${prop.afterValue} · Áp dụng từ ${prop.effectiveDateLabel} (không hồi tố kỳ đã chốt).'
              : 'Đã từ chối đề xuất nhân sự. Lý do: ${noteOrRejectReason?.trim()}'),
      timeline: [
        '${prop.proposerName} gửi đề nghị ${prop.code}',
        '${_fmtHm(_demoNow)} · Chủ Spa ${approve ? 'duyệt' : 'từ chối'} ${prop.code}',
      ],
      note: noteOrRejectReason?.trim(),
    );
    _ownerDecisionHistory.insert(0, hist);

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: prop.branchId,
        category: prop.category == 'Kho' ? 'Kho' : 'Nhân sự & lương',
        actorName: owner.fullName,
        actorRole: owner.role.shortLabel,
        actionTitle:
            'Chủ Spa ${approve ? 'duyệt' : 'từ chối'} ${prop.code}',
        detail: hist.summaryDetail,
        timestamp: _demoNow,
        sourceCode: prop.code,
      ),
    );
    return hist;
  }

  @override
  OwnerDecisionHistoryItem verifyDeletedBillByOwner({
    required AppAccount owner,
    required String billCode,
  }) {
    final idx = _bills.indexWhere((b) => b.code == billCode);
    if (idx < 0) throw StateError('Không tìm thấy hóa đơn $billCode.');
    final bill = _bills[idx];
    if (!bill.ownerVerified) {
      _bills[idx] = bill.copyWith(ownerVerified: true);
    }

    final hist = OwnerDecisionHistoryItem(
      id: 'dh_${_ownerDecisionHistory.length + 1}',
      code: bill.code,
      branchId: bill.branchId,
      category: 'Hóa đơn',
      title: 'Hóa đơn đã xóa ${bill.code} (${bill.customerName})',
      proposerLabel: bill.deletedBy ?? 'Lễ tân',
      resultLabel: 'Lý do hợp lệ',
      isApproved: true,
      decidedAt: _demoNow,
      summaryDetail:
          'Chủ Spa xác nhận đã kiểm tra bill xóa (${bill.deleteReason ?? ''}). Bill vẫn ở trạng thái Đã xóa (0đ doanh thu).',
      timeline: [
        '${bill.deletedBy ?? 'Lễ tân'} xóa hóa đơn ${bill.code} · Lý do: ${bill.deleteReason ?? ''}',
        '${_fmtHm(_demoNow)} · Chủ Spa bấm OK · Lý do hợp lệ (độc lập với Quản lý)',
      ],
    );
    _ownerDecisionHistory.insert(0, hist);

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: bill.branchId,
        category: 'Hóa đơn',
        actorName: owner.fullName,
        actorRole: owner.role.shortLabel,
        actionTitle: 'Chủ Spa xác nhận kiểm tra bill xóa ${bill.code}',
        detail:
            'Ghi nhận lý do hợp lệ (độc lập với Quản lý); hóa đơn vẫn ở trạng thái Đã xóa.',
        timestamp: _demoNow,
        sourceCode: bill.code,
      ),
    );
    return hist;
  }

  @override
  GoodsReceiptRecord ownerCreateDirectGoodsReceipt({
    required AppAccount owner,
    required String branchId,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  }) {
    final receiptLines = <GoodsReceiptLine>[];
    for (final entry in receivedQtyByInventoryId.entries) {
      if (entry.value <= 0) continue;
      final invIdx = _inventory.indexWhere(
        (i) => i.id == entry.key && i.branchId == branchId,
      );
      if (invIdx >= 0) {
        final item = _inventory[invIdx];
        final after = item.stock + entry.value;
        _inventory[invIdx] = item.copyWith(stock: after);
        receiptLines.add(
          GoodsReceiptLine(
            inventoryId: item.id,
            itemName: item.name,
            unit: item.unit,
            beforeStock: item.stock,
            receivedQty: entry.value,
            afterStock: after,
          ),
        );
      }
    }
    if (receiptLines.isEmpty) {
      throw StateError('Vui lòng chọn ít nhất 1 mặt hàng với số lượng > 0.');
    }

    final code =
        'PN-${(_goodsReceipts.length + 16).toString().padLeft(3, '0')}';
    final receipt = GoodsReceiptRecord(
      id: 'gr_${_goodsReceipts.length + 1}',
      code: code,
      branchId: branchId,
      actorName: 'Chủ Spa ${owner.fullName}',
      timestamp: _demoNow,
      lines: List.unmodifiable(receiptLines),
      voucherNote: voucherNote.trim().isEmpty
          ? 'Nhập hàng trực tiếp (Chủ Spa)'
          : voucherNote.trim(),
    );
    _goodsReceipts.insert(0, receipt);

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: branchId,
        category: 'Kho',
        actorName: owner.fullName,
        actorRole: owner.role.shortLabel,
        actionTitle: 'Chủ Spa nhập kho trực tiếp $code',
        detail: receiptLines
            .map((l) => '${l.itemName} (${l.beforeStock}+${l.receivedQty}=${l.afterStock})')
            .join(', '),
        timestamp: _demoNow,
        sourceCode: code,
      ),
    );
    return receipt;
  }

  @override
  BranchModel ownerCreateBranch({
    required AppAccount owner,
    required String name,
    required String address,
    required String phone,
    required String openHours,
    required int washBeds,
    required int massageBeds,
  }) {
    if (name.trim().isEmpty || address.trim().isEmpty) {
      throw StateError('Vui lòng nhập tên và địa chỉ chi nhánh.');
    }
    final code = 'CN-00${_branches.length + 2}';
    final created = BranchModel(
      id: 'cn_new_${_branches.length + 1}',
      code: code,
      name: name.trim(),
      address: address.trim(),
      phone: phone.trim(),
      openHours: openHours.trim(),
      isActive: false, // chinhanh.png bước 2–4: tạo mới ở trạng thái Chưa mở bán!
      washBeds: washBeds,
      massageBeds: massageBeds,
    );
    _branches.add(created);
    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'branch',
        targetId: created.id,
        actionLabel: 'Tạo chi nhánh',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: 'Chưa mở bán',
        summary:
            'Tạo ${created.name} ($code · $washBeds giường gội, $massageBeds giường massage).',
      ),
    );
    return created;
  }

  @override
  void ownerToggleBranchActive({
    required AppAccount owner,
    required String branchId,
  }) {
    final idx = _branches.indexWhere((b) => b.id == branchId);
    if (idx < 0) return;
    final curr = _branches[idx];
    final nextActive = !curr.isActive;
    _branches[idx] = curr.copyWith(isActive: nextActive);
    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'branch',
        targetId: branchId,
        actionLabel: nextActive ? 'Mở bán' : 'Tạm dừng',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: '17/12/2026',
        summary: nextActive
            ? 'Đã mở bán nhận lịch cho ${curr.name}.'
            : 'Đã tạm dừng nhận lịch mới tại ${curr.name} (lịch đã xác nhận vẫn giữ nguyên).',
      ),
    );
  }

  @override
  OwnerServiceMeta ownerCreateService({
    required AppAccount owner,
    required String name,
    required String category,
    required int price,
    required int durationMinutes,
    required List<String> branchIds,
    required String bedTypeLabel,
    required String requiredSkill,
    required int maxGuests,
  }) {
    if (name.trim().isEmpty || price <= 0) {
      throw StateError('Vui lòng nhập tên dịch vụ và giá niêm yết hợp lệ.');
    }
    final code = 'DV-${(_services.length + 21).toString().padLeft(3, '0')}';
    final svc = ServiceCatalogItem(
      id: 'dv_${_services.length + 1}',
      code: code,
      name: name.trim(),
      category: category.trim(),
      price: price,
      durationMinutes: durationMinutes,
      cleanupMinutes: 15,
      isCombo: category == 'Combo',
      sessionsCount: category == 'Liệu trình' ? 5 : 1,
    );
    _services.add(svc);
    final meta = OwnerServiceMeta(
      service: svc,
      branchIds: List.unmodifiable(branchIds),
      bedTypeLabel: bedTypeLabel,
      requiredSkill: requiredSkill,
      maxGuests: maxGuests,
      isActive: true,
    );
    _ownerServiceMetas.insert(0, meta);
    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'service',
        targetId: svc.id,
        actionLabel: 'Tạo & mở bán',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: '17/12/2026',
        summary:
            'Tạo dịch vụ $code (${svc.name}) · $priceđ · ${durationMinutes}p (+15p dọn).',
      ),
    );
    return meta;
  }

  @override
  void ownerToggleServiceActive({
    required AppAccount owner,
    required String serviceId,
  }) {
    final idx = _ownerServiceMetas.indexWhere((m) => m.service.id == serviceId);
    if (idx < 0) return;
    final curr = _ownerServiceMetas[idx];
    final nextActive = !curr.isActive;
    _ownerServiceMetas[idx] = curr.copyWith(isActive: nextActive);
    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'service',
        targetId: serviceId,
        actionLabel: nextActive ? 'Mở bán lại' : 'Ngừng bán',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: '17/12/2026',
        summary:
            '${nextActive ? 'Mở bán lại' : 'Ngừng bán'} ${curr.service.name} (lịch & bill cũ giữ nguyên snapshot).',
        beforeSummary: curr.isActive ? 'Đang bán' : 'Ngừng bán',
        afterSummary: nextActive ? 'Đang bán' : 'Ngừng bán',
      ),
    );
  }

  @override
  void ownerUpdateStaffProfile({
    required AppAccount owner,
    required AppAccount updatedStaff,
    required String effectiveDateLabel,
    required String reason,
  }) {
    if (reason.trim().length < 4) {
      throw StateError('Vui lòng nhập lý do chỉnh sửa hồ sơ.');
    }
    final idx = _accounts.indexWhere((a) => a.id == updatedStaff.id);
    if (idx < 0) throw StateError('Không tìm thấy nhân viên.');
    final old = _accounts[idx];
    _accounts[idx] = updatedStaff;

    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'staff',
        targetId: updatedStaff.id,
        actionLabel: 'Chỉnh sửa hồ sơ',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: effectiveDateLabel,
        summary: 'Cập nhật hồ sơ ${updatedStaff.fullName} (${updatedStaff.employeeCode}).',
        beforeSummary:
            '${old.position} · ${old.hourlyRate}đ/giờ · ${old.workStatus}',
        afterSummary:
            '${updatedStaff.position} · ${updatedStaff.hourlyRate}đ/giờ · ${updatedStaff.workStatus}',
        reason: reason.trim(),
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: updatedStaff.branchId,
        category: 'Nhân sự & lương',
        actorName: owner.fullName,
        actorRole: owner.role.shortLabel,
        actionTitle: 'Cập nhật hồ sơ ${updatedStaff.fullName}',
        detail:
            '${old.position} → ${updatedStaff.position}; Lương ${old.hourlyRate} → ${updatedStaff.hourlyRate}đ/giờ (hiệu lực $effectiveDateLabel).',
        timestamp: _demoNow,
        sourceCode: updatedStaff.employeeCode,
      ),
    );
  }

  @override
  void ownerUpdateTaxProfile({
    required AppAccount owner,
    required TaxBusinessProfile updatedProfile,
  }) {
    _taxProfile = updatedProfile.copyWith(
      lastEditSummary:
          '17/12/2026 ${_fmtHm(_demoNow)} · Chủ Spa cập nhật thông tin thuế',
    );
    _ownerChangeLogs.insert(
      0,
      OwnerChangeHistoryLog(
        id: 'och_${_ownerChangeLogs.length + 1}',
        domain: 'tax',
        targetId: 'tax_profile',
        actionLabel: 'Cập nhật thông tin thuế',
        actorName: 'Chủ Spa ${owner.fullName}',
        timestamp: _demoNow,
        effectiveDateLabel: updatedProfile.effectiveDateLabel,
        summary:
            'Cập nhật thông tin đăng ký ${updatedProfile.businessName} · ${updatedProfile.contactEmail}.',
      ),
    );
  }

  // === ĐỢT 5 IMPLEMENTATIONS (KHÁCH HÀNG — KH01–KH04) ===
  @override
  List<CustomerRefundRecord> getCustomerRefunds() =>
      List.unmodifiable(_customerRefunds);

  @override
  List<BookingRecord> createOnlineBookingWithDeposit({
    required AppAccount customer,
    required String branchId,
    required ServiceCatalogItem service,
    required int guestCount,
    required List<DateTime> sessionStartTimes,
    required String roomBed,
    required AppAccount technician,
    required int netTotalPrice,
    required int depositPaid,
    String? serviceNote,
  }) {
    if (sessionStartTimes.isEmpty) {
      throw StateError('Vui lòng chọn khung giờ phục vụ.');
    }
    final created = <BookingRecord>[];
    final totalSessions = sessionStartTimes.length;

    for (var i = 0; i < totalSessions; i++) {
      final start = sessionStartTimes[i];
      final code =
          'LH-${(_bookings.length + 35).toString().padLeft(3, '0')}';
      final components = service.isCombo
          ? const [
              ComboComponentProgress(
                name: 'Gội đầu dưỡng sinh (45p)',
                durationMinutes: 45,
              ),
              ComboComponentProgress(
                name: 'Massage cổ vai gáy (45p)',
                durationMinutes: 45,
              ),
            ]
          : const <ComboComponentProgress>[];

      final rec = BookingRecord(
        id: 'bk_${_bookings.length + 1}',
        code: code,
        branchId: branchId,
        customerName: customer.fullName,
        customerPhone: customer.phone,
        serviceName: service.name,
        startTime: start,
        durationMinutes: service.durationMinutes,
        roomBed: roomBed,
        technicianId: technician.id,
        technicianName: technician.fullName,
        priceSnapshot: i == 0 ? netTotalPrice : 0,
        depositPaid: i == 0 ? depositPaid : 0,
        statusLabel: 'Sắp đến',
        sourceLabel: 'Đặt online (ứng dụng)',
        guestCount: guestCount,
        serviceNote: serviceNote?.trim().isEmpty == true
            ? null
            : serviceNote?.trim(),
        isCombo: service.isCombo,
        comboComponents: components,
        courseSessionIndex: totalSessions > 1 ? i + 1 : null,
        courseTotalSessions: totalSessions > 1 ? totalSessions : null,
        timelineEvents: [
          '${_fmtHm(_demoNow)} · Khách đặt online & thanh toán cọc 30% (${i == 0 ? depositPaid : 0}đ)',
        ],
      );
      _bookings.insert(0, rec);
      created.add(rec);
    }

    // Đồng bộ giao dịch thu cọc sang Phiếu chốt ca Lễ tân!
    _shiftDepositEvents.insert(
      0,
      ShiftDepositEvent(
        id: 'dep_${_shiftDepositEvents.length + 1}',
        branchId: branchId,
        bookingCode: created.first.code,
        label: 'Thu cọc online 30% (${customer.fullName})',
        isRefund: false,
        amount: depositPaid,
        methodLabel: 'Chuyển khoản',
        timestamp: _demoNow,
      ),
    );

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: customer.fullName,
        actorRole: 'Khách hàng',
        actionTitle:
            'Khách đặt online ${created.first.code}${totalSessions > 1 ? ' ($totalSessions buổi)' : ''}',
        detail:
            '${service.name} ($guestCount khách) · Đã cọc 30% ($depositPaidđ) · $roomBed · KTV ${technician.fullName}.',
        timestamp: _demoNow,
        sourceCode: created.first.code,
      ),
    );
    return created;
  }

  @override
  RescheduleRequestRecord submitCustomerRescheduleRequest({
    required AppAccount customer,
    required String bookingId,
    required DateTime requestedStartTime,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    if (reason.trim().length < 4) {
      throw StateError('Vui lòng nhập lý do đổi lịch.');
    }
    final b = _bookings[idx];
    final newEnd = requestedStartTime.add(Duration(minutes: b.durationMinutes));
    final req = RescheduleRequestRecord(
      id: 'rr_${_rescheduleRequests.length + 1}',
      bookingCode: b.code,
      branchId: b.branchId,
      customerName: customer.fullName,
      customerPhone: customer.phone,
      serviceName: b.serviceName,
      guestCount: b.guestCount,
      oldSlotLabel:
          '${b.startTime.day.toString().padLeft(2, '0')}/${b.startTime.month.toString().padLeft(2, '0')}/${b.startTime.year} · ${_fmtHm(b.startTime)}–${_fmtHm(b.expectedEndTime)}',
      requestedSlotLabel:
          '${requestedStartTime.day.toString().padLeft(2, '0')}/${requestedStartTime.month.toString().padLeft(2, '0')}/${requestedStartTime.year} · ${_fmtHm(requestedStartTime)}–${_fmtHm(newEnd)}',
      requestedStartTime: requestedStartTime,
      reason: reason.trim(),
      resourceCheckOk: true,
      resourceCheckSummary:
          'Phòng/Giường: Trống · KTV đủ điều kiện: Có (đã tính 15 phút vệ sinh)',
      status: RequestStatus.pending,
    );
    _rescheduleRequests.insert(0, req);

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: b.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: customer.fullName,
        actorRole: 'Khách hàng',
        actionTitle: 'Gửi yêu cầu đổi lịch ${b.code}',
        detail:
            '${req.oldSlotLabel} → ${req.requestedSlotLabel} · Lý do: ${reason.trim()} (giữ nguyên cọc).',
        timestamp: _demoNow,
        sourceCode: b.code,
      ),
    );
    return req;
  }

  @override
  (BookingRecord, CustomerRefundRecord?) cancelBookingByCustomer({
    required AppAccount customer,
    required String bookingId,
    required String reason,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('Không tìm thấy lịch hẹn.');
    final curr = _bookings[idx];
    if (curr.statusLabel == 'Đã hủy' || curr.statusLabel == 'Đã hoàn thành') {
      throw StateError('Lịch hẹn này không thể hủy.');
    }

    final (pct, refundAmt, policyText) =
        SpaDepositPolicyHelper.calculateCustomerCancelRefund(
      appointmentStart: curr.startTime,
      now: _demoNow,
      depositPaid: curr.depositPaid,
    );

    final updated = curr.copyWith(
      statusLabel: 'Đã hủy',
      cancelReason: reason.trim().isEmpty ? 'Khách chủ động hủy trên app' : reason.trim(),
      cancelledBy: '${customer.fullName} (Khách hàng)',
      cancelledAt: _demoNow,
      depositPolicyResult: policyText,
      needsDispatch: false,
    );
    _bookings[idx] = updated;

    CustomerRefundRecord? refundRec;
    if (refundAmt > 0) {
      refundRec = CustomerRefundRecord(
        id: 'crf_${_customerRefunds.length + 1}',
        code: 'HT-${(_customerRefunds.length + 8).toString().padLeft(3, '0')}',
        bookingCode: curr.code,
        branchId: curr.branchId,
        customerName: customer.fullName,
        serviceName: curr.serviceName,
        depositPaid: curr.depositPaid,
        refundAmount: refundAmt,
        refundPercent: pct,
        policySummary: policyText,
        statusLabel: 'Đã duyệt hoàn · chờ thực chi',
        createdAt: _demoNow,
      );
      _customerRefunds.insert(0, refundRec);
    }

    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${_auditLogs.length + 1}',
        branchId: curr.branchId,
        category: 'Lịch hẹn & phục vụ',
        actorName: customer.fullName,
        actorRole: 'Khách hàng',
        actionTitle: 'Khách hủy lịch ${curr.code}',
        detail: '$policyText · Lý do: ${updated.cancelReason}',
        timestamp: _demoNow,
        sourceCode: curr.code,
      ),
    );
    return (updated, refundRec);
  }
}
