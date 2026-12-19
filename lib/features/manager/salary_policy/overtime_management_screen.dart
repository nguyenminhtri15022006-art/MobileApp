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
import '../../../core/widgets/spa_kpi_card.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../core/widgets/spa_text_field.dart';
import '../../../models/manager_hr_policy_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';
import 'policy_config_screen.dart';

/// QL11 (Tăng ca) – Bám sát tangca1.png & tangca2.png trong hệ màu vàng–kem
/// 4 tab: Chờ | Đã duyệt | Quy định | Lịch sử
class OvertimeManagementScreen extends StatefulWidget {
  const OvertimeManagementScreen({super.key});

  @override
  State<OvertimeManagementScreen> createState() =>
      _OvertimeManagementScreenState();
}

class _OvertimeManagementScreenState extends State<OvertimeManagementScreen> {
  String _tab = 'pending'; // pending | approved | rules | history

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final all = state.scopedOvertimeApprovals;
    final pending = all.where((o) => o.status == RequestStatus.pending).toList();
    final approved =
        all.where((o) => o.status == RequestStatus.approved).toList();
    final history =
        all.where((o) => o.status != RequestStatus.pending).toList();
    final otRules =
        state.policyConfigsByCategory(PolicyCategory.overtimeRule);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Tăng ca',
              subtitle: 'Điều hành > Lương & chính sách · $branchName',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  SpaKpiCard(
                    icon: Icons.hourglass_top_rounded,
                    label: 'Chờ xác nhận',
                    value: '${pending.length}',
                    valueColor: pending.isNotEmpty
                        ? SpaColors.warning
                        : SpaColors.goldDeep,
                  ),
                  const SizedBox(width: 8),
                  SpaKpiCard(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Đã xác nhận',
                    value: '${approved.length}',
                  ),
                ],
              ),
            ),
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                  value: 'pending',
                  label: 'Chờ',
                  count: pending.length,
                ),
                SpaFilterChipItem(
                  value: 'approved',
                  label: 'Đã duyệt',
                  count: approved.length,
                ),
                const SpaFilterChipItem(value: 'rules', label: 'Quy định'),
                SpaFilterChipItem(
                  value: 'history',
                  label: 'Lịch sử',
                  count: history.length,
                ),
              ],
              selected: _tab,
              onSelected: (v) => setState(() => _tab = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (_tab) {
                'pending' => _buildPendingList(context, pending),
                'approved' => _buildApprovedList(context, approved),
                'rules' => _buildRulesTab(context, otRules),
                _ => _buildHistoryTab(context, history),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingList(
    BuildContext context,
    List<OvertimeApprovalItem> items,
  ) {
    if (items.isEmpty) {
      return const SpaEmptyState(
        icon: Icons.check_circle_outline_rounded,
        title: 'Không có đề nghị tăng ca chờ duyệt',
        description: 'Tất cả lượt vượt giờ trong chi nhánh đã được xử lý.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        if (idx == items.length) {
          return const SpaNoticeBanner(
            message:
                'Ra ca muộn không tự động tính tăng ca; chỉ tính khi Quản lý xác nhận số phút vượt giờ hợp lệ (QD02/NT13).',
          );
        }
        final item = items[idx];
        return SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.staffName} · ${item.staffRole}',
                      style: SpaTypography.cardTitle,
                    ),
                  ),
                  const SpaStatusBadge(
                    label: 'Chờ xác nhận',
                    tone: SpaBadgeTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${SpaFormatters.date(item.date)} · ${item.shiftLabel} · Đề xuất +${item.overtimeProposedMinutes} phút',
                style: SpaTypography.bodyMedium.copyWith(
                  color: SpaColors.goldDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(item.reason, style: SpaTypography.bodySecondary),
              const SizedBox(height: 10),
              SpaButton(
                label: 'Xem chi tiết & xác nhận',
                variant: SpaButtonVariant.secondary,
                compact: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => OvertimeDetailScreen(overtimeId: item.id),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildApprovedList(
    BuildContext context,
    List<OvertimeApprovalItem> items,
  ) {
    if (items.isEmpty) {
      return const SpaEmptyState(
        icon: Icons.more_time_rounded,
        title: 'Chưa có lượt tăng ca đã duyệt',
        description: 'Các lượt tăng ca đã xác nhận sẽ cộng riêng vào kỳ lương.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        if (idx == items.length) {
          return const SpaNoticeBanner(
            message:
                'Tiền tăng ca đã xác nhận được cộng riêng vào kỳ lương tháng của nhân viên.',
          );
        }
        final item = items[idx];
        return SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.staffName} · ${SpaFormatters.date(item.date)}',
                      style: SpaTypography.cardTitle,
                    ),
                  ),
                  const SpaStatusBadge(
                    label: 'Đã duyệt',
                    tone: SpaBadgeTone.solidGold,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Duyệt +${item.approvedMinutes} phút · Tiền tăng ca: ${SpaFormatters.vnd(item.estimatedPayFor(item.approvedMinutes))}',
                style: SpaTypography.bodyMedium.copyWith(
                  color: SpaColors.goldDeep,
                ),
              ),
              Text(
                'Người duyệt: ${item.reviewerName ?? '-'}',
                style: SpaTypography.caption,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRulesTab(
    BuildContext context,
    List<PolicyConfigItem> otRules,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mức tính tăng ca', style: SpaTypography.sectionTitle),
              const SizedBox(height: 10),
              for (final r in otRules)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(r.name, style: SpaTypography.bodyMedium),
                      ),
                      Text(
                        '${r.currentValue}${r.unitLabel}',
                        style: SpaTypography.cardTitle.copyWith(
                          color: SpaColors.goldDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Giờ ban đêm', style: SpaTypography.bodyMedium),
                    ),
                    Text('Tính thêm theo quy định',
                        style: SpaTypography.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Điều kiện áp dụng', style: SpaTypography.sectionTitle),
              SizedBox(height: 8),
              Text(
                '• Giờ vượt ca cần Quản lý xác minh và phê duyệt thực tế.',
                style: SpaTypography.bodySecondary,
              ),
              SizedBox(height: 4),
              Text(
                '• Không tự động tính tăng ca từ giờ chấm ra muộn.',
                style: SpaTypography.bodySecondary,
              ),
              SizedBox(height: 4),
              Text(
                '• Đổi ca hoặc xếp 2 ca liên tiếp không tự coi là tăng ca.',
                style: SpaTypography.bodySecondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Tuân thủ QD18/C.1: Chỉnh sửa quy định phải qua Đề xuất gửi Chủ Spa duyệt!
        SpaButton(
          label: 'Đề xuất chỉnh sửa quy định (gửi Chủ Spa)',
          variant: SpaButtonVariant.secondary,
          icon: Icons.send_outlined,
          onPressed: () {
            if (otRules.isEmpty) return;
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PolicyProposalFlowScreen(
                  category: PolicyCategory.overtimeRule,
                  config: otRules.first,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHistoryTab(
    BuildContext context,
    List<OvertimeApprovalItem> history,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        if (history.isEmpty)
          const SpaEmptyState(
            icon: Icons.history_rounded,
            title: 'Chưa có lịch sử tăng ca',
            description: 'Các quyết định duyệt/từ chối sẽ lưu vết tại đây.',
          )
        else
          for (final item in history)
            SpaCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${SpaFormatters.date(item.date)} · ${item.staffName}',
                          style: SpaTypography.cardTitle,
                        ),
                      ),
                      SpaStatusBadge(
                        label: item.status == RequestStatus.approved
                            ? 'Duyệt'
                            : 'Từ chối',
                        tone: item.status == RequestStatus.approved
                            ? SpaBadgeTone.solidGold
                            : SpaBadgeTone.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Đề xuất ${item.overtimeProposedMinutes}p · Duyệt ${item.approvedMinutes}p · ${item.reviewerName ?? '-'}',
                    style: SpaTypography.caption,
                  ),
                  if (item.adjustReason != null &&
                      item.adjustReason!.isNotEmpty)
                    Text(
                      'Ghi chú: ${item.adjustReason}',
                      style: SpaTypography.bodySecondary,
                    ),
                ],
              ),
            ),
        const SpaNoticeBanner(
          message:
              'Hệ thống giữ nguyên giờ chấm công gốc song song với quyết định duyệt/từ chối tăng ca.',
        ),
      ],
    );
  }
}

/// Chi tiết tăng ca & Modal Xác nhận tăng ca (tangca1.png màn 2 & 3)
class OvertimeDetailScreen extends StatefulWidget {
  const OvertimeDetailScreen({super.key, required this.overtimeId});

  final String overtimeId;

  @override
  State<OvertimeDetailScreen> createState() => _OvertimeDetailScreenState();
}

class _OvertimeDetailScreenState extends State<OvertimeDetailScreen> {
  late int _approvedMinutes;
  bool _initialized = false;
  final _adjustCtrl = TextEditingController();

  @override
  void dispose() {
    _adjustCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final item = state.scopedOvertimeApprovals
        .firstWhere((o) => o.id == widget.overtimeId);
    if (!_initialized) {
      _approvedMinutes = item.overtimeProposedMinutes;
      _initialized = true;
    }
    final estPay = item.estimatedPayFor(_approvedMinutes);
    final hoursText = (_approvedMinutes / 60.0).toStringAsFixed(2);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết tăng ca',
              subtitle: '${item.staffName} · ${item.staffRole} · ${item.id}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đối chiếu thời gian',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _OtLine('Ngày làm', SpaFormatters.date(item.date)),
                        _OtLine(
                          'Ca được xếp',
                          '${item.shiftLabel} (${item.scheduledRange})',
                        ),
                        _OtLine('Chấm công thực tế', item.actualRange),
                        _OtLine(
                          'Vượt giờ',
                          '+${item.overtimeProposedMinutes} phút',
                        ),
                        const Divider(height: 16),
                        Text('Lý do nhân viên: ${item.reason}',
                            style: SpaTypography.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Xác nhận tăng ca',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Số phút được duyệt',
                                  style: SpaTypography.label),
                            ),
                            IconButton.outlined(
                              onPressed: _approvedMinutes >= 15
                                  ? () =>
                                      setState(() => _approvedMinutes -= 15)
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 17),
                              visualDensity: VisualDensity.compact,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '$_approvedMinutes phút',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            IconButton.outlined(
                              onPressed: () =>
                                  setState(() => _approvedMinutes += 15),
                              icon: const Icon(Icons.add_rounded, size: 17),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SpaTextField(
                          label: 'Lý do điều chỉnh / từ chối',
                          controller: _adjustCtrl,
                          maxLines: 2,
                          hintText: 'Nhập nếu khác đề xuất hoặc khi từ chối...',
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SpaColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: SpaColors.goldBorder),
                          ),
                          child: Text(
                            '${SpaFormatters.vnd(item.hourlyRate)}/giờ × $hoursText giờ × ${item.multiplierPercent}% = ${SpaFormatters.vnd(estPay)}',
                            style: SpaTypography.bodyMedium.copyWith(
                              color: SpaColors.goldDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Từ chối',
                          variant: SpaButtonVariant.danger,
                          onPressed: () => _handleReject(item),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaButton(
                          label: 'Xem lại & xác nhận',
                          onPressed: _approvedMinutes > 0
                              ? () => _openConfirmModal(item, estPay)
                              : null,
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

  Future<void> _openConfirmModal(
    OvertimeApprovalItem item,
    int estPay,
  ) async {
    final manager = SpaAppScope.of(context).currentUser!;
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Xác nhận tăng ca?',
      message:
          'Nhân viên: ${item.staffName}\nNgày: ${SpaFormatters.date(item.date)}\nThời lượng duyệt: $_approvedMinutes phút\nTiền tạm tính: ${SpaFormatters.vnd(estPay)}\nNgười xác nhận: QL ${manager.fullName}',
      confirmLabel: 'Xác nhận',
    );
    if (!ok || !mounted) return;
    final err = SpaAppScope.of(context).decideOvertime(
      overtimeId: item.id,
      approve: true,
      approvedMinutes: _approvedMinutes,
      adjustReason: _adjustCtrl.text,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã duyệt +$_approvedMinutes phút tăng ca cho ${item.staffName} và đồng bộ kỳ lương.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _handleReject(OvertimeApprovalItem item) async {
    if (_adjustCtrl.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập lý do từ chối tăng ca.'),
        ),
      );
      return;
    }
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Từ chối tăng ca?',
      message:
          'Đề nghị tăng ca của ${item.staffName} (${SpaFormatters.date(item.date)}) sẽ ghi nhận 0đ và lưu lịch sử.',
      confirmLabel: 'Từ chối',
      danger: true,
    );
    if (!ok || !mounted) return;
    SpaAppScope.of(context).decideOvertime(
      overtimeId: item.id,
      approve: false,
      approvedMinutes: 0,
      adjustReason: _adjustCtrl.text,
    );
    Navigator.of(context).pop();
  }
}

class _OtLine extends StatelessWidget {
  const _OtLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: SpaTypography.bodySecondary)),
          Text(value, style: SpaTypography.bodyMedium),
        ],
      ),
    );
  }
}
