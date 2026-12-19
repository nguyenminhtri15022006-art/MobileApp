import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/reception_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// LT07 – Phiếu chốt ca của Lễ tân (phieuchotca.png đủ 3 phần cuộn + Chi tiết chi + Chi tiết bàn giao + Modal xác nhận bất biến)
class ShiftClosingScreen extends StatefulWidget {
  const ShiftClosingScreen({super.key});

  @override
  State<ShiftClosingScreen> createState() => _ShiftClosingScreenState();
}

class _ShiftClosingScreenState extends State<ShiftClosingScreen> {
  static const int _openingCash = 1000000;
  final _countedCashCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _countedCashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final now = state.demoNow;
    final closedSnap = state.scopedShiftClosings.isNotEmpty
        ? state.scopedShiftClosings.first
        : null;

    final paidBills = state.scopedBills
        .where((b) => !b.isDeleted && b.isPaid)
        .toList();
    final unpaidBills = state.scopedBills
        .where((b) => !b.isDeleted && !b.isPaid)
        .toList();
    final deletedBills = state.scopedBills.where((b) => b.isDeleted).toList();
    final expenses = state.scopedShiftExpenses;
    final depositEvents = state.scopedShiftDepositEvents;

    final cashServiceCollected = paidBills
        .where((b) => b.paymentMethod == 'Tiền mặt')
        .fold<int>(0, (s, b) => s + (b.netTotal - b.depositAmount).clamp(0, b.netTotal)) +
        400000; // tiền mặt thu ca trước đó trong sáng
    final bankServiceCollected = paidBills
        .where((b) => b.paymentMethod != 'Tiền mặt')
        .fold<int>(0, (s, b) => s + (b.netTotal - b.depositAmount).clamp(0, b.netTotal));
    final newDepositsBank = depositEvents
        .where((d) => !d.isRefund && d.methodLabel == 'Chuyển khoản')
        .fold<int>(0, (s, d) => s + d.amount);
    final cashDepositRefunded = depositEvents
        .where((d) => d.isRefund && d.methodLabel == 'Tiền mặt')
        .fold<int>(0, (s, d) => s + d.amount);
    final cashExpenses = expenses.fold<int>(0, (s, e) => s + e.amount);

    final expectedCash =
        _openingCash + cashServiceCollected - cashDepositRefunded - cashExpenses;
    if (!_initialized) {
      _countedCashCtrl.text = '$expectedCash';
      _initialized = true;
    }

