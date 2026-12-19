import 'package:material_ui/material_ui.dart';
import '../../../core/theme/spa_colors.dart';
import '../../../core/theme/spa_spacing.dart';
import '../../../core/theme/spa_typography.dart';
import '../../../core/utils/spa_formatters.dart';
import '../../../core/widgets/spa_before_after_card.dart';
import '../../../core/widgets/spa_button.dart';
import '../../../core/widgets/spa_card.dart';
import '../../../core/widgets/spa_confirm_sheet.dart';
import '../../../core/widgets/spa_empty_state.dart';
import '../../../core/widgets/spa_filter_chips.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../core/widgets/spa_text_field.dart';
import '../../../models/manager_hr_policy_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL11 – Màn dùng chung cho Lương chức vụ, Phụ cấp, Phạt, Ngày lễ, Quy định tăng ca
/// Tham chiếu: luongtheochucvu.png, ls-luongthoecv.png, cauhinhphucap.png, phat.png, le.png, guidexuatchochu.png
/// Tuân thủ tuyệt đối QD18 / C.1 / NT37:
/// - Quản lý KHÔNG lưu trực tiếp mức mới áp dụng; mọi thay đổi đi qua
///   Danh sách đang áp dụng -> Tạo đề xuất -> Xem trước & gửi Chủ Spa -> Lịch sử đề xuất.
/// - Lịch sử của các loại tái sử dụng chung component SpaPolicyHistoryCard (NT53).
class PolicyConfigScreen extends StatefulWidget {
  const PolicyConfigScreen({super.key, required this.category});

  final PolicyCategory category;

  @override
  State<PolicyConfigScreen> createState() => _PolicyConfigScreenState();
}

class _PolicyConfigScreenState extends State<PolicyConfigScreen> {
  int _tab = 0; // 0: Đang áp dụng / Quy định, 1: Lịch sử đề xuất

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final configs = state.policyConfigsByCategory(widget.category);
    final proposals = state.policyProposalsByCategory(widget.category);

