import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_attendance_card.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_kpi_card.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_timeline_tile.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import '../manager/hr_shifts/shift_scheduling_screen.dart';
import '../manager/hr_shifts/staff_directory_screen.dart';
import '../manager/ops/inventory_management_screen.dart';
import '../manager/ops/pending_approvals_screen.dart';
import '../manager/ops/service_dispatch_screen.dart';
import 'attendance_history_screen.dart';
import 'my_requests_screen.dart';
import 'payroll_screen.dart';
import 'work_schedule_screen.dart';

/// B01 – Trang chủ dùng chung (1 bộ component duy nhất cho Lễ tân, KTV và Quản lý)
/// Thứ tự chuẩn Formatchinh.png:
/// 1. Header thương hiệu -> 2. Thẻ chấm công -> 3. 4 lối vào cá nhân ->
/// 4. 3 số liệu theo vai trò -> 5. Công việc được giao
class StaffHomeTab extends StatelessWidget {
  const StaffHomeTab({
    super.key,
    required this.onOpenMiddleTab,
    required this.onOpenTasksTab,
  });

  final VoidCallback onOpenMiddleTab;
  final VoidCallback onOpenTasksTab;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final now = state.demoNow;
    final todayShifts = state.myTodayShifts();
    final activeShift = todayShifts.isNotEmpty ? todayShifts.first : null;
    final nextShift = todayShifts.length > 1 ? todayShifts[1] : null;
    final tasks = state.myAssignedTasks;
    final pendingReqCount = state.myRequests
        .where((r) => r.status == RequestStatus.pending)
        .length;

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
            // 1. HEADER THƯƠNG HIỆU & CHÀO HỎI
            _buildBrandHeader(context, user, state),
            const SizedBox(height: 12),

            // 2. THẺ CHẤM CÔNG HÔM NAY (116–124dp)
            _buildAttendanceSection(context, state, activeShift, nextShift, now),
            const SizedBox(height: 12),

