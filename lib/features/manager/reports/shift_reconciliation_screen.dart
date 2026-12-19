import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_confirm_sheet.dart';
import '../../../core/widgets/spa_date_picker.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_filter_chips.dart';
import '../../../core/widgets/spa_kpi_card.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../models/manager_ops_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';
import 'operation_audit_log_screen.dart';

/// QL12 (3/4) – Đối soát ca (tham chiếu doisoat.png, hệ vàng–kem, khóa CN Quận 3)
/// Lễ tân chốt ca (bản chụp bất biến); Quản lý đối chiếu tiền mặt, chứng từ & bill đã xóa.
class ShiftReconciliationScreen extends StatefulWidget {
  const ShiftReconciliationScreen({super.key});

  @override
  State<ShiftReconciliationScreen> createState() =>
      _ShiftReconciliationScreenState();
}

class _ShiftReconciliationScreenState extends State<ShiftReconciliationScreen> {
  late SpaDateSelection _dateSelection;
  String _shiftFilter = 'all'; // all | Ca 1 | Ca 2
  ReconciliationStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _dateSelection = SpaDateSelection(
      isRange: true,
      startDate: DateTime(2026, 12, 14),
      endDate: DateTime(2026, 12, 17),
    );
  }

  bool _matchesDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final start = DateTime(
      _dateSelection.startDate.year,
      _dateSelection.startDate.month,
      _dateSelection.startDate.day,
    );
    final end = DateTime(
      _dateSelection.endDate.year,
      _dateSelection.endDate.month,
      _dateSelection.endDate.day,
    );
    return !d.isBefore(start) && !d.isAfter(end);
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final allInRange = state.scopedReconciliations
        .where((r) => _matchesDate(r.date))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final varianceCount = allInRange
        .where((r) => r.status == ReconciliationStatus.variance)
        .length;
    final balancedCount = allInRange
        .where((r) => r.status == ReconciliationStatus.balanced)
        .length;
    final unclosedCount = allInRange
        .where((r) => r.status == ReconciliationStatus.unclosed)
        .length;

    final filtered = allInRange.where((r) {
      if (_shiftFilter != 'all' && r.shiftName != _shiftFilter) return false;
      if (_statusFilter != null && r.status != _statusFilter) return false;
      return true;
    }).toList();

    // Nhóm theo ngày giảm dần
    final grouped = <String, List<ShiftReconciliationRecord>>{};
    for (final rec in filtered) {
      final key = SpaFormatters.date(rec.date);
      grouped.putIfAbsent(key, () => []).add(rec);
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Đối soát ca',
              subtitle: '$branchName · phạm vi khóa cố định',
              trailing: SpaStatusBadge(
                label: branchName,
                tone: SpaBadgeTone.active,
                icon: Icons.location_on_outlined,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showSpaDateSelectionSheet(
                          context: context,
                          initial: _dateSelection,
                        );
                        if (picked != null) {
                          setState(() => _dateSelection = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: SpaColors.cardSurface,
                          borderRadius: BorderRadius.circular(
                            SpaSpacing.radiusMd,
                          ),
                          border: Border.all(color: SpaColors.goldBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _dateSelection.displayLabel,
                                style: SpaTypography.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: SpaColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'all', label: 'Tất cả ca'),
                SpaFilterChipItem(value: 'Ca 1', label: 'Ca 1 (08:30–14:00)'),
                SpaFilterChipItem(value: 'Ca 2', label: 'Ca 2 (13:30–19:00)'),
              ],
              selected: _shiftFilter,
              onSelected: (v) => setState(() => _shiftFilter = v),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SpaKpiCard(
                    icon: Icons.error_outline_rounded,
                    label: 'Cần kiểm tra',
                    value: '$varianceCount',
                    valueColor: SpaColors.error,
                    onTap: () => setState(() {
                      _statusFilter =
                          _statusFilter == ReconciliationStatus.variance
                              ? null
                              : ReconciliationStatus.variance;
                    }),
                  ),
                  const SizedBox(width: 8),
                  SpaKpiCard(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Đã cân',
                    value: '$balancedCount',
                    valueColor: SpaColors.goldDeep,
                    onTap: () => setState(() {
                      _statusFilter =
                          _statusFilter == ReconciliationStatus.balanced
                              ? null
                              : ReconciliationStatus.balanced;
                    }),
                  ),
                  const SizedBox(width: 8),
                  SpaKpiCard(
                    icon: Icons.schedule_rounded,
                    label: 'Chưa chốt',
                    value: '$unclosedCount',
                    valueColor: SpaColors.warning,
                    onTap: () => setState(() {
                      _statusFilter =
                          _statusFilter == ReconciliationStatus.unclosed
                              ? null
                              : ReconciliationStatus.unclosed;
                    }),
                  ),
                ],
              ),
            ),
            if (_statusFilter != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Đang lọc: ${_statusFilter!.label}',
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.goldDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _statusFilter = null),
                      child: const Text('Bỏ lọc'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Không có phiên đối soát phù hợp',
                      description: 'Thử chọn khoảng ngày rộng hơn hoặc bỏ lọc ca.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      children: [
                        for (final entry in grouped.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 6),
                            child: Text(
                              entry.key,
                              style: SpaTypography.label.copyWith(
                                color: SpaColors.goldDeep,
                              ),
                            ),
                          ),
                          for (final rec in entry.value) ...[
                            _ReconciliationCard(
                              record: rec,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ShiftReconciliationDetailScreen(
                                    record: rec,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                        const SizedBox(height: 4),
                        SpaCard(
                          color: SpaColors.surfaceWarm,
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: SpaColors.goldDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Lễ tân lập phiếu chốt ca (bất biến); Quản lý đối chiếu tiền mặt thực đếm, chứng từ chi và bill đã xóa tại $branchName.',
                                  style: SpaTypography.caption,
                                ),
                              ),
                            ],
                          ),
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