    final countedCash = closedSnap?.countedCash ??
        (int.tryParse(_countedCashCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            expectedCash);
    final variance = countedCash - expectedCash;
    final totalBankTransfer = bankServiceCollected + newDepositsBank;

    // Doanh thu dịch vụ hoàn thành (tách bạch với tiền thực thu theo QD11)
    final grossCompleted = paidBills.fold<int>(
          0,
          (s, b) => s + (b.grossTotal ?? b.netTotal),
        ) +
        500000;
    final totalDiscount =
        paidBills.fold<int>(0, (s, b) => s + b.discountAmount) + 100000;
    final netCompleted = grossCompleted - totalDiscount;
    final handedOverAmount =
        unpaidBills.fold<int>(0, (s, b) => s + b.remainingToCollect);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Phiếu chốt ca',
              subtitle:
                  '${SpaFormatters.date(now)} · Ca 1 (08:30–14:00) · $branchName',
              trailing: closedSnap != null
                  ? const SpaStatusBadge(
                      label: 'Đã chốt',
                      tone: SpaBadgeTone.solidGold,
                    )
                  : const SpaStatusBadge(
                      label: 'Đang mở',
                      tone: SpaBadgeTone.warning,
                    ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  if (closedSnap != null) ...[
                    SpaNoticeBanner(
                      title:
                          'Phiếu ${closedSnap.id} đã chốt lúc ${SpaFormatters.time(closedSnap.closedAt)}',
                      message:
                          'Bản chụp bất biến đã được lưu và gửi sang mục Đối soát ca của Quản lý $branchName.',
                    ),
                    const SizedBox(height: 12),
                  ],

                  // === PHẦN 1/3: TỔNG QUAN & KIỂM TIỀN MẶT + DOANH THU DỊCH VỤ HOÀN THÀNH ===
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 18,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tổng quan & kiểm tiền mặt',
                                style: SpaTypography.sectionTitle
                                    .copyWith(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _LineRow(
                          'Tiền mặt đầu ca',
                          SpaFormatters.vnd(_openingCash),
                        ),
                        _LineRow(
                          'Thu tiền mặt dịch vụ',
                          '+${SpaFormatters.vnd(cashServiceCollected)}',
                          valueColor: SpaColors.goldDeep,
                        ),
                        _LineRow(
                          'Hoàn tiền cọc (tiền mặt)',
                          cashDepositRefunded > 0
                              ? '-${SpaFormatters.vnd(cashDepositRefunded)}'
                              : '0đ',
                          valueColor: SpaColors.error,
                        ),
                        _LineRow(
                          'Chi tiền mặt trong ca',
                          cashExpenses > 0
                              ? '-${SpaFormatters.vnd(cashExpenses)}'
                              : '0đ',
                          valueColor: SpaColors.error,
                        ),
                        const Divider(height: 14),
                        _LineRow(
                          'Tiền mặt cuối ca (dự kiến)',
                          SpaFormatters.vnd(expectedCash),
                          bold: true,
                        ),
                        const SizedBox(height: 8),
                        if (closedSnap == null)
                          SpaTextField(
                            label: 'Tiền mặt cuối ca (thực tế kiểm đếm)',
                            controller: _countedCashCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          )
                        else
                          _LineRow(
                            'Tiền mặt cuối ca (kiểm đếm)',
                            SpaFormatters.vnd(closedSnap.countedCash),
                            bold: true,
                          ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: variance == 0
                                ? SpaColors.surfaceWarm
                                : SpaColors.errorBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Chênh lệch két tiền mặt',
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: variance == 0
                                        ? SpaColors.goldDeep
                                        : SpaColors.error,
                                  ),
                                ),
                              ),
                              Text(
                                variance == 0
                                    ? '0đ · Khớp'
                                    : SpaFormatters.vndSigned(variance),
                                style: SpaTypography.cardTitle.copyWith(
                                  color: variance == 0
                                      ? SpaColors.goldDeep
                                      : SpaColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 18),
                        _LineRow(
                          'Chuyển khoản thu được',
                          SpaFormatters.vnd(totalBankTransfer),
                          subtitle:
                              'Dịch vụ ${SpaFormatters.vnd(bankServiceCollected)} + Cọc mới ${SpaFormatters.vnd(newDepositsBank)}',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.bar_chart_rounded,
                              size: 18,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Doanh thu dịch vụ hoàn thành',
                                style: SpaTypography.sectionTitle
                                    .copyWith(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _LineRow(
                          'Doanh thu gộp (giá gốc)',
                          SpaFormatters.vnd(grossCompleted),
                        ),
                        _LineRow(
                          'Ưu đãi / Voucher đã áp dụng',
                          '-${SpaFormatters.vnd(totalDiscount)}',
                          valueColor: SpaColors.error,
                        ),
                        const Divider(height: 14),
                        _LineRow(
                          'Giá trị dịch vụ sau giảm',
                          SpaFormatters.vnd(netCompleted),
                          bold: true,
                          valueColor: SpaColors.goldDeep,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // === PHẦN 2/3: THU TRONG CA & TIỀN CỌC / HOÀN TIỀN ===
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 18,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Thu trong ca (tiền thực thu)',
                                style: SpaTypography.sectionTitle
                                    .copyWith(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _LineRow(
                          'Thu tiền dịch vụ (thực thu)',
                          SpaFormatters.vnd(
                            cashServiceCollected + bankServiceCollected,
                          ),
                          subtitle:
                              'Tiền mặt ${SpaFormatters.vnd(cashServiceCollected)} · CK ${SpaFormatters.vnd(bankServiceCollected)}',
                        ),
                        _LineRow(
                          'Thu tiền cọc mới (Chuyển khoản)',
                          SpaFormatters.vnd(newDepositsBank),
                        ),
                        const Divider(height: 14),
                        _LineRow(
                          'Tổng thu trong ca (tiền vào)',
                          SpaFormatters.vnd(
                            cashServiceCollected +
                                bankServiceCollected +
                                newDepositsBank,
                          ),
                          bold: true,
                          valueColor: SpaColors.goldDeep,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Lưu ý: Cọc nhận từ ca trước chỉ để khấu trừ trên bill, không cộng lại vào thực thu ca này. Cọc bị giữ do khách vắng mặt (No-show) không hiển thị là hoàn tiền mặt.',
                          style: SpaTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tiền cọc & hoàn tiền trong ca',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 8),
                        for (final ev in depositEvents) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${ev.bookingCode} · ${ev.label}',
                                      style: SpaTypography.bodyMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${ev.methodLabel} · ${SpaFormatters.dateTime(ev.timestamp)}',
                                      style: SpaTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                ev.isRefund
                                    ? '-${SpaFormatters.vnd(ev.amount)}'
                                    : '+${SpaFormatters.vnd(ev.amount)}',
                                style: SpaTypography.bodyMedium.copyWith(
                                  color: ev.isRefund
                                      ? SpaColors.error
                                      : SpaColors.goldDeep,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 14),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // === PHẦN 3/3: CHI TRONG CA, BÀN GIAO CA 2 & BILL ĐÃ XÓA ===
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Chi trong ca (${SpaFormatters.vnd(cashExpenses)})',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            if (closedSnap == null)
                              TextButton.icon(
                                onPressed: () => _openAddExpenseSheet(context),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Thêm chi'),
                              ),
                          ],
                        ),
                        for (final exp in expenses) ...[
                          InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    _ShiftExpenseDetailScreen(expense: exp),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.receipt_outlined,
                                    size: 16,
                                    color: SpaColors.goldDeep,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          exp.title,
                                          style: SpaTypography.bodyMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${SpaFormatters.vnd(exp.amount)} · ${exp.voucherNote}',
                                          style: SpaTypography.caption,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: SpaColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(height: 8),
                        ],
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: SpaColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Tiền mặt bàn giao Ca 2',
                                  style: SpaTypography.bodyMedium,
                                ),
                              ),
                              Text(
                                SpaFormatters.vnd(countedCash),
                                style: SpaTypography.cardTitle.copyWith(
                                  color: SpaColors.goldDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lượt chưa hoàn thành bàn giao Ca 2
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lượt chưa hoàn thành bàn giao Ca 2 (${unpaidBills.length})',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 8),
                        if (unpaidBills.isEmpty)
                          const Text(
                            'Không có lượt chưa thanh toán bàn giao sang Ca 2.',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final b in unpaidBills) ...[
                            InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      _HandoverTurnDetailScreen(bill: b),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${b.customerName} · ${b.code}',
                                            style: SpaTypography.bodyMedium,
                                          ),
                                          Text(
                                            '${b.serviceSummary} · Còn thu ở Ca 2',
                                            style: SpaTypography.caption,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      SpaFormatters.vnd(b.remainingToCollect),
                                      style: SpaTypography.cardTitle.copyWith(
                                        color: SpaColors.goldDeep,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: SpaColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 8),
                          ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bill đã xóa / điều chỉnh
                  SpaCard(
                    borderColor: deletedBills.isNotEmpty
                        ? SpaColors.error.withValues(alpha: 0.45)
                        : SpaColors.goldBorder,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bill đã xóa / điều chỉnh (${deletedBills.length})',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 6),
                        if (deletedBills.isEmpty)
                          const Text(
                            'Không có bill đã xóa trong ca.',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final b in deletedBills) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${b.code} · ${b.customerName}',
                                        style: SpaTypography.bodyMedium,
                                      ),
                                      Text(
                                        'Lý do: ${b.deleteReason ?? ''} (Không tính vào doanh thu Ca 1)',
                                        style: SpaTypography.caption,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  SpaFormatters.vnd(b.netTotal),
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: SpaColors.error,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 12),
                          ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (closedSnap == null)
                    Row(
                      children: [
                        Expanded(
                          child: SpaButton(
                            label: 'Xem phiếu in',
                            icon: Icons.print_outlined,
                            variant: SpaButtonVariant.secondary,
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Đang mở bản xem trước phiếu chốt ca (Mô phỏng FE).',
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpaButton(
                            label: 'Xác nhận chốt ca',
                            icon: Icons.check_circle_outline_rounded,
                            onPressed: () => _openConfirmCloseModal(
                              context: context,
                              expectedCash: expectedCash,
                              countedCash: countedCash,
                              variance: variance,
                              cashServiceCollected: cashServiceCollected,
                              cashDepositRefunded: cashDepositRefunded,
                              cashExpenses: cashExpenses,
                              totalBankTransfer: totalBankTransfer,
                              grossCompleted: grossCompleted,
                              totalDiscount: totalDiscount,
                              netCompleted: netCompleted,
                              handedOverCount: unpaidBills.length,
                              handedOverAmount: handedOverAmount,
                              deletedBillCount: deletedBills.length,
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

  void _openAddExpenseSheet(BuildContext context) {
    final state = SpaAppScope.of(context);
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showSpaBottomSheet<void>(
      context: context,
      title: 'Thêm khoản chi trong ca',
      subtitle: 'Ghi nhận chi tiền mặt tại quầy có lưu chứng từ',
      child: Column(
        children: [
          SpaTextField(
            label: 'Nội dung chi',
            controller: titleCtrl,
            requiredField: true,
            hintText: 'VD: Mua nước suối đón khách',
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Số tiền (đ)',
            controller: amountCtrl,
            requiredField: true,
            keyboardType: TextInputType.number,
            hintText: '50000',
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Chứng từ / ghi chú',
            controller: noteCtrl,
            hintText: 'Mã hóa đơn hoặc ảnh đính kèm',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Lưu khoản chi',
            onPressed: () {
              final amt = int.tryParse(
                    amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;
              final err = state.addShiftExpense(
                title: titleCtrl.text,
                amount: amt,
                voucherNote: noteCtrl.text,
              );
              if (err != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(err)));
                return;
              }
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _openConfirmCloseModal({
    required BuildContext context,
    required int expectedCash,
    required int countedCash,
    required int variance,
    required int cashServiceCollected,
    required int cashDepositRefunded,
    required int cashExpenses,
    required int totalBankTransfer,
    required int grossCompleted,
    required int totalDiscount,
    required int netCompleted,
    required int handedOverCount,
    required int handedOverAmount,
    required int deletedBillCount,
  }) {
    final state = SpaAppScope.of(context);
    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận chốt ca',
      subtitle: 'Ca 1 · Bản chụp bất biến sau khi xác nhận (QD11)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LineRow('Tiền mặt (kiểm đếm)', SpaFormatters.vnd(countedCash)),
          _LineRow('Tiền mặt (dự kiến)', SpaFormatters.vnd(expectedCash)),
          _LineRow(
            'Chênh lệch',
            variance == 0 ? '0đ (Khớp)' : SpaFormatters.vndSigned(variance),
            valueColor: variance == 0 ? SpaColors.goldDeep : SpaColors.error,
            bold: true,
          ),
          _LineRow('Chuyển khoản thu được', SpaFormatters.vnd(totalBankTransfer)),
          _LineRow(
            'Lượt bàn giao Ca 2',
            '$handedOverCount lượt (${SpaFormatters.vnd(handedOverAmount)})',
          ),
          _LineRow('Bill đã xóa/điều chỉnh', '$deletedBillCount bill'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SpaButton(
                  label: 'Quay lại',
                  variant: SpaButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SpaButton(
                  label: 'Xác nhận chốt ca',
                  onPressed: () {
                    final snap = state.confirmShiftClosing(
                      shiftName: 'Ca 1',
                      openingCash: _openingCash,
                      countedCash: countedCash,
                      cashServiceCollected: cashServiceCollected,
                      cashDepositRefunded: cashDepositRefunded,
                      cashExpenses: cashExpenses,
                      bankTransferCollected: totalBankTransfer,
                      grossCompletedValue: grossCompleted,
                      totalDiscount: totalDiscount,
                      netCompletedValue: netCompleted,
                      handedOverCount: handedOverCount,
                      handedOverAmount: handedOverAmount,
                      deletedBillCount: deletedBillCount,
                    );
                    Navigator.of(context).pop();
                    if (snap != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Đã chốt ca ${snap.id} và đồng bộ sang Đối soát ca của Quản lý.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShiftExpenseDetailScreen extends StatelessWidget {
  const _ShiftExpenseDetailScreen({required this.expense});

  final ShiftExpenseItem expense;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Chi tiết khoản chi',
              subtitle: 'Chi trong ca · Lưu vết không chỉnh sửa',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LineRow('Nội dung', expense.title),
                        _LineRow(
                          'Số tiền',
                          SpaFormatters.vnd(expense.amount),
                          valueColor: SpaColors.error,
                          bold: true,
                        ),
                        _LineRow('Hình thức chi', expense.methodLabel),
                        _LineRow('Người thực hiện', expense.actorName),
                        _LineRow(
                          'Thời gian',
                          SpaFormatters.dateTime(expense.timestamp),
                        ),
                        _LineRow('Chứng từ chi', expense.voucherNote),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: const Row(
                      children: [
                        Icon(Icons.image_outlined, color: SpaColors.goldDeep),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ảnh hóa đơn đính kèm đã lưu vết (chỉ đọc).',
                            style: SpaTypography.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SpaButton(
                    label: 'Quay lại phiếu chốt ca',
                    variant: SpaButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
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

class _HandoverTurnDetailScreen extends StatelessWidget {
  const _HandoverTurnDetailScreen({required this.bill});

  final BillRecord bill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Chi tiết lượt bàn giao',
              subtitle: 'Lượt bàn giao Ca 2',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LineRow('Khách hàng', bill.customerName),
                        _LineRow('Dịch vụ', bill.serviceSummary),
                        _LineRow('Hóa đơn', bill.code),
                        _LineRow(
                          'Trạng thái',
                          bill.completedTimeLabel ?? 'Chưa hoàn thành',
                        ),
                        _LineRow(
                          'Số tiền còn phải thu',
                          SpaFormatters.vnd(bill.remainingToCollect),
                          valueColor: SpaColors.goldDeep,
                          bold: true,
                        ),
                        const _LineRow('Ca nhận bàn giao', 'Ca 2 (13:30–19:00)'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    message:
                        'Lượt này chưa tính vào thu trong Ca 1; sẽ được tiếp tục thu và hạch toán ở Ca 2 (QD11).',
                  ),
                  const SizedBox(height: 14),
                  SpaButton(
                    label: 'Quay lại phiếu chốt ca',
                    variant: SpaButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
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

class _LineRow extends StatelessWidget {
  const _LineRow(
    this.label,
    this.value, {
    this.subtitle,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? subtitle;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: bold ? SpaTypography.bodyMedium : SpaTypography.body,
                ),
                if (subtitle != null)
                  Text(subtitle!, style: SpaTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: (bold ? SpaTypography.cardTitle : SpaTypography.bodyMedium)
                .copyWith(color: valueColor ?? SpaColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
