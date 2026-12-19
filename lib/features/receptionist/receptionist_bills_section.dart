import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'shift_closing_screen.dart';

/// LT06 – Tab Bill của Lễ tân (tham chiếu bill.png, hệ vàng–kem)
/// - Có lối vào Phiếu chốt ca ngay trên đầu.
/// - 3 trạng thái: Chờ thanh toán | Đã thanh toán | Đã xóa.
/// - Xóa bill có hiệu lực ngay sau khi nhập lý do bắt buộc (QD10), không cần duyệt trước.
class ReceptionistBillsSection extends StatefulWidget {
  const ReceptionistBillsSection({super.key});

  @override
  State<ReceptionistBillsSection> createState() =>
      _ReceptionistBillsSectionState();
}

class _ReceptionistBillsSectionState extends State<ReceptionistBillsSection> {
  int _subTab = 0; // 0: Chờ thanh toán, 1: Đã thanh toán, 2: Đã xóa

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final allBills = state.scopedBills;
    final unpaid = allBills.where((b) => !b.isDeleted && !b.isPaid).toList();
    final paid = allBills.where((b) => !b.isDeleted && b.isPaid).toList();
    final deleted = allBills.where((b) => b.isDeleted).toList();

    final list = switch (_subTab) {
      0 => unpaid,
      1 => paid,
      _ => deleted,
    };

