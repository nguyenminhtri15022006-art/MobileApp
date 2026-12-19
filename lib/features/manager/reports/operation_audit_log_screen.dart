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
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../models/manager_ops_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL12 (4/4) – Nhật ký vận hành (nhatkyvanhanh1.png & nhatkyvanhanh2.png)
/// - Khóa phạm vi 1 chi nhánh (CN Quận 3), không có chọn chi nhánh.
/// - Chọn Một ngày hoặc Khoảng ngày; đổi tab vẫn giữ ngày đã chọn.
/// - Luôn sắp mới nhất trước (kể cả tab Tất cả).
/// - Bill đã xóa: Quản lý có nút "Xác nhận đã kiểm tra" độc lập với "Đã xem" & Chủ Spa (QD10–QD11).
class OperationAuditLogScreen extends StatefulWidget {
  const OperationAuditLogScreen({super.key, this.initialCategory = 'Tất cả'});

  final String initialCategory;

  @override
  State<OperationAuditLogScreen> createState() =>
      _OperationAuditLogScreenState();
}

class _OperationAuditLogScreenState extends State<OperationAuditLogScreen> {
  static const _categories = <String>[
    'Tất cả',
    'Lịch hẹn & phục vụ',
    'Nhân sự & lương',
    'Hóa đơn',
    'Kho',
    'Công việc',
  ];

  late String _category;
  late SpaDateSelection _dateSelection;
  bool _onlyUnread = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _category = _categories.contains(widget.initialCategory)
        ? widget.initialCategory
        : 'Tất cả';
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