    // Nhóm theo groupLabel (giữ đúng 2 nhóm Chấm công & Vận hành spa của phat.png!)
    final groups = <String, List<PolicyConfigItem>>{};
    for (final c in configs) {
      groups.putIfAbsent(c.groupLabel, () => []).add(c);
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: widget.category.title,
              subtitle: 'Điều hành > Lương & chính sách · $branchName',
              trailing: widget.category == PolicyCategory.allowance
                  ? SpaButton(
                      label: '+ Đề xuất',
                      compact: true,
                      expand: false,
                      onPressed: () {
                        final target = configs.firstWhere(
                          (c) => !c.isConfigured,
                          orElse: () => configs.first,
                        );
                        _openProposalForm(context, target);
                      },
                    )
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: widget.category == PolicyCategory.roleSalary
                        ? 'Mức đang áp dụng'
                        : widget.category == PolicyCategory.allowance
                            ? 'Đang áp dụng'
                            : 'Quy định',
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Lịch sử đề xuất',
                    count: proposals.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: _tab == 0
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      children: [
                        if (widget.category == PolicyCategory.holiday) ...[
                          const SpaNoticeBanner(
                            message:
                                'Áp dụng: Tất cả nhân viên · Tiền lương ngày lễ tính riêng (tối thiểu 300%). Mọi đề xuất thay đổi cần Chủ Spa phê duyệt.',
                          ),
                          const SizedBox(height: 10),
                        ] else if (widget.category == PolicyCategory.roleSalary) ...[
                          const SpaNoticeBanner(
                            message:
                                'Lương cơ bản theo chức vụ chưa gồm phụ cấp, phạt, tăng ca và hệ số lễ. Chạm chức vụ để gửi đề xuất điều chỉnh cho Chủ Spa.',
                          ),
                          const SizedBox(height: 10),
                        ] else ...[
                          SpaNoticeBanner(
                            message:
                                'Phạm vi: $branchName. Quản lý chỉ lập đề xuất — mức mới chỉ có hiệu lực sau khi Chủ Spa phê duyệt (QD18/NT37).',
                          ),
                          const SizedBox(height: 10),
                        ],
                        for (final entry in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8, top: 4),
                            child: Text(
                              entry.key,
                              style: SpaTypography.sectionTitle,
                            ),
                          ),
                          for (final item in entry.value)
                            _buildConfigCard(context, item, proposals),
                        ],
                      ],
                    )
                  : _buildHistoryTab(context, proposals),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigCard(
    BuildContext context,
    PolicyConfigItem item,
    List<PolicyProposalRecord> proposals,
  ) {
    final hasPending = proposals.any(
      (p) =>
          p.status == RequestStatus.pending &&
          p.targetName.toLowerCase().contains(item.name.toLowerCase()),
    );
    final valueDisplay = item.unitLabel.isEmpty || !item.isConfigured
        ? item.currentValue
        : '${item.currentValue}${item.unitLabel}';

    return SpaCard(
      margin: const EdgeInsets.only(bottom: 10),
      color: item.isLockedToOwner ? SpaColors.neutralBg : SpaColors.cardSurface,
      onTap: item.isLockedToOwner
          ? null
          : () => _openProposalForm(context, item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.name, style: SpaTypography.cardTitle),
              ),
              if (item.isLockedToOwner)
                const SpaStatusBadge(
                  label: 'Chủ spa quản lý',
                  tone: SpaBadgeTone.neutral,
                  icon: Icons.lock_outline_rounded,
                )
              else if (!item.isConfigured)
                const SpaStatusBadge(
                  label: 'Chưa cấu hình',
                  tone: SpaBadgeTone.warning,
                )
              else
                Text(
                  valueDisplay,
                  style: SpaTypography.cardTitle.copyWith(
                    color: SpaColors.goldDeep,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(item.conditionLabel, style: SpaTypography.caption),
          if (item.excludeNote != null)
            Text(item.excludeNote!, style: SpaTypography.micro),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hiệu lực: ${item.effectiveFrom}${item.affectedStaffCount != null ? ' · ${item.affectedStaffCount} NV' : ''}',
                  style: SpaTypography.micro,
                ),
              ),
              if (hasPending)
                const SpaStatusBadge(
                  label: 'Có đề xuất chờ duyệt',
                  tone: SpaBadgeTone.warning,
                )
              else if (!item.isLockedToOwner)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Đề xuất sửa',
                      style: SpaTypography.caption.copyWith(
                        color: SpaColors.goldDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: SpaColors.goldDeep,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(
    BuildContext context,
    List<PolicyProposalRecord> proposals,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        // Thanh tiến trình 4 bước giống luongtheochucvu.png màn 4
        SpaCard(
          color: SpaColors.surfaceWarm,
          elevated: false,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quy trình xử lý đề xuất chính sách',
                style: SpaTypography.label,
              ),
              const SizedBox(height: 8),
              Row(
                children: const [
                  _FlowStep('1. Đã gửi', true),
                  _FlowArrow(),
                  _FlowStep('2. Chủ duyệt', true),
                  _FlowArrow(),
                  _FlowStep('3. Ngày HL', false),
                  _FlowArrow(),
                  _FlowStep('4. Áp dụng', false),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (proposals.isEmpty)
          const SpaEmptyState(
            icon: Icons.history_rounded,
            title: 'Chưa có lịch sử đề xuất',
            description:
                'Các đề xuất gửi Chủ Spa cho mục này sẽ hiển thị tại đây.',
          )
        else
          for (final p in proposals)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SpaPolicyHistoryCard(
                code: p.code,
                title: p.targetName,
                subtitle: p.conditionLabel,
                beforeValue: p.beforeValue,
                afterValue: p.afterValue,
                effectiveDateLabel: p.effectiveDateLabel,
                proposerLabel: p.proposerName,
                statusLabel: p.status == RequestStatus.pending
                    ? 'Chờ chủ duyệt'
                    : p.status == RequestStatus.approved
                        ? 'Đã áp dụng'
                        : 'Đã từ chối',
                statusTone: p.status == RequestStatus.pending
                    ? SpaBadgeTone.warning
                    : p.status == RequestStatus.approved
                        ? SpaBadgeTone.solidGold
                        : SpaBadgeTone.error,
                onTap: () => _showProposalDetail(context, p),
              ),
            ),
        const SpaNoticeBanner(
          message:
              'Nếu bị Chủ Spa từ chối, hệ thống giữ nguyên mức đang áp dụng hiện hành và không thay đổi kỳ lương đã chốt (QD18/NT24).',
        ),
      ],
    );
  }

  void _openProposalForm(BuildContext context, PolicyConfigItem item) {
    Navigator.of(context)
        .push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PolicyProposalFlowScreen(
          category: widget.category,
          config: item,
        ),
      ),
    )
        .then((submitted) {
      if (submitted == true && mounted) {
        setState(() => _tab = 1);
      }
    });
  }

  void _showProposalDetail(BuildContext context, PolicyProposalRecord p) {
    showSpaBottomSheet<void>(
      context: context,
      title: '${p.code} · ${p.targetName}',
      subtitle: 'Tạo lúc ${SpaFormatters.dateTime(p.createdAt)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaBeforeAfterRow(
            label: 'Mức thay đổi',
            beforeValue: p.beforeValue,
            afterValue: p.afterValue,
          ),
          Text('Điều kiện: ${p.conditionLabel}', style: SpaTypography.bodySecondary),
          if (p.excludeNote != null)
            Text('Loại trừ: ${p.excludeNote}', style: SpaTypography.caption),
          const SizedBox(height: 6),
          Text('Ngày hiệu lực: ${p.effectiveDateLabel}',
              style: SpaTypography.bodyMedium),
          const SizedBox(height: 6),
          Text('Lý do: ${p.reason}', style: SpaTypography.body),
          if (p.reviewerName != null) ...[
            const Divider(height: 18),
            Text(
              'Người duyệt: ${p.reviewerName} · ${SpaFormatters.dateTime(p.reviewedAt!)}',
              style: SpaTypography.caption,
            ),
          ],
        ],
      ),
    );
  }
}

