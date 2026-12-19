import 'package:material_ui/material_ui.dart';
import '../data/in_memory_spa_repository.dart';
import '../data/spa_repository.dart';
import '../models/customer_models.dart';
import '../models/manager_hr_policy_models.dart';
import '../models/manager_ops_models.dart';
import '../models/owner_models.dart';
import '../models/reception_models.dart';
import '../models/spa_models.dart';

/// State trung tâm của ứng dụng FE (Single Source of Truth cho cả 5 vai trò)
class SpaAppState extends ChangeNotifier {
  SpaAppState({SpaRepository? repository})
      : _repo = repository ?? InMemorySpaRepository() {
    // Khởi động mặc định vào màn Đăng nhập; hỗ trợ chuyển nhanh 5 vai trò trên Demo Toolbar
    _currentUser = null;
  }

  final SpaRepository _repo;
  AppAccount? _currentUser;
  int _sessionVersion = 0;

  AppAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  int get sessionVersion => _sessionVersion;
  DateTime get demoNow => _repo.demoNow;

  BranchModel? get currentBranch {
    final user = _currentUser;
    if (user == null || user.branchId == 'all') return null;
    for (final b in _repo.getBranches()) {
      if (b.id == user.branchId) return b;
    }
    return null;
  }

  String branchNameById(String branchId) {
    if (branchId == 'all') return 'Toàn bộ chi nhánh';
    for (final b in _repo.getBranches()) {
      if (b.id == branchId) return b.name;
    }
    return branchId;
  }

  // === Auth (TC01–TC06) ===
  String? login(String username, String password) {
    final acc = _repo.authenticate(username, password);
    if (acc == null) {
      return 'Tên đăng nhập hoặc mật khẩu không hợp lệ.';
    }
    if (acc.isLocked) {
      return 'Tài khoản hiện đang bị khóa. Vui lòng liên hệ Quản trị viên.';
    }
    _currentUser = acc;
    _sessionVersion++;
    notifyListeners();
    return null;
  }

  void switchDemoRole(UserRole role) {
    final match = _repo.getAccounts().firstWhere(
          (a) => a.role == role && !a.requiresPasswordChange,
          orElse: () => _repo.getAccounts().first,
        );
    _currentUser = match;
    _sessionVersion++;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    _sessionVersion++;
    notifyListeners();
  }

  void resetDemoData() {
    final prevRole = _currentUser?.role;
    _repo.resetAll();
    if (prevRole != null) {
      switchDemoRole(prevRole);
    } else {
      _sessionVersion++;
      notifyListeners();
    }
  }

  String? registerCustomer({
    required String fullName,
    required String username,
    required String phone,
    required String email,
    required String password,
  }) {
    try {
      final created = _repo.registerCustomer(
        fullName: fullName,
        username: username,
        phone: phone,
        email: email,
        password: password,
      );
      _currentUser = created;
      _sessionVersion++;
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    final user = _currentUser;
    if (user == null) return 'Chưa đăng nhập.';
    if (user.password != currentPassword) {
      return 'Mật khẩu hiện tại không chính xác.';
    }
    if (newPassword.length < 6) {
      return 'Mật khẩu mới phải có ít nhất 6 ký tự.';
    }
    if (newPassword == currentPassword) {
      return 'Mật khẩu mới không được trùng mật khẩu hiện tại.';
    }
    final updated = user.copyWith(
      password: newPassword,
      requiresPasswordChange: false,
    );
    _repo.updateAccount(updated);
    _currentUser = updated;
    notifyListeners();
    return null;
  }

  String? resetPasswordByUsername(String usernameOrPhone, String newPassword) {
    final q = usernameOrPhone.trim().toLowerCase();
    for (final acc in _repo.getAccounts()) {
      if (acc.username.toLowerCase() == q ||
          acc.phone.replaceAll(' ', '') == q ||
          acc.email.toLowerCase() == q) {
        if (acc.isLocked) {
          return 'Tài khoản đang bị khóa, không thể đặt lại mật khẩu.';
        }
        _repo.updateAccount(
          acc.copyWith(password: newPassword, requiresPasswordChange: false),
        );
        notifyListeners();
        return null;
      }
    }
    return 'Không tìm thấy tài khoản phù hợp trong hệ thống mô phỏng.';
  }

  /// Nhân viên chỉ sửa thông tin liên hệ được phép (QD23 / NT52)
  void updatePersonalContact({required String phone, required String email}) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(phone: phone.trim(), email: email.trim());
    _repo.updateAccount(updated);
    _currentUser = updated;
    notifyListeners();
  }

