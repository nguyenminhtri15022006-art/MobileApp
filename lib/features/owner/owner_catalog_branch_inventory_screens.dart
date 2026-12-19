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

/// CS05 (3/7) – Quản lý Chi nhánh & Phòng/Giường (chinhanh.png)
class OwnerBranchesScreen extends StatefulWidget {
  const OwnerBranchesScreen({super.key});

  @override
  State<OwnerBranchesScreen> createState() => _OwnerBranchesScreenState();
}

class _OwnerBranchesScreenState extends State<OwnerBranchesScreen> {
  String _filter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final all = state.branches;
    final list = all.where((b) {
      if (_filter == 'Đang hoạt động') return b.isActive;
      if (_filter == 'Tạm dừng') return !b.isActive;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi nhánh',
              subtitle: 'OWNER · Thêm mới & cấu hình phòng/giường',
              trailing: SpaButton(
                label: '+ Thêm',
                compact: true,
                expand: false,
                onPressed: () => _openCreateBranchSheet(context),
              ),
            ),
            const SizedBox(height: 8),
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                  value: 'Tất cả',
                  label: 'Tất cả',
                  count: all.length,
                ),
                const SpaFilterChipItem(
                  value: 'Đang hoạt động',
                  label: 'Đang hoạt động',
                ),
                const SpaFilterChipItem(value: 'Tạm dừng', label: 'Tạm dừng'),
              ],
              selected: _filter,
              onSelected: (v) => setState(() => _filter = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final b = list[idx];
                  return SpaCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OwnerBranchDetailScreen(branchId: b.id),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${b.name} (${b.code})',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: b.isActive ? 'Đang hoạt động' : 'Chưa mở bán',
                              tone: b.isActive
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(b.address, style: SpaTypography.caption),
                        const SizedBox(height: 4),
                        Text(
                          '${b.washBeds} giường gội · ${b.massageBeds} giường massage · ${b.openHours}',
                          style: SpaTypography.caption.copyWith(
                            color: SpaColors.goldDeep,
                            fontWeight: FontWeight.w600,
                          ),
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

  void _openCreateBranchSheet(BuildContext context) {
    final state = SpaAppScope.of(context);
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '0903456789');

    showSpaBottomSheet<void>(
      context: context,
      title: 'Thêm chi nhánh mới',
      subtitle: 'Khởi tạo ở trạng thái Chưa mở bán (chinhanh.png)',
      child: Column(
        children: [
          SpaTextField(
            label: 'Tên chi nhánh',
            controller: nameCtrl,
            requiredField: true,
            hintText: 'VD: CN Bình Thạnh',
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Địa chỉ',
            controller: addrCtrl,
            requiredField: true,
            hintText: 'Số nhà, đường, quận...',
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Điện thoại liên hệ',
            controller: phoneCtrl,
          ),
          const SizedBox(height: 10),
          const SpaNoticeBanner(
            message:
                'Chi nhánh mới chưa nhận đặt lịch ngay; chỉ Mở bán sau khi cấu hình đủ phòng/giường và nhân sự.',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Lưu chi nhánh (Chưa mở bán)',
            onPressed: () {
              final err = state.ownerCreateBranch(
                name: nameCtrl.text,
                address: addrCtrl.text,
                phone: phoneCtrl.text,
                openHours: '08:30 – 19:00',
                washBeds: 2,
                massageBeds: 2,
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
}

class OwnerBranchDetailScreen extends StatelessWidget {
  const OwnerBranchDetailScreen({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branch = state.branches.firstWhere(
      (b) => b.id == branchId,
      orElse: () => state.branches.first,
    );
    final logs = state
        .ownerChangeLogsByDomain('branch')
        .where((l) => l.targetId == branch.id)
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: branch.name,
              subtitle: '${branch.code} · Chi tiết chi nhánh',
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
                                branch.name,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: branch.isActive
                                  ? 'Đang hoạt động'
                                  : 'Chưa mở bán / Tạm dừng',
                              tone: branch.isActive
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow('Địa chỉ', branch.address),
                        _KvRow('Điện thoại', branch.phone),
                        _KvRow('Giờ hoạt động', branch.openHours),
                        _KvRow(
                          'Phòng / Giường',
                          '${branch.washBeds} giường gội · ${branch.massageBeds} giường massage',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaButton(
                    label: branch.isActive
                        ? 'Tạm dừng nhận lịch mới'
                        : 'Mở bán chi nhánh',
                    variant: branch.isActive
                        ? SpaButtonVariant.secondary
                        : SpaButtonVariant.primary,
                    onPressed: () {
                      state.ownerToggleBranchActive(branch.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            branch.isActive
                                ? 'Đã tạm dừng nhận lịch mới (lịch đã xác nhận vẫn giữ nguyên).'
                                : 'Đã mở bán chi nhánh ${branch.name}.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lịch sử thay đổi',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 6),
                        if (logs.isEmpty)
                          const Text(
                            'Chưa có thay đổi gần đây.',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final l in logs)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                '• ${SpaFormatters.dateShort(l.timestamp)} · ${l.summary}',
                                style: SpaTypography.body,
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

/// CS05 (4/7) – Danh mục dịch vụ & lịch sử giá (dv.png)
class OwnerServicesScreen extends StatefulWidget {
  const OwnerServicesScreen({super.key});

  @override
  State<OwnerServicesScreen> createState() => _OwnerServicesScreenState();
}

class _OwnerServicesScreenState extends State<OwnerServicesScreen> {
  int _tab = 0; // 0: Đang bán, 1: Ngừng bán, 2: Lịch sử

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final metas = state.ownerServiceMetas;
    final active = metas.where((m) => m.isActive).toList();
    final inactive = metas.where((m) => !m.isActive).toList();
    final logs = state.ownerChangeLogsByDomain('service');

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Danh mục dịch vụ',
              subtitle: 'OWNER · Toàn bộ chi nhánh (+15p dọn chuẩn)',
              trailing: SpaButton(
                label: '+ Thêm',
                compact: true,
                expand: false,
                onPressed: () => _openAddServiceSheet(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Đang bán',
                    count: active.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Ngừng bán',
                    count: inactive.length,
                  ),
                  const SpaFilterChipItem(value: 2, label: 'Lịch sử'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: _tab == 2
                  ? ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: logs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final l = logs[idx];
                        return SpaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${SpaFormatters.dateTime(l.timestamp)} · ${l.actorName}',
                                      style: SpaTypography.caption,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: l.actionLabel,
                                    tone: SpaBadgeTone.active,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(l.summary, style: SpaTypography.bodyMedium),
                              if (l.beforeSummary != null &&
                                  l.afterSummary != null)
                                Text(
                                  '${l.beforeSummary} → ${l.afterSummary}',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: (_tab == 0 ? active : inactive).length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final m = (_tab == 0 ? active : inactive)[idx];
                        final s = m.service;
                        return SpaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${s.name} (${s.code})',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: m.isActive ? 'Đang bán' : 'Ngừng bán',
                                    tone: m.isActive
                                        ? SpaBadgeTone.active
                                        : SpaBadgeTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${SpaFormatters.vnd(s.price)} · ${s.durationMinutes}p (+${s.cleanupMinutes}p dọn = ${s.durationMinutes + s.cleanupMinutes}p chiếm lịch)',
                                style: SpaTypography.caption.copyWith(
                                  color: SpaColors.goldDeep,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${m.bedTypeLabel} · Kỹ năng: ${m.requiredSkill} · Tối đa ${m.maxGuests} khách',
                                style: SpaTypography.caption,
                              ),
                              const SizedBox(height: 8),
                              SpaButton(
                                label: m.isActive ? 'Ngừng bán' : 'Mở bán lại',
                                compact: true,
                                variant: SpaButtonVariant.secondary,
                                onPressed: () =>
                                    state.ownerToggleServiceActive(s.id),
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

  void _openAddServiceSheet(BuildContext context) {
    final state = SpaAppScope.of(context);
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '250000');
    var duration = 45;

    showSpaBottomSheet<void>(
      context: context,
      title: 'Thêm dịch vụ mới',
      subtitle: 'Tự động cộng 15 phút dọn dẹp vào tổng thời gian chiếm lịch',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpaTextField(
                label: 'Tên dịch vụ',
                controller: nameCtrl,
                requiredField: true,
                hintText: 'VD: Gội đầu thảo mộc cao cấp',
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Giá niêm yết (đ)',
                controller: priceCtrl,
                requiredField: true,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              const Text('Thời lượng dịch vụ', style: SpaTypography.label),
              const SizedBox(height: 6),
              SpaFilterChips<int>(
                items: const [
                  SpaFilterChipItem(value: 30, label: '30p (+15p)'),
                  SpaFilterChipItem(value: 45, label: '45p (+15p)'),
                  SpaFilterChipItem(value: 60, label: '60p (+15p)'),
                ],
                selected: duration,
                onSelected: (v) => setSheet(() => duration = v),
              ),
              const SizedBox(height: 10),
              SpaNoticeBanner(
                message:
                    'Tổng thời gian chiếm lịch: ${duration + 15} phút ($duration phút dịch vụ + 15 phút dọn dẹp). Lịch cũ luôn giữ snapshot giá cũ.',
              ),
              const SizedBox(height: 14),
              SpaButton(
                label: 'Lưu & mở bán',
                onPressed: () {
                  final price = int.tryParse(
                        priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                      ) ??
                      0;
                  final err = state.ownerCreateService(
                    name: nameCtrl.text,
                    category: 'Gội đầu & cổ vai gáy',
                    price: price,
                    durationMinutes: duration,
                    branchIds: const ['cn_q3', 'cn_td'],
                    bedTypeLabel: 'Giường gội dưỡng sinh',
                    requiredSkill: 'Gội đầu dưỡng sinh',
                    maxGuests: 2,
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
          );
        },
      ),
    );
  }
}

/// CS05 (5/7) – Kho & Nhập kho trực tiếp của Chủ Spa (kho.png)
class OwnerInventoryScreen extends StatefulWidget {
  const OwnerInventoryScreen({super.key});

  @override
  State<OwnerInventoryScreen> createState() => _OwnerInventoryScreenState();
}

class _OwnerInventoryScreenState extends State<OwnerInventoryScreen> {
  String _branchId = 'cn_q3';
  int _tab = 0; // 0: Tồn hiện tại, 1: Lịch sử cập nhật
  bool _onlyLowStock = false;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final items = state.scopedInventory
        .where((i) => i.branchId == _branchId)
        .where((i) => !_onlyLowStock || i.isBelowThreshold)
        .toList();
    final receipts = state.scopedGoodsReceipts
        .where((r) => r.branchId == _branchId)
        .toList();
    final stockChecks = state.scopedStockChecks
        .where((s) => s.branchId == _branchId)
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Kho & cung ứng',
              subtitle: 'OWNER · Chỉ Phiếu nhập thực tế mới tăng tồn (QD17)',
              trailing: SpaButton(
                label: '+ Nhập kho',
                compact: true,
                expand: false,
                onPressed: () => _openDirectReceiptSheet(context, items),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: DropdownButtonFormField<String>(
                initialValue: _branchId,
                isExpanded: true,
                items: [
                  for (final b in state.branches)
                    DropdownMenuItem(
                      value: b.id,
                      child: Text(
                        b.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpaTypography.body,
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _branchId = v);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaSegmentedTabs<int>(
                items: const [
                  SpaFilterChipItem(value: 0, label: 'Tồn hiện tại'),
                  SpaFilterChipItem(value: 1, label: 'Lịch sử cập nhật'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _tab == 0
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: SpaColors.goldDeep,
                          title: const Text(
                            'Chỉ hiển thị hàng sắp hết (< ngưỡng)',
                            style: SpaTypography.bodyMedium,
                          ),
                          value: _onlyLowStock,
                          onChanged: (v) => setState(() => _onlyLowStock = v),
                        ),
                        if (items.isEmpty)
                          const SpaEmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: 'Không có mặt hàng phù hợp',
                            description: 'Tất cả vật tư đang đủ ngưỡng an toàn.',
                          )
                        else
                          for (final item in items) ...[
                            SpaCard(
                              borderColor: item.isBelowThreshold
                                  ? SpaColors.error.withValues(alpha: 0.45)
                                  : SpaColors.goldBorder,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.name} (${item.code})',
                                          style: SpaTypography.cardTitle,
                                        ),
                                        Text(
                                          'Ngưỡng cảnh báo: ≤ ${item.threshold} ${item.unit}',
                                          style: SpaTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: '${item.stock} ${item.unit}',
                                    tone: item.isBelowThreshold
                                        ? SpaBadgeTone.error
                                        : SpaBadgeTone.active,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      children: [
                        const SpaNoticeBanner(
                          message:
                              'Lịch sử kho chỉ ghi nhận Phiếu nhập kho thực tế và Kiểm kê cuối ca (không lẫn đề xuất mua hàng chưa nhập — kho.png).',
                        ),
                        const SizedBox(height: 10),
                        for (final r in receipts) ...[
                          SpaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${r.code} · ${r.actorName}',
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    const SpaStatusBadge(
                                      label: 'Nhập kho',
                                      tone: SpaBadgeTone.active,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                for (final l in r.lines)
                                  Text(
                                    '• ${l.itemName}: ${l.beforeStock} + ${l.receivedQty} = ${l.afterStock} ${l.unit}',
                                    style: SpaTypography.body,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        for (final sc in stockChecks) ...[
                          SpaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${sc.code} · ${sc.checkerName}',
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    const SpaStatusBadge(
                                      label: 'Kiểm kê cuối ca',
                                      tone: SpaBadgeTone.warning,
                                    ),
                                  ],
                                ),
                                Text(
                                  'Lý do: ${sc.reason}',
                                  style: SpaTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDirectReceiptSheet(BuildContext context, List<InventoryItem> items) {
    if (items.isEmpty) return;
    final state = SpaAppScope.of(context);
    var selectedItem = items.first;
    final qtyCtrl = TextEditingController(text: '10');
    final noteCtrl = TextEditingController(text: 'Nhập hàng định kỳ tháng 12');

    showSpaBottomSheet<void>(
      context: context,
      title: 'Tạo phiếu nhập kho trực tiếp',
      subtitle:
          '${state.branchNameById(_branchId)} · Tăng tồn ngay khi xác nhận',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final qty = int.tryParse(qtyCtrl.text) ?? 0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mặt hàng', style: SpaTypography.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<InventoryItem>(
                initialValue: selectedItem,
                isExpanded: true,
                items: items
                    .map(
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text(
                          '${i.name} (Tồn: ${i.stock} ${i.unit})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpaTypography.body,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheet(() => selectedItem = v);
                },
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Số lượng nhập thêm',
                controller: qtyCtrl,
                requiredField: true,
                keyboardType: TextInputType.number,
                onChanged: (_) => setSheet(() {}),
              ),
              const SizedBox(height: 8),
              SpaCard(
                color: SpaColors.surfaceWarm,
                padding: const EdgeInsets.all(10),
                child: Text(
                  'Tồn trước: ${selectedItem.stock} + Nhập thêm: $qty = Tồn sau: ${selectedItem.stock + qty} ${selectedItem.unit}',
                  style: SpaTypography.bodyMedium.copyWith(
                    color: SpaColors.goldDeep,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Chứng từ / ghi chú',
                controller: noteCtrl,
              ),
              const SizedBox(height: 14),
              SpaButton(
                label: 'Xác nhận nhập kho',
                onPressed: () {
                  final (rec, err) = state.ownerCreateDirectGoodsReceipt(
                    branchId: _branchId,
                    receivedQtyByInventoryId: {selectedItem.id: qty},
                    voucherNote: noteCtrl.text,
                  );
                  if (err != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã tạo phiếu nhập ${rec?.code ?? ''} và cập nhật tồn kho.',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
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
            width: 118,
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
