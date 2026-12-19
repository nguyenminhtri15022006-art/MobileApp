import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_confirm_sheet.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_filter_chips.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../core/widgets/spa_text_field.dart';
import '../../../models/manager_ops_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL09 – Kho 3 tab: Tồn kho | Đặt hàng | Lịch sử (tonkho.png)
/// Tuân thủ QD17 / NT38 / NT40:
/// - Gửi đề nghị & Chủ duyệt KHÔNG tăng tồn; chỉ Phiếu nhập kho thực tế mới tăng tồn.
class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({
    super.key,
    this.initialTab = 0,
    this.initialDraftQtyByItemId,
  });

  final int initialTab;
  final Map<String, int>? initialDraftQtyByItemId;

  @override
  State<InventoryManagementScreen> createState() =>
      _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  late int _tab; // 0: Tồn kho, 1: Đặt hàng, 2: Lịch sử
  int _historySubTab = 0; // 0: Yêu cầu đã tạo, 1: Nhập kho
  String _search = '';
  String _stockFilter = 'all'; // all | below | out
  late final Map<String, int> _draftQtyByItemId;
  final _reasonCtrl = TextEditingController(
    text: 'Bổ sung vật tư dưới ngưỡng sau kiểm kê cuối ca.',
  );

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _draftQtyByItemId = Map<String, int>.from(
      widget.initialDraftQtyByItemId ?? const {},
    );
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final items = state.scopedInventory;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Kho',
              subtitle: 'Điều hành > Kho · $branchName (khóa chi nhánh)',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  const SpaFilterChipItem(value: 0, label: 'Tồn kho'),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Đặt hàng',
                    count: _draftQtyByItemId.isEmpty
                        ? null
                        : _draftQtyByItemId.length,
                  ),
                  const SpaFilterChipItem(value: 2, label: 'Lịch sử'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => _buildStockTab(context, state, items),
                1 => _buildOrderTab(context, state, items),
                _ => _buildHistoryTab(context, state),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockTab(
    BuildContext context,
    SpaAppState state,
    List<InventoryItem> items,
  ) {
    final belowCount = items.where((i) => i.isBelowThreshold).length;
    final outCount = items.where((i) => i.stock == 0).length;
    final filtered = items.where((i) {
      if (_stockFilter == 'below' && !i.isBelowThreshold) return false;
      if (_stockFilter == 'out' && i.stock != 0) return false;
      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        return SpaFormatters.normalizeSearch(i.name).contains(q) ||
            i.code.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final lastCheck = state.scopedStockChecks.firstOrNull;

    return Column(
      children: [
        Padding(
          padding: SpaSpacing.pageHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${items.length} mặt hàng ($belowCount dưới ngưỡng)',
                style: SpaTypography.caption.copyWith(
                  color: belowCount > 0 ? SpaColors.error : SpaColors.goldDeep,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                onChanged: (v) => setState(() => _search = v),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm tên hoặc mã vật tư...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SpaFilterChips<String>(
          items: [
            SpaFilterChipItem(
              value: 'all',
              label: 'Tất cả',
              count: items.length,
            ),
            SpaFilterChipItem(
              value: 'below',
              label: 'Dưới ngưỡng',
              count: belowCount,
            ),
            SpaFilterChipItem(
              value: 'out',
              label: 'Sắp hết',
              count: outCount,
            ),
          ],
          selected: _stockFilter,
          onSelected: (v) => setState(() => _stockFilter = v),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
            itemCount: filtered.length + (lastCheck != null ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              if (idx == filtered.length && lastCheck != null) {
                return SpaNoticeBanner(
                  message:
                      'Kiểm kê gần nhất: ${lastCheck.code} (${lastCheck.shiftLabel}) · ${lastCheck.checkerName}.',
                );
              }
              final item = filtered[idx];
              final inDraft = _draftQtyByItemId[item.id] ?? 0;
              return SpaCard(
                padding: const EdgeInsets.all(12),
                onTap: () => _openItemDetailSheet(context, item),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: item.isBelowThreshold
                            ? SpaColors.errorBg
                            : SpaColors.goldTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        size: 19,
                        color: item.isBelowThreshold
                            ? SpaColors.error
                            : SpaColors.goldDeep,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: SpaTypography.cardTitle),
                          Text(
                            '${item.code} · Ngưỡng: ${item.threshold} ${item.unit}',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${item.stock} ${item.unit}',
                          style: SpaTypography.cardTitle.copyWith(
                            color: item.isBelowThreshold
                                ? SpaColors.error
                                : SpaColors.goldDeep,
                          ),
                        ),
                        if (inDraft > 0)
                          Text(
                            '+$inDraft trong đơn',
                            style: SpaTypography.micro
                                .copyWith(color: SpaColors.warning),
                          ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      onPressed: () {
                        setState(() {
                          _draftQtyByItemId[item.id] =
                              (_draftQtyByItemId[item.id] ?? 0) + 5;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã thêm ${item.name} vào đơn đề nghị nháp (chưa tăng tồn).',
                            ),
                          ),
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: SpaColors.goldTint,
                        foregroundColor: SpaColors.goldDeep,
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      tooltip: 'Thêm vào đơn đặt',
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (_draftQtyByItemId.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            decoration: const BoxDecoration(
              color: SpaColors.cardSurface,
              border: Border(top: BorderSide(color: SpaColors.divider)),
            ),
            child: SpaButton(
              label: 'Đơn đang tạo (${_draftQtyByItemId.length} mặt hàng) →',
              compact: true,
              onPressed: () => setState(() => _tab = 1),
            ),
          ),
      ],
    );
  }

  void _openItemDetailSheet(BuildContext context, InventoryItem item) {
    int qty = _draftQtyByItemId[item.id] ??
        (item.threshold > item.stock ? item.threshold - item.stock + 5 : 10);

    showSpaBottomSheet<void>(
      context: context,
      title: item.name,
      subtitle: 'Mã ${item.code} · Tủ A · CN Quận 3',
      child: StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SpaStatusBadge(
                  label: 'Tồn hiện tại: ${item.stock} ${item.unit}',
                  tone: item.isBelowThreshold
                      ? SpaBadgeTone.error
                      : SpaBadgeTone.active,
                ),
                const SizedBox(width: 8),
                SpaStatusBadge(
                  label: 'Ngưỡng tối thiểu: ${item.threshold} ${item.unit}',
                  tone: SpaBadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text('Số lượng thêm vào đơn',
                      style: SpaTypography.label),
                ),
                IconButton.outlined(
                  onPressed: qty > 1 ? () => setSheet(() => qty--) : null,
                  icon: const Icon(Icons.remove_rounded, size: 16),
                  visualDensity: VisualDensity.compact,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$qty ${item.unit}', style: SpaTypography.cardTitle),
                ),
                IconButton.outlined(
                  onPressed: () => setSheet(() => qty++),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const SpaNoticeBanner(
              message:
                  'Thêm vào đơn đặt chỉ tạo đề nghị nháp, chưa làm thay đổi tồn kho (QD17).',
            ),
            const SizedBox(height: 14),
            SpaButton(
              label: 'Thêm vào đơn đặt',
              onPressed: () {
                setState(() => _draftQtyByItemId[item.id] = qty);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTab(
    BuildContext context,
    SpaAppState state,
    List<InventoryItem> items,
  ) {
    final draftLines = <PurchaseOrderLine>[];
    for (final entry in _draftQtyByItemId.entries) {
      final inv = items.where((i) => i.id == entry.key).firstOrNull;
      if (inv != null && entry.value > 0) {
        draftLines.add(
          PurchaseOrderLine(
            inventoryId: inv.id,
            itemCode: inv.code,
            itemName: inv.name,
            unit: inv.unit,
            stockSnapshot: inv.stock,
            thresholdSnapshot: inv.threshold,
            quantity: entry.value,
          ),
        );
      }
    }

    final totalQty = draftLines.fold<int>(0, (s, l) => s + l.quantity);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Đơn đề nghị nhập · Chưa gửi',
                        style: SpaTypography.sectionTitle),
                  ),
                  SpaButton(
                    label: '+ Thêm',
                    variant: SpaButtonVariant.secondary,
                    compact: true,
                    expand: false,
                    onPressed: () => setState(() => _tab = 0),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (draftLines.isEmpty)
                const SpaEmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Đơn đề nghị đang trống',
                  description:
                      'Quay lại tab Tồn kho bấm dấu + ở các mặt hàng dưới ngưỡng để tạo đề nghị nhanh.',
                )
              else
                for (final l in draftLines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.itemName, style: SpaTypography.cardTitle),
                              Text(
                                'Tồn ${l.stockSnapshot}/${l.thresholdSnapshot} ${l.unit}',
                                style: SpaTypography.micro,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (l.quantity <= 1) {
                                _draftQtyByItemId.remove(l.inventoryId);
                              } else {
                                _draftQtyByItemId[l.inventoryId] =
                                    l.quantity - 1;
                              }
                            });
                          },
                          icon: const Icon(Icons.remove_circle_outline,
                              size: 18),
                          visualDensity: VisualDensity.compact,
                        ),
                        Text('${l.quantity}', style: SpaTypography.cardTitle),
                        IconButton(
                          onPressed: () => setState(() {
                            _draftQtyByItemId[l.inventoryId] = l.quantity + 1;
                          }),
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          onPressed: () => setState(
                            () => _draftQtyByItemId.remove(l.inventoryId),
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: SpaColors.error,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
              const Divider(height: 18),
              SpaTextField(
                label: 'Lý do đề nghị nhập',
                controller: _reasonCtrl,
                requiredField: true,
                maxLines: 2,
                maxLength: 200,
              ),
              const SizedBox(height: 8),
              Text(
                'Tổng cộng: ${draftLines.length} mặt hàng · $totalQty ĐVT',
                style: SpaTypography.cardTitle
                    .copyWith(color: SpaColors.goldDeep),
              ),
              const SizedBox(height: 12),
              SpaButton(
                label: 'Xem lại & gửi đề nghị',
                icon: Icons.send_rounded,
                onPressed: draftLines.isEmpty
                    ? null
                    : () => _confirmSubmitOrder(context, state, draftLines),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const SpaNoticeBanner(
          message:
              'Đề nghị nhập gửi sang mục Cần duyệt của Chủ Spa và KHÔNG tăng tồn kho. Chỉ Phiếu nhập thực tế khi hàng về mới cộng tồn (QD17).',
        ),
      ],
    );
  }

  Future<void> _confirmSubmitOrder(
    BuildContext context,
    SpaAppState state,
    List<PurchaseOrderLine> lines,
  ) async {
    if (_reasonCtrl.text.trim().length < 4) return;
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Gửi đề nghị nhập kho?',
      message:
          'Gửi ${lines.length} mặt hàng sang mục Cần duyệt của Chủ Spa. Tồn kho hiện tại giữ nguyên cho đến khi lập phiếu nhập thực tế.',
      confirmLabel: 'Gửi đề nghị',
    );
    if (!ok || !context.mounted) return;
    final err = state.submitPurchaseOrder(
      lines: lines,
      reason: _reasonCtrl.text,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    setState(() {
      _draftQtyByItemId.clear();
      _tab = 2;
      _historySubTab = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã gửi đề nghị nhập sang Cần duyệt của Chủ Spa.'),
      ),
    );
  }

  Widget _buildHistoryTab(BuildContext context, SpaAppState state) {
    final orders = state.scopedPurchaseOrders;
    final receipts = state.scopedGoodsReceipts;

    return Column(
      children: [
        SpaFilterChips<int>(
          items: [
            SpaFilterChipItem(
              value: 0,
              label: 'Yêu cầu đã tạo',
              count: orders.length,
            ),
            SpaFilterChipItem(
              value: 1,
              label: 'Nhập kho thực tế',
              count: receipts.length,
            ),
          ],
          selected: _historySubTab,
          onSelected: (v) => setState(() => _historySubTab = v),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _historySubTab == 0
              ? ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: orders.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    if (idx == orders.length) {
                      return const SpaNoticeBanner(
                        message:
                            'Yêu cầu đề nghị (kể cả đã được Chủ duyệt) không thay đổi tồn kho cho đến khi ghi Phiếu nhập thực tế (NT40).',
                      );
                    }
                    final o = orders[idx];
                    return SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${o.code} · ${o.lines.length} mặt hàng (${o.totalQuantity} ĐVT)',
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                              SpaStatusBadge(
                                label: o.status == RequestStatus.pending
                                    ? 'Chờ chủ xử lý'
                                    : o.status == RequestStatus.approved
                                        ? (o.receiptRecorded
                                            ? 'Đã nhập kho'
                                            : 'Đã duyệt')
                                        : 'Đã từ chối',
                                tone: o.status == RequestStatus.pending
                                    ? SpaBadgeTone.warning
                                    : o.status == RequestStatus.approved
                                        ? SpaBadgeTone.solidGold
                                        : SpaBadgeTone.error,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${o.proposerName} · ${SpaFormatters.dateTime(o.createdAt)}',
                            style: SpaTypography.caption,
                          ),
                          Text(o.reason, style: SpaTypography.bodySecondary),
                          if (o.rejectReason != null)
                            Text(
                              'Lý do từ chối: ${o.rejectReason}',
                              style: SpaTypography.caption
                                  .copyWith(color: SpaColors.error),
                            ),
                          if (o.status == RequestStatus.approved &&
                              !o.receiptRecorded) ...[
                            const SizedBox(height: 10),
                            SpaButton(
                              label: '+ Ghi phiếu nhập thực tế (tăng tồn)',
                              compact: true,
                              onPressed: () =>
                                  _openRecordReceiptSheet(context, state, o),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: receipts.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    if (idx == receipts.length) {
                      return const SpaNoticeBanner(
                        message:
                            'Chỉ phiếu nhập thực tế đã xác nhận mới cộng số thực nhận vào tồn kho (QD17).',
                      );
                    }
                    final r = receipts[idx];
                    return SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${r.code}${r.linkedPurchaseCode != null ? ' (theo ${r.linkedPurchaseCode})' : ''}',
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                              const SpaStatusBadge(
                                label: 'Đã cộng tồn',
                                tone: SpaBadgeTone.active,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${r.actorName} · ${SpaFormatters.dateTime(r.timestamp)}',
                            style: SpaTypography.caption,
                          ),
                          const Divider(height: 14),
                          for (final l in r.lines)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                '• ${l.itemName}: ${l.beforeStock} + ${l.receivedQty} = ${l.afterStock} ${l.unit}',
                                style: SpaTypography.bodyMedium,
                              ),
                            ),
                          if (r.voucherNote != null &&
                              r.voucherNote!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('Chứng từ: ${r.voucherNote}',
                                style: SpaTypography.micro),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _openRecordReceiptSheet(
    BuildContext context,
    SpaAppState state,
    PurchaseOrderRecord po,
  ) {
    final qtyMap = {for (final l in po.lines) l.inventoryId: l.quantity};
    final voucherCtrl = TextEditingController(
      text: 'Phiếu giao hàng thực nhận theo ${po.code}',
    );

    showSpaBottomSheet<void>(
      context: context,
      title: 'Ghi phiếu nhập thực tế · ${po.code}',
      subtitle: 'Nhập đúng số thực nhận khi hàng về để tăng tồn (NT40)',
      child: StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final l in po.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.itemName, style: SpaTypography.cardTitle),
                          Text('Đề nghị: ${l.quantity} ${l.unit}',
                              style: SpaTypography.micro),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: (qtyMap[l.inventoryId] ?? 1) > 1
                          ? () => setSheet(
                                () => qtyMap[l.inventoryId] =
                                    (qtyMap[l.inventoryId] ?? 1) - 1,
                              )
                          : null,
                      icon: const Icon(Icons.remove_circle_outline, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text('${qtyMap[l.inventoryId]}',
                        style: SpaTypography.cardTitle),
                    IconButton(
                      onPressed: () => setSheet(
                        () => qtyMap[l.inventoryId] =
                            (qtyMap[l.inventoryId] ?? 0) + 1,
                      ),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            SpaTextField(
              label: 'Chứng từ giao hàng',
              controller: voucherCtrl,
              requiredField: true,
            ),
            const SizedBox(height: 14),
            SpaButton(
              label: 'Xác nhận nhập kho & cộng tồn',
              onPressed: () {
                final err = state.recordGoodsReceipt(
                  linkedPurchaseCode: po.code,
                  receivedQtyByInventoryId: qtyMap,
                  voucherNote: voucherCtrl.text,
                );
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                Navigator.of(ctx).pop();
                setState(() => _historySubTab = 1);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Đã ghi phiếu nhập kho thực tế và cập nhật tồn kho.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
