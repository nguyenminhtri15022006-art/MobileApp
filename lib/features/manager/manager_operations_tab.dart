import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/manager_hr_policy_models.dart';
import '../../models/manager_ops_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'hr_shifts/branch_attendance_screen.dart';
import 'hr_shifts/shift_scheduling_screen.dart';
import 'hr_shifts/staff_directory_screen.dart';
import 'ops/inventory_management_screen.dart';
import 'ops/manager_branch_info_screen.dart';
import 'ops/pending_approvals_screen.dart';
import 'ops/service_dispatch_screen.dart';
import 'ops/stock_check_screen.dart';
import 'ops/work_management_screen.dart';
import 'reports/hr_attendance_report_screen.dart';
import 'reports/operation_audit_log_screen.dart';
import 'reports/service_performance_screen.dart';
import 'reports/shift_reconciliation_screen.dart';
import 'salary_policy/overtime_management_screen.dart';
import 'salary_policy/policy_config_screen.dart';

/// QL01 – Màn hình Trung tâm Điều hành Quản lý (theo dieuhanh.png)
/// Khóa phạm vi 1 chi nhánh được phân quyền (QD19/DH01), hệ màu vàng–kem.
class ManagerOperationsTab extends StatelessWidget {
  const ManagerOperationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final branchName = state.branchNameById(user.branchId);
    final pendingReqCount = state.branchPendingRequests.length;
    final openExceptionsCount =
        state.scopedEscalatedExceptions.where((e) => !e.isResolved).length;
    final dispatchCount =
        state.scopedBookings.where((b) => b.needsDispatch).length;
    final pendingOtCount = state.scopedOvertimeApprovals
        .where((o) => o.status == RequestStatus.pending)
        .length;
    final pendingTaskReviewCount = state.scopedTaskExecutions
        .where((t) => t.status == TaskExecStatus.pendingReview)
        .length;
    final lowStockCount =
        state.scopedInventory.where((i) => i.isBelowThreshold).length;
    final varianceReconCount = state.scopedReconciliations
        .where((r) => r.status == ReconciliationStatus.variance)
        .length;
    final unreadLogCount = state.unreadAuditLogCount;