/// Luồng 2 bước: Tạo đề xuất -> Xem trước & Gửi Chủ Spa duyệt (guidexuatchochu.png / cauhinhphucap.png)
class PolicyProposalFlowScreen extends StatefulWidget {
  const PolicyProposalFlowScreen({
    super.key,
    required this.category,
    required this.config,
  });

  final PolicyCategory category;
  final PolicyConfigItem config;

  @override
  State<PolicyProposalFlowScreen> createState() =>
      _PolicyProposalFlowScreenState();
}

class _PolicyProposalFlowScreenState extends State<PolicyProposalFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _previewStep = false;
  late final TextEditingController _proposedValueCtrl;
  late final TextEditingController _conditionCtrl;
  late final TextEditingController _reasonCtrl;
  DateTime _effectiveDate = DateTime(2027, 1, 1);

  @override
  void initState() {
    super.initState();
    final suggested = switch (widget.category) {
      PolicyCategory.roleSalary =>
        widget.config.name.contains('Kỹ thuật') ? '65.000' : '45.000',
      PolicyCategory.allowance =>
        widget.config.isConfigured ? '25.000' : '50.000',
      PolicyCategory.holiday => '350',
      PolicyCategory.penalty => '60.000',
      PolicyCategory.overtimeRule => '175',
    };
    _proposedValueCtrl = TextEditingController(text: suggested);
    _conditionCtrl = TextEditingController(text: widget.config.conditionLabel);
    _reasonCtrl = TextEditingController(
      text: 'Đề xuất điều chỉnh theo thực tế vận hành CN Quận 3.',
    );
  }

  @override
  void dispose() {
    _proposedValueCtrl.dispose();
    _conditionCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  String get _beforeDisplay =>
      widget.config.unitLabel.isEmpty || !widget.config.isConfigured
          ? widget.config.currentValue
          : '${widget.config.currentValue}${widget.config.unitLabel}';

  String get _afterDisplay => widget.config.unitLabel.isEmpty
      ? _proposedValueCtrl.text.trim()
      : '${_proposedValueCtrl.text.trim()}${widget.config.unitLabel}';

  void _sendToOwner() {
    SpaAppScope.of(context).submitPolicyProposal(
      category: widget.category,
      targetName: widget.config.name,
      beforeValue: _beforeDisplay,
      afterValue: _afterDisplay,
      unitLabel: widget.config.unitLabel,
      conditionLabel: _conditionCtrl.text.trim(),
      effectiveDateLabel: SpaFormatters.date(_effectiveDate),
      reason: _reasonCtrl.text.trim(),
      affectedSummary: widget.config.affectedStaffCount != null
          ? '${widget.config.affectedStaffCount} nhân viên'
          : null,
      excludeNote: widget.config.excludeNote,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Đã gửi đề xuất sang mục Cần duyệt của Chủ Spa (mức hiện hành chưa thay đổi).',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: _previewStep
                  ? 'Xem trước & gửi chủ spa'
                  : 'Đề xuất ${widget.category.title.toLowerCase()}',
              subtitle: '${widget.config.name} · $branchName',
              trailing: _previewStep
                  ? const SpaStatusBadge(
                      label: 'Chưa gửi · Chưa áp dụng',
                      tone: SpaBadgeTone.warning,
                    )
                  : null,
            ),
            Expanded(
              child: _previewStep
                  ? _buildPreview(branchName)
                  : _buildForm(branchName),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(String branchName) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SpaTextField(
                    label: 'Mục chính sách',
                    readOnly: true,
                    controller: TextEditingController(text: widget.config.name),
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Phạm vi áp dụng (cố định)',
                    readOnly: true,
                    controller: TextEditingController(text: branchName),
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Mức hiện tại (đang áp dụng)',
                    readOnly: true,
                    controller: TextEditingController(text: _beforeDisplay),
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label:
                        'Mức đề xuất${widget.config.unitLabel.isNotEmpty ? ' (${widget.config.unitLabel})' : ''}',
                    controller: _proposedValueCtrl,
                    requiredField: true,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Vui lòng nhập mức đề xuất'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Điều kiện áp dụng',
                    controller: _conditionCtrl,
                    requiredField: true,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Ngày hiệu lực đề xuất',
                    requiredField: true,
                    readOnly: true,
                    controller: TextEditingController(
                      text: SpaFormatters.date(_effectiveDate),
                    ),
                    suffixIcon: const Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: SpaColors.goldDeep,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _effectiveDate,
                        firstDate: DateTime(2026, 12, 18),
                        lastDate: DateTime(2028, 12, 31),
                      );
                      if (picked != null) {
                        setState(() => _effectiveDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Lý do đề xuất',
                    controller: _reasonCtrl,
                    requiredField: true,
                    maxLines: 3,
                    maxLength: 200,
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? 'Vui lòng nhập lý do đề xuất'
                        : null,
                  ),
                ],
              ),
            ),
            if (widget.config.exampleFormula != null) ...[
              const SizedBox(height: 10),
              SpaNoticeBanner(
                title: 'Ví dụ cách tính',
                message: widget.config.exampleFormula!,
              ),
            ],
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
                  flex: 2,
                  child: SpaButton(
                    label: 'Xem trước đề xuất',
                    icon: Icons.visibility_outlined,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        setState(() => _previewStep = true);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(String branchName) {
    return ListView(
      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tóm tắt đề xuất ${widget.category.title}',
                style: SpaTypography.sectionTitle,
              ),
              const SizedBox(height: 10),
              SpaBeforeAfterRow(
                label: 'Thay đổi mức',
                beforeValue: _beforeDisplay,
                afterValue: _afterDisplay,
              ),
              const Divider(height: 16),
              _PreviewKV('Mục áp dụng', widget.config.name),
              _PreviewKV('Phạm vi', branchName),
              if (widget.config.affectedStaffCount != null)
                _PreviewKV(
                  'Nhân viên áp dụng',
                  '${widget.config.affectedStaffCount} nhân viên',
                ),
              _PreviewKV('Điều kiện', _conditionCtrl.text.trim()),
              if (widget.config.excludeNote != null)
                _PreviewKV('Loại trừ', widget.config.excludeNote!),
              _PreviewKV('Ngày hiệu lực', SpaFormatters.date(_effectiveDate)),
              _PreviewKV('Lý do đề xuất', _reasonCtrl.text.trim()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SpaNoticeBanner(
          title: 'Lưu ý quan trọng (QD18)',
          message:
              'Mức mới chỉ có hiệu lực từ ngày đã chọn sau khi Chủ Spa phê duyệt. Ca và kỳ lương đã chốt không bị tính lại; phụ cấp ca phát sinh không tính trùng tăng ca.',
          tone: SpaNoticeTone.warning,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SpaButton(
                label: 'Quay lại sửa',
                variant: SpaButtonVariant.secondary,
                onPressed: () => setState(() => _previewStep = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: SpaButton(
                label: 'Gửi chủ spa duyệt',
                icon: Icons.send_rounded,
                onPressed: _sendToOwner,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FlowStep extends StatelessWidget {
  const _FlowStep(this.label, this.active);
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        decoration: BoxDecoration(
          color: active ? SpaColors.goldTint : SpaColors.cardSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? SpaColors.goldPrimary : SpaColors.goldBorder,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SpaTypography.micro.copyWith(
            fontSize: 9.5,
            color: active ? SpaColors.goldDeep : SpaColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FlowArrow extends StatelessWidget {
  const _FlowArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 10,
        color: SpaColors.goldPrimary,
      ),
    );
  }
}

class _PreviewKV extends StatelessWidget {
  const _PreviewKV(this.label, this.value);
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
            child: Text(label, style: SpaTypography.bodySecondary),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: SpaTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
