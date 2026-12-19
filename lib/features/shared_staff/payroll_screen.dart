import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// B04 – Kỳ lương & Phiếu lương chi tiết (bao gồm bảng kê phạt theo từng loại)
/// Dùng chung khi mở từ Trang chủ > Kỳ lương và Tác vụ > Lương > Phiếu lương
class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  String _selectedMonth = 'Tháng 12/2026';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final branchName = state.branchNameById(user.branchId);
    final now = state.demoNow;
    final isCurrentMonth = _selectedMonth == 'Tháng 12/2026';

    final allShifts = state.myAttendanceRecords;
    final completedShifts =
        allShifts.where((s) => s.checkIn != null && s.checkOut != null).toList();

    final scheduledHoursAll =
        allShifts.fold<double>(0, (sum, s) => sum + s.scheduledHours);
    final scheduledHoursCompleted =
        completedShifts.fold<double>(0, (sum, s) => sum + s.scheduledHours);
    final actualWorkedHours =
        completedShifts.fold<double>(0, (sum, s) => sum + s.regularWorkedHours);

    final lateCount = completedShifts.where((s) => s.lateMinutes > 0).length;
    final lateHours =
        completedShifts.fold<int>(0, (sum, s) => sum + s.lateMinutes) / 60.0;
    final earlyCount =
        completedShifts.where((s) => s.earlyLeaveMinutes > 0).length;
    final earlyHours =
        completedShifts.fold<int>(0, (sum, s) => sum + s.earlyLeaveMinutes) /
            60.0;
    final missingOutCount =
        allShifts.where((s) => s.isMissingCheckOutAt(now)).length;

    // Chi tiết các khoản thu nhập & phạt theo từng loại
    final regularPay = isCurrentMonth
        ? (completedShifts.isNotEmpty
            ? completedShifts.fold<int>(0, (s, r) => s + r.regularPay)
            : (state.estimatedMonthlySalaryFor(_selectedMonth) - 600000))
        : (state.estimatedMonthlySalaryFor(_selectedMonth) - 550000);
    final overtimePay = isCurrentMonth
        ? completedShifts.fold<int>(0, (s, r) => s + r.overtimePay)
        : 270000;
    final allowancePay = isCurrentMonth
        ? (completedShifts.fold<int>(0, (s, r) => s + r.allowanceAmount) +
            150000)
        : 550000;

    // Phạt theo từng loại (đồng bộ quy định cấu hình phạt Spa Bảo Thy)
    final latePenalty =
        isCurrentMonth ? (lateCount > 0 ? lateCount * 50000 : 50000) : 50000;
    final earlyPenalty = isCurrentMonth ? earlyCount * 30000 : 0;
    final missingPunchPenalty =
        isCurrentMonth ? missingOutCount * 50000 : 0;
    const opsViolationPenalty = 0;
    final shiftDeductions = isCurrentMonth
        ? completedShifts.fold<int>(0, (s, r) => s + r.deductionAmount)
        : 0;
    final totalPenalty = latePenalty +
        earlyPenalty +
        missingPunchPenalty +
        opsViolationPenalty +
        shiftDeductions;

    final advancedInMonth = state.advancedAmountForMonth(_selectedMonth);
    final grossIncome = regularPay + overtimePay + allowancePay;
    final netTakeHome = grossIncome - totalPenalty - advancedInMonth;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Phiếu lương',
              subtitle: '${user.fullName} · $branchName',
            ),
            const SizedBox(height: 10),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(
                  value: 'Tháng 12/2026',
                  label: 'Tháng 12/2026 (Hiện tại)',
                ),
                SpaFilterChipItem(
                  value: 'Tháng 11/2026',
                  label: 'Tháng 11/2026 (Đã chốt)',
                ),
              ],
              selected: _selectedMonth,
              onSelected: (v) => setState(() => _selectedMonth = v),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  // Thẻ tổng thực nhận phiếu lương
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Phiếu lương · $_selectedMonth',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: isCurrentMonth ? 'Đang tổng hợp' : 'Đã chốt',
                              tone: isCurrentMonth
                                  ? SpaBadgeTone.warning
                                  : SpaBadgeTone.solidGold,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          SpaFormatters.vnd(netTakeHome > 0 ? netTakeHome : 0),
                          style: SpaTypography.kpiValue.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.position} · $branchName · Đơn giá ${SpaFormatters.vnd(user.hourlyRate)}/giờ',
                          style: SpaTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. Các khoản thu nhập
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '1. Thu nhập & phụ cấp',
                          style: SpaTypography.sectionTitle,
                        ),
                        const SizedBox(height: 8),
                        _MetricRow(
                          'Lương công theo giờ',
                          SpaFormatters.vnd(regularPay),
                        ),
                        _MetricRow(
                          'Tiền tăng ca đã duyệt (150%)',
                          SpaFormatters.vnd(overtimePay),
                        ),
                        _MetricRow(
                          'Phụ cấp ăn ca / ca phát sinh',
                          SpaFormatters.vnd(allowancePay),
                        ),
                        const Divider(height: 18),
                        _MetricRow(
                          'Tổng thu nhập trước khấu trừ',
                          SpaFormatters.vnd(grossIncome),
                          bold: true,
                          valueColor: SpaColors.goldDeep,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Các khoản phạt theo từng loại & tạm ứng
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                '2. Chi tiết các khoản phạt & khấu trừ',
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: totalPenalty > 0
                                  ? '-${SpaFormatters.vnd(totalPenalty)}'
                                  : 'Không phạt',
                              tone: totalPenalty > 0
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _MetricRow(
                          'Phạt đi trễ (${lateCount > 0 ? lateCount : 1} lần)',
                          '-${SpaFormatters.vnd(latePenalty)}',
                          valueColor:
                              latePenalty > 0 ? SpaColors.error : null,
                        ),
                        _MetricRow(
                          'Phạt về sớm ($earlyCount lần)',
                          earlyPenalty > 0
                              ? '-${SpaFormatters.vnd(earlyPenalty)}'
                              : '0đ',
                          valueColor:
                              earlyPenalty > 0 ? SpaColors.error : null,
                        ),
                        _MetricRow(
                          'Phạt quên chấm công ($missingOutCount lần)',
                          missingPunchPenalty > 0
                              ? '-${SpaFormatters.vnd(missingPunchPenalty)}'
                              : '0đ',
                          valueColor: missingPunchPenalty > 0
                              ? SpaColors.error
                              : null,
                        ),
                        const _MetricRow(
                          'Phạt vi phạm quy trình / đồng phục',
                          '0đ',
                        ),
                        if (shiftDeductions > 0)
                          _MetricRow(
                            'Khấu trừ khác theo ca',
                            '-${SpaFormatters.vnd(shiftDeductions)}',
                            valueColor: SpaColors.error,
                          ),
                        const Divider(height: 18),
                        _MetricRow(
                          'Tổng tiền phạt các loại',
                          '-${SpaFormatters.vnd(totalPenalty)}',
                          bold: true,
                          valueColor: SpaColors.error,
                        ),
                        _MetricRow(
                          'Đã ứng lương trong $_selectedMonth',
                          advancedInMonth > 0
                              ? '-${SpaFormatters.vnd(advancedInMonth)}'
                              : '0đ',
                          valueColor: advancedInMonth > 0
                              ? SpaColors.warning
                              : null,
                        ),
                        const Divider(height: 18),
                        _MetricRow(
                          'Thực nhận dự kiến',
                          SpaFormatters.vnd(netTakeHome > 0 ? netTakeHome : 0),
                          bold: true,
                          valueColor: SpaColors.goldDeep,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Tổng quan công tháng
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '3. Tổng quan công $_selectedMonth',
                          style: SpaTypography.sectionTitle,
                        ),
                        const SizedBox(height: 10),
                        _MetricRow('Ca được xếp', '${allShifts.length} ca'),
                        _MetricRow(
                            'Ca đã hoàn thành', '${completedShifts.length} ca'),
                        _MetricRow(
                          'Giờ theo lịch cả tháng',
                          SpaFormatters.hours(scheduledHoursAll),
                        ),
                        _MetricRow(
                          'Giờ theo lịch của ca đã làm',
                          SpaFormatters.hours(scheduledHoursCompleted),
                        ),
                        _MetricRow(
                          'Đi trễ',
                          '$lateCount lần · ${SpaFormatters.hours(lateHours)}',
                        ),
                        _MetricRow(
                          'Về sớm',
                          '$earlyCount lần · ${SpaFormatters.hours(earlyHours)}',
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Tổng giờ làm thực tế',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            Text(
                              SpaFormatters.hours(actualWorkedHours),
                              style: SpaTypography.cardTitle.copyWith(
                                color: SpaColors.goldDeep,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    message:
                        'Ca đang diễn ra chưa tính thành tiền cuối cùng; đề xuất đổi lương chờ Chủ duyệt chưa ảnh hưởng phiếu lương hiện tại (QD18/LG02).',
                  ),
                  const SizedBox(height: 14),
                  SpaButton(
                    label: 'Xem chi tiết theo ngày',
                    icon: Icons.calendar_view_day_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _DailyPayrollDetailScreen(
                            records: allShifts
                                .where((s) => !s.scheduledStart.isAfter(now))
                                .toList(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyPayrollDetailScreen extends StatelessWidget {
  const _DailyPayrollDetailScreen({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final now = SpaAppScope.of(context).demoNow;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Chi tiết theo ngày',
              subtitle: 'Tháng 12/2026 · Mức chính sách đang hiệu lực',
            ),
            Expanded(
              child: records.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Chưa có dữ liệu công theo ngày',
                      description: 'Dữ liệu công từng ca sẽ hiển thị tại đây.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final rec = records[idx];
                        final inProgress = rec.isInProgressAt(now);
                        final missingOut = rec.isMissingCheckOutAt(now);

                        return SpaCard(
                          padding: EdgeInsets.zero,
                          child: ExpansionTile(
                            initiallyExpanded: idx == 0,
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              14,
                              0,
                              14,
                              14,
                            ),
                            shape: const Border(),
                            title: Text(
                              '${SpaFormatters.weekdayVi(rec.date)} · ${SpaFormatters.date(rec.date)}',
                              style: SpaTypography.cardTitle,
                            ),
                            subtitle: Text(
                              '${rec.shiftType.label} · ${rec.statusAt(now)}',
                              style: SpaTypography.caption,
                            ),
                            trailing: Text(
                              inProgress || missingOut
                                  ? 'Chưa chốt'
                                  : SpaFormatters.vnd(rec.estimatedTotalPay),
                              style: SpaTypography.cardTitle.copyWith(
                                color: missingOut
                                    ? SpaColors.error
                                    : SpaColors.goldDeep,
                              ),
                            ),
                            children: [
                              const Divider(),
                              const SizedBox(height: 6),
                              _MetricRow(
                                'Giờ theo lịch',
                                SpaFormatters.hours(rec.scheduledHours),
                              ),
                              _MetricRow(
                                'Giờ làm thực tế',
                                inProgress || missingOut
                                    ? 'Đang ghi nhận'
                                    : SpaFormatters.hours(
                                        rec.regularWorkedHours,
                                      ),
                              ),
                              _MetricRow(
                                'Tăng ca đã duyệt',
                                '${rec.approvedOvertimeMinutes} phút',
                              ),
                              const Divider(height: 16),
                              _MetricRow(
                                'Đơn giá lương giờ',
                                '${SpaFormatters.vnd(rec.hourlyRateSnapshot)}/giờ',
                              ),
                              _MetricRow(
                                'Tiền công theo giờ',
                                inProgress || missingOut
                                    ? '—'
                                    : SpaFormatters.vnd(rec.regularPay),
                              ),
                              _MetricRow(
                                'Tiền tăng ca (150%)',
                                SpaFormatters.vnd(rec.overtimePay),
                              ),
                              _MetricRow(
                                rec.shiftType == ShiftType.extra
                                    ? 'Phụ cấp ca phát sinh'
                                    : 'Phụ cấp ăn ca',
                                SpaFormatters.vnd(rec.allowanceAmount),
                              ),
                              _MetricRow(
                                'Khấu trừ / phạt',
                                SpaFormatters.vnd(rec.deductionAmount),
                              ),
                              const Divider(height: 16),
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Thực nhận tạm tính',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  Text(
                                    inProgress || missingOut
                                        ? 'Chờ hoàn tất ca'
                                        : SpaFormatters.vnd(
                                            rec.estimatedTotalPay,
                                          ),
                                    style: SpaTypography.cardTitle.copyWith(
                                      color: SpaColors.goldDeep,
                                    ),
                                  ),
                                ],
                              ),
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
}

class _MetricRow extends StatelessWidget {
  const _MetricRow(
    this.label,
    this.value, {
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? SpaTypography.cardTitle : SpaTypography.bodySecondary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: (bold ? SpaTypography.cardTitle : SpaTypography.bodyMedium)
                .copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