  bool _matchesCategory(AuditLogEntry e) {
    if (_category == 'Tất cả') return true;
    final cat = SpaFormatters.normalizeSearch(e.category);
    switch (_category) {
      case 'Lịch hẹn & phục vụ':
        return cat.contains('lich hen') ||
            cat.contains('phuc vu') ||
            cat.contains('dieu phoi');
      case 'Nhân sự & lương':
        return cat.contains('nhan su') ||
            cat.contains('luong') ||
            cat.contains('cham cong');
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
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);

    final inRange = state.scopedAuditLogs
        .where((e) => _matchesDate(e.timestamp) && _matchesCategory(e))
        .where((e) {
      if (q.isEmpty) return true;
      final hay = SpaFormatters.normalizeSearch(
        '${e.actionTitle} ${e.detail} ${e.actorName} ${e.sourceCode ?? ''} ${e.category}',
      );
      return hay.contains(q);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final unreadInView =
        inRange.where((e) => !state.isAuditLogRead(e.id)).length;
    final visible = _onlyUnread
        ? inRange.where((e) => !state.isAuditLogRead(e.id)).toList()
        : inRange;

    // Nhóm theo từng ngày (mới nhất trước)
    final grouped = <String, List<AuditLogEntry>>{};
    for (final entry in visible) {
      final key = SpaFormatters.date(entry.timestamp);
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Nhật ký vận hành',
              subtitle: '$branchName · chỉ hiển thị chi nhánh quản lý',
            ),
            // Ô chọn thời gian (Một ngày / Khoảng ngày) + nút lọc Chưa xem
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
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => setState(() => _onlyUnread = !_onlyUnread),
                    borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: _onlyUnread
                            ? SpaColors.goldDeep
                            : SpaColors.cardSurface,
                        borderRadius: BorderRadius.circular(
                          SpaSpacing.radiusMd,
                        ),
                        border: Border.all(
                          color: _onlyUnread
                              ? SpaColors.goldDeep
                              : SpaColors.goldBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.filter_list_rounded,
                            size: 16,
                            color: _onlyUnread
                                ? SpaColors.textOnGold
                                : SpaColors.goldDeep,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Chưa xem',
                            style: SpaTypography.caption.copyWith(
                              color: _onlyUnread
                                  ? SpaColors.textOnGold
                                  : SpaColors.textPrimary,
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

            // Tab ngang chọn loại hoạt động (giữ nguyên khoảng ngày đã chọn)
            SpaFilterChips<String>(
              items: [
                for (final c in _categories)
                  SpaFilterChipItem(value: c, label: c),
              ],
              selected: _category,
              onSelected: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 8),

            // Ô tìm kiếm tiếng Việt có dấu/không dấu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: InputDecoration(
                  hintText: 'Tìm mã bill, mã lịch, nhân viên, khách...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: SpaColors.textSecondary,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Dải tóm tắt số thao tác & chưa xem
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaCard(
                color: SpaColors.surfaceWarm,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.list_alt_rounded,
                      size: 16,
                      color: SpaColors.goldDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${inRange.length} thao tác · $unreadInView chưa xem',
                        style: SpaTypography.bodyMedium.copyWith(
                          color: unreadInView > 0
                              ? SpaColors.error
                              : SpaColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'Mới nhất trước',
                      style: SpaTypography.micro,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Danh sách thao tác nhóm theo ngày
            Expanded(
              child: visible.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.history_toggle_off_rounded,
                      title: 'Không có nhật ký phù hợp',
                      description:
                          'Thử đổi khoảng ngày, chọn tab Tất cả hoặc xóa từ khóa tìm kiếm.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      children: [
                        for (final group in grouped.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: SpaColors.goldDeep,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  group.key,
                                  style: SpaTypography.label.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final item in group.value) ...[
                            _AuditEntryTile(
                              entry: item,
                              isRead: state.isAuditLogRead(item.id),
                              onTap: () {
                                state.markAuditLogRead(item.id);
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        AuditLogDetailScreen(entry: item),
                                  ),
                                );
                              },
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
                                size: 15,
                                color: SpaColors.goldDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Chỉ hiển thị thao tác tại $branchName. Đổi tab hoạt động vẫn giữ khoảng ngày đã chọn.',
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

class _AuditEntryTile extends StatelessWidget {
  const _AuditEntryTile({
    required this.entry,
    required this.isRead,
    required this.onTap,
  });

  final AuditLogEntry entry;
  final bool isRead;
  final VoidCallback onTap;

  bool get _isDeletedBill =>
      entry.category == 'Hóa đơn' &&
      SpaFormatters.normalizeSearch(entry.actionTitle).contains('xoa');

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = _iconAndTone();
    return SpaCard(
      onTap: onTap,
      color: _isDeletedBill && !isRead
          ? SpaColors.errorBg
          : (!isRead ? SpaColors.surfaceWarm : SpaColors.cardSurface),
      borderColor: _isDeletedBill
          ? SpaColors.error.withValues(alpha: 0.45)
          : (!isRead ? SpaColors.goldPrimary : SpaColors.goldBorder),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _isDeletedBill ? SpaColors.errorBg : SpaColors.goldTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: _isDeletedBill ? SpaColors.error : SpaColors.goldDeep,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!isRead) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _isDeletedBill
                              ? SpaColors.error
                              : SpaColors.goldDeep,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Expanded(
                      child: Text(
                        '${SpaFormatters.time(entry.timestamp)} · ${entry.actorName}',
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    SpaStatusBadge(label: entry.category, tone: tone),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  entry.actionTitle,
                  style: SpaTypography.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  entry.detail,
                  style: SpaTypography.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: SpaColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  (IconData, SpaBadgeTone) _iconAndTone() {
    if (_isDeletedBill) {
      return (Icons.receipt_long_outlined, SpaBadgeTone.error);
    }
    final c = SpaFormatters.normalizeSearch(entry.category);
    if (c.contains('kho')) {
      return (Icons.inventory_2_outlined, SpaBadgeTone.active);
    }
    if (c.contains('lich') || c.contains('phuc vu')) {
      return (Icons.event_repeat_rounded, SpaBadgeTone.warning);
    }
    if (c.contains('cong viec')) {
      return (Icons.checklist_rounded, SpaBadgeTone.active);
    }
    return (Icons.manage_accounts_outlined, SpaBadgeTone.neutral);
  }
}

/// Màn hình Chi tiết thao tác theo ngữ cảnh (nhatkyvanhanh2.png: Xóa bill / Đổi lịch / Chấm công / Kiểm kê)
class AuditLogDetailScreen extends StatelessWidget {
  const AuditLogDetailScreen({super.key, required this.entry});

  final AuditLogEntry entry;

  bool get _isDeletedBill =>
      entry.category == 'Hóa đơn' &&
      SpaFormatters.normalizeSearch(entry.actionTitle).contains('xoa');

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(entry.branchId);
    final isRead = state.isAuditLogRead(entry.id);

    BillRecord? linkedBill;
    if (entry.sourceCode != null) {
      for (final b in state.scopedBills) {
        if (b.code == entry.sourceCode) {
          linkedBill = b;
          break;
        }
      }
    }

    StockCheckRecord? linkedStockCheck;
    if (entry.sourceCode != null) {
      for (final sc in state.scopedStockChecks) {
        if (sc.code == entry.sourceCode) {
          linkedStockCheck = sc;
          break;
        }
      }
    }

    final detailHeaderTitle = _isDeletedBill
        ? 'Chi tiết thao tác · Xóa bill'
        : linkedStockCheck != null
            ? 'Chi tiết thao tác · Kiểm kê'
            : 'Chi tiết thao tác · ${entry.category}';

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: detailHeaderTitle,
              subtitle:
                  '$branchName · ${SpaFormatters.dateTime(entry.timestamp)}',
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
                                entry.actionTitle,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            SpaStatusBadge(
                              label: entry.category,
                              tone: _isDeletedBill
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _DetailRow(
                          'Người thực hiện',
                          '${entry.actorName} (${entry.actorRole})',
                        ),
                        _DetailRow('Chi nhánh', branchName),
                        _DetailRow(
                          'Thời gian ghi nhận',
                          SpaFormatters.dateTime(entry.timestamp),
                        ),
                        if (entry.sourceCode != null)
                          _DetailRow('Mã đối tượng', entry.sourceCode!),
                        _DetailRow('Nội dung chi tiết', entry.detail),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 1. Khối ngữ cảnh XÓA BILL (QD10–QD11: không duyệt/từ chối xóa; xác nhận kiểm tra độc lập)
                  if (_isDeletedBill && linkedBill != null) ...[
                    SpaCard(
                      borderColor: SpaColors.error.withValues(alpha: 0.45),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thông tin hóa đơn đã xóa',
                            style: SpaTypography.cardTitle.copyWith(
                              color: SpaColors.error,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _DetailRow('Mã hóa đơn', linkedBill.code),
                          _DetailRow('Khách hàng', linkedBill.customerName),
                          _DetailRow('Dịch vụ', linkedBill.serviceSummary),
                          _DetailRow(
                            'Số tiền gốc',
                            SpaFormatters.vnd(linkedBill.netTotal),
                          ),
                          _DetailRow(
                            'Doanh thu hạch toán',
                            '0đ (Tiền đã thu chuyển mục chờ đối soát)',
                          ),
                          _DetailRow(
                            'Lý do xóa (bắt buộc)',
                            linkedBill.deleteReason ?? 'Lập trùng hóa đơn',
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const SpaStatusBadge(
                                label: 'Đã thu / chờ thu',
                                tone: SpaBadgeTone.warning,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: SpaColors.textSecondary,
                                ),
                              ),
                              const SpaStatusBadge(
                                label: 'Đã xóa',
                                tone: SpaBadgeTone.error,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MiniLinkChip(
                                label: 'Xem bill gốc',
                                onTap: () => _showQuickInfo(
                                  context,
                                  'Bill gốc ${linkedBill!.code}',
                                  'Khách: ${linkedBill.customerName}\nDịch vụ: ${linkedBill.serviceSummary}\nTổng gốc: ${SpaFormatters.vnd(linkedBill.netTotal)}\nTrạng thái: Đã xóa (0đ doanh thu).',
                                ),
                              ),
                              _MiniLinkChip(
                                label: 'Xem bill thay thế',
                                onTap: () => _showQuickInfo(
                                  context,
                                  'Bill thay thế HD-1026',
                                  'Khách: Chị Hải Yến\nDịch vụ: Massage toàn thân tinh dầu\nĐã thanh toán: 400.000đ · Hợp lệ.',
                                ),
                              ),
                              _MiniLinkChip(
                                label: 'Xem phiếu chốt ca',
                                onTap: () => _showQuickInfo(
                                  context,
                                  'Phiếu chốt ca liên quan',
                                  'Tiền bill ${linkedBill!.code} được tách riêng ở dòng "Bill đã xóa – chờ đối soát", không cộng vào doanh thu ca.',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SpaCard(
                      color: linkedBill.managerVerified
                          ? SpaColors.surfaceWarm
                          : SpaColors.cardSurface,
                      borderColor: linkedBill.managerVerified
                          ? SpaColors.goldPrimary
                          : SpaColors.goldBorder,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                linkedBill.managerVerified
                                    ? Icons.verified_rounded
                                    : Icons.pending_actions_rounded,
                                color: SpaColors.goldDeep,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  linkedBill.managerVerified
                                      ? 'Đã kiểm tra · QL Mai Anh'
                                      : 'Chờ Quản lý xác nhận kiểm tra',
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            linkedBill.managerVerified
                                ? 'Đã ghi nhận Quản lý kiểm tra độc lập với Chủ Spa; hóa đơn vẫn giữ nguyên trạng thái Đã xóa.'
                                : 'Thao tác này tách riêng với trạng thái "Đã xem" và độc lập với xác nhận của Chủ Spa. Không có nút duyệt hoặc khôi phục xóa bill.',
                            style: SpaTypography.caption,
                          ),
                          if (!linkedBill.managerVerified) ...[
                            const SizedBox(height: 12),
                            SpaButton(
                              label: 'Xác nhận đã kiểm tra',
                              icon: Icons.verified_outlined,
                              onPressed: () {
                                state.verifyDeletedBillByManager(
                                  linkedBill!.code,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Đã xác nhận kiểm tra bill ${linkedBill.code}.',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // 2. Khối ngữ cảnh KIỂM KÊ CUỐI CA (Step 8 của nhatkyvanhanh2.png)
                  if (linkedStockCheck != null) ...[
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bảng chênh lệch kiểm kê (${linkedStockCheck.code})',
                            style: SpaTypography.cardTitle,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: SpaColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    'Mặt hàng',
                                    style: SpaTypography.caption,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Trước',
                                    style: SpaTypography.caption,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Thực',
                                    style: SpaTypography.caption,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Chênh',
                                    style: SpaTypography.caption,
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final line in linkedStockCheck.lines) ...[
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      line.itemName,
                                      style: SpaTypography.body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${line.systemStock}',
                                      style: SpaTypography.body,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${line.countedStock}',
                                      style: SpaTypography.bodyMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      line.variance == 0
                                          ? '0'
                                          : '${line.variance}',
                                      style: SpaTypography.bodyMedium.copyWith(
                                        color: line.variance < 0
                                            ? SpaColors.error
                                            : SpaColors.goldDeep,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Divider(height: 16),
                          _DetailRow(
                            'Lý do kiểm kê',
                            linkedStockCheck.reason,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tồn kho đã được cập nhật khi xác nhận kiểm kê; không phải đề nghị nhập hàng.',
                            style: SpaTypography.caption.copyWith(
                              color: SpaColors.goldDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 3. Khối ghi chú chung cho Nhân sự / Lịch hẹn / Công việc
                  if (!_isDeletedBill && linkedStockCheck == null) ...[
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: SpaColors.goldDeep,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Mọi thao tác phát sinh tại $branchName đều được lưu vết bất biến kèm người thực hiện, thời điểm và lý do.',
                              style: SpaTypography.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  SpaButton(
                    label: isRead ? 'Đã xem nhật ký này' : 'Đánh dấu đã xem',
                    icon: isRead
                        ? Icons.check_circle_rounded
                        : Icons.visibility_outlined,
                    variant: isRead
                        ? SpaButtonVariant.secondary
                        : SpaButtonVariant.primary,
                    onPressed: () {
                      state.markAuditLogRead(entry.id);
                      Navigator.of(context).pop();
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

  void _showQuickInfo(BuildContext context, String title, String content) {
    showSpaBottomSheet<void>(
      context: context,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(content, style: SpaTypography.body),
          const SizedBox(height: 14),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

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
            width: 126,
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

class _MiniLinkChip extends StatelessWidget {
  const _MiniLinkChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: SpaColors.goldTint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SpaColors.goldBorder),
        ),
        child: Text(
          '$label ›',
          style: SpaTypography.caption.copyWith(
            color: SpaColors.goldDeep,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
