import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_before_after_card.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'my_requests_screen.dart';

/// B03 – Lịch sử chấm công cá nhân & Chi tiết mốc gốc / mốc sửa
class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final now = state.demoNow;

    // Chỉ lấy các ca từ hiện tại trở về trước
    final records = state.myAttendanceRecords
        .where((r) => !r.scheduledStart.isAfter(now))
        .toList();

    final filtered = records.where((r) {
      switch (_filter) {
        case 'late':
          return r.lateMinutes > 0;
        case 'early':
          return r.earlyLeaveMinutes > 0;
        case 'missing':
          return r.isMissingCheckOutAt(now);
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch sử chấm công',
              subtitle: '${user.fullName} · Tháng 12/2026',
            ),
            const SizedBox(height: 10),
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                    value: 'all', label: 'Tất cả', count: records.length),
                SpaFilterChipItem(
                  value: 'late',
                  label: 'Đi trễ',
                  count: records.where((r) => r.lateMinutes > 0).length,
                ),
                SpaFilterChipItem(
                  value: 'early',
                  label: 'Về sớm',
                  count: records.where((r) => r.earlyLeaveMinutes > 0).length,
                ),
                SpaFilterChipItem(
                  value: 'missing',
                  label: 'Thiếu chấm công',
                  count: records.where((r) => r.isMissingCheckOutAt(now)).length,
                ),
              ],
              selected: _filter,
              onSelected: (v) => setState(() => _filter = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.fact_check_outlined,
                      title: 'Không có bản ghi phù hợp',
                      description:
                          'Không tìm thấy lượt chấm công nào theo bộ lọc đang chọn.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        SpaSpacing.pagePadding,
                        4,
                        SpaSpacing.pagePadding,
                        20,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final rec = filtered[idx];
                        final status = rec.statusAt(now);
                        final tone = _toneFor(rec, now);
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _AttendanceDetailScreen(record: rec),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${SpaFormatters.date(rec.date)} · ${rec.shiftType.label}',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(label: status, tone: tone),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 14,
                                    color: SpaColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Vào ${rec.checkIn != null ? SpaFormatters.time(rec.checkIn!) : '--:--'} · Ra ${rec.checkOut != null ? SpaFormatters.time(rec.checkOut!) : (rec.isInProgressAt(now) ? 'Đang trong ca' : 'Chưa ghi nhận')}',
                                      style: SpaTypography.bodySecondary,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: SpaColors.textSecondary,
                                  ),
                                ],
                              ),
                              if (rec.editLogs.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Có ${rec.editLogs.length} lần Quản lý điều chỉnh (giữ mốc gốc)',
                                  style: SpaTypography.micro.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  SpaBadgeTone _toneFor(AttendanceRecord rec, DateTime now) {
    if (rec.isMissingCheckOutAt(now)) return SpaBadgeTone.error;
    if (rec.lateMinutes > 0 || rec.earlyLeaveMinutes > 0) {
      return SpaBadgeTone.warning;
    }
    if (rec.isInProgressAt(now)) return SpaBadgeTone.active;
    return SpaBadgeTone.solidGold;
  }
}

class _AttendanceDetailScreen extends StatelessWidget {
  const _AttendanceDetailScreen({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final now = state.demoNow;
    final missingOut = record.isMissingCheckOutAt(now);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết chấm công',
              subtitle:
                  '${SpaFormatters.date(record.date)} · ${record.shiftType.label}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${record.shiftType.label} · ${SpaFormatters.time(record.scheduledStart)}–${SpaFormatters.time(record.scheduledEnd)}',
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: record.statusAt(now),
                              tone: missingOut
                                  ? SpaBadgeTone.error
                                  : record.lateMinutes > 0
                                      ? SpaBadgeTone.warning
                                      : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 8),
                        _DetailRow(
                          'Giờ vào (gốc)',
                          record.originalCheckIn != null
                              ? SpaFormatters.time(record.originalCheckIn!)
                              : 'Chưa ghi nhận',
                        ),
                        _DetailRow(
                          'Giờ ra (gốc)',
                          record.originalCheckOut != null
                              ? SpaFormatters.time(record.originalCheckOut!)
                              : 'Chưa ghi nhận',
                        ),
                        _DetailRow(
                          'Giờ hiệu lực',
                          '${record.checkIn != null ? SpaFormatters.time(record.checkIn!) : '--:--'} → ${record.checkOut != null ? SpaFormatters.time(record.checkOut!) : '--:--'}',
                        ),
                        _DetailRow('Đi trễ', '${record.lateMinutes} phút'),
                        _DetailRow(
                            'Về sớm', '${record.earlyLeaveMinutes} phút'),
                        _DetailRow(
                          'Tăng ca đã duyệt',
                          '${record.approvedOvertimeMinutes} phút',
                        ),
                      ],
                    ),
                  ),
                  if (record.editLogs.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lịch sử điều chỉnh công',
                            style: SpaTypography.cardTitle,
                          ),
                          const SizedBox(height: 8),
                          for (final log in record.editLogs) ...[
                            SpaBeforeAfterRow(
                              label: log.fieldLabel,
                              beforeValue: log.beforeValue,
                              afterValue: log.afterValue,
                            ),
                            Text(
                              '${log.editorName} · ${SpaFormatters.dateTime(log.editedAt)}',
                              style: SpaTypography.caption,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Lý do: ${log.reason}',
                              style: SpaTypography.bodySecondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (missingOut) ...[
                    const SizedBox(height: 14),
                    const SpaNoticeBanner(
                      title: 'Thiếu giờ ra · Chờ xác minh',
                      message:
                          'Ca đã kết thúc nhưng chưa ghi nhận giờ ra. Nhân viên không tự sửa mốc công; hãy gửi yêu cầu bổ sung để Quản lý xác minh.',
                      tone: SpaNoticeTone.error,
                    ),
                    const SizedBox(height: 12),
                    SpaButton(
                      label: 'Yêu cầu bổ sung chấm công',
                      icon: Icons.edit_calendar_rounded,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CreateRequestScreen(
                              initialType: StaffRequestType.attendanceFix,
                              initialDate: record.date,
                              initialShiftLabel:
                                  '${record.shiftType.label} · ${SpaFormatters.time(record.scheduledStart)}–${SpaFormatters.time(record.scheduledEnd)}',
                            ),
                          ),
                        );
                      },
                    ),
                  ] else if (record.isInProgressAt(now)) ...[
                    const SizedBox(height: 14),
                    const SpaNoticeBanner(
                      message:
                          'Ca đang diễn ra lúc 10:00 — chưa có giờ ra nên trạng thái là Đang làm, không báo Thiếu giờ ra (QD02/NT19).',
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: SpaTypography.bodySecondary)),
          Text(value, style: SpaTypography.bodyMedium),
        ],
      ),
    );
  }
}
