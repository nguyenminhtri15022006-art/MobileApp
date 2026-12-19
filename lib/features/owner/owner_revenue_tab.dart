import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/owner_models.dart';
import '../../state/spa_app_state.dart';

/// CS01 – Tab Doanh thu của Chủ Spa (doanhthuchinhanh.png & doanhthutheodichvu.png)
/// Tuân thủ QD22 / NT25 / NT44 / NT45:
/// - Hai chiều Chi nhánh → Dịch vụ và Dịch vụ → Chi nhánh đọc cùng 1 tập OwnerRevenueAllocationLine -> TỔNG KHỚP TUYỆT ĐỐI!
/// - Bill đã xóa đóng góp 0đ doanh thu; kỳ chứa ca chưa chốt ghi rõ "Tạm tính".
class OwnerRevenueTab extends StatefulWidget {
  const OwnerRevenueTab({super.key});

  @override
  State<OwnerRevenueTab> createState() => _OwnerRevenueTabState();
}

class _OwnerRevenueTabState extends State<OwnerRevenueTab> {
  String _period = 'Tháng'; // Năm | Tháng | Tuần

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final lines = state.ownerRevenueLines;
    final hasUnclosedShift = state.scopedShiftClosings.isEmpty;

    final filteredLines = _period == 'Tuần'
        ? lines.where((l) => l.weekIndex == 3).toList()
        : lines;
    final totalNet =
        filteredLines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);

    final weekTotals = List<int>.generate(5, (i) {
      final w = i + 1;
      return lines
          .where((l) => l.weekIndex == w)
          .fold<int>(0, (s, l) => s + l.netAllocatedAmount);
    });
    final maxWeek = weekTotals.fold<int>(1, (m, v) => v > m ? v : m);

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Header OWNER
            Row(
              children: [
                const SpaBrandLogo(compact: true),
                Container(
                  height: 24,
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: SpaColors.goldPrimary.withValues(alpha: 0.45),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Doanh thu',
                        style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                      ),
                      Text(
                        'OWNER Spa Bảo Thy · Toàn bộ chi nhánh',
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.goldDeep,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (hasUnclosedShift)
                  const SpaStatusBadge(
                    label: 'Tạm tính',
                    tone: SpaBadgeTone.warning,
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Bộ chọn kỳ: Năm | Tháng | Tuần
            SpaSegmentedTabs<String>(
              items: const [
                SpaFilterChipItem(value: 'Năm', label: 'Năm'),
                SpaFilterChipItem(value: 'Tháng', label: 'Tháng'),
                SpaFilterChipItem(value: 'Tuần', label: 'Tuần'),
              ],
              selected: _period,
              onSelected: (v) => setState(() => _period = v),
            ),
            const SizedBox(height: 10),

            SpaCard(
              color: SpaColors.surfaceWarm,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 16,
                    color: SpaColors.goldDeep,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tháng 12/2026 · Số liệu đến ${SpaFormatters.date(state.demoNow)}${hasUnclosedShift ? ' (Tạm tính · còn ca chưa chốt)' : ''}',
                      style: SpaTypography.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Tổng doanh thu + Biểu đồ 5 tuần vàng-kem
            SpaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _period == 'Tuần'
                        ? 'Doanh thu Tuần 3 (14–17/12)'
                        : 'Doanh thu lũy kế đến 17/12',
                    style: SpaTypography.caption,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          SpaFormatters.vnd(totalNet),
                          style: SpaTypography.kpiValue.copyWith(fontSize: 24),
                        ),
                      ),
                      const SpaStatusBadge(
                        label: 'Bill xóa = 0đ',
                        tone: SpaBadgeTone.active,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 124,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 5; i++)
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    weekTotals[i] == 0
                                        ? '0đ'
                                        : '${(weekTotals[i] / 1000000).toStringAsFixed(1).replaceAll('.', ',')}tr',
                                    style: SpaTypography.micro.copyWith(
                                      color: i == 2
                                          ? SpaColors.goldDeep
                                          : SpaColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: weekTotals[i] == 0
                                        ? 6
                                        : (weekTotals[i] / maxWeek * 72)
                                            .clamp(12, 72),
                                    decoration: BoxDecoration(
                                      gradient: i == 2
                                          ? SpaColors.goldButtonGradient
                                          : null,
                                      color: i == 2
                                          ? null
                                          : (weekTotals[i] > 0
                                              ? SpaColors.goldPrimary
                                                  .withValues(alpha: 0.55)
                                              : SpaColors.goldBorder),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Tuần ${i + 1}',
                                    style: SpaTypography.micro,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3 lối vào chính theo doanhthuchinhanh.png & doanhthutheodichvu.png
            _NavRowCard(
              icon: Icons.storefront_outlined,
              title: 'Doanh thu theo chi nhánh',
              subtitle: 'Chi nhánh → Dịch vụ → Hóa đơn phân bổ (khớp tổng)',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OwnerRevenueByBranchScreen(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _NavRowCard(
              icon: Icons.spa_outlined,
              title: 'Doanh thu theo dịch vụ',
              subtitle: 'Dịch vụ → Chi nhánh → Hóa đơn nguồn (khớp tổng)',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OwnerRevenueByServiceScreen(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _NavRowCard(
              icon: Icons.receipt_long_outlined,
              title: 'Hóa đơn của dịch vụ',
              subtitle: 'Tra cứu chi tiết phân bổ giảm giá từng bill hợp lệ',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OwnerRevenueBillsScreen(
                    title: 'Hóa đơn doanh thu tháng 12/2026',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bước 2 doanhthuchinhanh.png – Doanh thu theo chi nhánh
class OwnerRevenueByBranchScreen extends StatefulWidget {
  const OwnerRevenueByBranchScreen({super.key});

  @override
  State<OwnerRevenueByBranchScreen> createState() =>
      _OwnerRevenueByBranchScreenState();
}

class _OwnerRevenueByBranchScreenState
    extends State<OwnerRevenueByBranchScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final lines = state.ownerRevenueLines;
    final total = lines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);

    final byBranch = <String, List<OwnerRevenueAllocationLine>>{};
    for (final l in lines) {
      byBranch.putIfAbsent(l.branchId, () => []).add(l);
    }

    final branchIds = byBranch.keys.where((id) {
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch(state.branchNameById(id))
          .contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Doanh thu theo chi nhánh',
              subtitle: 'Tháng 12/2026 · Số liệu đến 17/12/2026',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm chi nhánh...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaCard(
                color: SpaColors.surfaceWarm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng doanh thu thuần toàn hệ thống',
                      style: SpaTypography.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      SpaFormatters.vnd(total),
                      style: SpaTypography.kpiValue.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: branchIds.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final bId = branchIds[idx];
                  final bLines = byBranch[bId]!;
                  final sum = bLines.fold<int>(
                    0,
                    (s, l) => s + l.netAllocatedAmount,
                  );
                  return SpaCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OwnerBranchRevenueDetailScreen(branchId: bId),
                      ),
                    ),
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
                            Icons.storefront_outlined,
                            color: SpaColors.goldDeep,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.branchNameById(bId),
                                style: SpaTypography.cardTitle,
                              ),
                              Text(
                                '${bLines.length} nhóm bill phân bổ',
                                style: SpaTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          SpaFormatters.vnd(sum),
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

/// Bước 3 doanhthuchinhanh.png – Chi tiết chi nhánh -> Doanh thu theo dịch vụ
class OwnerBranchRevenueDetailScreen extends StatelessWidget {
  const OwnerBranchRevenueDetailScreen({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(branchId);
    final lines = state.ownerRevenueLines
        .where((l) => l.branchId == branchId)
        .toList();
    final total = lines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);

    final bySvc = <String, List<OwnerRevenueAllocationLine>>{};
    for (final l in lines) {
      bySvc.putIfAbsent(l.serviceName, () => []).add(l);
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết · $branchName',
              subtitle: 'Tháng 12/2026 · Doanh thu theo dịch vụ',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dòng doanh thu',
                                style: SpaTypography.caption,
                              ),
                              Text(
                                '${lines.length} lượt',
                                style: SpaTypography.kpiValue,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Doanh thu thuần',
                                style: SpaTypography.caption,
                              ),
                              Text(
                                SpaFormatters.vnd(total),
                                style: SpaTypography.kpiValue,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Doanh thu theo dịch vụ',
                    style: SpaTypography.sectionTitle,
                  ),
                  const SizedBox(height: 8),
                  for (final entry in bySvc.entries) ...[
                    SpaCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OwnerRevenueBillsScreen(
                            title: '${entry.key} · $branchName',
                            branchIdFilter: branchId,
                            serviceNameFilter: entry.key,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.spa_outlined,
                            color: SpaColors.goldDeep,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: SpaTypography.bodyMedium,
                                ),
                                Text(
                                  '${entry.value.length} dòng hóa đơn',
                                  style: SpaTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            SpaFormatters.vnd(
                              entry.value.fold<int>(
                                0,
                                (s, l) => s + l.netAllocatedAmount,
                              ),
                            ),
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
}

/// Bước 2 doanhthutheodichvu.png – Doanh thu theo dịch vụ (tổng khớp tuyệt đối với Chi nhánh!)
class OwnerRevenueByServiceScreen extends StatefulWidget {
  const OwnerRevenueByServiceScreen({super.key});

  @override
  State<OwnerRevenueByServiceScreen> createState() =>
      _OwnerRevenueByServiceScreenState();
}

class _OwnerRevenueByServiceScreenState
    extends State<OwnerRevenueByServiceScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final lines = state.ownerRevenueLines;
    final total = lines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);

    final bySvc = <String, List<OwnerRevenueAllocationLine>>{};
    for (final l in lines) {
      bySvc.putIfAbsent(l.serviceName, () => []).add(l);
    }

    final names = bySvc.keys
        .where(
          (n) => q.isEmpty || SpaFormatters.normalizeSearch(n).contains(q),
        )
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Doanh thu theo dịch vụ',
              subtitle: 'Tháng 12/2026 · Toàn bộ chi nhánh',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm dịch vụ...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaCard(
                color: SpaColors.surfaceWarm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng doanh thu dịch vụ (thuần · khớp tuyệt đối theo chi nhánh)',
                      style: SpaTypography.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      SpaFormatters.vnd(total),
                      style: SpaTypography.kpiValue.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: names.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final name = names[idx];
                  final sLines = bySvc[name]!;
                  final sum = sLines.fold<int>(
                    0,
                    (s, l) => s + l.netAllocatedAmount,
                  );
                  return SpaCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OwnerServiceRevenueDetailScreen(serviceName: name),
                      ),
                    ),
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
                            Icons.spa_outlined,
                            color: SpaColors.goldDeep,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: SpaTypography.cardTitle),
                              Text(
                                '${sLines.length} hóa đơn phân bổ',
                                style: SpaTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          SpaFormatters.vnd(sum),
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

/// Bước 3 doanhthutheodichvu.png – Chi tiết 1 dịch vụ theo các chi nhánh
class OwnerServiceRevenueDetailScreen extends StatelessWidget {
  const OwnerServiceRevenueDetailScreen({super.key, required this.serviceName});

  final String serviceName;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final lines = state.ownerRevenueLines
        .where((l) => l.serviceName == serviceName)
        .toList();
    final total = lines.fold<int>(0, (s, l) => s + l.netAllocatedAmount);

    final byBranch = <String, List<OwnerRevenueAllocationLine>>{};
    for (final l in lines) {
      byBranch.putIfAbsent(l.branchId, () => []).add(l);
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: serviceName,
              subtitle: 'Tháng 12/2026 · Tất cả chi nhánh',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Số hóa đơn phân bổ',
                                style: SpaTypography.caption,
                              ),
                              Text(
                                '${lines.length} bill',
                                style: SpaTypography.kpiValue,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Doanh thu dịch vụ',
                                style: SpaTypography.caption,
                              ),
                              Text(
                                SpaFormatters.vnd(total),
                                style: SpaTypography.kpiValue,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chi tiết theo chi nhánh',
                    style: SpaTypography.sectionTitle,
                  ),
                  const SizedBox(height: 8),
                  for (final entry in byBranch.entries) ...[
                    SpaCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OwnerRevenueBillsScreen(
                            title:
                                '$serviceName · ${state.branchNameById(entry.key)}',
                            branchIdFilter: entry.key,
                            serviceNameFilter: serviceName,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            color: SpaColors.goldDeep,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${state.branchNameById(entry.key)} (${entry.value.length} bill)',
                              style: SpaTypography.bodyMedium,
                            ),
                          ),
                          Text(
                            SpaFormatters.vnd(
                              entry.value.fold<int>(
                                0,
                                (s, l) => s + l.netAllocatedAmount,
                              ),
                            ),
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
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  SpaButton(
                    label: 'Xem tất cả ${lines.length} hóa đơn nguồn',
                    icon: Icons.receipt_long_outlined,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OwnerRevenueBillsScreen(
                          title: 'Hóa đơn · $serviceName',
                          serviceNameFilter: serviceName,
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

/// Bước 4 & 5 doanhthuchinhanh.png – Danh sách & Chi tiết phân bổ giảm giá trên Bill nguồn
class OwnerRevenueBillsScreen extends StatelessWidget {
  const OwnerRevenueBillsScreen({
    super.key,
    required this.title,
    this.branchIdFilter,
    this.serviceNameFilter,
  });

  final String title;
  final String? branchIdFilter;
  final String? serviceNameFilter;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final list = state.ownerRevenueLines.where((l) {
      if (branchIdFilter != null && l.branchId != branchIdFilter) return false;
      if (serviceNameFilter != null && l.serviceName != serviceNameFilter) {
        return false;
      }
      return true;
    }).toList();
    final total = list.fold<int>(0, (s, l) => s + l.netAllocatedAmount);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: title,
              subtitle:
                  '${list.length} dòng phân bổ · ${SpaFormatters.vnd(total)}',
            ),
            Expanded(
              child: list.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.receipt_outlined,
                      title: 'Không có hóa đơn phù hợp',
                      description: 'Thử chọn chi nhánh hoặc dịch vụ khác.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      itemCount: list.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        if (idx == list.length) {
                          return const SpaNoticeBanner(
                            message:
                                'Nếu một hóa đơn gồm nhiều dịch vụ, tại đây chỉ cộng phần doanh thu thuần đã phân bổ cho dịch vụ đang xem (NT44).',
                          );
                        }
                        final line = list[idx];
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OwnerRevenueBillDetailScreen(line: line),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${line.billCode} · ${line.customerName}',
                                      style: SpaTypography.cardTitle,
                                    ),
                                    Text(
                                      '${SpaFormatters.dateShort(line.date)} · ${state.branchNameById(line.branchId)} · ${line.serviceName}',
                                      style: SpaTypography.caption,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                SpaFormatters.vnd(line.netAllocatedAmount),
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

class OwnerRevenueBillDetailScreen extends StatelessWidget {
  const OwnerRevenueBillDetailScreen({super.key, required this.line});

  final OwnerRevenueAllocationLine line;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final sameBillLines = state.ownerRevenueLines
        .where((l) => l.billCode == line.billCode)
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Bill ${line.billCode}',
              subtitle:
                  '${state.branchNameById(line.branchId)} · ${SpaFormatters.date(line.date)}',
              trailing: const SpaStatusBadge(
                label: 'Đã thanh toán',
                tone: SpaBadgeTone.solidGold,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _KvRow('Khách hàng', line.customerName),
                        _KvRow('Chi nhánh', state.branchNameById(line.branchId)),
                        _KvRow('Ngày lập', SpaFormatters.date(line.date)),
                        _KvRow('Thanh toán', line.paymentMethod),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chi tiết phân bổ dịch vụ trong hóa đơn',
                          style: SpaTypography.cardTitle,
                        ),
                        const Divider(height: 16),
                        for (final item in sameBillLines) ...[
                          _KvRow(
                            item.serviceName,
                            SpaFormatters.vnd(item.grossAmount),
                          ),
                          if (item.allocatedDiscount > 0)
                            _KvRow(
                              'Giảm giá phân bổ (${item.serviceName})',
                              '-${SpaFormatters.vnd(item.allocatedDiscount)}',
                            ),
                          _KvRow(
                            'Thuần ${item.serviceName}',
                            SpaFormatters.vnd(item.netAllocatedAmount),
                            bold: true,
                          ),
                          const Divider(height: 12),
                        ],
                        _KvRow(
                          'Tổng doanh thu thuần hóa đơn',
                          SpaFormatters.vnd(line.billTotalNet),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaNoticeBanner(
                    message:
                        'Phần doanh thu ${line.serviceName} của hóa đơn này là ${SpaFormatters.vnd(line.netAllocatedAmount)}. Tổng doanh thu thuần của toàn bộ hóa đơn là ${SpaFormatters.vnd(line.billTotalNet)}.',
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

class _NavRowCard extends StatelessWidget {
  const _NavRowCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
              color: SpaColors.goldTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: SpaColors.goldDeep, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SpaTypography.cardTitle),
                Text(
                  subtitle,
                  style: SpaTypography.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: SpaColors.textSecondary,
          ),
        ],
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
          Expanded(
            child: Text(
              label,
              style: bold ? SpaTypography.bodyMedium : SpaTypography.caption,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: bold
                ? SpaTypography.cardTitle.copyWith(color: SpaColors.goldDeep)
                : SpaTypography.bodyMedium,
          ),
        ],
      ),
    );
  }
}
