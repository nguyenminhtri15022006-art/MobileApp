import '../models/customer_models.dart';
import '../models/manager_hr_policy_models.dart';
import '../models/manager_ops_models.dart';
import '../models/owner_models.dart';
import '../models/reception_models.dart';
import '../models/spa_models.dart';

/// Interface trừu tượng của tầng dữ liệu (sẵn sàng thay InMemory bằng API Backend sau này)
abstract class SpaRepository {
  DateTime get demoNow;
  List<BranchModel> getBranches();
  List<AppAccount> getAccounts();
  List<AttendanceRecord> getAttendanceRecords();
  List<StaffRequest> getStaffRequests();
  List<PeerShiftSwapRequest> getPeerShiftSwaps();
  List<SalaryAdvanceRequest> getSalaryAdvances();
  List<ShiftPreferenceSubmission> getShiftPreferences();
  List<AssignedTaskItem> getAssignedTasks();
  List<ChatConversation> getConversations();
  List<InternalContentItem> getInternalContents();
  List<RecruitmentItem> getRecruitments();
  List<ServiceCatalogItem> getServices();
  List<BookingRecord> getBookings();
  List<BillRecord> getBills();
  List<InventoryItem> getInventory();
  List<ApprovalProposal> getProposals();
  List<AuditLogEntry> getAuditLogs();

  void resetAll();

  AppAccount? authenticate(String username, String password);
  AppAccount registerCustomer({
    required String fullName,
    required String username,
    required String phone,
    required String email,
    required String password,
  });
  void updateAccount(AppAccount updated);

  AttendanceRecord checkInShift({
    required String attendanceId,
    required DateTime checkInTime,
  });
  AttendanceRecord checkOutShift({
    required String attendanceId,
    required DateTime checkOutTime,
  });

  StaffRequest createStaffRequest({
    required AppAccount staff,
    required StaffRequestType type,
    required DateTime targetDate,
    required String shiftLabel,
    required String reason,
    String? detailNote,
    String? attachmentName,
  });

