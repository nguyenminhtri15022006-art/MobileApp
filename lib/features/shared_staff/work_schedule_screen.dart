import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// B02 – Lịch làm việc cá nhân (Ca 1 08:30–14:00, Ca 2 13:30–19:00, Ca phát sinh ngang hàng)
class WorkScheduleScreen extends StatefulWidget {
  const WorkScheduleScreen({super.key});

  @override
  State<WorkScheduleScreen> createState() => _WorkScheduleScreenState();
}

class _WorkScheduleScreenState extends State<WorkScheduleScreen> {
  int _weekOffset = 0; // 0: Tuần 14/12–20/12/2026

  DateTime get _weekStart =>
      DateTime(2026, 12, 14).add(Duration(days: _weekOffset * 7));

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final now = state.demoNow;
    final myShifts =
        state.myAttendanceRecords.where((e) => e.isPublished).toList();
    final weekEnd = _weekStart.add(const Duration(days: 6));

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch làm việc',
              subtitle:
                  '${user.fullName} · ${state.branchNameById(user.branchId)}',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpaSpacing.pagePadding,
                12,
                SpaSpacing.pagePadding,
                8,
              ),
              child: SpaCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                elevated: false,
                color: SpaColors.surfaceWarm,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _weekOffset--),
                      icon: const Icon(Icons.chevron_left_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _weekOffset == 0
                                ? 'Tuần này'
                                : _weekOffset > 0
                                    ? 'Tuần kế tiếp'
                                    : 'Tuần trước',
                            style: SpaTypography.cardTitle,
                          ),
                          Text(
                            '${SpaFormatters.dateShort(_weekStart)} – ${SpaFormatters.date(weekEnd)}',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _weekOffset++),
                      icon: const Icon(Icons.chevron_right_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  SpaSpacing.pagePadding,
                  4,
                  SpaSpacing.pagePadding,
                  20,
                ),
                itemCount: 8,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == 7) {
                    return const SpaNoticeBanner(
                      message:
                          'Chỉ hiển thị lịch đã công bố. Ca 1 (08:30–14:00) và Ca 2 (13:30–19:00) chồng 30 phút bàn giao; Ca phát sinh hiển thị ngang hàng.',
                    );
                  }
                  final day = _weekStart.add(Duration(days: index));
                  final dayShifts = myShifts
                      .where(
                        (s) =>
                            s.date.year == day.year &&
                            s.date.month == day.month &&
                            s.date.day == day.day,
                      )
                      .toList()
                    ..sort(
                        (a, b) => a.scheduledStart.compareTo(b.scheduledStart));

                  final ca1 = dayShifts
                      .where((s) => s.shiftType == ShiftType.ca1)
                      .firstOrNull;
                  final ca2 = dayShifts
                      .where((s) => s.shiftType == ShiftType.ca2)
                      .firstOrNull;
                  final extras = dayShifts
                      .where((s) => s.shiftType == ShiftType.extra)
                      .toList();

                  final isToday = day.year == now.year &&
                      day.month == now.month &&
                      day.day == now.day;

                  return SpaCard(
                    borderColor:
                        isToday ? SpaColors.goldPrimary : SpaColors.goldBorder,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${SpaFormatters.weekdayVi(day)} · ${SpaFormatters.dateShort(day)}',
                              style: SpaTypography.cardTitle,
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 8),
                              const SpaStatusBadge(
                                label: 'Hôm nay',
                                tone: SpaBadgeTone.solidGold,
                              ),
                            ],
                            const Spacer(),
                            if (dayShifts.isEmpty)
                              const SpaStatusBadge(
                                label: 'Không được xếp ca',
                                tone: SpaBadgeTone.neutral,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _ShiftSlotBox(
                                title: 'Ca 1',
                                hours: '08:30–14:00',
                                record: ca1,
                                now: now,
                                onTap: ca1 != null
                                    ? () => _showShiftDetail(context, ca1, now)
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ShiftSlotBox(
                                title: 'Ca 2',
                                hours: '13:30–19:00',
                                record: ca2,
                                now: now,
                                onTap: ca2 != null
                                    ? () => _showShiftDetail(context, ca2, now)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        for (final ex in extras) ...[
                          const SizedBox(height: 8),
                          _ShiftSlotBox(
                            title: 'Ca phát sinh',
                            hours:
                                '${SpaFormatters.time(ex.scheduledStart)}–${SpaFormatters.time(ex.scheduledEnd)}',
                            record: ex,
                            now: now,
                            isExtra: true,
                            onTap: () => _showShiftDetail(context, ex, now),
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

  void _showShiftDetail(
    BuildContext context,
    AttendanceRecord rec,
    DateTime now,
  ) {
    final state = SpaAppScope.of(context);
    showSpaBottomSheet<void>(
      context: context,
      title: '${rec.shiftType.label} · ${SpaFormatters.date(rec.date)}',
      subtitle: state.branchNameById(rec.branchId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoLine(
            'Khung giờ',
            '${SpaFormatters.time(rec.scheduledStart)} – ${SpaFormatters.time(rec.scheduledEnd)}',
          ),
          _InfoLine('Trạng thái', rec.statusAt(now)),
          _InfoLine(
            'Giờ vào thực tế',
            rec.checkIn != null ? SpaFormatters.time(rec.checkIn!) : 'Chưa ghi nhận',
          ),
          _InfoLine(
            'Giờ ra thực tế',
            rec.checkOut != null ? SpaFormatters.time(rec.checkOut!) : 'Chưa ghi nhận',
          ),
          if (rec.shiftType == ShiftType.extra) ...[
            const SizedBox(height: 10),
            const SpaNoticeBanner(
              message:
                  'Ca phát sinh được tính phụ cấp 1 lần sau khi hoàn thành có công xác nhận theo chính sách hiệu lực.',
            ),
          ],
        ],
      ),
    );
  }
}

class _ShiftSlotBox extends StatelessWidget {
  const _ShiftSlotBox({
    required this.title,
    required this.hours,
    required this.record,
    required this.now,
    this.isExtra = false,
    this.onTap,
  });

  final String title;
  final String hours;
  final AttendanceRecord? record;
  final DateTime now;
  final bool isExtra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasShift = record != null;
    final status = record?.statusAt(now);
    final isInProgress = record?.isInProgressAt(now) ?? false;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: hasShift
              ? (isExtra ? SpaColors.warningBg : SpaColors.goldTint)
              : SpaColors.neutralBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasShift
                ? (isExtra ? SpaColors.warningBorder : SpaColors.goldPrimary)
                : SpaColors.neutralBorder,
            width: isInProgress ? 1.4 : 0.9,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: SpaTypography.label.copyWith(
                    color: hasShift
                        ? SpaColors.textPrimary
                        : SpaColors.textMuted,
                  ),
                ),
                const Spacer(),
                if (hasShift)
                  Icon(
                    isExtra ? Icons.bolt_rounded : Icons.check_circle_outline,
                    size: 14,
                    color: isExtra ? SpaColors.warning : SpaColors.goldDeep,
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              hours,
              style: SpaTypography.caption.copyWith(
                color: hasShift
                    ? SpaColors.textSecondary
                    : SpaColors.textMuted,
              ),
            ),
            if (status != null) ...[
              const SizedBox(height: 4),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpaTypography.micro.copyWith(
                  color: record!.isMissingCheckOutAt(now)
                      ? SpaColors.error
                      : SpaColors.goldDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: SpaTypography.bodySecondary),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: SpaTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
