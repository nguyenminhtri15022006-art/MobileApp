import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_date_picker.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_kpi_card.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/manager_ops_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import '../manager/reports/operation_audit_log_screen.dart';
import '../manager/reports/shift_reconciliation_screen.dart';

/// CS05 (6/7) – Tài chính & thuế đa chi nhánh (taichinhvathue.png: 3 tab Đối soát ca | Hóa đơn & chứng từ | Thông tin thuế)
class OwnerFinanceTaxScreen extends StatefulWidget {
  const OwnerFinanceTaxScreen({super.key});

  @override
  State<OwnerFinanceTaxScreen> createState() => _OwnerFinanceTaxScreenState();
}

class _OwnerFinanceTaxScreenState extends State<OwnerFinanceTaxScreen> {
  int _tab = 0; // 0: Đối soát ca, 1: Hóa đơn & chứng từ, 2: Thông tin thuế
  String _branchId = 'all';
  bool _revealTaxCode = false;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Tài chính & thuế',
              subtitle: 'OWNER · Đối soát ca, chứng từ & thông tin thuế',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: const [
                  SpaFilterChipItem(value: 0, label: 'Đối soát ca'),
                  SpaFilterChipItem(value: 1, label: 'Chứng từ'),
                  SpaFilterChipItem(value: 2, label: 'Thông tin thuế'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => _buildReconciliationTab(context, state),
                1 => _buildVouchersTab(context, state),
                _ => _buildTaxTab(context, state),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReconciliationTab(BuildContext context, SpaAppState state) {
    final recons = state.scopedReconciliations
        .where((r) => _branchId == 'all' || r.branchId == _branchId)
        .toList();
    final varianceCnt = recons
        .where((r) => r.status == ReconciliationStatus.variance)
        .length;
    final balancedCnt = recons
        .where((r) => r.status == ReconciliationStatus.balanced)
        .length;
    final unclosedCnt = recons
        .where((r) => r.status == ReconciliationStatus.unclosed)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        DropdownButtonFormField<String>(
          initialValue: _branchId,
          isExpanded: true,
          items: [
            const DropdownMenuItem(
              value: 'all',
              child: Text(
                'Tất cả chi nhánh',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpaTypography.body,
              ),
            ),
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
        const SizedBox(height: 10),
        Row(
          children: [
            SpaKpiCard(
              icon: Icons.error_outline_rounded,
              label: 'Chênh lệch',
              value: '$varianceCnt',
              valueColor: SpaColors.error,
            ),
            const SizedBox(width: 8),
            SpaKpiCard(
              icon: Icons.check_circle_outline_rounded,
              label: 'Khớp',
              value: '$balancedCnt',
              valueColor: SpaColors.goldDeep,
            ),
            const SizedBox(width: 8),
            SpaKpiCard(
              icon: Icons.schedule_rounded,
              label: 'Chưa chốt',
              value: '$unclosedCnt',
              valueColor: SpaColors.warning,
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final r in recons) ...[
          SpaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ShiftReconciliationDetailScreen(record: r),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.branchNameById(r.branchId)} · ${r.shiftName} · ${SpaFormatters.date(r.date)}',
                        style: SpaTypography.cardTitle,
                      ),
                      Text(
                        'Lễ tân ${r.receptionistName}',
                        style: SpaTypography.caption,
                      ),
                    ],
                  ),
                ),
                SpaStatusBadge(
                  label: r.status == ReconciliationStatus.variance
                      ? 'Chênh ${SpaFormatters.vndSigned(r.variance)}'
                      : r.status.label,
                  tone: r.status == ReconciliationStatus.variance
                      ? SpaBadgeTone.error
                      : (r.status == ReconciliationStatus.balanced
                          ? SpaBadgeTone.active
                          : SpaBadgeTone.warning),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SpaNoticeBanner(
          message:
              'Chủ Spa chỉ xem và kiểm tra đối soát đa chi nhánh; không thực hiện chốt lại phiếu chốt ca đã khóa.',
        ),
      ],
    );
  }

  Widget _buildVouchersTab(BuildContext context, SpaAppState state) {
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);
    final bills = state.scopedBills
        .where((b) => _branchId == 'all' || b.branchId == _branchId)
        .where(
          (b) =>
              q.isEmpty ||
              SpaFormatters.normalizeSearch(
                '${b.code} ${b.customerName} ${b.serviceSummary}',
              ).contains(q),
        )
        .toList();
    final expenses = state.scopedShiftExpenses
        .where((e) => _branchId == 'all' || e.branchId == _branchId)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          style: SpaTypography.body,
          decoration: const InputDecoration(
            hintText: 'Tìm mã chứng từ, hóa đơn hoặc khách hàng...',
            prefixIcon: Icon(Icons.search_rounded, size: 18),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        const Text('Hóa đơn toàn hệ thống', style: SpaTypography.label),
        const SizedBox(height: 6),
        for (final b in bills) ...[
          SpaCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.code} · ${b.customerName}',
                        style: SpaTypography.cardTitle,
                      ),
                      Text(
                        '${state.branchNameById(b.branchId)} · ${b.isDeleted ? 'Đã xóa (0đ)' : (b.isPaid ? 'Đã thanh toán' : 'Chờ thanh toán')}',
                        style: SpaTypography.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  SpaFormatters.vnd(b.netTotal),
                  style: SpaTypography.cardTitle.copyWith(
                    color: b.isDeleted ? SpaColors.error : SpaColors.goldDeep,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        const Text('Phiếu chi tại quầy', style: SpaTypography.label),
        const SizedBox(height: 6),
        for (final e in expenses) ...[
          SpaCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.title, style: SpaTypography.bodyMedium),
                      Text(
                        '${e.actorName} · ${e.voucherNote}',
                        style: SpaTypography.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  '-${SpaFormatters.vnd(e.amount)}',
                  style: SpaTypography.bodyMedium.copyWith(
                    color: SpaColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildTaxTab(BuildContext context, SpaAppState state) {
    final profile = state.taxBusinessProfile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin đăng ký kinh doanh',
                style: SpaTypography.cardTitle,
              ),
              const Divider(height: 16),
              _KvRow('Tên cơ sở', profile.businessName),
              Row(
                children: [
                  const SizedBox(
                    width: 118,
                    child: Text('Mã số thuế', style: SpaTypography.caption),
                  ),
                  Expanded(
                    child: Text(
                      _revealTaxCode ? profile.taxCode : profile.maskedTaxCode,
                      style: SpaTypography.bodyMedium,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _revealTaxCode
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                      color: SpaColors.goldDeep,
                    ),
                    onPressed: () =>
                        setState(() => _revealTaxCode = !_revealTaxCode),
                  ),
                ],
              ),
              _KvRow('Địa chỉ đăng ký', profile.address),
              _KvRow('Email liên hệ', profile.contactEmail),
              _KvRow('Danh tính hóa đơn', profile.invoiceIdentity),
              _KvRow('Ngày hiệu lực', profile.effectiveDateLabel),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Chi nhánh liên kết', style: SpaTypography.cardTitle),
              const SizedBox(height: 6),
              for (final b in state.branches)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: SpaColors.goldDeep,
                  title: Text(b.name, style: SpaTypography.bodyMedium),
                  subtitle: Text(
                    (profile.linkedBranches[b.id] ?? false)
                        ? 'Đã liên kết xuất chứng từ'
                        : 'Chưa liên kết',
                    style: SpaTypography.caption,
                  ),
                  value: profile.linkedBranches[b.id] ?? false,
                  onChanged: (v) {
                    final nextMap =
                        Map<String, bool>.from(profile.linkedBranches);
                    nextMap[b.id] = v;
                    state.ownerUpdateTaxProfile(
                      profile.copyWith(linkedBranches: nextMap),
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SpaButton(
          label: 'Chỉnh sửa thông tin thuế',
          icon: Icons.edit_outlined,
          onPressed: () => _openEditTaxSheet(context, state),
        ),
        const SizedBox(height: 10),
        SpaNoticeBanner(
          title: 'Nhật ký chỉnh sửa gần nhất',
          message:
              '${profile.lastEditSummary}. Dữ liệu phục vụ lưu chứng từ; nghĩa vụ thuế đối chiếu theo hồ sơ thực tế.',
        ),
      ],
    );
  }

  void _openEditTaxSheet(BuildContext context, SpaAppState state) {
    final p = state.taxBusinessProfile;
    final nameCtrl = TextEditingController(text: p.businessName);
    final emailCtrl = TextEditingController(text: p.contactEmail);
    final addrCtrl = TextEditingController(text: p.address);

    showSpaBottomSheet<void>(
      context: context,
      title: 'Cập nhật thông tin thuế',
      child: Column(
        children: [
          SpaTextField(
            label: 'Tên cơ sở kinh doanh',
            controller: nameCtrl,
            requiredField: true,
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Email liên hệ chứng từ',
            controller: emailCtrl,
            requiredField: true,
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Địa chỉ đăng ký',
            controller: addrCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Lưu thông tin',
            onPressed: () {
              state.ownerUpdateTaxProfile(
                p.copyWith(
                  businessName: nameCtrl.text.trim(),
                  contactEmail: emailCtrl.text.trim(),
                  address: addrCtrl.text.trim(),
                ),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// CS06 – Nhật ký quản lý đa chi nhánh của Chủ Spa (nhatkyvanhanh1.png & nhatkyvanhanh2.png)
/// - Có chọn chi nhánh (Tất cả chi nhánh / CN Quận 3 / CN Thủ Đức) + chọn Một ngày / Khoảng ngày.
/// - Luôn sắp mới nhất trước; KHÔNG đặt nút duyệt trực tiếp trong Nhật ký (NT43).
class OwnerAuditLogScreen extends StatefulWidget {
  const OwnerAuditLogScreen({super.key});

  @override
  State<OwnerAuditLogScreen> createState() => _OwnerAuditLogScreenState();
}

class _OwnerAuditLogScreenState extends State<OwnerAuditLogScreen> {
  static const _categories = <String>[
    'Tất cả',
    'Lịch hẹn & phục vụ',
    'Nhân sự & lương',
    'Hóa đơn',
    'Kho',
    'Công việc',
  ];

  String _branchId = 'all';
  String _category = 'Tất cả';
  late SpaDateSelection _dateSelection;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dateSelection = SpaDateSelection(
      isRange: true,
      startDate: DateTime(2026, 12, 12),
      endDate: DateTime(2026, 12, 17),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesDate(DateTime ts) {
    final d = DateTime(ts.year, ts.month, ts.day);
    final s = DateTime(
      _dateSelection.startDate.year,
      _dateSelection.startDate.month,
      _dateSelection.startDate.day,
    );
    final e = DateTime(
      _dateSelection.endDate.year,
      _dateSelection.endDate.month,
      _dateSelection.endDate.day,
    );
    return !d.isBefore(s) && !d.isAfter(e);
  }

  bool _matchesCategory(AuditLogEntry e) {
    if (_category == 'Tất cả') return true;
    final cat = SpaFormatters.normalizeSearch(e.category);
    switch (_category) {
      case 'Lịch hẹn & phục vụ':
        return cat.contains('lich hen') || cat.contains('phuc vu');
      case 'Nhân sự & lương':
        return cat.contains('nhan su') || cat.contains('luong');
      case 'Hóa đơn':
        return cat.contains('hoa don') || cat.contains('bill');
      case 'Kho':
        return cat.contains('kho') || cat.contains('kiem ke');
      case 'Công việc':
        return cat.contains('cong viec');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);

    final list = state.scopedAuditLogs
        .where((e) => _branchId == 'all' || e.branchId == _branchId)
        .where((e) => _matchesDate(e.timestamp) && _matchesCategory(e))
        .where((e) {
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch(
        '${e.actionTitle} ${e.detail} ${e.actorName} ${e.sourceCode ?? ''}',
      ).contains(q);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Nhật ký quản lý',
              subtitle: 'OWNER · Toàn bộ chi nhánh (mới nhất trước)',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _branchId,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text(
                            'Tất cả chi nhánh',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpaTypography.body,
                          ),
                        ),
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
                  const SizedBox(width: 8),
                  InkWell(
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
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: SpaColors.cardSurface,
                        borderRadius: BorderRadius.circular(
                          SpaSpacing.radiusMd,
                        ),
                        border: Border.all(color: SpaColors.goldBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: SpaColors.goldDeep,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _dateSelection.displayLabel,
                            style: SpaTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SpaFilterChips<String>(
              items: [
                for (final c in _categories)
                  SpaFilterChipItem(value: c, label: c),
              ],
              selected: _category,
              onSelected: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm mã, nhân viên, khách, thao tác...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.history_toggle_off_rounded,
                      title: 'Không có nhật ký phù hợp',
                      description: 'Thử chọn khoảng ngày rộng hơn hoặc bỏ lọc.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: list.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        if (idx == list.length) {
                          return const SpaNoticeBanner(
                            message:
                                'Nhật ký chỉ dùng để tra cứu đa chi nhánh (mới nhất trước). Việc duyệt đề xuất thực hiện ở tab Cần duyệt (NT43).',
                          );
                        }
                        final e = list[idx];
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AuditLogDetailScreen(entry: e),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${SpaFormatters.dateTime(e.timestamp)} · ${e.actorName}',
                                      style: SpaTypography.caption,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: e.category,
                                    tone: e.category == 'Hóa đơn'
                                        ? SpaBadgeTone.error
                                        : SpaBadgeTone.active,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${e.actionTitle} (${state.branchNameById(e.branchId)})',
                                style: SpaTypography.bodyMedium,
                              ),
                              Text(
                                e.detail,
                                style: SpaTypography.caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
