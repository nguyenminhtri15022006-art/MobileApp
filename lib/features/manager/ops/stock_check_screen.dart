import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_confirm_sheet.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../models/manager_ops_models.dart';
import '../../../state/spa_app_state.dart';
import 'inventory_management_screen.dart';

/// QL10 – Kiểm kê cuối ca (kiemke.png — tách riêng khỏi Kho, không phải phiếu nhập kho)
class StockCheckScreen extends StatefulWidget {
  const StockCheckScreen({super.key});

  @override
  State<StockCheckScreen> createState() => _StockCheckScreenState();
}

class _StockCheckScreenState extends State<StockCheckScreen> {
  final Map<String, int> _countedById = {};
  bool _initialized = false;
  String _varianceReason = 'Đã sử dụng trong ca';
  StockCheckRecord? _confirmedRecord;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final inv = SpaAppScope.of(context).scopedInventory;
      for (final item in inv) {
        _countedById[item.id] = item.stock;
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);

    if (_confirmedRecord != null) {
      return _buildConfirmedView(context, _confirmedRecord!, branchName);
    }

    final items = state.scopedInventory;
    final lines = items
        .map(
          (i) => StockCheckLine(
            inventoryId: i.id,
            itemCode: i.code,
            itemName: i.name,
            unit: i.unit,
            systemStock: i.stock,
            countedStock: _countedById[i.id] ?? i.stock,
            threshold: i.threshold,
          ),
        )
        .toList();
    final diffCount = lines.where((l) => l.variance != 0).length;
    final belowCount = lines.where((l) => l.isBelowAfterCount).length;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Kiểm kê cuối ca',
              subtitle:
                  '$branchName · Ca 1 · ${SpaFormatters.dateTime(state.demoNow)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    elevated: false,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fact_check_outlined,
                          size: 19,
                          color: SpaColors.goldDeep,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${lines.length}/${lines.length} mặt hàng đã kiểm kê · $diffCount chênh lệch · $belowCount dưới ngưỡng',
                            style: SpaTypography.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Header bảng 4 cột (kiemke.png)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: const [
                        Expanded(
                          flex: 4,
                          child: Text('Mặt hàng', style: SpaTypography.micro),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Hệ thống',
                            textAlign: TextAlign.center,
                            style: SpaTypography.micro,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Thực đếm',
                            textAlign: TextAlign.center,
                            style: SpaTypography.micro,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Chênh',
                            textAlign: TextAlign.right,
                            style: SpaTypography.micro,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final l in lines)
                    SpaCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.itemName, style: SpaTypography.cardTitle),
                                Text(
                                  'Ngưỡng ${l.threshold} ${l.unit}',
                                  style: SpaTypography.micro,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${l.systemStock}',
                              textAlign: TextAlign.center,
                              style: SpaTypography.bodyMedium,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: l.countedStock > 0
                                      ? () => setState(() {
                                            _countedById[l.inventoryId] =
                                                l.countedStock - 1;
                                          })
                                      : null,
                                  child: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 19,
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    '${l.countedStock}',
                                    style: SpaTypography.cardTitle,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => setState(() {
                                    _countedById[l.inventoryId] =
                                        l.countedStock + 1;
                                  }),
                                  child: const Icon(
                                    Icons.add_circle_outline,
                                    size: 19,
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              l.variance == 0
                                  ? '0'
                                  : '${l.variance > 0 ? '+' : ''}${l.variance}',
                              textAlign: TextAlign.right,
                              style: SpaTypography.cardTitle.copyWith(
                                color: l.variance < 0
                                    ? SpaColors.error
                                    : l.variance > 0
                                        ? SpaColors.warning
                                        : SpaColors.neutral,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lý do chênh lệch (bắt buộc khi có chênh lệch)',
                          style: SpaTypography.label,
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _varianceReason,
                          isExpanded: true,
                          items: const [
                            'Đã sử dụng trong ca',
                            'Hao hụt / đổ vỡ trong phục vụ',
                            'Sai lệch đếm tồn ca trước',
                          ]
                              .map((r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(
                                      r,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.body,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _varianceReason = v);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const SpaNoticeBanner(
                    message:
                        'Lưu nháp chưa làm thay đổi tồn kho. Xác nhận kiểm kê sẽ cập nhật tồn về số đếm (biến động Kiểm kê, không tạo phiếu nhập kho - NT39).',
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: SpaColors.cardSurface,
                border: Border(top: BorderSide(color: SpaColors.divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SpaButton(
                      label: 'Lưu nháp',
                      variant: SpaButtonVariant.secondary,
                      compact: true,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Đã lưu nháp kiểm kê (tồn hệ thống giữ nguyên).',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SpaButton(
                      label: 'Kiểm tra & xác nhận',
                      compact: true,
                      onPressed: () =>
                          _confirmStockCheck(context, state, lines),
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

  Future<void> _confirmStockCheck(
    BuildContext context,
    SpaAppState state,
    List<StockCheckLine> lines,
  ) async {
    final diffs = lines.where((l) => l.variance != 0).toList();
    final below = lines.where((l) => l.isBelowAfterCount).toList();
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Xác nhận kiểm kê?',
      message:
          '${diffs.length} mặt hàng có chênh lệch (${diffs.map((d) => '${d.itemName}: ${d.systemStock}→${d.countedStock}').join(', ')})\n${below.length} mặt hàng dưới ngưỡng sau đếm.\nLý do: $_varianceReason',
      confirmLabel: 'Xác nhận kiểm kê',
    );
    if (!ok || !context.mounted) return;
    final rec = state.confirmStockCheck(
      shiftLabel: 'Ca 1 · ${SpaFormatters.dateTime(state.demoNow)}',
      lines: lines,
      reason: _varianceReason,
    );
    setState(() => _confirmedRecord = rec);
  }

  Widget _buildConfirmedView(
    BuildContext context,
    StockCheckRecord rec,
    String branchName,
  ) {
    final below = rec.lines.where((l) => l.isBelowAfterCount).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Kiểm kê đã xác nhận',
              subtitle: '${rec.code} · $branchName',
              trailing: const SpaStatusBadge(
                label: 'Hoàn tất',
                tone: SpaBadgeTone.solidGold,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Phiếu kiểm kê ${rec.code}',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 6),
                        Text('Người kiểm kê: ${rec.checkerName}',
                            style: SpaTypography.bodySecondary),
                        Text('Ca: ${rec.shiftLabel}',
                            style: SpaTypography.bodySecondary),
                        Text('Lý do: ${rec.reason}',
                            style: SpaTypography.bodySecondary),
                        const Divider(height: 18),
                        for (final l in rec.lines)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(l.itemName,
                                      style: SpaTypography.bodyMedium),
                                ),
                                Text(
                                  'Tồn mới: ${l.countedStock} ${l.unit}',
                                  style: SpaTypography.cardTitle.copyWith(
                                    color: l.isBelowAfterCount
                                        ? SpaColors.error
                                        : SpaColors.goldDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaNoticeBanner(
                    title: 'Gợi ý đặt hàng (${below.length} mặt hàng dưới ngưỡng)',
                    message:
                        'Hàng dưới ngưỡng đã được đánh dấu trong Kho; chưa tự tạo đề nghị nhập. Chọn "Để sau" vẫn giữ nguyên kết quả kiểm kê (NT39).',
                    tone: below.isNotEmpty
                        ? SpaNoticeTone.warning
                        : SpaNoticeTone.info,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Để sau (về Điều hành)',
                          variant: SpaButtonVariant.secondary,
                          compact: true,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      if (below.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: SpaButton(
                            label: 'Tạo đề nghị nhập',
                            compact: true,
                            onPressed: () {
                              final draftMap = {
                                for (final b in below)
                                  b.inventoryId:
                                      (b.threshold - b.countedStock) + 5,
                              };
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => InventoryManagementScreen(
                                    initialTab: 1,
                                    initialDraftQtyByItemId: draftMap,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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
}