    final totalTodayItems = pendingReqCount +
        openExceptionsCount +
        dispatchCount +
        pendingOtCount;

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SpaSpacing.pagePadding,
            10,
            SpaSpacing.pagePadding,
            24,
          ),
          children: [
            // Header thương hiệu + vai trò + chi nhánh khóa cố định
            Row(
              children: [
                const SpaBrandLogo(compact: true),
                Container(
                  height: 26,
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: SpaColors.goldPrimary.withValues(alpha: 0.45),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Điều hành',
                        style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                      ),
                      Text(
                        'Quản lý vận hành · $branchName',
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.goldDeep,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SpaStatusBadge(
                  label: branchName,
                  tone: SpaBadgeTone.active,
                  icon: Icons.location_on_outlined,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Banner nhắc việc hôm nay
            SpaCard(
              color: SpaColors.surfaceWarm,
              borderColor: SpaColors.goldPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const StaffRequestApprovalScreen(),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: SpaColors.goldButtonGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: SpaColors.textOnGold,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hôm nay • $totalTodayItems việc cần xử lý',
                          style: SpaTypography.cardTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Chỉ tổng hợp dữ liệu tại $branchName',
                          style: SpaTypography.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: SpaColors.goldDeep,
                    size: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 1. NHÂN SỰ & CA LÀM (QL02–QL05)
            _OpsSection(
              title: 'Nhân sự & ca làm',
              items: [
                _OpsMenuItem(
                  icon: Icons.people_outline_rounded,
                  title: 'Danh sách nhân viên',
                  subtitle:
                      '${state.staffInCurrentScope.length} nhân sự thuộc $branchName',
                  onTap: () => _push(context, const StaffDirectoryScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.calendar_month_outlined,
                  title: 'Xếp ca',
                  subtitle: 'Ca 1 (08:30–14:00), Ca 2 (13:30–19:00), Ca phát sinh',
                  onTap: () => _push(context, const ShiftSchedulingScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.fact_check_outlined,
                  title: 'Bảng công toàn spa',
                  subtitle: 'Theo dõi realtime ca đang chạy & sửa công có lý do',
                  onTap: () => _push(context, const BranchAttendanceScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2. CÔNG VIỆC (QL14)
            _OpsSection(
              title: 'Công việc',
              items: [
                _OpsMenuItem(
                  icon: Icons.checklist_rounded,
                  title: 'Danh sách công việc',
                  subtitle:
                      '${state.scopedWorkTemplates.length} mẫu công việc · ảnh bằng chứng & lịch sử',
                  onTap: () => _push(context, const WorkTemplatesScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.auto_mode_rounded,
                  title: 'Giao việc tự động',
                  subtitle: 'Lịch giao mỗi ca & duyệt ảnh kết quả thực hiện',
                  badgeCount: pendingTaskReviewCount,
                  onTap: () => _push(context, const AutoAssignScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 3. CẦN XỬ LÝ (QL06–QL07)
            _OpsSection(
              title: 'Cần xử lý',
              items: [
                _OpsMenuItem(
                  icon: Icons.approval_outlined,
                  title: 'Duyệt yêu cầu nhân viên',
                  subtitle: 'Xin nghỉ, đổi ca, bổ sung chấm công (kèm lý do)',
                  badgeCount: pendingReqCount,
                  onTap: () =>
                      _push(context, const StaffRequestApprovalScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.swap_horiz_rounded,
                  title: 'Yêu cầu đổi lịch của khách',
                  subtitle: 'Ngoại lệ lịch vượt quyền do Lễ tân chuyển lên',
                  badgeCount: openExceptionsCount,
                  onTap: () =>
                      _push(context, const EscalatedExceptionsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. CHI NHÁNH (QL13 – chỉ xem 1 chi nhánh)
            _OpsSection(
              title: 'Chi nhánh',
              items: [
                _OpsMenuItem(
                  icon: Icons.storefront_outlined,
                  title: 'Thông tin chi nhánh',
                  subtitle: '$branchName · chỉ xem, khóa phạm vi quản lý',
                  onTap: () => _push(context, const ManagerBranchInfoScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 5. PHỤC VỤ (QL08)
            _OpsSection(
              title: 'Phục vụ',
              items: [
                _OpsMenuItem(
                  icon: Icons.hub_outlined,
                  title: 'Lượt cần điều phối',
                  subtitle: 'Đổi phòng/giường & KTV cho lượt vướng tài nguyên',
                  badgeCount: dispatchCount,
                  onTap: () => _push(context, const ServiceDispatchScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.meeting_room_outlined,
                  title: 'Tình trạng phòng / giường',
                  subtitle: 'Trống · Đang phục vụ · Đang dọn 15p (lưới 30p)',
                  onTap: () => _push(context, const RoomBedStatusScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.event_note_outlined,
                  title: 'Lịch phục vụ trong ngày',
                  subtitle:
                      '${state.scopedBookings.length} lượt tại $branchName',
                  onTap: () =>
                      _push(context, const DailyServiceScheduleScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 6. KHO & KIỂM KÊ (QL09–QL10 / QD17)
            _OpsSection(
              title: 'Kho',
              items: [
                _OpsMenuItem(
                  icon: Icons.inventory_2_outlined,
                  title: 'Kho (Tồn kho · Đặt hàng · Lịch sử)',
                  subtitle: lowStockCount > 0
                      ? '$lowStockCount mặt hàng dưới ngưỡng · Phiếu nhập mới tăng tồn'
                      : 'Tồn hiện tại, đề nghị nhập & phiếu nhập thực tế',
                  badgeCount: lowStockCount,
                  onTap: () =>
                      _push(context, const InventoryManagementScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.fact_check_rounded,
                  title: 'Kiểm kê cuối ca',
                  subtitle: 'Tách riêng khỏi Kho · cập nhật tồn khi xác nhận',
                  onTap: () => _push(context, const StockCheckScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 7. LƯƠNG & CHÍNH SÁCH (QL11 / QD18)
            _OpsSection(
              title: 'Lương & chính sách',
              items: [
                _OpsMenuItem(
                  icon: Icons.payments_outlined,
                  title: 'Cấu hình lương theo chức vụ',
                  subtitle: 'Xem mức áp dụng & gửi đề xuất Chủ Spa duyệt',
                  onTap: () => _push(
                    context,
                    const PolicyConfigScreen(
                      category: PolicyCategory.roleSalary,
                    ),
                  ),
                ),
                _OpsMenuItem(
                  icon: Icons.gavel_outlined,
                  title: 'Cấu hình phạt',
                  subtitle: 'Quy định chấm công & vận hành spa (gửi đề xuất)',
                  onTap: () => _push(
                    context,
                    const PolicyConfigScreen(
                      category: PolicyCategory.penalty,
                    ),
                  ),
                ),
                _OpsMenuItem(
                  icon: Icons.card_giftcard_outlined,
                  title: 'Cấu hình phụ cấp',
                  subtitle: 'Ăn ca, đi lại, trách nhiệm & phụ cấp ca phát sinh',
                  onTap: () => _push(
                    context,
                    const PolicyConfigScreen(
                      category: PolicyCategory.allowance,
                    ),
                  ),
                ),
                _OpsMenuItem(
                  icon: Icons.celebration_outlined,
                  title: 'Hệ số lương ngày lễ',
                  subtitle: 'Ngày lễ theo quy định tối thiểu 300% (gửi đề xuất)',
                  onTap: () => _push(
                    context,
                    const PolicyConfigScreen(
                      category: PolicyCategory.holiday,
                    ),
                  ),
                ),
                _OpsMenuItem(
                  icon: Icons.more_time_rounded,
                  title: 'Cấu hình tăng ca',
                  subtitle: 'Duyệt phút tăng ca thực tế & đề xuất quy định',
                  badgeCount: pendingOtCount,
                  onTap: () =>
                      _push(context, const OvertimeManagementScreen()),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 8. BÁO CÁO VẬN HÀNH (QL12)
            _OpsSection(
              title: 'Báo cáo vận hành',
              items: [
                _OpsMenuItem(
                  icon: Icons.bar_chart_rounded,
                  title: 'Hiệu suất phục vụ',
                  subtitle: 'Tổng quan · Theo KTV · Theo dịch vụ (drill-down)',
                  onTap: () =>
                      _push(context, const ServicePerformanceScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.groups_outlined,
                  title: 'Nhân sự & chấm công',
                  subtitle: 'Chấm công · Đổi ca & nghỉ · Tăng ca chi nhánh',
                  onTap: () =>
                      _push(context, const HrAttendanceReportScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.compare_arrows_rounded,
                  title: 'Đối soát ca',
                  subtitle: 'Tiền mặt dự kiến, chênh lệch, chứng từ & chốt ca',
                  badgeCount: varianceReconCount,
                  onTap: () =>
                      _push(context, const ShiftReconciliationScreen()),
                ),
                _OpsMenuItem(
                  icon: Icons.history_rounded,
                  title: 'Nhật ký vận hành',
                  subtitle: 'Tra cứu thao tác & kiểm tra bill đã xóa (mới nhất)',
                  badgeCount: unreadLogCount,
                  onTap: () =>
                      _push(context, const OperationAuditLogScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _OpsSection extends StatelessWidget {
  const _OpsSection({required this.title, required this.items});

  final String title;
  final List<_OpsMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              title,
              style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            items[i],
          ],
        ],
      ),
    );
  }
}

class _OpsMenuItem extends StatelessWidget {
  const _OpsMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: SpaColors.goldTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: SpaColors.goldDeep),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SpaTypography.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: SpaTypography.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              SpaStatusBadge(
                label: '$badgeCount',
                tone: SpaBadgeTone.error,
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: SpaColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
