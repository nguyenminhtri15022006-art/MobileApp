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
import '../hr_shifts/shift_scheduling_screen.dart';
import 'service_dispatch_screen.dart';

/// QL06 – Duyệt yêu cầu nhân viên (duyetnv.png)
class StaffRequestApprovalScreen extends StatefulWidget {
  const StaffRequestApprovalScreen({super.key});

  @override
  State<StaffRequestApprovalScreen> createState() =>
      _StaffRequestApprovalScreenState();
}

class _StaffRequestApprovalScreenState
    extends State<StaffRequestApprovalScreen> {
  int _tab = 0; // 0: Chờ duyệt, 1: Đã xử lý
  StaffRequestType? _typeFilter;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final all = state.scopedAllStaffRequests;
    final pending = all.where((r) => r.status == RequestStatus.pending).toList();
    final handled = all.where((r) => r.status != RequestStatus.pending).toList();

    final source = _tab == 0 ? pending : handled;
    final filtered = source.where((r) {
      if (_typeFilter != null && r.type != _typeFilter) return false;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Yêu cầu nhân viên',
              subtitle: 'Điều hành > Cần xử lý · $branchName',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Chờ duyệt',
                    count: pending.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Đã xử lý',
                    count: handled.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            SpaFilterChips<StaffRequestType?>(
              items: const [
                SpaFilterChipItem(value: null, label: 'Tất cả'),
                SpaFilterChipItem(
                  value: StaffRequestType.leave,
                  label: 'Nghỉ phép',
                ),
                SpaFilterChipItem(
                  value: StaffRequestType.shiftSwap,
                  label: 'Đổi ca',
                ),
                SpaFilterChipItem(
                  value: StaffRequestType.attendanceFix,
                  label: 'Chỉnh công',
                ),
                SpaFilterChipItem(
                  value: StaffRequestType.overtime,
                  label: 'Tăng ca',
                ),
              ],
              selected: _typeFilter,
              onSelected: (v) => setState(() => _typeFilter = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.approval_outlined,
                      title: 'Không có yêu cầu nào',
                      description:
                          'Tất cả yêu cầu của nhân viên trong chi nhánh theo bộ lọc đã được xử lý.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final req = filtered[idx];
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _StaffRequestDetailScreen(requestId: req.id),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      req.staffName,
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: req.status.label,
                                    tone: req.status == RequestStatus.pending
                                        ? SpaBadgeTone.warning
                                        : req.status == RequestStatus.approved
                                            ? SpaBadgeTone.solidGold
                                            : SpaBadgeTone.error,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${req.type.label} · ${SpaFormatters.dateShort(req.targetDate)} · ${req.shiftLabel}',
                                style: SpaTypography.bodyMedium.copyWith(
                                  color: SpaColors.goldDeep,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                req.reason,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SpaTypography.bodySecondary,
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

class _StaffRequestDetailScreen extends StatelessWidget {
  const _StaffRequestDetailScreen({required this.requestId});
  final String requestId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final req =
        state.scopedAllStaffRequests.firstWhere((r) => r.id == requestId);
    final isPending = req.status == RequestStatus.pending;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết yêu cầu',
              subtitle: '${req.id} · ${req.staffName}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                req.staffName,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: req.status.label,
                              tone: isPending
                                  ? SpaBadgeTone.warning
                                  : req.status == RequestStatus.approved
                                      ? SpaBadgeTone.solidGold
                                      : SpaBadgeTone.error,
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _ReqRow('Loại yêu cầu', req.type.label),
                        _ReqRow(
                          'Thời gian',
                          '${SpaFormatters.date(req.targetDate)} · ${req.shiftLabel}',
                        ),
                        _ReqRow(
                          'Ngày gửi',
                          SpaFormatters.dateTime(req.createdAt),
                        ),
                        const SizedBox(height: 6),
                        Text('Lý do: ${req.reason}', style: SpaTypography.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Hộp Kiểm tra nhân sự ca làm giống duyetnv.png
                  if (req.type == StaffRequestType.leave && isPending)
                    const SpaNoticeBanner(
                      title: 'Kiểm tra nhân sự ca làm',
                      message:
                          'Ca 1: 9/9 → 8/9 nếu duyệt · Cần bổ sung 1 người (vào Xếp ca sau khi duyệt để phân người thay thế).',
                      tone: SpaNoticeTone.error,
                    ),
                  if (!isPending) ...[
                    SpaNoticeBanner(
                      title: req.status == RequestStatus.approved
                          ? 'Đã duyệt & gửi thông báo'
                          : 'Đã từ chối yêu cầu',
                      message: req.status == RequestStatus.approved
                          ? 'Đã cập nhật kết quả và gửi thông báo cho ${req.staffName} (${req.reviewerName ?? ''}).'
                          : 'Lý do từ chối: ${req.rejectReason ?? ''}',
                      tone: req.status == RequestStatus.approved
                          ? SpaNoticeTone.info
                          : SpaNoticeTone.error,
                    ),
                  ],
                ],
              ),
            ),
            if (isPending)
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
                        label: 'Từ chối',
                        variant: SpaButtonVariant.danger,
                        compact: true,
                        onPressed: () => _openRejectSheet(context, req),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SpaButton(
                        label: 'Duyệt',
                        compact: true,
                        onPressed: () => _confirmApprove(context, req),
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

  Future<void> _confirmApprove(BuildContext context, StaffRequest req) async {
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Duyệt yêu cầu của ${req.staffName}?',
      message: req.type == StaffRequestType.leave
          ? 'Duyệt nghỉ sẽ tạo ca thiếu 1 người (9/9 → 8/9). Hệ thống sẽ gửi thông báo cho ${req.staffName}.'
          : 'Xác nhận duyệt yêu cầu ${req.type.label} (${req.id}) và thông báo nhân viên?',
      confirmLabel: 'Duyệt & thông báo',
    );
    if (!ok || !context.mounted) return;
    SpaAppScope.of(context).decideStaffRequest(
      requestId: req.id,
      approve: true,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã duyệt ${req.id} và đồng bộ trạng thái về Yêu cầu của ${req.staffName}.',
        ),
      ),
    );
  }

  void _openRejectSheet(BuildContext context, StaffRequest req) {
    final ctrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Từ chối yêu cầu ${req.id}',
      subtitle: 'Bắt buộc nhập lý do từ chối (QL06)',
      child: Column(
        children: [
          SpaTextField(
            label: 'Lý do từ chối',
            controller: ctrl,
            requiredField: true,
            maxLines: 2,
            hintText: 'Nhập lý do cụ thể gửi lại nhân viên...',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Xác nhận từ chối',
            variant: SpaButtonVariant.danger,
            onPressed: () {
              if (ctrl.text.trim().length < 4) return;
              SpaAppScope.of(context).decideStaffRequest(
                requestId: req.id,
                approve: false,
                rejectReason: ctrl.text,
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// QL07 – Ngoại lệ lịch do Lễ tân chuyển (không có ảnh riêng — dựng đúng đặc tả DH04/QL07/NT48-49)
class EscalatedExceptionsScreen extends StatelessWidget {
  const EscalatedExceptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final items = state.scopedEscalatedExceptions;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Yêu cầu đổi lịch (Ngoại lệ)',
              subtitle: 'Ngoại lệ Lễ tân chuyển lên · $branchName',
            ),
            Expanded(
              child: items.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.event_available_rounded,
                      title: 'Không có ngoại lệ lịch nào',
                      description:
                          'Lễ tân tự xử lý yêu cầu đổi lịch thông thường; chỉ trường hợp vượt quyền/thiếu nguồn lực mới chuyển lên đây (QL07).',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                      itemCount: items.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        if (idx == items.length) {
                          return const SpaNoticeBanner(
                            message:
                                'Màn ngoại lệ chỉ hiển thị chứng cứ & lý do Lễ tân chuyển; không tự xếp người hay gửi lời mời nhận ca trong app (NT35/QL07).',
                          );
                        }
                        final ex = items[idx];
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _ExceptionDetailScreen(exceptionId: ex.id),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${ex.bookingCode} · ${ex.customerName}',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: ex.isResolved ? 'Đã xử lý' : 'Đang mở',
                                    tone: ex.isResolved
                                        ? SpaBadgeTone.solidGold
                                        : SpaBadgeTone.error,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(ex.exceptionType,
                                  style: SpaTypography.bodyMedium
                                      .copyWith(color: SpaColors.goldDeep)),
                              Text(
                                '${ex.serviceName} · Lễ tân chuyển: ${ex.receptionistName}',
                                style: SpaTypography.caption,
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

class _ExceptionDetailScreen extends StatelessWidget {
  const _ExceptionDetailScreen({required this.exceptionId});
  final String exceptionId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final ex =
        state.scopedEscalatedExceptions.firstWhere((e) => e.id == exceptionId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết ngoại lệ · ${ex.bookingCode}',
              subtitle: ex.id,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ex.customerName,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: ex.isResolved ? 'Đã xử lý' : 'Đang mở',
                              tone: ex.isResolved
                                  ? SpaBadgeTone.solidGold
                                  : SpaBadgeTone.error,
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _ReqRow('Dịch vụ', ex.serviceName),
                        _ReqRow('Lịch cũ', ex.originalSlotLabel),
                        _ReqRow('Khung giờ mong muốn', ex.requestedSlotLabel),
                        _ReqRow('Người chuyển', ex.receptionistName),
                        const SizedBox(height: 6),
                        Text(
                          'Nguồn lực Lễ tân đã kiểm tra:',
                          style: SpaTypography.label,
                        ),
                        Text(ex.checkedResourcesSummary,
                            style: SpaTypography.bodySecondary),
                        const SizedBox(height: 6),
                        Text('Lý do chuyển: ${ex.reason}',
                            style: SpaTypography.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    message:
                        'Quản lý liên hệ khách/nhân viên ngoài app nếu cần, rồi vào Xếp ca hoặc Điều phối lượt để thao tác tại màn nguồn (QL07).',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Mở Xếp ca',
                          variant: SpaButtonVariant.secondary,
                          compact: true,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ShiftSchedulingScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SpaButton(
                          label: 'Mở Điều phối lượt',
                          variant: SpaButtonVariant.secondary,
                          compact: true,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ServiceDispatchScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!ex.isResolved) ...[
                    const SizedBox(height: 12),
                    SpaButton(
                      label: 'Ghi nhận đã xử lý tại màn nguồn',
                      onPressed: () => _openResolveSheet(context, ex),
                    ),
                  ] else if (ex.resolutionNote != null) ...[
                    const SizedBox(height: 12),
                    SpaNoticeBanner(
                      title: 'Kết quả xử lý đã ghi nhận',
                      message: ex.resolutionNote!,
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

  void _openResolveSheet(BuildContext context, EscalatedBookingException ex) {
    final ctrl = TextEditingController(
      text: 'Đã điều phối sang P.đôi 1 và phân KTV thay thế tại màn Điều phối.',
    );
    showSpaBottomSheet<void>(
      context: context,
      title: 'Ghi nhận kết quả xử lý ngoại lệ',
      child: Column(
        children: [
          SpaTextField(
            label: 'Tóm tắt kết quả đã xử lý ở màn nguồn',
            controller: ctrl,
            requiredField: true,
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Xác nhận hoàn tất ngoại lệ',
            onPressed: () {
              if (ctrl.text.trim().length < 4) return;
              SpaAppScope.of(context).resolveEscalatedException(
                exceptionId: ex.id,
                resolutionNote: ctrl.text,
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _ReqRow extends StatelessWidget {
  const _ReqRow(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(k, style: SpaTypography.bodySecondary),
          ),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: SpaTypography.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