    return Column(
      children: [
        // Lối vào Phiếu chốt ca (bill.png bước 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SpaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ShiftClosingScreen(),
              ),
            ),
            color: SpaColors.surfaceWarm,
            borderColor: SpaColors.goldPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                    Icons.receipt_long_rounded,
                    color: SpaColors.textOnGold,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Phiếu chốt ca', style: SpaTypography.cardTitle),
                      Text(
                        state.scopedShiftClosings.isNotEmpty
                            ? 'Đã chốt ${state.scopedShiftClosings.first.id} (bản chụp bất biến)'
                            : 'Kiểm tiền mặt, bàn giao Ca 2 & chốt ca hiện tại',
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
                ),
              ],
            ),
          ),
        ),

        // 3 sub-tab: Chờ thanh toán | Đã thanh toán | Đã xóa
        SpaFilterChips<int>(
          items: [
            SpaFilterChipItem(
              value: 0,
              label: 'Chờ thanh toán',
              count: unpaid.length,
            ),
            SpaFilterChipItem(
              value: 1,
              label: 'Đã thanh toán',
              count: paid.length,
            ),
            SpaFilterChipItem(
              value: 2,
              label: 'Đã xóa',
              count: deleted.length,
            ),
          ],
          selected: _subTab,
          onSelected: (v) => setState(() => _subTab = v),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: list.isEmpty
              ? const SpaEmptyState(
                  icon: Icons.receipt_outlined,
                  title: 'Không có hóa đơn trong mục này',
                  description:
                      'Khi khách check-in hoặc phát sinh thanh toán, hóa đơn sẽ tự động xuất hiện.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final bill = list[idx];
                    return _BillCard(
                      bill: bill,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BillDetailScreen(billId: bill.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill, required this.onTap});

  final BillRecord bill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (badgeLabel, tone) = bill.isDeleted
        ? ('Bill đã xóa', SpaBadgeTone.error)
        : (bill.isPaid
            ? ('Đã thanh toán', SpaBadgeTone.solidGold)
            : ('Chờ thanh toán', SpaBadgeTone.warning));

    return SpaCard(
      onTap: onTap,
      borderColor: bill.isDeleted
          ? SpaColors.error.withValues(alpha: 0.45)
          : SpaColors.goldBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bill.isDeleted ? SpaColors.errorBg : SpaColors.goldTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  bill.isDeleted
                      ? Icons.delete_sweep_outlined
                      : Icons.receipt_long_outlined,
                  size: 18,
                  color: bill.isDeleted ? SpaColors.error : SpaColors.goldDeep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bill.code,
                            style: SpaTypography.cardTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SpaStatusBadge(label: badgeLabel, tone: tone),
                      ],
                    ),
                    Text(
                      '${bill.customerName} · ${bill.serviceSummary}',
                      style: SpaTypography.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 14),
          Row(
            children: [
              if (bill.depositAmount > 0 && !bill.isDeleted)
                Expanded(
                  child: Text(
                    'Đã cọc: ${SpaFormatters.vnd(bill.depositAmount)}',
                    style: SpaTypography.caption.copyWith(
                      color: SpaColors.goldDeep,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Expanded(
                  child: Text(
                    bill.isDeleted
                        ? '0đ doanh thu · chờ đối soát'
                        : (bill.paymentMethod ?? 'Thanh toán tại quầy'),
                    style: SpaTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Text(
                bill.isDeleted
                    ? SpaFormatters.vnd(bill.netTotal)
                    : (bill.isPaid
                        ? SpaFormatters.vnd(bill.netTotal)
                        : 'Còn thu ${SpaFormatters.vnd(bill.remainingToCollect)}'),
                style: SpaTypography.cardTitle.copyWith(
                  color: bill.isDeleted ? SpaColors.error : SpaColors.goldDeep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Màn hình Chi tiết hóa đơn (bill.png bước 2–6): Thu tiền trừ cọc, In hóa đơn, Xóa bill ngay (QD10)
class BillDetailScreen extends StatefulWidget {
  const BillDetailScreen({super.key, required this.billId});

  final String billId;

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  String _paymentMethod = 'Chuyển khoản';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final bill = state.scopedBills.firstWhere(
      (b) => b.id == widget.billId,
      orElse: () => state.scopedBills.first,
    );

    final (statusLabel, tone) = bill.isDeleted
        ? ('Bill đã xóa', SpaBadgeTone.error)
        : (bill.isPaid
            ? ('Đã thanh toán', SpaBadgeTone.solidGold)
            : ('Chờ thanh toán', SpaBadgeTone.warning));

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết hóa đơn',
              subtitle: bill.code,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                bill.code,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(label: statusLabel, tone: tone),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow('Khách hàng', bill.customerName),
                        _KvRow('Dịch vụ', bill.serviceSummary),
                        if (bill.appointmentTimeLabel != null)
                          _KvRow('Lịch hẹn', bill.appointmentTimeLabel!),
                        if (bill.arrivedTimeLabel != null)
                          _KvRow('Khách đã đến', bill.arrivedTimeLabel!),
                        if (bill.completedTimeLabel != null)
                          _KvRow('Hoàn thành dịch vụ', bill.completedTimeLabel!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. TRẠNG THÁI BILL ĐÃ XÓA (bước 6 bill.png)
                  if (bill.isDeleted) ...[
                    SpaCard(
                      color: SpaColors.errorBg,
                      borderColor: SpaColors.error.withValues(alpha: 0.45),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _KvRow(
                            'Số tiền gốc',
                            SpaFormatters.vnd(bill.netTotal),
                          ),
                          _KvRow('Trạng thái', 'Đã xóa (0đ doanh thu)'),
                          _KvRow(
                            'Người xóa',
                            bill.deletedBy ?? 'Lễ tân',
                          ),
                          if (bill.deletedAt != null)
                            _KvRow(
                              'Thời gian xóa',
                              SpaFormatters.dateTime(bill.deletedAt!),
                            ),
                          _KvRow(
                            'Lý do xóa',
                            bill.deleteReason ?? 'Không có',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CheckLine('Không ghi nhận doanh thu (0đ).'),
                          _CheckLine(
                            'Tiền đã thu (nếu có) tách riêng sang mục Bill đã xóa – chờ đối soát.',
                          ),
                          _CheckLine(
                            'Đã đẩy 1 sự kiện nguồn cho Quản lý (Nhật ký) và Chủ Spa (Cần kiểm tra).',
                          ),
                          _CheckLine(
                            'Hóa đơn gốc được lưu vết chỉ đọc, không thể chỉnh sửa.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SpaButton(
                      label: 'Về danh sách',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ]
                  // 2. TRẠNG THÁI CHỜ THANH TOÁN (bước 2–3, 5 bill.png)
                  else if (!bill.isPaid) ...[
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _KvRow(
                            'Giá dịch vụ',
                            SpaFormatters.vnd(bill.grossTotal ?? bill.netTotal),
                          ),
                          if (bill.discountAmount > 0)
                            _KvRow(
                              bill.discountLabel ?? 'Ưu đãi / Voucher',
                              '-${SpaFormatters.vnd(bill.discountAmount)}',
                            ),
                          const Divider(height: 14),
                          _KvRow(
                            'Thành tiền sau ưu đãi',
                            SpaFormatters.vnd(bill.netTotal),
                            bold: true,
                          ),
                          if (bill.depositAmount > 0)
                            _KvRow(
                              'Đã cọc (${bill.depositSource ?? 'Online'})',
                              '-${SpaFormatters.vnd(bill.depositAmount)}',
                            ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: SpaColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: SpaColors.goldPrimary),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Còn phải thu',
                                    style: SpaTypography.cardTitle.copyWith(
                                      color: SpaColors.goldDeep,
                                    ),
                                  ),
                                ),
                                Text(
                                  SpaFormatters.vnd(bill.remainingToCollect),
                                  style: SpaTypography.kpiValue.copyWith(
                                    fontSize: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (bill.depositCode != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Nguồn cọc: ${bill.depositSource} · Mã cọc: ${bill.depositCode}',
                              style: SpaTypography.caption,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hình thức thu phần còn lại',
                            style: SpaTypography.label,
                          ),
                          const SizedBox(height: 8),
                          SpaSegmentedTabs<String>(
                            items: const [
                              SpaFilterChipItem(
                                value: 'Tiền mặt',
                                label: 'Tiền mặt',
                              ),
                              SpaFilterChipItem(
                                value: 'Chuyển khoản',
                                label: 'Chuyển khoản',
                              ),
                            ],
                            selected: _paymentMethod,
                            onSelected: (v) =>
                                setState(() => _paymentMethod = v),
                          ),
                          if (bill.depositAmount > 0) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Khi thu tiền, hệ thống tự trừ phần đã cọc (${SpaFormatters.vnd(bill.depositAmount)}) — không thu trùng.',
                              style: SpaTypography.caption,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SpaButton(
                      label:
                          'Xác nhận thanh toán (${SpaFormatters.vnd(bill.remainingToCollect)})',
                      icon: Icons.payments_outlined,
                      onPressed: () => _openCollectConfirmSheet(context, bill),
                    ),
                    const SizedBox(height: 10),
                    SpaButton(
                      label: 'Xóa bill',
                      icon: Icons.delete_outline_rounded,
                      variant: SpaButtonVariant.danger,
                      onPressed: () => _openDeleteBillSheet(context, bill),
                    ),
                  ]
                  // 3. TRẠNG THÁI ĐÃ THANH TOÁN (bước 4 bill.png)
                  else ...[
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _KvRow(
                            'Tổng tiền (sau ưu đãi)',
                            SpaFormatters.vnd(bill.netTotal),
                            bold: true,
                          ),
                          if (bill.depositAmount > 0)
                            _KvRow(
                              'Đã cọc trước',
                              SpaFormatters.vnd(bill.depositAmount),
                            ),
                          _KvRow(
                            'Thanh toán còn lại (${bill.paymentMethod ?? 'Chuyển khoản'})',
                            SpaFormatters.vnd(
                              (bill.netTotal - bill.depositAmount)
                                  .clamp(0, bill.netTotal),
                            ),
                          ),
                          if (bill.paidAt != null)
                            _KvRow(
                              'Thời điểm thu',
                              SpaFormatters.dateTime(bill.paidAt!),
                            ),
                          const Divider(height: 16),
                          const _KvRow('Còn lại', '0đ', bold: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SpaButton(
                      label: 'In hóa đơn',
                      icon: Icons.print_outlined,
                      onPressed: () => showSpaBottomSheet<void>(
                        context: context,
                        title: 'Xem trước phiếu in · ${bill.code}',
                        subtitle: 'Spa Bảo Thy · CN Quận 3',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _KvRow('Khách hàng', bill.customerName),
                            _KvRow('Dịch vụ', bill.serviceSummary),
                            _KvRow(
                              'Tổng thanh toán',
                              SpaFormatters.vnd(bill.netTotal),
                              bold: true,
                            ),
                            _KvRow(
                              'Hình thức',
                              bill.paymentMethod ?? 'Chuyển khoản',
                            ),
                            const SizedBox(height: 12),
                            SpaButton(
                              label: 'Xác nhận in phiếu (Mô phỏng FE)',
                              onPressed: () {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Đã gửi lệnh in hóa đơn ${bill.code}.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SpaButton(
                      label: 'Xóa bill trước khi chốt ca',
                      icon: Icons.delete_outline_rounded,
                      variant: SpaButtonVariant.danger,
                      onPressed: () => _openDeleteBillSheet(context, bill),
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

  void _openCollectConfirmSheet(BuildContext context, BillRecord bill) {
    final state = SpaAppScope.of(context);
    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận thu tiền',
      subtitle: 'Hóa đơn ${bill.code} · ${bill.customerName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KvRow('Thành tiền sau ưu đãi', SpaFormatters.vnd(bill.netTotal)),
          _KvRow('Đã cọc', SpaFormatters.vnd(bill.depositAmount)),
          _KvRow(
            'Còn phải thu',
            SpaFormatters.vnd(bill.remainingToCollect),
            bold: true,
          ),
          _KvRow('Hình thức thu', _paymentMethod),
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
                  label:
                      'Xác nhận thu ${SpaFormatters.vnd(bill.remainingToCollect)}',
                  onPressed: () {
                    final err = state.collectBillPayment(
                      billId: bill.id,
                      paymentMethod: _paymentMethod,
                    );
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ??
                              'Đã thu ${SpaFormatters.vnd(bill.remainingToCollect)} ($_paymentMethod) cho ${bill.code}.',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openDeleteBillSheet(BuildContext context, BillRecord bill) {
    final state = SpaAppScope.of(context);
    const presetReasons = [
      'Tạo trùng hóa đơn khi khách đổi dịch vụ',
      'Khách đổi sang gói Combo / Liệu trình khác',
      'Sai thông tin dịch vụ hoặc ưu đãi áp dụng',
      'Lý do khác (ghi cụ thể bên dưới)',
    ];
    var selectedReason = presetReasons.first;
    final customCtrl = TextEditingController();

    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận xóa bill',
      subtitle:
          '${bill.code} · ${SpaFormatters.vnd(bill.netTotal)} · Hiệu lực ngay (QD10)',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Lý do xóa *', style: SpaTypography.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                isExpanded: true,
                items: presetReasons
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                          r,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpaTypography.body,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheet(() => selectedReason = v);
                },
              ),
              if (selectedReason.startsWith('Lý do khác')) ...[
                const SizedBox(height: 10),
                SpaTextField(
                  label: 'Nhập lý do cụ thể',
                  controller: customCtrl,
                  requiredField: true,
                  hintText: 'Ghi rõ lý do xóa bill...',
                ),
              ],
              const SizedBox(height: 10),
              const SpaNoticeBanner(
                message:
                    'Lễ tân có thể xóa bill trước khi chốt ca, không cần chờ quản lý duyệt. Sự kiện sẽ gửi Quản lý (Nhật ký) & Chủ Spa (Cần kiểm tra).',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SpaButton(
                      label: 'Hủy',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpaButton(
                      label: 'Xác nhận xóa',
                      variant: SpaButtonVariant.danger,
                      onPressed: () {
                        final reason = selectedReason.startsWith('Lý do khác')
                            ? customCtrl.text.trim()
                            : selectedReason;
                        final err = state.deleteBillByReceptionist(
                          billId: bill.id,
                          reason: reason,
                        );
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                          return;
                        }
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã xóa ${bill.code} (0đ doanh thu · đã gửi lưu vết cho Quản lý & Chủ Spa).',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 138,
            child: Text(label, style: SpaTypography.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: bold ? SpaTypography.cardTitle : SpaTypography.bodyMedium,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: SpaColors.goldDeep,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: SpaTypography.caption)),
        ],
      ),
    );
  }
}
