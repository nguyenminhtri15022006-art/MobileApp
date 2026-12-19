import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_before_after_card.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/owner_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// CS02–CS04 – Tab Cần duyệt của Chủ Spa (duyetnhap.png, duyetnhansu.png, cankiemtra.png, LS.png)
/// - Chờ duyệt: Kho (duyệt KHÔNG tăng tồn — QD17) & Nhân sự (áp dụng từ ngày hiệu lực — QD18).
/// - Cần kiểm tra: Hậu kiểm bill đã xóa (OK · Lý do hợp lệ độc lập Quản lý; không duyệt/từ chối xóa — QD10).
/// - Lịch sử: Tra cứu quyết định đa chi nhánh + timeline.
class OwnerApprovalsTab extends StatefulWidget {
  const OwnerApprovalsTab({super.key});

  @override
  State<OwnerApprovalsTab> createState() => _OwnerApprovalsTabState();
}

class _OwnerApprovalsTabState extends State<OwnerApprovalsTab> {
  int _tab = 0; // 0: Chờ duyệt, 1: Cần kiểm tra, 2: Lịch sử
  String _categoryFilter = 'Tất cả';
  String _branchFilter = 'all';
  String _historyCatFilter = 'Tất cả';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final pendingProposals = state.proposals
        .where((p) => p.status == RequestStatus.pending)
        .toList();
    final pendingDeletedBills = state.scopedBills
        .where((b) => b.isDeleted && !b.ownerVerified)
        .toList();

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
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
                          'Cần duyệt',
                          style:
                              SpaTypography.screenTitle.copyWith(fontSize: 19),
                        ),
                        Text(
                          'OWNER · Duyệt đề xuất & Hậu kiểm bill xóa',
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
                ],
              ),
            ),

            // 3 sub-tab: Chờ duyệt | Cần kiểm tra | Lịch sử
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Chờ duyệt',
                    count: pendingProposals.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Cần kiểm tra',
                    count: pendingDeletedBills.length,
                  ),
                  const SpaFilterChipItem(value: 2, label: 'Lịch sử'),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: switch (_tab) {
                0 => _buildPendingTab(context, state, pendingProposals),
                1 => _buildCheckDeletedTab(context, state, pendingDeletedBills),
                _ => _buildHistoryTab(context, state),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTab(
    BuildContext context,
    SpaAppState state,
    List<ApprovalProposal> pending,
  ) {
    final filtered = pending.where((p) {
      if (_categoryFilter != 'Tất cả' && p.category != _categoryFilter) {
        return false;
      }
      if (_branchFilter != 'all' && p.branchId != _branchFilter) return false;
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _branchFilter,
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
                    if (v != null) setState(() => _branchFilter = v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SpaFilterChips<String>(
          items: const [
            SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
            SpaFilterChipItem(value: 'Kho', label: 'Kho'),
            SpaFilterChipItem(value: 'Nhân sự', label: 'Nhân sự'),
          ],
          selected: _categoryFilter,
          onSelected: (v) => setState(() => _categoryFilter = v),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const SpaEmptyState(
                  icon: Icons.verified_outlined,
                  title: 'Không còn đề xuất chờ duyệt',
                  description:
                      'Khi Quản lý chi nhánh gửi đề nghị nhập hàng hoặc đề xuất lương/chính sách, mục sẽ hiển thị tại đây.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final p = filtered[idx];
                    return SpaPolicyHistoryCard(
                      code: p.code,
                      title: p.title,
                      subtitle:
                          '${p.category} · ${state.branchNameById(p.branchId)}',
                      beforeValue: p.beforeValue,
                      afterValue: p.afterValue,
                      effectiveDateLabel: p.effectiveDateLabel,
                      proposerLabel: p.proposerName,
                      statusLabel: 'Chờ duyệt',
                      statusTone: SpaBadgeTone.warning,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              OwnerProposalDetailScreen(proposalId: p.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCheckDeletedTab(
    BuildContext context,
    SpaAppState state,
    List<BillRecord> pendingDeleted,
  ) {
    final filtered = pendingDeleted.where((b) {
      if (_branchFilter != 'all' && b.branchId != _branchFilter) return false;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        const SpaNoticeBanner(
          message:
              'Cần kiểm tra: các thao tác xóa bill đã thực hiện, chờ đối chiếu hậu kiểm. Không phải chờ duyệt để xóa (QD10).',
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const SpaEmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: 'Đã đối chiếu toàn bộ bill xóa',
            description:
                'Mọi bill xóa đã xác nhận kiểm tra đều được lưu trong tab Lịch sử.',
          )
        else
          for (final bill in filtered) ...[
            SpaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OwnerDeletedBillCheckScreen(billCode: bill.code),
                ),
              ),
              borderColor: SpaColors.error.withValues(alpha: 0.45),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SpaColors.errorBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: SpaColors.error,
                      size: 20,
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
                                '${bill.code} · Hóa đơn đã xóa',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            const SpaStatusBadge(
                              label: 'Cần kiểm tra',
                              tone: SpaBadgeTone.error,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${bill.deletedBy ?? 'Lễ tân'} · ${state.branchNameById(bill.branchId)}',
                          style: SpaTypography.caption,
                        ),
                        Text(
                          '${SpaFormatters.vnd(bill.netTotal)} · Lý do: ${bill.deleteReason ?? ''}',
                          style: SpaTypography.bodyMedium,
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
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Widget _buildHistoryTab(BuildContext context, SpaAppState state) {
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);
    final items = state.ownerDecisionHistory.where((h) {
      if (_historyCatFilter != 'Tất cả' && h.category != _historyCatFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch(
        '${h.code} ${h.title} ${h.proposerLabel} ${h.summaryDetail}',
      ).contains(q);
    }).toList();

    return Column(
      children: [
        SpaFilterChips<String>(
          items: const [
            SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
            SpaFilterChipItem(value: 'Nhập hàng', label: 'Nhập hàng'),
            SpaFilterChipItem(value: 'Nhân sự', label: 'Nhân sự'),
            SpaFilterChipItem(value: 'Hóa đơn', label: 'Hóa đơn'),
          ],
          selected: _historyCatFilter,
          onSelected: (v) => setState(() => _historyCatFilter = v),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            style: SpaTypography.body,
            decoration: const InputDecoration(
              hintText: 'Tìm theo mã, nội dung, người xử lý...',
              prefixIcon: Icon(Icons.search_rounded, size: 18),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? const SpaEmptyState(
                  icon: Icons.history_rounded,
                  title: 'Chưa có lịch sử phù hợp',
                  description: 'Thử đổi bộ lọc hoặc từ khóa tìm kiếm.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final h = items[idx];
                    return SpaCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              _OwnerDecisionHistoryDetailScreen(item: h),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${h.code} · ${h.category}',
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    SpaStatusBadge(
                                      label: h.resultLabel,
                                      tone: h.isApproved
                                          ? SpaBadgeTone.active
                                          : SpaBadgeTone.error,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  h.title,
                                  style: SpaTypography.bodyMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${state.branchNameById(h.branchId)} · ${SpaFormatters.dateTime(h.decidedAt)}',
                                  style: SpaTypography.caption,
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
                  },
                ),
        ),
      ],
    );
  }
}

/// Chi tiết đề nghị chờ duyệt (duyetnhap.png & duyetnhansu.png)
class OwnerProposalDetailScreen extends StatelessWidget {
  const OwnerProposalDetailScreen({super.key, required this.proposalId});

  final String proposalId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final proposal = state.proposals.firstWhere(
      (p) => p.id == proposalId,
      orElse: () => state.proposals.first,
    );
    final isKho = proposal.category == 'Kho';

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: isKho ? 'Chi tiết đề nghị nhập' : 'Chi tiết đề xuất nhân sự',
              subtitle:
                  '${proposal.code} · ${state.branchNameById(proposal.branchId)}',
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
                                proposal.title,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: proposal.status.label,
                              tone: proposal.status == RequestStatus.pending
                                  ? SpaBadgeTone.warning
                                  : (proposal.status == RequestStatus.approved
                                      ? SpaBadgeTone.active
                                      : SpaBadgeTone.error),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow('Mã đề nghị', proposal.code),
                        _KvRow('Người đề nghị', proposal.proposerName),
                        _KvRow(
                          'Chi nhánh',
                          state.branchNameById(proposal.branchId),
                        ),
                        _KvRow('Mức / Tồn hiện tại', proposal.beforeValue),
                        _KvRow('Mức / Số lượng đề xuất', proposal.afterValue),
                        _KvRow('Hiệu lực dự kiến', proposal.effectiveDateLabel),
                        _KvRow('Lý do đề xuất', proposal.reason),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaNoticeBanner(
                    message: isKho
                        ? 'Duyệt đề nghị KHÔNG làm thay đổi số tồn kho (QD17). Chỉ khi Quản lý hoặc Chủ Spa lập Phiếu nhập kho thực tế tồn mới tăng.'
                        : 'Mức mới chỉ áp dụng từ ngày hiệu lực sau khi duyệt, không hồi tố các kỳ lương đã chốt (QD18).',
                  ),
                  const SizedBox(height: 16),
                  if (proposal.status == RequestStatus.pending)
                    Row(
                      children: [
                        Expanded(
                          child: SpaButton(
                            label: 'Từ chối',
                            variant: SpaButtonVariant.danger,
                            onPressed: () =>
                                _openRejectSheet(context, proposal),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpaButton(
                            label: isKho ? 'Duyệt đề nghị' : 'Duyệt đề xuất',
                            icon: Icons.check_circle_outline_rounded,
                            onPressed: () =>
                                _openApproveSheet(context, proposal, isKho),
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

  void _openApproveSheet(
    BuildContext context,
    ApprovalProposal proposal,
    bool isKho,
  ) {
    final state = SpaAppScope.of(context);
    final noteCtrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận duyệt ${proposal.code}?',
      subtitle: proposal.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KvRow('Trước', proposal.beforeValue),
          _KvRow('Sau duyệt', proposal.afterValue),
          const SizedBox(height: 8),
          SpaTextField(
            label: 'Ghi chú (không bắt buộc)',
            controller: noteCtrl,
            hintText: 'Nhập ghi chú duyệt...',
          ),
          const SizedBox(height: 10),
          SpaNoticeBanner(
            message: isKho
                ? 'Xác nhận: duyệt đề nghị chưa cập nhật số tồn kho.'
                : 'Áp dụng từ ${proposal.effectiveDateLabel}.',
          ),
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
                  label: 'Xác nhận duyệt',
                  onPressed: () {
                    final (_, err) = state.decideApprovalProposalByOwner(
                      proposalId: proposal.id,
                      approve: true,
                      noteOrRejectReason: noteCtrl.text,
                    );
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ??
                              'Đã duyệt ${proposal.code} và gửi thông báo cho Quản lý.',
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

  void _openRejectSheet(BuildContext context, ApprovalProposal proposal) {
    final state = SpaAppScope.of(context);
    final reasonCtrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận từ chối ${proposal.code}?',
      subtitle: 'Bắt buộc nhập lý do từ chối',
      child: Column(
        children: [
          SpaTextField(
            label: 'Lý do từ chối',
            controller: reasonCtrl,
            requiredField: true,
            hintText: 'VD: Kiểm tra lại số lượng cần mua / bổ sung đánh giá...',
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
                  label: 'Xác nhận từ chối',
                  variant: SpaButtonVariant.danger,
                  onPressed: () {
                    final (_, err) = state.decideApprovalProposalByOwner(
                      proposalId: proposal.id,
                      approve: false,
                      noteOrRejectReason: reasonCtrl.text,
                    );
                    if (err != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                      return;
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã từ chối ${proposal.code}.'),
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
}

/// Bước 2–4 cankiemtra.png – Chi tiết hậu kiểm bill đã xóa của Chủ Spa (độc lập với Quản lý!)
class OwnerDeletedBillCheckScreen extends StatelessWidget {
  const OwnerDeletedBillCheckScreen({super.key, required this.billCode});

  final String billCode;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final bill = state.scopedBills.firstWhere(
      (b) => b.code == billCode,
      orElse: () => state.scopedBills.first,
    );

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết hóa đơn đã xóa · ${bill.code}',
              subtitle: state.branchNameById(bill.branchId),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thông tin hóa đơn gốc (chỉ đọc)',
                          style: SpaTypography.cardTitle,
                        ),
                        const Divider(height: 14),
                        _KvRow('Khách hàng', bill.customerName),
                        _KvRow('Dịch vụ', bill.serviceSummary),
                        _KvRow('Số tiền gốc', SpaFormatters.vnd(bill.netTotal)),
                        _KvRow(
                          'Doanh thu hạch toán',
                          '0đ (Tiền đã thu chờ đối soát)',
                        ),
                        _KvRow('Người xóa', bill.deletedBy ?? 'Lễ tân'),
                        _KvRow('Lý do xóa', bill.deleteReason ?? ''),
                        _KvRow(
                          'Quản lý chi nhánh kiểm tra',
                          bill.managerVerified ? 'Đã kiểm tra' : 'Chưa kiểm tra',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (bill.ownerVerified)
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      borderColor: SpaColors.goldPrimary,
                      child: const Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: SpaColors.goldDeep,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Lý do hợp lệ · Chủ Spa đã xác nhận kiểm tra. Bill vẫn ở trạng thái Đã xóa và đã lưu vào Lịch sử.',
                              style: SpaTypography.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    SpaButton(
                      label: 'OK · Lý do hợp lệ',
                      icon: Icons.verified_outlined,
                      onPressed: () {
                        state.verifyDeletedBillByOwner(bill.code);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã xác nhận kiểm tra ${bill.code} và lưu vào Lịch sử & Nhật ký.',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    const SpaNoticeBanner(
                      message:
                          'Nút OK chỉ ghi nhận Chủ Spa đã hậu kiểm (độc lập với Quản lý); không phải duyệt/từ chối xóa. Nếu lý do bất thường, Chủ Spa xử lý ngoài ứng dụng.',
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
}

class _OwnerDecisionHistoryDetailScreen extends StatelessWidget {
  const _OwnerDecisionHistoryDetailScreen({required this.item});

  final OwnerDecisionHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch sử · ${item.code}',
              subtitle:
                  '${state.branchNameById(item.branchId)} · ${item.category}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: item.resultLabel,
                              tone: item.isApproved
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.error,
                            ),
                          ],
                        ),
                        const Divider(height: 14),
                        _KvRow('Người gửi / thực hiện', item.proposerLabel),
                        _KvRow(
                          'Thời gian xử lý',
                          SpaFormatters.dateTime(item.decidedAt),
                        ),
                        const SizedBox(height: 6),
                        Text(item.summaryDetail, style: SpaTypography.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tiến trình xử lý',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 8),
                        for (final step in item.timeline)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(step, style: SpaTypography.body),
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