  PeerShiftSwapRequest createPeerShiftSwap({
    required AppAccount fromStaff,
    required AppAccount toStaff,
    required DateTime targetDate,
    required String fromShiftLabel,
    required String toShiftLabel,
    required String reason,
  });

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
  });

  ShiftPreferenceSubmission submitShiftPreference({
    required AppAccount staff,
    required String weekLabel,
    required List<String> selectedSlots,
  });

  void sendChatMessage({
    required String conversationId,
    required AppAccount sender,
    required String text,
  });

  ChatConversation startOrOpenDirectChat({
    required AppAccount current,
    required AppAccount peer,
  });

  void markConversationRead(String conversationId);
  void markInternalContentRead(String contentId);

  // === Quản lý: Nhân sự & Ca làm + Lương & Chính sách ===
  List<ExtraShiftDefinition> getExtraShifts();
  List<PolicyConfigItem> getPolicyConfigs();
  List<PolicyProposalRecord> getPolicyProposals();
  List<OvertimeApprovalItem> getOvertimeApprovals();

  void updateStaffByManager({
    required AppAccount manager,
    required AppAccount updatedStaff,
  });

  void saveShiftRoster({
    required AppAccount manager,
    required DateTime date,
    required ShiftType shiftType,
    required List<String> staffIds,
    required bool publish,
  });

  void publishDaySchedule({
    required AppAccount manager,
    required DateTime date,
  });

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
  });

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
  });

  void deleteExtraShift({
    required AppAccount manager,
    required String extraShiftId,
  });

  AttendanceRecord managerUpdateAttendance({
    required AppAccount manager,
    required String attendanceId,
    DateTime? newCheckIn,
    DateTime? newCheckOut,
    required String reason,
  });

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
  });

  OvertimeApprovalItem decideOvertime({
    required AppAccount manager,
    required String overtimeId,
    required bool approve,
    required int approvedMinutes,
    String? adjustReason,
  });

  // === Đợt 2B: Công việc, Cần xử lý, Phục vụ, Kho & Kiểm kê, Báo cáo & Nhật ký ===
  List<WorkTemplate> getWorkTemplates();
  List<WorkTemplateLog> getWorkTemplateLogs();
  List<AutoAssignSchedule> getAutoAssignSchedules();
  List<TaskExecutionResult> getTaskExecutionResults();
  List<EscalatedBookingException> getEscalatedExceptions();
  List<RoomBedResource> getRoomBeds();
  List<PurchaseOrderRecord> getPurchaseOrders();
  List<GoodsReceiptRecord> getGoodsReceipts();
  List<StockCheckRecord> getStockChecks();
  List<ShiftReconciliationRecord> getShiftReconciliations();
  Set<String> getReadAuditLogIds();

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
  });

  void toggleWorkTemplateStatus({
    required AppAccount manager,
    required String templateId,
  });

  AutoAssignSchedule createAutoAssignSchedule({
    required AppAccount manager,
    required WorkTemplate template,
    required String rolesLabel,
    required int assigneeCount,
    required String frequencyLabel,
  });

  void toggleAutoAssignSchedule({required String scheduleId});

  void reviewTaskExecution({
    required AppAccount manager,
    required String resultId,
    required bool approve,
    String? redoReason,
  });

  StaffRequest decideStaffRequest({
    required AppAccount manager,
    required String requestId,
    required bool approve,
    String? rejectReason,
  });

  void resolveEscalatedException({
    required AppAccount manager,
    required String exceptionId,
    required String resolutionNote,
  });

  void reassignBookingDispatch({
    required AppAccount manager,
    required String bookingId,
    required String newRoomBed,
    required String newTechnicianId,
    required String reason,
  });

  PurchaseOrderRecord submitPurchaseOrder({
    required AppAccount manager,
    required List<PurchaseOrderLine> lines,
    required String reason,
  });

  GoodsReceiptRecord recordGoodsReceipt({
    required AppAccount manager,
    required String linkedPurchaseCode,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  });

  StockCheckRecord confirmStockCheck({
    required AppAccount manager,
    required String shiftLabel,
    required List<StockCheckLine> lines,
    required String reason,
  });

  void markAuditLogRead(String logId);

  void verifyDeletedBillByManager({
    required AppAccount manager,
    required String billCode,
  });

  // === ĐỢT 3: KTV & LỄ TÂN (KTV01–KTV03, LT01–LT08) ===
  List<RescheduleRequestRecord> getRescheduleRequests();
  List<ShiftExpenseItem> getShiftExpenses();
  List<ShiftDepositEvent> getShiftDepositEvents();
  List<ShiftClosingSnapshot> getShiftClosingSnapshots();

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
  });

  BillRecord markBookingCustomerArrived({
    required AppAccount receptionist,
    required String bookingId,
  });

  BookingRecord startBookingService({
    required AppAccount receptionist,
    required String bookingId,
  });

  BookingRecord toggleComboComponentCompleted({
    required AppAccount receptionist,
    required String bookingId,
    required int componentIndex,
  });

  BookingRecord completeBookingService({
    required AppAccount receptionist,
    required String bookingId,
  });

  BookingRecord rescheduleBookingByPhone({
    required AppAccount receptionist,
    required String bookingId,
    required DateTime newStartTime,
    required String newRoomBed,
    required AppAccount newTechnician,
    required String reason,
  });

  BookingRecord cancelBooking({
    required AppAccount receptionist,
    required String bookingId,
    required String cancelType, // 'customer' | 'no_show' | 'spa'
    required String reason,
  });

  RescheduleRequestRecord decideRescheduleRequest({
    required AppAccount receptionist,
    required String requestId,
    required bool approve,
    String? rejectReason,
  });

  EscalatedBookingException escalateBookingExceptionToManager({
    required AppAccount receptionist,
    required String bookingId,
    required String exceptionType,
    required String requestedSlotLabel,
    required String checkedResourcesSummary,
    required String reason,
  });

  BillRecord collectBillPayment({
    required AppAccount receptionist,
    required String billId,
    required String paymentMethod, // 'Tiền mặt' | 'Chuyển khoản'
  });

  BillRecord deleteBillByReceptionist({
    required AppAccount receptionist,
    required String billId,
    required String reason,
  });

  ShiftExpenseItem addShiftExpense({
    required AppAccount receptionist,
    required String title,
    required int amount,
    required String voucherNote,
  });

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
  });

  // === ĐỢT 4: CHỦ SPA (OWNER — CS01–CS06) ===
  List<OwnerRevenueAllocationLine> getOwnerRevenueLines();
  List<OwnerDecisionHistoryItem> getOwnerDecisionHistory();
  List<CustomerProfileRecord> getCustomers();
  List<OwnerServiceMeta> getOwnerServiceMetas();
  List<OwnerChangeHistoryLog> getOwnerChangeLogs();
  TaxBusinessProfile getTaxBusinessProfile();

  OwnerDecisionHistoryItem decideApprovalProposalByOwner({
    required AppAccount owner,
    required String proposalId,
    required bool approve,
    String? noteOrRejectReason,
  });

  OwnerDecisionHistoryItem verifyDeletedBillByOwner({
    required AppAccount owner,
    required String billCode,
  });

  GoodsReceiptRecord ownerCreateDirectGoodsReceipt({
    required AppAccount owner,
    required String branchId,
    required Map<String, int> receivedQtyByInventoryId,
    required String voucherNote,
  });

  BranchModel ownerCreateBranch({
    required AppAccount owner,
    required String name,
    required String address,
    required String phone,
    required String openHours,
    required int washBeds,
    required int massageBeds,
  });

  void ownerToggleBranchActive({
    required AppAccount owner,
    required String branchId,
  });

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
  });

  void ownerToggleServiceActive({
    required AppAccount owner,
    required String serviceId,
  });

  void ownerUpdateStaffProfile({
    required AppAccount owner,
    required AppAccount updatedStaff,
    required String effectiveDateLabel,
    required String reason,
  });

  void ownerUpdateTaxProfile({
    required AppAccount owner,
    required TaxBusinessProfile updatedProfile,
  });

  // === ĐỢT 5: KHÁCH HÀNG (KH01–KH04) ===
  List<CustomerRefundRecord> getCustomerRefunds();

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
  });

  RescheduleRequestRecord submitCustomerRescheduleRequest({
    required AppAccount customer,
    required String bookingId,
    required DateTime requestedStartTime,
    required String reason,
  });

  (BookingRecord, CustomerRefundRecord?) cancelBookingByCustomer({
    required AppAccount customer,
    required String bookingId,
    required String reason,
  });
}