class _ReconciliationCard extends StatelessWidget {
  const _ReconciliationCard({
    required this.record,
    required this.onTap,
  });

  final ShiftReconciliationRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (badgeLabel, badgeTone) = switch (record.status) {
      ReconciliationStatus.variance => (
          'Chênh ${SpaFormatters.vndSigned(record.variance)}',
          SpaBadgeTone.error,
        ),
      ReconciliationStatus.balanced => ('Khớp tiền', SpaBadgeTone.active),
      ReconciliationStatus.unclosed => ('Chưa chốt ca', SpaBadgeTone.warning),
    };

    return SpaCard(
      onTap: onTap,
      borderColor: record.status == ReconciliationStatus.variance
          ? SpaColors.error.withValues(alpha: 0.45)
          : SpaColors.goldBorder,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: record.status == ReconciliationStatus.variance
                  ? SpaColors.errorBg
                  : SpaColors.goldTint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              record.status == ReconciliationStatus.variance
                  ? Icons.warning_amber_rounded
                  : Icons.point_of_sale_rounded,
              color: record.status == ReconciliationStatus.variance
                  ? SpaColors.error
                  : SpaColors.goldDeep,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.shiftName} · ${record.shiftHours}',
                  style: SpaTypography.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Lễ tân ${record.receptionistName}',
                  style: SpaTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                SpaStatusBadge(label: badgeLabel, tone: badgeTone),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Xem chi tiết',
                style: SpaTypography.caption.copyWith(
                  color: SpaColors.goldDeep,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: SpaColors.goldDeep,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Màn hình Chi tiết đối soát ca (Step 3 của doisoat.png)
class ShiftReconciliationDetailScreen extends StatelessWidget {
  const ShiftReconciliationDetailScreen({super.key, required this.record});

  final ShiftReconciliationRecord record;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(record.branchId);
    final (badgeLabel, badgeTone) = switch (record.status) {
      ReconciliationStatus.variance => (
          'Chênh ${SpaFormatters.vndSigned(record.variance)}',
          SpaBadgeTone.error,
        ),
      ReconciliationStatus.balanced => ('Khớp tiền', SpaBadgeTone.active),
      ReconciliationStatus.unclosed => ('Chưa chốt ca', SpaBadgeTone.warning),
    };

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết đối soát · ${record.shiftName}',
              subtitle: '$branchName · ${SpaFormatters.date(record.date)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: SpaColors.goldTint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: SpaColors.goldDeep,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$branchName · ${SpaFormatters.date(record.date)}',
                                style: SpaTypography.cardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Lễ tân ${record.receptionistName} · ${record.shiftHours}',
                                style: SpaTypography.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        SpaStatusBadge(label: badgeLabel, tone: badgeTone),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bảng tính tiền mặt trong két
                  SpaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MoneyRow(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Tiền đầu ca',
                          value: '+${SpaFormatters.vnd(record.openingCash)}',
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.payments_outlined,
                          label: 'Tiền mặt thu trong ca',
                          subtitle: 'Gồm tiền cọc tiền mặt thực thu trong ca',
                          value: '+${SpaFormatters.vnd(record.cashCollected)}',
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.undo_rounded,
                          label: 'Hoàn tiền mặt',
                          value: record.cashRefunded > 0
                              ? '-${SpaFormatters.vnd(record.cashRefunded)}'
                              : '0đ',
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.shopping_bag_outlined,
                          label: 'Chi trong ca',
                          subtitle: record.expenseVoucherCode != null
                              ? 'Phiếu ${record.expenseVoucherCode}'
                              : null,
                          value: record.cashExpenses > 0
                              ? '-${SpaFormatters.vnd(record.cashExpenses)}'
                              : '0đ',
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: const BoxDecoration(
                            gradient: SpaColors.goldButtonGradient,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calculate_outlined,
                                size: 18,
                                color: SpaColors.textOnGold,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tiền mặt dự kiến',
                                  style: SpaTypography.cardTitle.copyWith(
                                    color: SpaColors.textOnGold,
                                  ),
                                ),
                              ),
                              Text(
                                SpaFormatters.vnd(record.expectedCash),
                                style: SpaTypography.cardTitle.copyWith(
                                  color: SpaColors.textOnGold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _MoneyRow(
                          icon: Icons.fact_check_outlined,
                          label: 'Tiền mặt thực đếm',
                          value: record.status == ReconciliationStatus.unclosed
                              ? 'Chưa chốt (tạm tính ${SpaFormatters.vnd(record.countedCash)})'
                              : SpaFormatters.vnd(record.countedCash),
                          bold: true,
                        ),
                        const Divider(height: 1),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: record.variance != 0
                                ? SpaColors.errorBg
                                : SpaColors.surfaceWarm,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(SpaSpacing.radiusLg),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                record.variance != 0
                                    ? Icons.warning_amber_rounded
                                    : Icons.verified_outlined,
                                size: 18,
                                color: record.variance != 0
                                    ? SpaColors.error
                                    : SpaColors.goldDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Chênh lệch',
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: record.variance != 0
                                        ? SpaColors.error
                                        : SpaColors.goldDeep,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                record.variance == 0
                                    ? '0đ · Khớp'
                                    : SpaFormatters.vndSigned(record.variance),
                                style: SpaTypography.cardTitle.copyWith(
                                  color: record.variance != 0
                                      ? SpaColors.error
                                      : SpaColors.goldDeep,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Không cộng vào tiền mặt dự kiến',
                    style: SpaTypography.sectionTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  SpaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MoneyRow(
                          icon: Icons.account_balance_outlined,
                          label: 'Chuyển khoản',
                          subtitle: 'Không nằm trong két tiền mặt',
                          value: SpaFormatters.vnd(
                            record.bankTransferCollected,
                          ),
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.local_offer_outlined,
                          label: 'Voucher / Giảm giá',
                          subtitle: 'Đã trừ trực tiếp trên hóa đơn',
                          value: SpaFormatters.vnd(record.voucherDiscount),
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.swap_horiz_rounded,
                          label: record.handedOverBillCode != null
                              ? 'Bill bàn giao chưa thu ${record.handedOverBillCode}'
                              : 'Bill bàn giao chưa thu',
                          subtitle: 'Chuyển ca sau tiếp tục thu',
                          value: SpaFormatters.vnd(
                            record.handedOverUnpaidAmount,
                          ),
                        ),
                        const Divider(height: 1),
                        _MoneyRow(
                          icon: Icons.delete_sweep_outlined,
                          label: record.deletedBillCode != null
                              ? 'Bill đã xóa – chờ đối soát (${record.deletedBillCode})'
                              : 'Bill đã xóa – chờ đối soát',
                          subtitle:
                              '0đ doanh thu · tiền đã thu tách riêng chờ đối soát (QD10)',
                          value: SpaFormatters.vnd(
                            record.deletedBillPendingAmount,
                          ),
                          valueColor: record.deletedBillPendingAmount > 0
                              ? SpaColors.error
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Xem chứng từ',
                          icon: Icons.attach_file_rounded,
                          variant: SpaButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ReconciliationVouchersScreen(record: record),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaButton(
                          label: 'Phiếu chốt ca',
                          icon: Icons.description_outlined,
                          onPressed: () => _showShiftSnapshotSheet(
                            context,
                            branchName,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showShiftSnapshotSheet(BuildContext context, String branchName) {
    showSpaBottomSheet<void>(
      context: context,
      title: 'Phiếu chốt ca · ${record.shiftName}',
      subtitle:
          '$branchName · ${SpaFormatters.date(record.date)} · Bản chụp bất biến',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaCard(
            color: SpaColors.surfaceWarm,
            child: Column(
              children: [
                _KvRow('Người chốt ca', 'Lễ tân ${record.receptionistName}'),
                _KvRow('Khung giờ', record.shiftHours),
                _KvRow(
                  'Trạng thái',
                  record.status.label,
                ),
                _KvRow(
                  'Tiền mặt dự kiến',
                  SpaFormatters.vnd(record.expectedCash),
                ),
                _KvRow(
                  'Tiền mặt thực đếm',
                  SpaFormatters.vnd(record.countedCash),
                ),
                _KvRow(
                  'Chênh lệch',
                  record.variance == 0
                      ? '0đ (Khớp)'
                      : SpaFormatters.vndSigned(record.variance),
                ),
                _KvRow(
                  'Chuyển khoản',
                  SpaFormatters.vnd(record.bankTransferCollected),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Phiếu chốt ca lưu lại bản chụp cố định tại thời điểm bàn giao. Nếu có sai lệch, Quản lý đối chiếu chứng từ và Nhật ký vận hành (không sửa đè phiếu cũ).',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 12),
          SpaButton(
            label: 'Đóng',
            variant: SpaButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Màn hình Chứng từ & cần kiểm tra (Step 4 của doisoat.png)
class ReconciliationVouchersScreen extends StatelessWidget {
  const ReconciliationVouchersScreen({super.key, required this.record});

  final ShiftReconciliationRecord record;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(record.branchId);

    BillRecord? deletedBill;
    if (record.deletedBillCode != null) {
      for (final b in state.scopedBills) {
        if (b.code == record.deletedBillCode) {
          deletedBill = b;
          break;
        }
      }
    }

    BillRecord? handedOverBill;
    if (record.handedOverBillCode != null) {
      for (final b in state.scopedBills) {
        if (b.code == record.handedOverBillCode) {
          handedOverBill = b;
          break;
        }
      }
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chứng từ & cần kiểm tra',
              subtitle:
                  '$branchName · ${record.shiftName} · ${SpaFormatters.date(record.date)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.badge_outlined,
                          color: SpaColors.goldDeep,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$branchName · ${record.shiftName} · ${SpaFormatters.date(record.date)}',
                                style: SpaTypography.cardTitle,
                              ),
                              Text(
                                'Lễ tân ${record.receptionistName}',
                                style: SpaTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (record.cashExpenses > 0) ...[
                    _VoucherItemCard(
                      icon: Icons.receipt_outlined,
                      iconBg: SpaColors.goldTint,
                      iconColor: SpaColors.goldDeep,
                      title:
                          'Chi trong ca · ${SpaFormatters.vnd(record.cashExpenses)}',
                      subtitle:
                          '${record.expenseVoucherCode ?? 'Phiếu chi'} · ${record.expenseNote ?? 'Chi phục vụ vận hành'}',
                      actionLabel: 'Xem chứng từ',
                      onTap: () => showSpaBottomSheet<void>(
                        context: context,
                        title:
                            'Phiếu chi ${record.expenseVoucherCode ?? 'PC'}',
                        subtitle:
                            '$branchName · ${SpaFormatters.date(record.date)}',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _KvRow(
                              'Số tiền chi',
                              SpaFormatters.vnd(record.cashExpenses),
                            ),
                            _KvRow(
                              'Nội dung',
                              record.expenseNote ?? 'Chi tại quầy',
                            ),
                            _KvRow(
                              'Người lập',
                              'Lễ tân ${record.receptionistName}',
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: SpaColors.surfaceWarm,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: SpaColors.goldBorder),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    color: SpaColors.goldDeep,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Ảnh hóa đơn đính kèm: hoa_don_chi_quay.jpg (đã lưu)',
                                      style: SpaTypography.caption,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (record.deletedBillCode != null) ...[
                    _VoucherItemCard(
                      icon: Icons.delete_outline_rounded,
                      iconBg: SpaColors.errorBg,
                      iconColor: SpaColors.error,
                      title: 'Bill đã xóa ${record.deletedBillCode}',
                      subtitle: deletedBill != null
                          ? '${deletedBill.deletedBy ?? 'Lễ tân'} · Lý do: ${deletedBill.deleteReason ?? 'Không có'}\n${deletedBill.managerVerified ? 'Quản lý đã xác nhận kiểm tra' : 'Chờ Quản lý kiểm tra trong Nhật ký'}'
                          : 'Bill đã xóa chờ đối soát (0đ doanh thu)',
                      actionLabel: 'Xem bill gốc',
                      onTap: () => showSpaBottomSheet<void>(
                        context: context,
                        title: 'Bill đã xóa · ${record.deletedBillCode}',
                        subtitle: '0đ doanh thu · tách riêng chờ đối soát',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _KvRow(
                              'Khách hàng',
                              deletedBill?.customerName ?? 'Chị Hải Yến',
                            ),
                            _KvRow(
                              'Dịch vụ',
                              deletedBill?.serviceSummary ??
                                  'Massage toàn thân tinh dầu',
                            ),
                            _KvRow(
                              'Tiền gốc trên bill',
                              SpaFormatters.vnd(
                                deletedBill?.netTotal ??
                                    record.deletedBillPendingAmount,
                              ),
                            ),
                            _KvRow(
                              'Lý do xóa',
                              deletedBill?.deleteReason ?? 'Lập trùng hóa đơn',
                            ),
                            _KvRow(
                              'Xác nhận Quản lý',
                              (deletedBill?.managerVerified ?? false)
                                  ? 'Đã kiểm tra'
                                  : 'Chưa kiểm tra',
                            ),
                            const SizedBox(height: 12),
                            if (deletedBill != null &&
                                !deletedBill.managerVerified)
                              SpaButton(
                                label: 'Xác nhận đã kiểm tra',
                                icon: Icons.verified_outlined,
                                onPressed: () {
                                  state.verifyDeletedBillByManager(
                                    deletedBill!.code,
                                  );
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Đã ghi nhận Quản lý kiểm tra bill ${deletedBill.code} (độc lập với Chủ Spa).',
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (record.handedOverBillCode != null &&
                      record.handedOverUnpaidAmount > 0) ...[
                    _VoucherItemCard(
                      icon: Icons.swap_horiz_rounded,
                      iconBg: SpaColors.goldTint,
                      iconColor: SpaColors.goldDeep,
                      title:
                          'Bill bàn giao ${record.handedOverBillCode} · ${SpaFormatters.vnd(record.handedOverUnpaidAmount)}',
                      subtitle: 'Chưa thu đủ trong ca · chuyển Ca sau thu tiếp',
                      actionLabel: 'Xem bill',
                      onTap: () => showSpaBottomSheet<void>(
                        context: context,
                        title: 'Bill bàn giao ${record.handedOverBillCode}',
                        subtitle: 'Khách còn đang sử dụng dịch vụ qua giao ca',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _KvRow(
                              'Khách hàng',
                              handedOverBill?.customerName ?? 'Nguyễn Thu An',
                            ),
                            _KvRow(
                              'Dịch vụ',
                              handedOverBill?.serviceSummary ??
                                  'Gội đầu dưỡng sinh · Massage cổ vai gáy',
                            ),
                            _KvRow(
                              'Tổng bill',
                              SpaFormatters.vnd(
                                handedOverBill?.netTotal ?? 350000,
                              ),
                            ),
                            _KvRow(
                              'Đã thu / cọc',
                              SpaFormatters.vnd(
                                handedOverBill?.paidAmount ?? 120000,
                              ),
                            ),
                            _KvRow(
                              'Còn bàn giao ca sau',
                              SpaFormatters.vnd(record.handedOverUnpaidAmount),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (record.variance != 0) ...[
                    const SizedBox(height: 4),
                    SpaCard(
                      color: SpaColors.errorBg,
                      borderColor: SpaColors.error.withValues(alpha: 0.45),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: SpaColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Chênh ${SpaFormatters.vnd(record.variance.abs())}: đối chiếu chứng từ chi, bill đã xóa và tiền thực đếm tại quầy.',
                              style: SpaTypography.bodyMedium.copyWith(
                                color: SpaColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  SpaButton(
                    label: 'Xem nhật ký thao tác',
                    icon: Icons.history_rounded,
                    variant: SpaButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OperationAuditLogScreen(
                          initialCategory: 'Hóa đơn',
                        ),
                      ),
                    ),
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

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.bold = false,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 17, color: SpaColors.goldDeep),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: bold ? SpaTypography.bodyMedium : SpaTypography.body,
                  maxLines: 2,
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
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: Text(
              value,
              style: (bold ? SpaTypography.cardTitle : SpaTypography.bodyMedium)
                  .copyWith(color: valueColor ?? SpaColors.textPrimary),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoucherItemCard extends StatelessWidget {
  const _VoucherItemCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 19),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: SpaTypography.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SpaStatusBadge(
            label: '$actionLabel ›',
            tone: SpaBadgeTone.active,
          ),
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(label, style: SpaTypography.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: SpaTypography.bodyMedium,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