            // 3. BỐN LỐI VÀO CÁ NHÂN
            SpaCard(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              radius: 16,
              child: Row(
                children: [
                  SpaQuickShortcutTile(
                    icon: Icons.calendar_month_rounded,
                    label: 'Lịch làm việc',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const WorkScheduleScreen(),
                      ),
                    ),
                  ),
                  SpaQuickShortcutTile(
                    icon: Icons.payments_outlined,
                    label: 'Kỳ lương',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PayrollScreen(),
                      ),
                    ),
                  ),
                  SpaQuickShortcutTile(
                    icon: Icons.assignment_outlined,
                    label: 'Yêu cầu',
                    badgeCount: pendingReqCount,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MyRequestsScreen(),
                      ),
                    ),
                  ),
                  SpaQuickShortcutTile(
                    icon: Icons.history_rounded,
                    label: 'Lịch sử công',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AttendanceHistoryScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. BA SỐ LIỆU THEO VAI TRÒ
            _buildRoleKpiRow(context, user.role, state),
            const SizedBox(height: 16),

            // 5. CÔNG VIỆC ĐƯỢC GIAO
            Row(
              children: [
                const SpaLotusIcon(size: 18, filled: true),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Công việc được giao',
                    style: SpaTypography.sectionTitle,
                  ),
                ),
                InkWell(
                  onTap: onOpenTasksTab,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Xem tất cả',
                          style: SpaTypography.label.copyWith(
                            color: SpaColors.textPrimary,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: SpaColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (tasks.isEmpty)
              const SpaCard(
                elevated: false,
                child: SpaEmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'Chưa có công việc được giao hôm nay',
                  description:
                      'Các công việc mới phân công trong chi nhánh sẽ hiển thị tại đây.',
                ),
              )
            else
              SpaCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: List.generate(tasks.length, (idx) {
                    final task = tasks[idx];
                    return SpaTaskTimelineTile(
                      timeLabel: task.timeLabel,
                      title: task.title,
                      statusLabel: task.statusLabel,
                      statusTone: task.isInProgress
                          ? SpaBadgeTone.solidGold
                          : SpaBadgeTone.warning,
                      isFirst: idx == 0,
                      isLast: idx == tasks.length - 1,
                      onTap: () => _openAssignedTaskTarget(
                        context,
                        user.role,
                        task,
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader(
    BuildContext context,
    AppAccount user,
    SpaAppState state,
  ) {
    final branchName = state.branchNameById(user.branchId);
    final isManager = user.role == UserRole.manager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SpaBrandLogo(compact: true),
            Container(
              height: 28,
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: SpaColors.goldPrimary.withValues(alpha: 0.45),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spa Bảo Thy',
                    style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                  ),
                  Text(
                    user.role.headerRoleLabel,
                    style: SpaTypography.caption.copyWith(
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w700,
                      color: SpaColors.goldDeep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: SpaColors.goldSoft,
                shape: BoxShape.circle,
                border: Border.all(color: SpaColors.goldPrimary, width: 1.2),
              ),
              alignment: Alignment.center,
              child: Text(
                user.initials,
                style: SpaTypography.cardTitle.copyWith(
                  color: SpaColors.goldDeep,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: SpaTypography.body.copyWith(fontSize: 15),
                      children: [
                        const TextSpan(text: 'Xin chào, '),
                        TextSpan(
                          text: user.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        isManager
                            ? Icons.location_on_outlined
                            : Icons.calendar_today_rounded,
                        size: 13,
                        color: SpaColors.goldDeep,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isManager
                            ? '$branchName · ${SpaFormatters.date(state.demoNow)}'
                            : SpaFormatters.date(state.demoNow),
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttendanceSection(
    BuildContext context,
    SpaAppState state,
    AttendanceRecord? shift,
    AttendanceRecord? nextShift,
    DateTime now,
  ) {
    if (shift == null) {
      return SpaAttendanceCard(
        shiftName: 'Không có ca',
        shiftHours: 'Hôm nay',
        checkInText: 'Không được xếp ca trong ngày',
        statusLabel: 'Không có ca',
        statusTone: SpaBadgeTone.neutral,
        actionLabel: 'Xem lịch',
        actionIcon: Icons.calendar_today_rounded,
        onAction: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const WorkScheduleScreen(),
          ),
        ),
        onHistoryTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AttendanceHistoryScreen(),
          ),
        ),
      );
    }

    final status = shift.statusAt(now);
    final hasIn = shift.checkIn != null;
    final hasOut = shift.checkOut != null;

    late final SpaBadgeTone tone;
    late final String actionLabel;
    late final IconData actionIcon;
    late final String checkText;
    bool actionEnabled = true;

    if (!hasIn) {
      tone = SpaBadgeTone.warning;
      actionLabel = 'Vào ca';
      actionIcon = Icons.login_rounded;
      checkText = 'Chưa ghi nhận giờ vào';
    } else if (!hasOut) {
      tone = SpaBadgeTone.active;
      actionLabel = 'Ra ca';
      actionIcon = Icons.logout_rounded;
      checkText = 'Vào ${SpaFormatters.time(shift.checkIn!)}';
    } else {
      tone = SpaBadgeTone.neutral;
      actionLabel = 'Đã ra ca';
      actionIcon = Icons.check_rounded;
      checkText =
          'Vào ${SpaFormatters.time(shift.checkIn!)} · Ra ${SpaFormatters.time(shift.checkOut!)}';
      actionEnabled = false;
    }

    return SpaAttendanceCard(
      shiftName: shift.shiftType.label,
      shiftHours:
          '${SpaFormatters.time(shift.scheduledStart)} – ${SpaFormatters.time(shift.scheduledEnd)}',
      checkInText: checkText,
      statusLabel: status,
      statusTone: tone,
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      actionEnabled: actionEnabled,
      onHistoryTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AttendanceHistoryScreen(),
        ),
      ),
      onAction: () {
        if (!hasIn) {
          _openCheckInSheet(context, state, shift);
        } else if (!hasOut) {
          _openCheckOutSheet(context, state, shift, nextShift);
        }
      },
    );
  }

  void _openCheckInSheet(
    BuildContext context,
    SpaAppState state,
    AttendanceRecord shift,
  ) {
    showSpaBottomSheet<void>(
      context: context,
      title: 'Chọn ca chấm công vào',
      subtitle: 'Xác nhận qua Wi‑Fi Spa Bảo Thy (mô phỏng FE)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaCard(
            color: SpaColors.surfaceWarm,
            elevated: false,
            child: Row(
              children: [
                const Icon(Icons.radio_button_checked,
                    color: SpaColors.goldDeep, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${shift.shiftType.label} · ${SpaFormatters.time(shift.scheduledStart)} – ${SpaFormatters.time(shift.scheduledEnd)}',
                        style: SpaTypography.cardTitle,
                      ),
                      Text(
                        'Giờ ghi nhận: ${SpaFormatters.time(state.demoNow)} · ${state.branchNameById(shift.branchId)}',
                        style: SpaTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Xác nhận vào ca',
            icon: Icons.login_rounded,
            onPressed: () {
              state.checkIn(shift.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Đã ghi nhận vào ${shift.shiftType.label} lúc ${SpaFormatters.time(state.demoNow)}.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openCheckOutSheet(
    BuildContext context,
    SpaAppState state,
    AttendanceRecord shift,
    AttendanceRecord? nextShift,
  ) {
    int selectedOption = 0; // 0: Chỉ ra ca hiện tại, 1: Ra ca hiện tại & vào ca kế
    showSpaBottomSheet<void>(
      context: context,
      title: nextShift != null ? 'Chọn thao tác ra ca' : 'Xác nhận ra ca',
      subtitle:
          '${shift.shiftType.label} · ${SpaFormatters.time(shift.scheduledStart)} – ${SpaFormatters.time(shift.scheduledEnd)}',
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (nextShift != null) ...[
                _RadioOptionCard(
                  selected: selectedOption == 0,
                  title: 'Chỉ ra ${shift.shiftType.label}',
                  subtitle: 'Ghi nhận giờ ra ${SpaFormatters.time(state.demoNow)}',
                  onTap: () => setSheetState(() => selectedOption = 0),
                ),
                const SizedBox(height: 8),
                _RadioOptionCard(
                  selected: selectedOption == 1,
                  title: 'Ra ${shift.shiftType.label} và vào ${nextShift.shiftType.label}',
                  subtitle:
                      'Ghi nhận cùng thời điểm (${SpaFormatters.time(nextShift.scheduledStart)}–${SpaFormatters.time(nextShift.scheduledEnd)})',
                  onTap: () => setSheetState(() => selectedOption = 1),
                ),
              ] else
                SpaNoticeBanner(
                  message:
                      'Ghi nhận giờ ra lúc ${SpaFormatters.time(state.demoNow)} (mô phỏng). Ra sau giờ ca chỉ tính tăng ca khi được Quản lý duyệt.',
                ),
              const SizedBox(height: 14),
              SpaButton(
                label: nextShift != null ? 'Xác nhận' : 'Xác nhận ra ca',
                icon: Icons.logout_rounded,
                onPressed: () {
                  if (nextShift != null && selectedOption == 1) {
                    state.checkOutAndInNext(
                      currentShiftId: shift.id,
                      nextShiftId: nextShift.id,
                    );
                  } else {
                    state.checkOut(shift.id);
                  }
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã cập nhật mốc chấm công.')),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRoleKpiRow(
    BuildContext context,
    UserRole role,
    SpaAppState state,
  ) {
    final bookings = state.scopedBookings;
    if (role == UserRole.receptionist) {
      final upcoming =
          bookings.where((b) => b.statusLabel == 'Sắp đến').length;
      final serving =
          bookings.where((b) => b.statusLabel == 'Đang phục vụ').length;
      return Row(
        children: [
          SpaKpiCard(
            icon: Icons.calendar_today_rounded,
            label: 'Lịch hẹn hôm nay',
            value: '${bookings.length}',
            onTap: onOpenMiddleTab,
          ),
          const SizedBox(width: 8),
          SpaKpiCard(
            icon: Icons.groups_outlined,
            label: 'Khách sắp đến',
            value: '$upcoming',
            onTap: onOpenMiddleTab,
          ),
          const SizedBox(width: 8),
          SpaKpiCard(
            icon: Icons.schedule_rounded,
            label: 'Đang phục vụ',
            value: '$serving',
            onTap: onOpenMiddleTab,
          ),
        ],
      );
    }

    if (role == UserRole.technician) {
      final serving =
          bookings.where((b) => b.statusLabel == 'Đang phục vụ').length;
      final upcoming =
          bookings.where((b) => b.statusLabel == 'Sắp đến').length;
      return Row(
        children: [
          SpaKpiCard(
            icon: Icons.spa_outlined,
            label: 'Lượt hôm nay',
            value: '${bookings.length}',
            onTap: onOpenMiddleTab,
          ),
          const SizedBox(width: 8),
          SpaKpiCard(
            icon: Icons.schedule_rounded,
            label: 'Đang phục vụ',
            value: '$serving',
            onTap: onOpenMiddleTab,
          ),
          const SizedBox(width: 8),
          SpaKpiCard(
            icon: Icons.hourglass_bottom_rounded,
            label: 'Sắp tới',
            value: '$upcoming',
            onTap: onOpenMiddleTab,
          ),
        ],
      );
    }

    // Quản lý — bấm KPI trỏ thẳng vào màn hình xử lý tương ứng trong Điều hành
    final workingStaff = state.branchAttendanceRecords
        .where((a) => a.isInProgressAt(state.demoNow))
        .length;
    final needDispatch = bookings.where((b) => b.needsDispatch).length;
    final pendingTasks = state.branchPendingRequests.length + needDispatch;

    return Row(
      children: [
        SpaKpiCard(
          icon: Icons.fact_check_outlined,
          label: 'Việc cần xử lý',
          value: '$pendingTasks',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const StaffRequestApprovalScreen(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SpaKpiCard(
          icon: Icons.groups_outlined,
          label: 'Nhân sự đang làm',
          value: '$workingStaff',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const StaffDirectoryScreen(
                initialStatusFilter: 'working',
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SpaKpiCard(
          icon: Icons.hub_outlined,
          label: 'Lượt cần điều phối',
          value: '$needDispatch',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ServiceDispatchScreen(),
            ),
          ),
        ),
      ],
    );
  }

  void _openAssignedTaskTarget(
    BuildContext context,
    UserRole role,
    AssignedTaskItem task,
  ) {
    if (role == UserRole.manager) {
      if (task.sourceCode.startsWith('XC')) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ShiftSchedulingScreen(),
          ),
        );
        return;
      }
      if (task.sourceCode.startsWith('KK')) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const InventoryManagementScreen(),
          ),
        );
        return;
      }
      if (task.sourceCode.startsWith('DP')) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ServiceDispatchScreen(),
          ),
        );
        return;
      }
      if (task.sourceCode.startsWith('YC')) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const StaffRequestApprovalScreen(),
          ),
        );
        return;
      }
      onOpenMiddleTab();
      return;
    }

    // Lễ tân / KTV: mở thẳng phân hệ công việc/lịch hẹn tương ứng
    if (task.sourceCode.startsWith('LH') || task.sourceCode.startsWith('PV')) {
      onOpenMiddleTab();
      return;
    }
    if (task.sourceCode.startsWith('CV')) {
      onOpenTasksTab();
      return;
    }
    _showTaskDetail(context, task);
  }

  void _showTaskDetail(BuildContext context, AssignedTaskItem task) {
    showSpaBottomSheet<void>(
      context: context,
      title: task.title,
      subtitle: 'Mã nguồn: ${task.sourceCode} · ${task.timeLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SpaStatusBadge(
                label: task.statusLabel,
                tone: task.isInProgress
                    ? SpaBadgeTone.solidGold
                    : SpaBadgeTone.warning,
              ),
              const SizedBox(width: 8),
              Text(
                'Liên kết hồ sơ nguồn ${task.sourceCode}',
                style: SpaTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(task.description, style: SpaTypography.body),
          const SizedBox(height: 12),
          const SpaNoticeBanner(
            message:
                'Chạm thẻ công việc chỉ mở chi tiết hồ sơ nguồn; không tự hoàn thành hay duyệt từ màn Trang chủ (B01/B06).',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Mở phân hệ xử lý',
            icon: Icons.open_in_new_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              onOpenMiddleTab();
            },
          ),
        ],
      ),
    );
  }
}

class _RadioOptionCard extends StatelessWidget {
  const _RadioOptionCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      onTap: onTap,
      elevated: false,
      color: selected ? SpaColors.surfaceWarm : SpaColors.cardSurface,
      borderColor: selected ? SpaColors.goldPrimary : SpaColors.goldBorder,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? SpaColors.goldDeep : SpaColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SpaTypography.cardTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: SpaTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