  void updateNotificationSettings({
    required bool schedule,
    required bool requests,
    required bool messages,
    required bool system,
  }) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      notifySchedule: schedule,
      notifyRequests: requests,
      notifyMessages: messages,
      notifySystem: system,
    );
    _repo.updateAccount(updated);
    _currentUser = updated;
    notifyListeners();
  }

  // === Dữ liệu theo phạm vi vai trò & chi nhánh ===
  List<BranchModel> get branches => _repo.getBranches();
  List<AppAccount> get allAccounts => _repo.getAccounts();

  List<AppAccount> get staffInCurrentScope {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo.getAccounts().where((a) {
      if (a.role == UserRole.customer || a.role == UserRole.owner) return false;
      if (user.role == UserRole.owner) return true;
      return a.branchId == user.branchId;
    }).toList();
  }

  List<AttendanceRecord> get myAttendanceRecords {
    final user = _currentUser;
    if (user == null) return const [];
    final list = _repo
        .getAttendanceRecords()
        .where((e) => e.staffId == user.id)
        .toList();
    list.sort((a, b) => b.scheduledStart.compareTo(a.scheduledStart));
    return list;
  }

  List<AttendanceRecord> myTodayShifts() {
    final now = demoNow;
    return myAttendanceRecords
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .toList()
      ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
  }

  List<AttendanceRecord> get branchAttendanceRecords {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getAttendanceRecords();
    return _repo
        .getAttendanceRecords()
        .where((e) => e.branchId == user.branchId)
        .toList();
  }

  void checkIn(String attendanceId) {
    _repo.checkInShift(attendanceId: attendanceId, checkInTime: demoNow);
    notifyListeners();
  }

  void checkOut(String attendanceId) {
    _repo.checkOutShift(attendanceId: attendanceId, checkOutTime: demoNow);
    notifyListeners();
  }

  void checkOutAndInNext({
    required String currentShiftId,
    required String nextShiftId,
  }) {
    _repo.checkOutShift(attendanceId: currentShiftId, checkOutTime: demoNow);
    _repo.checkInShift(attendanceId: nextShiftId, checkInTime: demoNow);
    notifyListeners();
  }

  List<StaffRequest> get myRequests {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo.getStaffRequests().where((r) => r.staffId == user.id).toList();
  }

  List<StaffRequest> get branchPendingRequests {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo
        .getStaffRequests()
        .where(
          (r) =>
              r.status == RequestStatus.pending &&
              (user.role == UserRole.owner || r.branchId == user.branchId),
        )
        .toList();
  }

  String? createStaffRequest({
    required StaffRequestType type,
    required DateTime targetDate,
    required String shiftLabel,
    required String reason,
    String? detailNote,
    String? attachmentName,
  }) {
    final user = _currentUser;
    if (user == null) return 'Chưa đăng nhập.';
    try {
      _repo.createStaffRequest(
        staff: user,
        type: type,
        targetDate: targetDate,
        shiftLabel: shiftLabel,
        reason: reason,
        detailNote: detailNote,
        attachmentName: attachmentName,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  bool isPastDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(demoNow.year, demoNow.month, demoNow.day);
    return d.isBefore(today);
  }

  List<PeerShiftSwapRequest> get myPeerShiftSwaps {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo
        .getPeerShiftSwaps()
        .where((s) => s.fromStaffId == user.id || s.toStaffId == user.id)
        .toList();
  }

  String? createPeerShiftSwap({
    required AppAccount toStaff,
    required DateTime targetDate,
    required String fromShiftLabel,
    required String toShiftLabel,
    required String reason,
  }) {
    final user = _currentUser;
    if (user == null) return 'Chưa đăng nhập.';
    try {
      _repo.createPeerShiftSwap(
        fromStaff: user,
        toStaff: toStaff,
        targetDate: targetDate,
        fromShiftLabel: fromShiftLabel,
        toShiftLabel: toShiftLabel,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  List<SalaryAdvanceRequest> get mySalaryAdvances {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo
        .getSalaryAdvances()
        .where((e) => e.staffId == user.id)
        .toList();
  }

  /// Mức lương tháng tham chiếu cho màn Ứng lương & Thống kê lương (dữ liệu mẫu nhất quán theo vai trò)
  int estimatedMonthlySalaryFor(String monthLabel) {
    final user = _currentUser;
    if (user == null) return 0;
    final baseRate = user.hourlyRate > 0 ? user.hourlyRate : 60000;
    // Quy đổi ~120–132 giờ/tháng + phụ cấp chuẩn vai trò
    switch (monthLabel) {
      case 'Tháng 12/2026':
        return (baseRate * 124) + 600000;
      case 'Tháng 11/2026':
        return (baseRate * 128) + 550000;
      case 'Tháng 10/2026':
        return (baseRate * 122) + 500000;
      case 'Tháng 09/2026':
        return (baseRate * 118) + 450000;
      case 'Tháng 08/2026':
        return (baseRate * 126) + 520000;
      case 'Tháng 07/2026':
        return (baseRate * 115) + 420000;
      default:
        return (baseRate * 120) + 500000;
    }
  }

  int advancedAmountForMonth(String monthLabel) {
    return mySalaryAdvances
        .where(
          (a) =>
              a.targetMonthLabel == monthLabel &&
              a.status != RequestStatus.rejected,
        )
        .fold<int>(0, (s, a) => s + a.amount);
  }

  String? submitSalaryAdvance({
    required int amount,
    required String reason,
    String paymentMethod = 'Chuyển khoản',
    DateTime? advanceDate,
    String targetMonthLabel = 'Tháng 12/2026',
    String? bankNote,
  }) {
    final user = _currentUser;
    if (user == null) return 'Chưa đăng nhập.';
    try {
      final monthlyCap = estimatedMonthlySalaryFor(targetMonthLabel);
      _repo.createSalaryAdvance(
        staff: user,
        amount: amount,
        reason: reason,
        paymentMethod: paymentMethod,
        advanceDate: advanceDate ?? demoNow,
        targetMonthLabel: targetMonthLabel,
        branchName: branchNameById(user.branchId),
        bankNote: bankNote,
        monthlySalaryCap: monthlyCap,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  List<ShiftPreferenceSubmission> get myShiftPreferences {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo
        .getShiftPreferences()
        .where((e) => e.staffId == user.id)
        .toList();
  }

  void submitShiftPreference({
    required String weekLabel,
    required List<String> selectedSlots,
  }) {
    final user = _currentUser;
    if (user == null) return;
    _repo.submitShiftPreference(
      staff: user,
      weekLabel: weekLabel,
      selectedSlots: selectedSlots,
    );
    notifyListeners();
  }

  List<AssignedTaskItem> get myAssignedTasks {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo.getAssignedTasks().where((t) {
      if (t.assignedStaffId != null) return t.assignedStaffId == user.id;
      return t.role == user.role && t.branchId == user.branchId;
    }).toList();
  }

  List<ChatConversation> get myConversations {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getConversations();
    return _repo
        .getConversations()
        .where((c) => c.branchId == user.branchId)
        .toList();
  }

  int get unreadMessageCount =>
      myConversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

  void sendMessage(String conversationId, String text) {
    final user = _currentUser;
    if (user == null || text.trim().isEmpty) return;
    _repo.sendChatMessage(
      conversationId: conversationId,
      sender: user,
      text: text,
    );
    notifyListeners();
  }

  ChatConversation openDirectChat(AppAccount peer) {
    final user = _currentUser!;
    final conv = _repo.startOrOpenDirectChat(current: user, peer: peer);
    notifyListeners();
    return conv;
  }

  void markConversationRead(String conversationId) {
    _repo.markConversationRead(conversationId);
    notifyListeners();
  }

  List<InternalContentItem> get internalContents => _repo.getInternalContents();
  List<RecruitmentItem> get recruitments => _repo.getRecruitments();
  List<ServiceCatalogItem> get services => _repo.getServices();

  void markInternalContentRead(String id) {
    _repo.markInternalContentRead(id);
    notifyListeners();
  }

  // === Dữ liệu tổng hợp cho KPI Trang chủ & Preview các vai trò ===
  List<BookingRecord> get scopedBookings {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner || user.role == UserRole.customer) {
      return _repo.getBookings();
    }
    if (user.role == UserRole.technician) {
      return _repo
          .getBookings()
          .where((b) => b.technicianId == user.id)
          .toList();
    }
    return _repo
        .getBookings()
        .where((b) => b.branchId == user.branchId)
        .toList();
  }

  List<BillRecord> get scopedBills {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getBills();
    return _repo.getBills().where((b) => b.branchId == user.branchId).toList();
  }

  List<InventoryItem> get scopedInventory {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getInventory();
    return _repo
        .getInventory()
        .where((i) => i.branchId == user.branchId)
        .toList();
  }

  List<ApprovalProposal> get proposals => _repo.getProposals();

  List<AuditLogEntry> get scopedAuditLogs {
    final user = _currentUser;
    if (user == null) return const [];
    final list = user.role == UserRole.owner
        ? _repo.getAuditLogs().toList()
        : _repo
            .getAuditLogs()
            .where((l) => l.branchId == user.branchId)
            .toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  // === Quản lý: Nhân sự & Ca làm + Lương & Chính sách ===
  List<ExtraShiftDefinition> get scopedExtraShifts {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getExtraShifts();
    return _repo
        .getExtraShifts()
        .where((e) => e.branchId == user.branchId)
        .toList();
  }

  List<PolicyConfigItem> policyConfigsByCategory(PolicyCategory category) =>
      _repo.getPolicyConfigs().where((c) => c.category == category).toList();

  List<PolicyProposalRecord> policyProposalsByCategory(
    PolicyCategory category,
  ) {
    final user = _currentUser;
    if (user == null) return const [];
    return _repo.getPolicyProposals().where((p) {
      final scopeOk =
          user.role == UserRole.owner || p.branchId == user.branchId;
      return scopeOk && p.category == category;
    }).toList();
  }

  List<OvertimeApprovalItem> get scopedOvertimeApprovals {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.owner) return _repo.getOvertimeApprovals();
    return _repo
        .getOvertimeApprovals()
        .where((o) => o.branchId == user.branchId)
        .toList();
  }

  List<StaffRequest> requestsForStaff(String staffId) =>
      _repo.getStaffRequests().where((r) => r.staffId == staffId).toList();

  List<AttendanceRecord> attendanceForStaff(String staffId) {
    final list = _repo
        .getAttendanceRecords()
        .where((a) => a.staffId == staffId)
        .toList();
    list.sort((a, b) => b.scheduledStart.compareTo(a.scheduledStart));
    return list;
  }

  String? updateStaffByManager(AppAccount updatedStaff) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.updateStaffByManager(manager: manager, updatedStaff: updatedStaff);
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? saveShiftRoster({
    required DateTime date,
    required ShiftType shiftType,
    required List<String> staffIds,
    bool publish = false,
  }) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.saveShiftRoster(
        manager: manager,
        date: date,
        shiftType: shiftType,
        staffIds: staffIds,
        publish: publish,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? publishDaySchedule(DateTime date) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.publishDaySchedule(manager: manager, date: date);
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? createExtraShift({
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
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.createExtraShift(
        manager: manager,
        date: date,
        startTime: startTime,
        endTime: endTime,
        roleLabel: roleLabel,
        requiredSkills: requiredSkills,
        targetCount: targetCount,
        reason: reason,
        staffIds: staffIds,
        relatedBookingCode: relatedBookingCode,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? updateExtraShift({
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
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.updateExtraShift(
        manager: manager,
        extraShiftId: extraShiftId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        roleLabel: roleLabel,
        requiredSkills: requiredSkills,
        targetCount: targetCount,
        reason: reason,
        staffIds: staffIds,
        relatedBookingCode: relatedBookingCode,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? deleteExtraShift(String extraShiftId) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.deleteExtraShift(manager: manager, extraShiftId: extraShiftId);
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? managerUpdateAttendance({
    required String attendanceId,
    DateTime? newCheckIn,
    DateTime? newCheckOut,
    required String reason,
  }) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.managerUpdateAttendance(
        manager: manager,
        attendanceId: attendanceId,
        newCheckIn: newCheckIn,
        newCheckOut: newCheckOut,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void submitPolicyProposal({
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
    final manager = _currentUser;
    if (manager == null) return;
    _repo.submitPolicyProposal(
      manager: manager,
      category: category,
      targetName: targetName,
      beforeValue: beforeValue,
      afterValue: afterValue,
      unitLabel: unitLabel,
      conditionLabel: conditionLabel,
      effectiveDateLabel: effectiveDateLabel,
      reason: reason,
      affectedSummary: affectedSummary,
      excludeNote: excludeNote,
    );
    notifyListeners();
  }

  String? decideOvertime({
    required String overtimeId,
    required bool approve,
    required int approvedMinutes,
    String? adjustReason,
  }) {
    final manager = _currentUser;
    if (manager == null) return 'Chưa đăng nhập.';
    try {
      _repo.decideOvertime(
        manager: manager,
        overtimeId: overtimeId,
        approve: approve,
        approvedMinutes: approvedMinutes,
        adjustReason: adjustReason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  // === ĐỢT 2B: Công việc, Cần xử lý, Phục vụ, Kho & Kiểm kê, Báo cáo & Nhật ký ===
  List<WorkTemplate> get scopedWorkTemplates {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getWorkTemplates()
        .where((t) => u.role == UserRole.owner || t.branchId == u.branchId)
        .toList();
  }

  List<WorkTemplateLog> get workTemplateLogs => _repo.getWorkTemplateLogs();

  List<AutoAssignSchedule> get scopedAutoAssignSchedules {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getAutoAssignSchedules()
        .where((s) => u.role == UserRole.owner || s.branchId == u.branchId)
        .toList();
  }

  List<TaskExecutionResult> get scopedTaskExecutions {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getTaskExecutionResults()
        .where((r) => u.role == UserRole.owner || r.branchId == u.branchId)
        .toList();
  }

  List<StaffRequest> get scopedAllStaffRequests {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getStaffRequests()
        .where((r) => u.role == UserRole.owner || r.branchId == u.branchId)
        .toList();
  }

  List<EscalatedBookingException> get scopedEscalatedExceptions {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getEscalatedExceptions()
        .where((e) => u.role == UserRole.owner || e.branchId == u.branchId)
        .toList();
  }

  List<RoomBedResource> get scopedRoomBeds {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getRoomBeds()
        .where((r) => u.role == UserRole.owner || r.branchId == u.branchId)
        .toList();
  }

  List<PurchaseOrderRecord> get scopedPurchaseOrders {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getPurchaseOrders()
        .where((p) => u.role == UserRole.owner || p.branchId == u.branchId)
        .toList();
  }

  List<GoodsReceiptRecord> get scopedGoodsReceipts {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getGoodsReceipts()
        .where((g) => u.role == UserRole.owner || g.branchId == u.branchId)
        .toList();
  }

  List<StockCheckRecord> get scopedStockChecks {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getStockChecks()
        .where((s) => u.role == UserRole.owner || s.branchId == u.branchId)
        .toList();
  }

  List<ShiftReconciliationRecord> get scopedReconciliations {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getShiftReconciliations()
        .where((r) => u.role == UserRole.owner || r.branchId == u.branchId)
        .toList();
  }

  bool isAuditLogRead(String logId) =>
      _repo.getReadAuditLogIds().contains(logId);

  int get unreadAuditLogCount =>
      scopedAuditLogs.where((l) => !isAuditLogRead(l.id)).length;

  void saveWorkTemplate({
    WorkTemplate? existing,
    required String name,
    required String instructions,
    required int requiredPhotos,
    required List<String> roles,
    required int deadlineBeforeShiftEndMinutes,
    required bool requiresManagerApproval,
    List<String> samplePhotoLabels = const [],
  }) {
    final m = _currentUser;
    if (m == null) return;
    _repo.saveWorkTemplate(
      manager: m,
      existing: existing,
      name: name,
      instructions: instructions,
      requiredPhotos: requiredPhotos,
      roles: roles,
      deadlineBeforeShiftEndMinutes: deadlineBeforeShiftEndMinutes,
      requiresManagerApproval: requiresManagerApproval,
      samplePhotoLabels: samplePhotoLabels,
    );
    notifyListeners();
  }

  void toggleWorkTemplateStatus(String templateId) {
    final m = _currentUser;
    if (m == null) return;
    _repo.toggleWorkTemplateStatus(manager: m, templateId: templateId);
    notifyListeners();
  }

  void createAutoAssignSchedule({
    required WorkTemplate template,
    required String rolesLabel,
    required int assigneeCount,
    required String frequencyLabel,
  }) {
    final m = _currentUser;
    if (m == null) return;
    _repo.createAutoAssignSchedule(
      manager: m,
      template: template,
      rolesLabel: rolesLabel,
      assigneeCount: assigneeCount,
      frequencyLabel: frequencyLabel,
    );
    notifyListeners();
  }

  void toggleAutoAssignSchedule(String scheduleId) {
    _repo.toggleAutoAssignSchedule(scheduleId: scheduleId);
    notifyListeners();
  }

  void reviewTaskExecution({
    required String resultId,
    required bool approve,
    String? redoReason,
  }) {
    final m = _currentUser;
    if (m == null) return;
    _repo.reviewTaskExecution(
      manager: m,
      resultId: resultId,
      approve: approve,
      redoReason: redoReason,
    );
    notifyListeners();
  }

  String? decideStaffRequest({
    required String requestId,
    required bool approve,
    String? rejectReason,
  }) {
    final m = _currentUser;
    if (m == null) return 'Chưa đăng nhập.';
    try {
      _repo.decideStaffRequest(
        manager: m,
        requestId: requestId,
        approve: approve,
        rejectReason: rejectReason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void resolveEscalatedException({
    required String exceptionId,
    required String resolutionNote,
  }) {
    final m = _currentUser;
    if (m == null) return;
    _repo.resolveEscalatedException(
      manager: m,
      exceptionId: exceptionId,
      resolutionNote: resolutionNote,
    );
    notifyListeners();
  }

  String? reassignBookingDispatch({
    required String bookingId,
    required String newRoomBed,
    required String newTechnicianId,
    required String reason,
  }) {
    final m = _currentUser;
    if (m == null) return 'Chưa đăng nhập.';
    try {
      _repo.reassignBookingDispatch(
        manager: m,
        bookingId: bookingId,
        newRoomBed: newRoomBed,
        newTechnicianId: newTechnicianId,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? submitPurchaseOrder({
    required List<PurchaseOrderLine> lines,
    required String reason,
  }) {
    final m = _currentUser;
    if (m == null) return 'Chưa đăng nhập.';
    try {
      _repo.submitPurchaseOrder(manager: m, lines: lines, reason: reason);
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? recordGoodsReceipt({
    required String linkedPurchaseCode,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  }) {
    final m = _currentUser;
    if (m == null) return 'Chưa đăng nhập.';
    try {
      _repo.recordGoodsReceipt(
        manager: m,
        linkedPurchaseCode: linkedPurchaseCode,
        receivedQtyByInventoryId: receivedQtyByInventoryId,
        voucherNote: voucherNote,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  StockCheckRecord confirmStockCheck({
    required String shiftLabel,
    required List<StockCheckLine> lines,
    required String reason,
  }) {
    final m = _currentUser!;
    final rec = _repo.confirmStockCheck(
      manager: m,
      shiftLabel: shiftLabel,
      lines: lines,
      reason: reason,
    );
    notifyListeners();
    return rec;
  }

  void markAuditLogRead(String logId) {
    _repo.markAuditLogRead(logId);
    notifyListeners();
  }

  void verifyDeletedBillByManager(String billCode) {
    final m = _currentUser;
    if (m == null) return;
    _repo.verifyDeletedBillByManager(manager: m, billCode: billCode);
    notifyListeners();
  }

  // === ĐỢT 3: KTV & LỄ TÂN ===
  List<RescheduleRequestRecord> get scopedRescheduleRequests {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getRescheduleRequests()
        .where((r) => u.role == UserRole.owner || r.branchId == u.branchId)
        .toList();
  }

  List<ShiftExpenseItem> get scopedShiftExpenses {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getShiftExpenses()
        .where((e) => u.role == UserRole.owner || e.branchId == u.branchId)
        .toList();
  }

  List<ShiftDepositEvent> get scopedShiftDepositEvents {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getShiftDepositEvents()
        .where((e) => u.role == UserRole.owner || e.branchId == u.branchId)
        .toList();
  }

  List<ShiftClosingSnapshot> get scopedShiftClosings {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getShiftClosingSnapshots()
        .where((s) => u.role == UserRole.owner || s.branchId == u.branchId)
        .toList();
  }

  List<AppAccount> get branchTechnicians => staffInCurrentScope
      .where((a) => a.role == UserRole.technician && !a.isLocked)
      .toList();

  AppAccount? get branchReceptionist {
    for (final a in staffInCurrentScope) {
      if (a.role == UserRole.receptionist && !a.isLocked) return a;
    }
    return null;
  }

  String? createCounterBooking({
    required ServiceCatalogItem service,
    required String customerName,
    required String customerPhone,
    required int guestCount,
    required List<DateTime> sessionStartTimes,
    required String roomBed,
    required AppAccount technician,
    String? serviceNote,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.createCounterBooking(
        receptionist: u,
        service: service,
        customerName: customerName,
        customerPhone: customerPhone,
        guestCount: guestCount,
        sessionStartTimes: sessionStartTimes,
        roomBed: roomBed,
        technician: technician,
        serviceNote: serviceNote,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  BillRecord? markBookingCustomerArrived(String bookingId) {
    final u = _currentUser;
    if (u == null) return null;
    final bill = _repo.markBookingCustomerArrived(
      receptionist: u,
      bookingId: bookingId,
    );
    notifyListeners();
    return bill;
  }

  String? startBookingService(String bookingId) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.startBookingService(receptionist: u, bookingId: bookingId);
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void toggleComboComponentCompleted(String bookingId, int componentIndex) {
    final u = _currentUser;
    if (u == null) return;
    _repo.toggleComboComponentCompleted(
      receptionist: u,
      bookingId: bookingId,
      componentIndex: componentIndex,
    );
    notifyListeners();
  }

  void completeBookingService(String bookingId) {
    final u = _currentUser;
    if (u == null) return;
    _repo.completeBookingService(receptionist: u, bookingId: bookingId);
    notifyListeners();
  }

  String? rescheduleBookingByPhone({
    required String bookingId,
    required DateTime newStartTime,
    required String newRoomBed,
    required AppAccount newTechnician,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.rescheduleBookingByPhone(
        receptionist: u,
        bookingId: bookingId,
        newStartTime: newStartTime,
        newRoomBed: newRoomBed,
        newTechnician: newTechnician,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? cancelBooking({
    required String bookingId,
    required String cancelType,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.cancelBooking(
        receptionist: u,
        bookingId: bookingId,
        cancelType: cancelType,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? decideRescheduleRequest({
    required String requestId,
    required bool approve,
    String? rejectReason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.decideRescheduleRequest(
        receptionist: u,
        requestId: requestId,
        approve: approve,
        rejectReason: rejectReason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? escalateBookingExceptionToManager({
    required String bookingId,
    required String exceptionType,
    required String requestedSlotLabel,
    required String checkedResourcesSummary,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.escalateBookingExceptionToManager(
        receptionist: u,
        bookingId: bookingId,
        exceptionType: exceptionType,
        requestedSlotLabel: requestedSlotLabel,
        checkedResourcesSummary: checkedResourcesSummary,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? collectBillPayment({
    required String billId,
    required String paymentMethod,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.collectBillPayment(
        receptionist: u,
        billId: billId,
        paymentMethod: paymentMethod,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? deleteBillByReceptionist({
    required String billId,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.deleteBillByReceptionist(
        receptionist: u,
        billId: billId,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  String? addShiftExpense({
    required String title,
    required int amount,
    required String voucherNote,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.addShiftExpense(
        receptionist: u,
        title: title,
        amount: amount,
        voucherNote: voucherNote,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  ShiftClosingSnapshot? confirmShiftClosing({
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
    final u = _currentUser;
    if (u == null) return null;
    final snap = _repo.confirmShiftClosing(
      receptionist: u,
      shiftName: shiftName,
      openingCash: openingCash,
      countedCash: countedCash,
      cashServiceCollected: cashServiceCollected,
      cashDepositRefunded: cashDepositRefunded,
      cashExpenses: cashExpenses,
      bankTransferCollected: bankTransferCollected,
      grossCompletedValue: grossCompletedValue,
      totalDiscount: totalDiscount,
      netCompletedValue: netCompletedValue,
      handedOverCount: handedOverCount,
      handedOverAmount: handedOverAmount,
      deletedBillCount: deletedBillCount,
      note: note,
    );
    notifyListeners();
    return snap;
  }

  // === ĐỢT 4: CHỦ SPA (OWNER — CS01–CS06) ===
  List<OwnerRevenueAllocationLine> get ownerRevenueLines =>
      _repo.getOwnerRevenueLines();

  List<OwnerDecisionHistoryItem> get ownerDecisionHistory =>
      _repo.getOwnerDecisionHistory();

  List<CustomerProfileRecord> get customers => _repo.getCustomers();

  List<OwnerServiceMeta> get ownerServiceMetas => _repo.getOwnerServiceMetas();

  List<OwnerChangeHistoryLog> ownerChangeLogsByDomain(String domain) => _repo
      .getOwnerChangeLogs()
      .where((l) => l.domain == domain)
      .toList();

  TaxBusinessProfile get taxBusinessProfile => _repo.getTaxBusinessProfile();

  (OwnerDecisionHistoryItem?, String?) decideApprovalProposalByOwner({
    required String proposalId,
    required bool approve,
    String? noteOrRejectReason,
  }) {
    final u = _currentUser;
    if (u == null) return (null, 'Chưa đăng nhập.');
    try {
      final hist = _repo.decideApprovalProposalByOwner(
        owner: u,
        proposalId: proposalId,
        approve: approve,
        noteOrRejectReason: noteOrRejectReason,
      );
      notifyListeners();
      return (hist, null);
    } on StateError catch (e) {
      return (null, e.message);
    }
  }

  OwnerDecisionHistoryItem? verifyDeletedBillByOwner(String billCode) {
    final u = _currentUser;
    if (u == null) return null;
    final hist = _repo.verifyDeletedBillByOwner(owner: u, billCode: billCode);
    notifyListeners();
    return hist;
  }

  (GoodsReceiptRecord?, String?) ownerCreateDirectGoodsReceipt({
    required String branchId,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  }) {
    final u = _currentUser;
    if (u == null) return (null, 'Chưa đăng nhập.');
    try {
      final rec = _repo.ownerCreateDirectGoodsReceipt(
        owner: u,
        branchId: branchId,
        receivedQtyByInventoryId: receivedQtyByInventoryId,
        voucherNote: voucherNote,
      );
      notifyListeners();
      return (rec, null);
    } on StateError catch (e) {
      return (null, e.message);
    }
  }

  String? ownerCreateBranch({
    required String name,
    required String address,
    required String phone,
    required String openHours,
    required int washBeds,
    required int massageBeds,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.ownerCreateBranch(
        owner: u,
        name: name,
        address: address,
        phone: phone,
        openHours: openHours,
        washBeds: washBeds,
        massageBeds: massageBeds,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void ownerToggleBranchActive(String branchId) {
    final u = _currentUser;
    if (u == null) return;
    _repo.ownerToggleBranchActive(owner: u, branchId: branchId);
    notifyListeners();
  }

  String? ownerCreateService({
    required String name,
    required String category,
    required int price,
    required int durationMinutes,
    required List<String> branchIds,
    required String bedTypeLabel,
    required String requiredSkill,
    required int maxGuests,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.ownerCreateService(
        owner: u,
        name: name,
        category: category,
        price: price,
        durationMinutes: durationMinutes,
        branchIds: branchIds,
        bedTypeLabel: bedTypeLabel,
        requiredSkill: requiredSkill,
        maxGuests: maxGuests,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void ownerToggleServiceActive(String serviceId) {
    final u = _currentUser;
    if (u == null) return;
    _repo.ownerToggleServiceActive(owner: u, serviceId: serviceId);
    notifyListeners();
  }

  String? ownerUpdateStaffProfile({
    required AppAccount updatedStaff,
    required String effectiveDateLabel,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.ownerUpdateStaffProfile(
        owner: u,
        updatedStaff: updatedStaff,
        effectiveDateLabel: effectiveDateLabel,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  void ownerUpdateTaxProfile(TaxBusinessProfile updatedProfile) {
    final u = _currentUser;
    if (u == null) return;
    _repo.ownerUpdateTaxProfile(owner: u, updatedProfile: updatedProfile);
    notifyListeners();
  }

  // === ĐỢT 5: KHÁCH HÀNG (KH01–KH04) ===
  List<CustomerRefundRecord> get myCustomerRefunds {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getCustomerRefunds()
        .where((r) => u.role == UserRole.owner || r.customerName == u.fullName)
        .toList();
  }

  List<BookingRecord> get myCustomerBookings {
    final u = _currentUser;
    if (u == null) return const [];
    return _repo
        .getBookings()
        .where((b) => b.customerName == u.fullName)
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  List<RoomBedResource> roomBedsForBranch(String branchId) =>
      _repo.getRoomBeds().where((r) => r.branchId == branchId).toList();

  List<AppAccount> techniciansForBranch(String branchId) => _repo
      .getAccounts()
      .where(
        (a) =>
            a.role == UserRole.technician &&
            !a.isLocked &&
            a.branchId == branchId,
      )
      .toList();

  List<BookingRecord> bookingsForBranch(String branchId) =>
      _repo.getBookings().where((b) => b.branchId == branchId).toList();

  (List<BookingRecord>, String?) createOnlineBookingWithDeposit({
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
    final u = _currentUser;
    if (u == null) return (const [], 'Chưa đăng nhập.');
    try {
      final created = _repo.createOnlineBookingWithDeposit(
        customer: u,
        branchId: branchId,
        service: service,
        guestCount: guestCount,
        sessionStartTimes: sessionStartTimes,
        roomBed: roomBed,
        technician: technician,
        netTotalPrice: netTotalPrice,
        depositPaid: depositPaid,
        serviceNote: serviceNote,
      );
      notifyListeners();
      return (created, null);
    } on StateError catch (e) {
      return (const [], e.message);
    }
  }

  String? submitCustomerRescheduleRequest({
    required String bookingId,
    required DateTime requestedStartTime,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return 'Chưa đăng nhập.';
    try {
      _repo.submitCustomerRescheduleRequest(
        customer: u,
        bookingId: bookingId,
        requestedStartTime: requestedStartTime,
        reason: reason,
      );
      notifyListeners();
      return null;
    } on StateError catch (e) {
      return e.message;
    }
  }

  (CustomerRefundRecord?, String?) cancelBookingByCustomer({
    required String bookingId,
    required String reason,
  }) {
    final u = _currentUser;
    if (u == null) return (null, 'Chưa đăng nhập.');
    try {
      final (_, refund) = _repo.cancelBookingByCustomer(
        customer: u,
        bookingId: bookingId,
        reason: reason,
      );
      notifyListeners();
      return (refund, null);
    } on StateError catch (e) {
      return (null, e.message);
    }
  }
}

class SpaAppScope extends InheritedNotifier<SpaAppState> {
  const SpaAppScope({
    super.key,
    required SpaAppState state,
    required super.child,
  }) : super(notifier: state);

  static SpaAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SpaAppScope>();
    assert(scope != null, 'SpaAppScope not found in widget tree');
    return scope!.notifier!;
  }
}
