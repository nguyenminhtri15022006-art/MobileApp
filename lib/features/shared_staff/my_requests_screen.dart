import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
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

/// B05 – Yêu cầu của tôi
/// - Tab 1: Yêu cầu gửi Quản lý (Xin nghỉ, Bổ sung chấm công, Đề nghị tăng ca — KHÔNG gồm Đổi ca)
/// - Tab 2: Đổi ca với đồng nghiệp (trao đổi trực tiếp giữa nhân viên, chọn ca & danh sách người thuộc ca đó)
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  int _sectionTab = 0; // 0: Gửi Quản lý, 1: Đổi ca đồng nghiệp
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    // Chỉ hiển thị các yêu cầu gửi Quản lý (bỏ Đổi ca khỏi luồng Quản lý)
    final requests = state.myRequests
        .where((r) => r.type != StaffRequestType.shiftSwap)
        .toList();
    final peerSwaps = state.myPeerShiftSwaps;

    final filtered = requests.where((r) {
      if (_statusFilter == 'pending') return r.status == RequestStatus.pending;
      if (_statusFilter == 'approved') {
        return r.status == RequestStatus.approved;
      }
      if (_statusFilter == 'rejected') {
        return r.status == RequestStatus.rejected;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Yêu cầu của tôi',
              subtitle:
                  '${user.fullName} · ${state.branchNameById(user.branchId)}',
              trailing: SpaButton(
                label: _sectionTab == 0 ? '+ Tạo' : '+ Đổi ca',
                compact: true,
                expand: false,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _sectionTab == 0
                          ? const CreateRequestScreen()
                          : const PeerShiftSwapScreen(),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpaSpacing.pagePadding,
                10,
                SpaSpacing.pagePadding,
                8,
              ),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Gửi Quản lý',
                    count: requests.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Đổi ca đồng nghiệp',
                    count: peerSwaps.length,
                  ),
                ],
                selected: _sectionTab,
                onSelected: (v) => setState(() => _sectionTab = v),
              ),
            ),
            if (_sectionTab == 0) ...[
              SpaFilterChips<String>(
                items: [
                  SpaFilterChipItem(
                      value: 'all', label: 'Tất cả', count: requests.length),
                  SpaFilterChipItem(
                    value: 'pending',
                    label: 'Chờ duyệt',
                    count: requests
                        .where((r) => r.status == RequestStatus.pending)
                        .length,
                  ),
                  SpaFilterChipItem(
                    value: 'approved',
                    label: 'Đã duyệt',
                    count: requests
                        .where((r) => r.status == RequestStatus.approved)
                        .length,
                  ),
                  SpaFilterChipItem(
                    value: 'rejected',
                    label: 'Từ chối',
                    count: requests
                        .where((r) => r.status == RequestStatus.rejected)
                        .length,
                  ),
                ],
                selected: _statusFilter,
                onSelected: (v) => setState(() => _statusFilter = v),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? SpaEmptyState(
                        icon: Icons.assignment_outlined,
                        title: 'Chưa có yêu cầu nào',
                        description:
                            'Bạn có thể tạo yêu cầu Xin nghỉ, Bổ sung chấm công hoặc Đề nghị tăng ca gửi Quản lý.',
                        actionLabel: '+ Tạo yêu cầu',
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CreateRequestScreen(),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          SpaSpacing.pagePadding,
                          4,
                          SpaSpacing.pagePadding,
                          20,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final req = filtered[idx];
                          return SpaCard(
                            onTap: () => _showDetail(context, req),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${req.type.label} · ${req.id}',
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    SpaStatusBadge(
                                      label: req.status.label,
                                      tone: _badgeTone(req.status),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${SpaFormatters.date(req.targetDate)} · ${req.shiftLabel}',
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                                const SizedBox(height: 4),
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
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SpaSpacing.pagePadding,
                  0,
                  SpaSpacing.pagePadding,
                  10,
                ),
                child: const SpaNoticeBanner(
                  message:
                      'Đổi ca là trao đổi trực tiếp giữa các nhân viên với nhau (chọn ca muốn đổi và người thuộc ca đó), không gửi lên hàng chờ duyệt của Quản lý.',
                ),
              ),
              Expanded(
                child: peerSwaps.isEmpty
                    ? SpaEmptyState(
                        icon: Icons.swap_horiz_rounded,
                        title: 'Chưa có trao đổi đổi ca',
                        description:
                            'Chọn ca muốn đổi và chọn đồng nghiệp đang trực ca đó để gửi lời đề nghị trao đổi.',
                        actionLabel: '+ Trao đổi ca với đồng nghiệp',
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PeerShiftSwapScreen(),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          SpaSpacing.pagePadding,
                          0,
                          SpaSpacing.pagePadding,
                          20,
                        ),
                        itemCount: peerSwaps.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final s = peerSwaps[idx];
                          return SpaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${s.id} · Đổi với ${s.toStaffName}',
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    SpaStatusBadge(
                                      label: s.statusLabel,
                                      tone: s.statusLabel.contains('xác nhận')
                                          ? SpaBadgeTone.solidGold
                                          : SpaBadgeTone.active,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ngày ${SpaFormatters.date(s.targetDate)} · ${s.fromShiftLabel} ⇄ ${s.toShiftLabel}',
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.reason,
                                  style: SpaTypography.bodySecondary,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  SpaBadgeTone _badgeTone(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return SpaBadgeTone.warning;
      case RequestStatus.approved:
        return SpaBadgeTone.solidGold;
      case RequestStatus.rejected:
        return SpaBadgeTone.error;
    }
  }

  void _showDetail(BuildContext context, StaffRequest req) {
    showSpaBottomSheet<void>(
      context: context,
      title: '${req.type.label} (${req.id})',
      subtitle: 'Gửi lúc ${SpaFormatters.dateTime(req.createdAt)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaStatusBadge(label: req.status.label, tone: _badgeTone(req.status)),
          const SizedBox(height: 10),
          Text(
            'Ngày áp dụng: ${SpaFormatters.date(req.targetDate)}',
            style: SpaTypography.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text('Ca làm: ${req.shiftLabel}', style: SpaTypography.bodyMedium),
          const SizedBox(height: 6),
          Text('Lý do: ${req.reason}', style: SpaTypography.body),
          if (req.detailNote != null && req.detailNote!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Chi tiết: ${req.detailNote}',
                style: SpaTypography.bodySecondary),
          ],
          if (req.reviewerName != null) ...[
            const Divider(height: 20),
            Text(
              'Người xử lý: ${req.reviewerName} · ${SpaFormatters.dateTime(req.reviewedAt!)}',
              style: SpaTypography.caption,
            ),
          ],
          if (req.rejectReason != null) ...[
            const SizedBox(height: 6),
            SpaNoticeBanner(
              title: 'Lý do từ chối',
              message: req.rejectReason!,
              tone: SpaNoticeTone.error,
            ),
          ],
          const SizedBox(height: 12),
          const SpaNoticeBanner(
            message:
                'Gửi yêu cầu không tự đổi lịch/công hay lương; chỉ quyết định duyệt của Quản lý mới cập nhật nguồn.',
          ),
        ],
      ),
    );
  }
}

/// Tạo yêu cầu gửi Quản lý (CHỈ gồm Xin nghỉ, Bổ sung chấm công, Đề nghị tăng ca — đã bỏ Đổi ca)
class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({
    super.key,
    this.initialType,
    this.initialDate,
    this.initialShiftLabel,
  });

  final StaffRequestType? initialType;
  final DateTime? initialDate;
  final String? initialShiftLabel;

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late StaffRequestType _type;
  late DateTime _targetDate;
  late String _shiftLabel;
  final _detailCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String? _attachment;
  String? _error;

  static const _managerRequestTypes = [
    StaffRequestType.leave,
    StaffRequestType.attendanceFix,
    StaffRequestType.overtime,
  ];

  static const _shiftOptions = [
    'Ca 1 · 08:30–14:00',
    'Ca 2 · 13:30–19:00',
    'Ca phát sinh · 17:00–19:00',
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initialType;
    _type = (init != null && init != StaffRequestType.shiftSwap)
        ? init
        : StaffRequestType.leave;
    _targetDate = widget.initialDate ?? DateTime(2026, 12, 18);
    _shiftLabel = widget.initialShiftLabel ?? _shiftOptions.first;
  }

  @override
  void dispose() {
    _detailCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2026, 11, 1),
      lastDate: DateTime(2027, 6, 30),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final err = SpaAppScope.of(context).createStaffRequest(
      type: _type,
      targetDate: _targetDate,
      shiftLabel: _shiftLabel,
      reason: _reasonCtrl.text,
      detailNote: _detailCtrl.text,
      attachmentName: _attachment,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã gửi yêu cầu ${_type.label} đến Quản lý chi nhánh.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Tạo yêu cầu',
              subtitle: 'Quản lý chi nhánh sẽ xét duyệt yêu cầu của bạn',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. Chọn loại yêu cầu gửi Quản lý',
                        style: SpaTypography.sectionTitle,
                      ),
                      const SizedBox(height: 8),
                      SpaCard(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: _managerRequestTypes.map((t) {
                            final selected = _type == t;
                            return InkWell(
                              onTap: () => setState(() => _type = t),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? SpaColors.surfaceWarm
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 20,
                                      color: selected
                                          ? SpaColors.goldDeep
                                          : SpaColors.textSecondary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        t.label,
                                        style: SpaTypography.bodyMedium.copyWith(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SpaCard(
                        color: SpaColors.surfaceWarm,
                        elevated: false,
                        padding: const EdgeInsets.all(10),
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => const PeerShiftSwapScreen(),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.swap_horiz_rounded,
                              size: 18,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Muốn đổi ca? Chuyển sang Đổi ca với đồng nghiệp (không qua Quản lý).',
                                style: SpaTypography.caption.copyWith(
                                  color: SpaColors.textPrimary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: SpaColors.goldDeep,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '2. Thông tin ${_type.label}',
                        style: SpaTypography.sectionTitle,
                      ),
                      const SizedBox(height: 8),
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SpaTextField(
                              label: 'Ngày áp dụng',
                              requiredField: true,
                              readOnly: true,
                              controller: TextEditingController(
                                text: SpaFormatters.date(_targetDate),
                              ),
                              suffixIcon: const Icon(
                                Icons.calendar_today_rounded,
                                size: 17,
                                color: SpaColors.goldDeep,
                              ),
                              onTap: _pickDate,
                            ),
                            const SizedBox(height: 12),
                            const Text('Ca làm', style: SpaTypography.label),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _shiftOptions.contains(_shiftLabel)
                                  ? _shiftLabel
                                  : _shiftOptions.first,
                              isExpanded: true,
                              decoration: const InputDecoration(),
                              items: _shiftOptions
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        s,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: SpaTypography.body,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _shiftLabel = v);
                                }
                              },
                            ),
                            if (_type != StaffRequestType.leave) ...[
                              const SizedBox(height: 12),
                              SpaTextField(
                                label: _type == StaffRequestType.attendanceFix
                                    ? 'Mốc giờ vào / ra đề nghị bổ sung'
                                    : 'Số phút tăng ca đề nghị',
                                controller: _detailCtrl,
                                hintText: _type == StaffRequestType.attendanceFix
                                    ? 'VD: Bổ sung giờ ra 19:00'
                                    : 'VD: +60 phút (14:00–15:00)',
                              ),
                            ],
                            const SizedBox(height: 12),
                            SpaTextField(
                              label: 'Lý do',
                              controller: _reasonCtrl,
                              requiredField: true,
                              maxLines: 3,
                              maxLength: 200,
                              hintText: 'Nhập lý do cụ thể...',
                              validator: (v) =>
                                  (v == null || v.trim().length < 5)
                                      ? 'Vui lòng nhập lý do rõ ràng (ít nhất 5 ký tự)'
                                      : null,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _attachment ?? 'Tệp đính kèm (không bắt buộc)',
                                    style: SpaTypography.caption,
                                  ),
                                ),
                                SpaButton(
                                  label: _attachment == null
                                      ? 'Chọn tệp'
                                      : 'Đổi tệp',
                                  variant: SpaButtonVariant.secondary,
                                  compact: true,
                                  expand: false,
                                  icon: Icons.attach_file_rounded,
                                  onPressed: () {
                                    setState(() {
                                      _attachment = 'chung_tu_minh_hoa.jpg';
                                    });
                                  },
                                ),
                              ],
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              SpaNoticeBanner(
                                message: _error!,
                                tone: SpaNoticeTone.error,
                              ),
                            ],
                            const SizedBox(height: 16),
                            SpaButton(
                              label: 'Gửi yêu cầu',
                              icon: Icons.send_rounded,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Trao đổi đổi ca trực tiếp giữa các nhân viên với nhau (chọn ca muốn đổi + danh sách người thuộc ca đó)
class PeerShiftSwapScreen extends StatefulWidget {
  const PeerShiftSwapScreen({super.key});

  @override
  State<PeerShiftSwapScreen> createState() => _PeerShiftSwapScreenState();
}

class _PeerShiftSwapScreenState extends State<PeerShiftSwapScreen> {
  DateTime _targetDate = DateTime(2026, 12, 17);
  ShiftType _myShift = ShiftType.ca1;
  ShiftType _targetShift = ShiftType.ca2;
  String? _selectedColleagueId;
  final _reasonCtrl = TextEditingController();
  String? _error;

  String _shiftDisplay(ShiftType t) =>
      t == ShiftType.ca1 ? 'Ca 1 · 08:30–14:00' : 'Ca 2 · 13:30–19:00';

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  List<AppAccount> _staffInTargetShift(SpaAppState state) {
    final me = state.currentUser!;
    final scheduledIds = state.branchAttendanceRecords
        .where(
          (a) =>
              a.staffId != me.id &&
              a.date.year == _targetDate.year &&
              a.date.month == _targetDate.month &&
              a.date.day == _targetDate.day &&
              a.shiftType == _targetShift,
        )
        .map((a) => a.staffId)
        .toSet();

    return state.staffInCurrentScope
        .where((acc) => scheduledIds.contains(acc.id))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final today = DateTime(
      state.demoNow.year,
      state.demoNow.month,
      state.demoNow.day,
    );
    final shiftStaff = _staffInTargetShift(state);
    if (_selectedColleagueId != null &&
        !shiftStaff.any((s) => s.id == _selectedColleagueId)) {
      _selectedColleagueId = null;
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Đổi ca với đồng nghiệp',
              subtitle: 'Trao đổi trực tiếp giữa nhân viên · Không gửi Quản lý',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  const SpaNoticeBanner(
                    message:
                        'Chọn ngày và ca muốn đổi sang, sau đó chọn đồng nghiệp đang trực ca đó để gửi đề nghị trao đổi trực tiếp qua tin nhắn.',
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Ngày muốn đổi ca',
                          requiredField: true,
                          readOnly: true,
                          controller: TextEditingController(
                            text: SpaFormatters.date(_targetDate),
                          ),
                          suffixIcon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: SpaColors.goldDeep,
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _targetDate,
                              firstDate: today,
                              lastDate: DateTime(2027, 3, 31),
                            );
                            if (picked != null) {
                              setState(() {
                                _targetDate = picked;
                                _selectedColleagueId = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text('Ca hiện tại của bạn *',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<ShiftType>(
                          initialValue: _myShift,
                          isExpanded: true,
                          items: const [ShiftType.ca1, ShiftType.ca2]
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      _shiftDisplay(s),
                                      style: SpaTypography.body,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _myShift = v;
                                _targetShift = v == ShiftType.ca1
                                    ? ShiftType.ca2
                                    : ShiftType.ca1;
                                _selectedColleagueId = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text('Ca muốn đổi sang *',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<ShiftType>(
                          initialValue: _targetShift,
                          isExpanded: true,
                          items: const [ShiftType.ca1, ShiftType.ca2]
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      _shiftDisplay(s),
                                      style: SpaTypography.body,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _targetShift = v;
                                _selectedColleagueId = null;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Danh sách nhân viên thuộc ${_targetShift.label} ngày ${SpaFormatters.dateShort(_targetDate)} (${shiftStaff.length})',
                    style: SpaTypography.sectionTitle,
                  ),
                  const SizedBox(height: 8),
                  if (shiftStaff.isEmpty)
                    const SpaCard(
                      elevated: false,
                      child: SpaEmptyState(
                        icon: Icons.people_outline_rounded,
                        title: 'Chưa có đồng nghiệp được xếp ca này',
                        description:
                            'Chọn ngày hoặc ca khác đã có lịch công bố để xem danh sách nhân viên thuộc ca đó.',
                      ),
                    )
                  else
                    for (final peer in shiftStaff)
                      SpaCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: _selectedColleagueId == peer.id
                            ? SpaColors.surfaceWarm
                            : SpaColors.cardSurface,
                        borderColor: _selectedColleagueId == peer.id
                            ? SpaColors.goldPrimary
                            : SpaColors.goldBorder,
                        elevated: false,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        onTap: () =>
                            setState(() => _selectedColleagueId = peer.id),
                        child: Row(
                          children: [
                            Icon(
                              _selectedColleagueId == peer.id
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 20,
                              color: _selectedColleagueId == peer.id
                                  ? SpaColors.goldDeep
                                  : SpaColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    peer.fullName,
                                    style: SpaTypography.cardTitle,
                                  ),
                                  Text(
                                    '${peer.position} · ${peer.phone}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: peer.role.shortLabel,
                              tone: SpaBadgeTone.neutral,
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 10),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Lời nhắn / Lý do đổi ca',
                          controller: _reasonCtrl,
                          requiredField: true,
                          maxLines: 3,
                          hintText:
                              'VD: Mình có việc gia đình buổi sáng, nhờ bạn đổi giúp sang Ca 2 nhé.',
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          SpaNoticeBanner(
                            message: _error!,
                            tone: SpaNoticeTone.error,
                          ),
                        ],
                        const SizedBox(height: 14),
                        SpaButton(
                          label: 'Gửi trao đổi cho đồng nghiệp',
                          icon: Icons.swap_horiz_rounded,
                          onPressed: () {
                            setState(() => _error = null);
                            if (_myShift == _targetShift) {
                              setState(() => _error =
                                  'Ca muốn đổi sang phải khác ca hiện tại của bạn.');
                              return;
                            }
                            if (_selectedColleagueId == null) {
                              setState(() => _error =
                                  'Vui lòng chọn một đồng nghiệp thuộc ca muốn đổi.');
                              return;
                            }
                            final colleague = shiftStaff.firstWhere(
                              (s) => s.id == _selectedColleagueId,
                            );
                            final err = state.createPeerShiftSwap(
                              toStaff: colleague,
                              targetDate: _targetDate,
                              fromShiftLabel: _shiftDisplay(_myShift),
                              toShiftLabel: _shiftDisplay(_targetShift),
                              reason: _reasonCtrl.text,
                            );
                            if (err != null) {
                              setState(() => _error = err);
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Đã gửi đề nghị đổi ca trực tiếp cho ${colleague.fullName} (qua Tin nhắn nội bộ).',
                                ),
                              ),
                            );
                            Navigator.of(context).pop();
                          },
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
