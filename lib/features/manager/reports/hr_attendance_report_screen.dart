import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_confirm_sheet.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_filter_chips.dart';
import '../../../core/widgets/spa_kpi_card.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';
import '../hr_shifts/branch_attendance_screen.dart';

/// QL12 (2/4) – Báo cáo Nhân sự & chấm công: Tổng quan | Chấm công | Đổi ca & nghỉ | Tăng ca
/// Tham chiếu: chamcong.png, doica.png, tangca.png (hệ vàng–kem)
class HrAttendanceReportScreen extends StatefulWidget {
  const HrAttendanceReportScreen({super.key});

  @override
  State<HrAttendanceReportScreen> createState() =>
      _HrAttendanceReportScreenState();
}

class _HrAttendanceReportScreenState extends State<HrAttendanceReportScreen> {
  String _tab = 'overview'; // overview | attendance | swap_leave | overtime

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final now = state.demoNow;
    final allAtt = state.branchAttendanceRecords;
    final allReqs = state.scopedAllStaffRequests;
    final allOt = state.scopedOvertimeApprovals;

    final fullCount = allAtt
        .where((a) =>
            a.checkIn != null &&
            a.checkOut != null &&
            a.lateMinutes == 0 &&
            a.earlyLeaveMinutes == 0)
        .length;
    final missingCount = allAtt.where((a) => a.isMissingCheckOutAt(now)).length;
    final lateCount = allAtt.where((a) => a.lateMinutes > 0).length;
    final editedCount = allAtt.where((a) => a.editLogs.isNotEmpty).length;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Nhân sự & chấm công',
              subtitle: '01–17/12/2026 · $branchName',
              trailing: const SpaStatusBadge(
                label: 'Quản lý',
                tone: SpaBadgeTone.solidGold,
              ),
            ),
            const SizedBox(height: 10),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'overview', label: 'Tổng quan'),
                SpaFilterChipItem(value: 'attendance', label: 'Chấm công'),
                SpaFilterChipItem(value: 'swap_leave', label: 'Đổi ca & nghỉ'),
                SpaFilterChipItem(value: 'overtime', label: 'Tăng ca'),
              ],
              selected: _tab,
              onSelected: (v) => setState(() => _tab = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (_tab) {
                'overview' => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    children: [
                      Row(
                        children: [
                          SpaKpiCard(
                            icon: Icons.people_outline,
                            label: 'Nhân viên',
                            value: '${state.staffInCurrentScope.length}',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.calendar_month_outlined,
                            label: 'Ca đã xếp',
                            value: '${allAtt.length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SpaKpiCard(
                            icon: Icons.check_circle_outline,
                            label: 'Ca đủ công',
                            value: '$fullCount',
                          ),
                          const SizedBox(width: 8),
                          SpaKpiCard(
                            icon: Icons.warning_amber_rounded,
                            label: 'Thiếu mốc',
                            value: '$missingCount',
                            valueColor: missingCount > 0
                                ? SpaColors.error
                                : SpaColors.goldDeep,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Cần theo dõi',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 8),
                            _RLine('Đi muộn', '$lateCount'),
                            _RLine('Thiếu giờ ra sau ca', '$missingCount'),
                            _RLine('Quản lý sửa giờ', '$editedCount'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Lịch và tăng ca',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 8),
                            _RLine(
                              'Đổi ca đã duyệt',
                              '${allReqs.where((r) => r.type == StaffRequestType.shiftSwap && r.status == RequestStatus.approved).length}',
                            ),
                            _RLine(
                              'Nghỉ đã duyệt',
                              '${allReqs.where((r) => r.type == StaffRequestType.leave && r.status == RequestStatus.approved).length}',
                            ),
                            _RLine(
                              'Tăng ca đã xác nhận',
                              '${allOt.where((o) => o.status == RequestStatus.approved).length}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const SpaNoticeBanner(
                        message:
                            'Ca đủ công có cả giờ vào và giờ ra đã xác nhận (chamcong.png).',
                      ),
                    ],
                  ),
                'attendance' => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    itemCount: allAtt.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final a = allAtt[idx];
                      return SpaCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ManagerAttendanceDetailScreen(
                              attendanceId: a.id,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${a.staffName} · ${SpaFormatters.dateShort(a.date)} (${a.shiftType.label})',
                                    style: SpaTypography.cardTitle,
                                  ),
                                  Text(
                                    'Vào ${a.checkIn != null ? SpaFormatters.time(a.checkIn!) : '--'} → Ra ${a.checkOut != null ? SpaFormatters.time(a.checkOut!) : '--'}${a.editLogs.isNotEmpty ? ' · Quản lý sửa' : ''}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: a.isMissingCheckOutAt(now)
                                  ? 'Thiếu giờ ra'
                                  : a.statusAt(now),
                              tone: a.isMissingCheckOutAt(now)
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                'swap_leave' => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    itemCount: allReqs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final r = allReqs[idx];
                      return SpaCard(
                        onTap: () => showSpaBottomSheet<void>(
                          context: context,
                          title: 'Chi tiết ${r.type.label} (${r.id})',
                          subtitle:
                              '${r.staffName} · ${SpaFormatters.date(r.targetDate)}',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _RLine('Ca làm', r.shiftLabel),
                              _RLine('Trạng thái', r.status.label),
                              _RLine('Lý do', r.reason),
                              if (r.reviewerName != null)
                                _RLine('Người duyệt', r.reviewerName!),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${SpaFormatters.dateShort(r.targetDate)} · ${r.staffName}',
                                    style: SpaTypography.cardTitle,
                                  ),
                                  Text(
                                    '${r.type.label} · ${r.shiftLabel}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: r.status.label,
                              tone: r.status == RequestStatus.approved
                                  ? SpaBadgeTone.solidGold
                                  : r.status == RequestStatus.rejected
                                      ? SpaBadgeTone.error
                                      : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                _ => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    itemCount: allOt.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final o = allOt[idx];
                      return SpaCard(
                        onTap: () => showSpaBottomSheet<void>(
                          context: context,
                          title: 'Chi tiết tăng ca · ${o.staffName}',
                          subtitle: SpaFormatters.date(o.date),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _RLine('Ca phân công',
                                  '${o.shiftLabel} (${o.scheduledRange})'),
                              _RLine('Chấm công thực tế', o.actualRange),
                              _RLine('Số phút duyệt', '${o.approvedMinutes} phút'),
                              _RLine(
                                'Tiền tăng ca (150%)',
                                SpaFormatters.vnd(
                                  o.estimatedPayFor(o.approvedMinutes),
                                ),
                              ),
                              if (o.adjustReason != null)
                                _RLine('Lý do/Ghi chú', o.adjustReason!),
                              const SizedBox(height: 12),
                              SpaButton(
                                label: 'Mở Bảng công',
                                variant: SpaButtonVariant.secondary,
                                compact: true,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const BranchAttendanceScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${SpaFormatters.dateShort(o.date)} · ${o.staffName}',
                                    style: SpaTypography.cardTitle,
                                  ),
                                  Text(
                                    '${o.shiftLabel} · +${o.overtimeProposedMinutes}p (duyệt ${o.approvedMinutes}p)',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: o.status.label,
                              tone: o.status == RequestStatus.approved
                                  ? SpaBadgeTone.solidGold
                                  : o.status == RequestStatus.rejected
                                      ? SpaBadgeTone.error
                                      : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RLine extends StatelessWidget {
  const _RLine(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(k, style: SpaTypography.bodySecondary)),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: SpaTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
