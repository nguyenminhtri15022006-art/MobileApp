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
import '../../../models/manager_hr_policy_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL03 – Xếp Ca 1, Ca 2 & Ca phát sinh theo ngày
/// Tham chiếu bố cục: xepca.png, themnvvaoca.png, caphatsinh.jpg (chuyển sang vàng–kem)
/// Ràng buộc QD01/NT32/NT33:
/// - Ca 1 (08:30–14:00), Ca 2 (13:30–19:00), Ca phát sinh ngang hàng
/// - Gợi ý 9 người KHÔNG phải giới hạn tối đa (luôn hiện nút Xếp ca để bổ sung người thứ 10+)
/// - Ca chưa có người chỉ hiện "+ Xếp ca"; ca đã có người hiện cả "Xếp ca" và "Chỉnh sửa ca"
class ShiftSchedulingScreen extends StatefulWidget {
  const ShiftSchedulingScreen({super.key});

  @override
  State<ShiftSchedulingScreen> createState() => _ShiftSchedulingScreenState();
}

class _ShiftSchedulingScreenState extends State<ShiftSchedulingScreen> {
  int _weekOffset = 0; // Tuần 14/12 – 20/12/2026
  int _dayIndex = 3; // Thứ Năm 17/12/2026

  DateTime get _weekStart =>
      DateTime(2026, 12, 14).add(Duration(days: _weekOffset * 7));
  DateTime get _selectedDate => _weekStart.add(Duration(days: _dayIndex));

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final weekEnd = _weekStart.add(const Duration(days: 6));

    final dayRecords = state.branchAttendanceRecords
        .where((a) => _sameDay(a.date, _selectedDate))
        .toList();
    final ca1 = dayRecords.where((a) => a.shiftType == ShiftType.ca1).toList();
    final ca2 = dayRecords.where((a) => a.shiftType == ShiftType.ca2).toList();
    final extras = state.scopedExtraShifts
        .where((e) => _sameDay(e.date, _selectedDate))
        .toList();

    final hasDraft = dayRecords.any((a) => !a.isPublished) ||
        extras.any((e) => !e.isPublished);
    final isPastDay = state.isPastDate(_selectedDate);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Xếp ca',
              subtitle: 'Điều hành > Nhân sự & ca làm · $branchName',
              trailing: SpaStatusBadge(
                label: isPastDay
                    ? 'Ngày đã qua'
                    : hasDraft
                        ? 'Có bản nháp'
                        : 'Đã công bố',
                tone: isPastDay
                    ? SpaBadgeTone.neutral
                    : hasDraft
                        ? SpaBadgeTone.warning
                        : SpaBadgeTone.active,
              ),
            ),
            // Bộ chọn tuần + thanh ngày Th 2 -> CN (xepca.png)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpaSpacing.pagePadding,
                10,
                SpaSpacing.pagePadding,
                8,
              ),
              child: Column(
                children: [
                  SpaCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    elevated: false,
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() => _weekOffset--),
                          icon: const Icon(Icons.chevron_left_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Text(
                            'Tuần ${SpaFormatters.dateShort(_weekStart)} – ${SpaFormatters.date(weekEnd)}',
                            textAlign: TextAlign.center,
                            style: SpaTypography.cardTitle,
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _weekOffset++),
                          icon: const Icon(Icons.chevron_right_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 58,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 7,
                      separatorBuilder: (_, _) => const SizedBox(width: 7),
                      itemBuilder: (_, idx) {
                        final d = _weekStart.add(Duration(days: idx));
                        final active = idx == _dayIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _dayIndex = idx),
                          child: Container(
                            width: 52,
                            decoration: BoxDecoration(
                              gradient: active
                                  ? SpaColors.goldButtonGradient
                                  : null,
                              color: active ? null : SpaColors.cardSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active
                                    ? SpaColors.goldDeep
                                    : SpaColors.goldBorder,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  SpaFormatters.weekdayShortVi(d),
                                  style: SpaTypography.micro.copyWith(
                                    color: active
                                        ? SpaColors.textOnGold
                                        : SpaColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${d.day}/${d.month}',
                                  style: SpaTypography.label.copyWith(
                                    color: active
                                        ? SpaColors.textOnGold
                                        : SpaColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // 3 mục ngang hàng: Ca 1, Ca 2, Ca phát sinh
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  SpaSpacing.pagePadding,
                  4,
                  SpaSpacing.pagePadding,
                  20,
                ),
                children: [
                  if (isPastDay) ...[
                    const SpaNoticeBanner(
                      title: 'Đã qua ngày làm việc',
                      message:
                          'Ngày đã qua chỉ xem lịch sử phân ca, không thể xếp mới hoặc chỉnh sửa.',
                      tone: SpaNoticeTone.warning,
                    ),
                    const SizedBox(height: 10),
                  ],
                  _RegularShiftCard(
                    title: 'Ca 1',
                    hours: '08:30 – 14:00',
                    records: ca1,
                    isReadOnly: isPastDay,
                    onAssignMore: () => _openAssignScreen(
                      context,
                      ShiftType.ca1,
                      ca1,
                      editMode: false,
                    ),
                    onEditShift: () => _openAssignScreen(
                      context,
                      ShiftType.ca1,
                      ca1,
                      editMode: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _RegularShiftCard(
                    title: 'Ca 2',
                    hours: '13:30 – 19:00',
                    records: ca2,
                    isReadOnly: isPastDay,
                    onAssignMore: () => _openAssignScreen(
                      context,
                      ShiftType.ca2,
                      ca2,
                      editMode: false,
                    ),
                    onEditShift: () => _openAssignScreen(
                      context,
                      ShiftType.ca2,
                      ca2,
                      editMode: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Ca phát sinh ngang hàng (hỗ trợ nhiều giờ, thêm / sửa / xóa)
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 18,
                              color: SpaColors.warning,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Ca phát sinh',
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: '${extras.length} ca',
                              tone: extras.isEmpty
                                  ? SpaBadgeTone.neutral
                                  : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Ca khung giờ riêng bổ sung ngoài Ca 1 / Ca 2 (hỗ trợ kéo dài nhiều giờ; liên hệ nhân viên trước khi xếp).',
                          style: SpaTypography.caption,
                        ),
                        if (extras.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          for (final ex in extras)
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: SpaColors.warningBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: SpaColors.warningBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${ex.id} · ${SpaFormatters.time(ex.startTime)}–${SpaFormatters.time(ex.endTime)} (${SpaFormatters.hours(ex.endTime.difference(ex.startTime).inMinutes / 60.0)}) · ${ex.roleLabel}',
                                          style: SpaTypography.cardTitle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      SpaStatusBadge(
                                        label: ex.isPublished
                                            ? 'Đã công bố'
                                            : 'Bản nháp',
                                        tone: ex.isPublished
                                            ? SpaBadgeTone.active
                                            : SpaBadgeTone.warning,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Nhân sự (${ex.staffIds.length}/${ex.targetCount}): ${ex.staffIds.map((id) => state.staffInCurrentScope.where((u) => u.id == id).map((u) => u.fullName).firstOrNull ?? id).join(', ')}',
                                    style: SpaTypography.bodySecondary,
                                  ),
                                  Text(
                                    'Lý do: ${ex.reason}',
                                    style: SpaTypography.caption,
                                  ),
                                  if (!isPastDay) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SpaButton(
                                            label: 'Sửa ca',
                                            variant: SpaButtonVariant.secondary,
                                            compact: true,
                                            icon: Icons.edit_outlined,
                                            onPressed: () =>
                                                Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    CreateExtraShiftScreen(
                                                  initialDate: ex.date,
                                                  existing: ex,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: SpaButton(
                                            label: 'Xóa ca',
                                            variant: SpaButtonVariant.danger,
                                            compact: true,
                                            icon: Icons.delete_outline_rounded,
                                            onPressed: () =>
                                                _confirmDeleteExtraShift(
                                              context,
                                              state,
                                              ex,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                        if (!isPastDay) ...[
                          const SizedBox(height: 10),
                          SpaButton(
                            label: '+ Thêm ca phát sinh',
                            variant: SpaButtonVariant.secondary,
                            compact: true,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CreateExtraShiftScreen(
                                  initialDate: _selectedDate,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Thanh đáy Lưu bản nháp / Công bố lịch (khóa hoàn toàn nếu đã qua ngày)
            if (!isPastDay)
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
                        label: 'Lưu bản nháp',
                        variant: SpaButtonVariant.secondary,
                        compact: true,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Đã giữ bản nháp lịch ngày ${SpaFormatters.date(_selectedDate)}.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SpaButton(
                        label: 'Công bố lịch',
                        compact: true,
                        icon: Icons.publish_rounded,
                        onPressed: () {
                          final err = state.publishDaySchedule(_selectedDate);
                          if (err != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(err)),
                            );
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Đã công bố lịch ngày ${SpaFormatters.date(_selectedDate)} sang lịch cá nhân, bảng công và Thông báo nội bộ.',
                              ),
                            ),
                          );
                        },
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

  Future<void> _confirmDeleteExtraShift(
    BuildContext context,
    SpaAppState state,
    ExtraShiftDefinition ex,
  ) async {
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Xóa ca phát sinh ${ex.id}?',
      message:
          'Xóa khung ${SpaFormatters.time(ex.startTime)}–${SpaFormatters.time(ex.endTime)} (${ex.roleLabel}) khỏi lịch ngày ${SpaFormatters.date(ex.date)}. Thao tác này cũng gỡ lịch dự kiến của nhân viên chưa vào ca.',
      confirmLabel: 'Xóa ca phát sinh',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final err = state.deleteExtraShift(ex.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ?? 'Đã xóa ca phát sinh ${ex.id}.',
        ),
      ),
    );
  }

  void _openAssignScreen(
    BuildContext context,
    ShiftType shiftType,
    List<AttendanceRecord> existing, {
    required bool editMode,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AssignStaffToShiftScreen(
          date: _selectedDate,
          shiftType: shiftType,
          initialStaffIds: existing.map((e) => e.staffId).toList(),
          editMode: editMode,
        ),
      ),
    );
  }
}

class _RegularShiftCard extends StatelessWidget {
  const _RegularShiftCard({
    required this.title,
    required this.hours,
    required this.records,
    required this.onAssignMore,
    required this.onEditShift,
    this.isReadOnly = false,
  });

  final String title;
  final String hours;
  final List<AttendanceRecord> records;
  final VoidCallback onAssignMore;
  final VoidCallback onEditShift;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context) {
    final hasPeople = records.isNotEmpty;
    final hasDraft = records.any((r) => !r.isPublished);

    return SpaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: SpaTypography.sectionTitle),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '• $hours',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.bodySecondary,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: SpaStatusBadge(
                  label: hasPeople
                      ? (hasDraft
                          ? 'Đã xếp ${records.length} (Nháp)'
                          : 'Đã xếp ${records.length}')
                      : 'Chưa xếp',
                  tone: hasPeople
                      ? (hasDraft ? SpaBadgeTone.warning : SpaBadgeTone.active)
                      : SpaBadgeTone.neutral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Gợi ý: 9 người (không giới hạn số người tối đa)',
            style: SpaTypography.micro,
          ),
          if (hasPeople) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: records
                  .map(
                    (r) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: SpaColors.goldTint,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: SpaColors.goldBorder),
                      ),
                      child: Text(
                        r.staffName,
                        style: SpaTypography.caption.copyWith(
                          color: SpaColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (!isReadOnly) ...[
              const SizedBox(height: 12),
              // NT32: Ca đã có người luôn hiện cả "Xếp ca" và "Chỉnh sửa ca"
              Row(
                children: [
                  Expanded(
                    child: SpaButton(
                      label: 'Xếp ca',
                      compact: true,
                      icon: Icons.person_add_alt_1_rounded,
                      onPressed: onAssignMore,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SpaButton(
                      label: 'Chỉnh sửa ca',
                      variant: SpaButtonVariant.secondary,
                      compact: true,
                      icon: Icons.edit_outlined,
                      onPressed: onEditShift,
                    ),
                  ),
                ],
              ),
            ],
          ] else if (!isReadOnly) ...[
            const SizedBox(height: 10),
            // NT32: Ca trống chỉ hiện "+ Xếp ca", không có "Chỉnh sửa ca"
            SpaButton(
              label: '+ Xếp ca',
              compact: true,
              onPressed: onAssignMore,
            ),
          ],
        ],
      ),
    );
  }
}

/// Màn hình Xếp nhân viên vào ca / Chỉnh sửa ca (themnvvaoca.png & xepca.png màn 3)
class AssignStaffToShiftScreen extends StatefulWidget {
  const AssignStaffToShiftScreen({
    super.key,
    required this.date,
    required this.shiftType,
    required this.initialStaffIds,
    required this.editMode,
  });

  final DateTime date;
  final ShiftType shiftType;
  final List<String> initialStaffIds;
  final bool editMode;

  @override
  State<AssignStaffToShiftScreen> createState() =>
      _AssignStaffToShiftScreenState();
}

class _AssignStaffToShiftScreenState extends State<AssignStaffToShiftScreen> {
  late Set<String> _selectedIds;
  String _search = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.from(widget.initialStaffIds);
  }

  String? _ineligibleReason(AppAccount staff, SpaAppState state) {
    // Kiểm tra trùng ca chồng giờ cùng ngày (Ca 1 08:30–14:00 & Ca 2 13:30–19:00 chồng 30p)
    final start = widget.shiftType == ShiftType.ca1
        ? DateTime(widget.date.year, widget.date.month, widget.date.day, 8, 30)
        : DateTime(widget.date.year, widget.date.month, widget.date.day, 13, 30);
    final end = widget.shiftType == ShiftType.ca1
        ? DateTime(widget.date.year, widget.date.month, widget.date.day, 14, 0)
        : DateTime(widget.date.year, widget.date.month, widget.date.day, 19, 0);

    for (final a in state.branchAttendanceRecords) {
      if (a.staffId == staff.id &&
          a.date.year == widget.date.year &&
          a.date.month == widget.date.month &&
          a.date.day == widget.date.day &&
          a.shiftType != widget.shiftType) {
        if (a.scheduledStart.isBefore(end) && start.isBefore(a.scheduledEnd)) {
          return 'Đã xếp ${a.shiftType.label} (${SpaFormatters.time(a.scheduledStart)}–${SpaFormatters.time(a.scheduledEnd)}) · trùng giờ';
        }
      }
    }

    // Kiểm tra nhân viên Lan Anh đang nghỉ phép ngày 17/12 (demo theo themnvvaoca.png)
    if (staff.id == 'acc_ktv_05' &&
        widget.date.day == 17 &&
        widget.date.month == 12) {
      return 'Đã duyệt nghỉ phép ngày này';
    }
    return null;
  }

  void _save() {
    final err = SpaAppScope.of(context).saveShiftRoster(
      date: widget.date,
      shiftType: widget.shiftType,
      staffIds: _selectedIds.toList(),
      publish: false,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã lưu bản nháp ${widget.shiftType.label} (${_selectedIds.length} nhân sự).',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchStaff = state.staffInCurrentScope;
    final hours =
        widget.shiftType == ShiftType.ca1 ? '08:30–14:00' : '13:30–19:00';
    final assignedList =
        branchStaff.where((s) => _selectedIds.contains(s.id)).toList();

    final candidates = branchStaff.where((s) {
      if (_roleFilter == 'ktv' && s.role != UserRole.technician) return false;
      if (_roleFilter == 'lt' && s.role != UserRole.receptionist) return false;
      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        return SpaFormatters.normalizeSearch(s.fullName).contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title:
                  '${widget.editMode ? 'Chỉnh sửa' : 'Xếp nhân viên'} • ${widget.shiftType.label}',
              subtitle:
                  '${SpaFormatters.weekdayVi(widget.date)} ${SpaFormatters.dateShort(widget.date)} • $hours',
              trailing: SpaStatusBadge(
                label: 'Đã chọn ${_selectedIds.length}',
                tone: SpaBadgeTone.active,
              ),
            ),
            // Banner tiến độ gợi ý 9 người (không chặn > 9)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaNoticeBanner(
                message: _selectedIds.length >= 9
                    ? 'Đã xếp ${_selectedIds.length} người (đạt/vượt mức gợi ý 9 người — vẫn cho phép bổ sung thêm).'
                    : 'Đã xếp ${_selectedIds.length}/9 gợi ý · Chỉ chọn nhân viên không trùng ca và không nghỉ phép.',
              ),
            ),
            if (widget.editMode && assignedList.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SpaCard(
                  padding: const EdgeInsets.all(10),
                  color: SpaColors.surfaceWarm,
                  elevated: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Đã xếp (${assignedList.length})',
                          style: SpaTypography.label),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: assignedList
                            .map(
                              (s) => InputChip(
                                label: Text(
                                  '${s.fullName} (${s.role.shortLabel})',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.textPrimary,
                                  ),
                                ),
                                backgroundColor: SpaColors.cardSurface,
                                side: const BorderSide(
                                  color: SpaColors.goldBorder,
                                ),
                                deleteIcon: const Icon(
                                  Icons.remove_circle_outline_rounded,
                                  size: 16,
                                  color: SpaColors.error,
                                ),
                                onDeleted: () =>
                                    setState(() => _selectedIds.remove(s.id)),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: SpaSpacing.pageHorizontal,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên nhân viên...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: SpaColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                  value: 'all',
                  label: 'Tất cả',
                  count: branchStaff.length,
                ),
                SpaFilterChipItem(
                  value: 'ktv',
                  label: 'KTV',
                  count: branchStaff
                      .where((s) => s.role == UserRole.technician)
                      .length,
                ),
                SpaFilterChipItem(
                  value: 'lt',
                  label: 'Lễ tân',
                  count: branchStaff
                      .where((s) => s.role == UserRole.receptionist)
                      .length,
                ),
              ],
              selected: _roleFilter,
              onSelected: (v) => setState(() => _roleFilter = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: candidates.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final staff = candidates[idx];
                  final blockedReason = _ineligibleReason(staff, state);
                  final isSelected = _selectedIds.contains(staff.id);
                  final disabled = blockedReason != null && !isSelected;

                  return SpaCard(
                    color: disabled
                        ? SpaColors.neutralBg
                        : isSelected
                            ? SpaColors.surfaceWarm
                            : SpaColors.cardSurface,
                    borderColor: isSelected
                        ? SpaColors.goldPrimary
                        : SpaColors.goldBorder,
                    elevated: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    onTap: disabled
                        ? null
                        : () {
                            setState(() {
                              if (isSelected) {
                                _selectedIds.remove(staff.id);
                              } else {
                                _selectedIds.add(staff.id);
                              }
                            });
                          },
                    child: Row(
                      children: [
                        Checkbox(
                          value: isSelected,
                          onChanged: disabled
                              ? null
                              : (v) {
                                  setState(() {
                                    if (v == true) {
                                      _selectedIds.add(staff.id);
                                    } else {
                                      _selectedIds.remove(staff.id);
                                    }
                                  });
                                },
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    staff.fullName,
                                    style: SpaTypography.cardTitle.copyWith(
                                      color: disabled
                                          ? SpaColors.textMuted
                                          : SpaColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  SpaStatusBadge(
                                    label: staff.role.shortLabel,
                                    tone: SpaBadgeTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                blockedReason ?? 'Rảnh ca này · Không trùng ca',
                                style: SpaTypography.caption.copyWith(
                                  color: disabled
                                      ? SpaColors.error
                                      : SpaColors.goldDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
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
                      label: 'Hủy',
                      variant: SpaButtonVariant.secondary,
                      compact: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SpaButton(
                      label: 'Lưu vào bản nháp (${_selectedIds.length})',
                      compact: true,
                      onPressed: _save,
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

/// Luồng 3 bước Tạo / Chỉnh sửa ca phát sinh (hỗ trợ khung giờ dài nhiều giờ từ 08:30–22:00)
class CreateExtraShiftScreen extends StatefulWidget {
  const CreateExtraShiftScreen({
    super.key,
    required this.initialDate,
    this.existing,
  });

  final DateTime initialDate;
  final ExtraShiftDefinition? existing;

  @override
  State<CreateExtraShiftScreen> createState() => _CreateExtraShiftScreenState();
}

class _CreateExtraShiftScreenState extends State<CreateExtraShiftScreen> {
  int _step = 0; // 0: Thông tin ca, 1: Chọn nhân viên, 2: Xem lại & lưu ca
  late DateTime _date;
  String _startLabel = '14:00';
  String _endLabel = '19:00';
  String _roleLabel = 'KTV';
  late List<String> _requiredSkills;
  int _targetCount = 1;
  late final TextEditingController _bookingCtrl;
  late final TextEditingController _reasonCtrl;
  late final Set<String> _pickedStaffIds;
  bool _confirmedOutsideApp = false;

  static const _timeOptions = [
    '08:30',
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
    '12:00',
    '12:30',
    '13:00',
    '13:30',
    '14:00',
    '14:30',
    '15:00',
    '15:30',
    '16:00',
    '16:30',
    '17:00',
    '17:30',
    '18:00',
    '18:30',
    '19:00',
    '19:30',
    '20:00',
    '20:30',
    '21:00',
    '21:30',
    '22:00',
  ];

  bool get _isEditing => widget.existing != null;
  String get _timeSlotLabel => '$_startLabel – $_endLabel';

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _date = ex?.date ?? widget.initialDate;
    if (ex != null) {
      final s = SpaFormatters.time(ex.startTime);
      final e = SpaFormatters.time(ex.endTime);
      _startLabel = _timeOptions.contains(s) ? s : '14:00';
      _endLabel = _timeOptions.contains(e) ? e : '19:00';
      _roleLabel = ex.roleLabel;
      _requiredSkills = List<String>.from(ex.requiredSkills);
      _targetCount = ex.targetCount;
      _bookingCtrl = TextEditingController(text: ex.relatedBookingCode ?? '');
      _reasonCtrl = TextEditingController(text: ex.reason);
      _pickedStaffIds = Set<String>.from(ex.staffIds);
      _confirmedOutsideApp = true;
    } else {
      _requiredSkills = ['Gội đầu dưỡng sinh'];
      _bookingCtrl = TextEditingController(text: 'LH-031');
      _reasonCtrl = TextEditingController(
        text: 'Bổ sung KTV giờ cao điểm theo lịch phát sinh.',
      );
      _pickedStaffIds = {};
    }
  }

  @override
  void dispose() {
    _bookingCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  (DateTime, DateTime) _parseSlot() {
    final s = _startLabel.split(':');
    final e = _endLabel.split(':');
    return (
      DateTime(_date.year, _date.month, _date.day, int.parse(s[0]), int.parse(s[1])),
      DateTime(_date.year, _date.month, _date.day, int.parse(e[0]), int.parse(e[1])),
    );
  }

  double get _durationHours {
    final (start, end) = _parseSlot();
    return end.difference(start).inMinutes / 60.0;
  }

  String? _conflictReason(AppAccount staff, SpaAppState state) {
    final (start, end) = _parseSlot();
    final ignorePrefix =
        widget.existing != null ? 'att_ex_${widget.existing!.id}_' : null;
    for (final a in state.branchAttendanceRecords) {
      if (ignorePrefix != null && a.id.startsWith(ignorePrefix)) continue;
      if (a.staffId == staff.id &&
          a.date.year == _date.year &&
          a.date.month == _date.month &&
          a.date.day == _date.day &&
          a.scheduledStart.isBefore(end) &&
          start.isBefore(a.scheduledEnd)) {
        return 'Đang có ca: ${a.shiftType.label} (${SpaFormatters.time(a.scheduledStart)}–${SpaFormatters.time(a.scheduledEnd)})';
      }
    }
    if (staff.id == 'acc_ktv_05' && _date.day == 17 && _date.month == 12) {
      return 'Đang nghỉ phép (đã duyệt)';
    }
    return null;
  }

  void _saveExtraShift() {
    final (start, end) = _parseSlot();
    final state = SpaAppScope.of(context);
    final err = _isEditing
        ? state.updateExtraShift(
            extraShiftId: widget.existing!.id,
            date: _date,
            startTime: start,
            endTime: end,
            roleLabel: _roleLabel,
            requiredSkills: _requiredSkills,
            targetCount: _targetCount,
            reason: _reasonCtrl.text,
            staffIds: _pickedStaffIds.toList(),
            relatedBookingCode: _bookingCtrl.text,
          )
        : state.createExtraShift(
            date: _date,
            startTime: start,
            endTime: end,
            roleLabel: _roleLabel,
            requiredSkills: _requiredSkills,
            targetCount: _targetCount,
            reason: _reasonCtrl.text,
            staffIds: _pickedStaffIds.toList(),
            relatedBookingCode: _bookingCtrl.text,
          );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Đã cập nhật ca phát sinh ${widget.existing!.id}.'
              : 'Đã lưu ca phát sinh vào bản nháp lịch ngày.',
        ),
      ),
    );
    Navigator.of(context).pop();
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
              title: _step == 0
                  ? (_isEditing ? 'Chỉnh sửa ca phát sinh' : 'Tạo ca phát sinh')
                  : _step == 1
                      ? 'Chọn nhân viên'
                      : 'Xem lại & lưu ca',
              subtitle: 'Bước ${_step + 1}/3 · $branchName',
            ),
            Expanded(
              child: _step == 0
                  ? _buildStep1(state, branchName)
                  : _step == 1
                      ? _buildStep2(state)
                      : _buildStep3(state, branchName),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(SpaAppState state, String branchName) {
    final today = DateTime(
      state.demoNow.year,
      state.demoNow.month,
      state.demoNow.day,
    );
    final validDuration = _durationHours >= 1.0;

    return ListView(
      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpaTextField(
                label: 'Chi nhánh',
                requiredField: true,
                readOnly: true,
                controller: TextEditingController(text: branchName),
              ),
              const SizedBox(height: 12),
              SpaTextField(
                label: 'Ngày làm',
                requiredField: true,
                readOnly: true,
                controller:
                    TextEditingController(text: SpaFormatters.date(_date)),
                suffixIcon: const Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: SpaColors.goldDeep,
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date.isBefore(today) ? today : _date,
                    firstDate: today,
                    lastDate: DateTime(2027, 3, 31),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 12),
              const Text('Khung giờ ca phát sinh (linh hoạt nhiều giờ) *',
                  style: SpaTypography.label),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _startLabel,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Giờ bắt đầu',
                      ),
                      items: _timeOptions
                          .sublist(0, _timeOptions.length - 1)
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t, style: SpaTypography.body),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _startLabel = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _endLabel,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Giờ kết thúc',
                      ),
                      items: _timeOptions
                          .sublist(1)
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t, style: SpaTypography.body),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _endLabel = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SpaNoticeBanner(
                tone: validDuration ? SpaNoticeTone.info : SpaNoticeTone.error,
                message: validDuration
                    ? 'Thời lượng ca phát sinh: ${SpaFormatters.hours(_durationHours)} ($_timeSlotLabel).'
                    : 'Giờ kết thúc phải sau giờ bắt đầu ít nhất 1 giờ.',
              ),
              const SizedBox(height: 12),
              const Text('Vị trí / Vai trò *', style: SpaTypography.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _roleLabel,
                isExpanded: true,
                items: const ['KTV', 'Lễ tân']
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r, style: SpaTypography.body),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _roleLabel = v;
                      _pickedStaffIds.clear();
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text('Số lượng nhân sự *', style: SpaTypography.label),
                  ),
                  IconButton.outlined(
                    onPressed: _targetCount > 1
                        ? () => setState(() => _targetCount--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 17),
                    visualDensity: VisualDensity.compact,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('$_targetCount', style: SpaTypography.cardTitle),
                  ),
                  IconButton.outlined(
                    onPressed: () => setState(() => _targetCount++),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Liên quan lịch (tùy chọn)',
                controller: _bookingCtrl,
                hintText: 'VD: LH-031',
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Lý do',
                controller: _reasonCtrl,
                requiredField: true,
                maxLines: 3,
                maxLength: 200,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SpaButton(
          label: 'Chọn nhân viên',
          icon: Icons.arrow_forward_rounded,
          onPressed: () {
            if (!validDuration) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Giờ kết thúc phải sau giờ bắt đầu ít nhất 1 giờ.'),
                ),
              );
              return;
            }
            if (_reasonCtrl.text.trim().length < 5) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Vui lòng nhập lý do tạo ca phát sinh.'),
                ),
              );
              return;
            }
            setState(() => _step = 1);
          },
        ),
      ],
    );
  }

  Widget _buildStep2(SpaAppState state) {
    final matchingStaff = state.staffInCurrentScope.where((s) {
      if (_roleLabel == 'KTV') return s.role == UserRole.technician;
      return s.role == UserRole.receptionist;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
      children: [
        SpaCard(
          color: SpaColors.surfaceWarm,
          elevated: false,
          child: Text(
            'Ca phát sinh · ${SpaFormatters.date(_date)} · $_timeSlotLabel (${SpaFormatters.hours(_durationHours)}) · $_roleLabel (cần $_targetCount)',
            style: SpaTypography.cardTitle,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Danh sách nhân viên phù hợp (${matchingStaff.length})',
          style: SpaTypography.sectionTitle,
        ),
        const SizedBox(height: 8),
        for (final s in matchingStaff) ...[
          Builder(
            builder: (context) {
              final conflict = _conflictReason(s, state);
              final selected = _pickedStaffIds.contains(s.id);
              final disabled = conflict != null;
              return SpaCard(
                margin: const EdgeInsets.only(bottom: 8),
                color: disabled
                    ? SpaColors.neutralBg
                    : selected
                        ? SpaColors.surfaceWarm
                        : SpaColors.cardSurface,
                borderColor:
                    selected ? SpaColors.goldPrimary : SpaColors.goldBorder,
                elevated: false,
                onTap: disabled
                    ? null
                    : () {
                        setState(() {
                          if (selected) {
                            _pickedStaffIds.remove(s.id);
                          } else {
                            _pickedStaffIds.add(s.id);
                          }
                        });
                      },
                child: Row(
                  children: [
                    Checkbox(
                      value: selected,
                      onChanged: disabled
                          ? null
                          : (v) {
                              setState(() {
                                if (v == true) {
                                  _pickedStaffIds.add(s.id);
                                } else {
                                  _pickedStaffIds.remove(s.id);
                                }
                              });
                            },
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.fullName} (${s.role.shortLabel})',
                            style: SpaTypography.cardTitle.copyWith(
                              color: disabled
                                  ? SpaColors.textMuted
                                  : SpaColors.textPrimary,
                            ),
                          ),
                          Text(
                            conflict ?? 'Sẵn sàng (không trùng ca)',
                            style: SpaTypography.caption.copyWith(
                              color:
                                  disabled ? SpaColors.error : SpaColors.goldDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 6),
        SpaCard(
          color: SpaColors.warningBg,
          borderColor: SpaColors.warningBorder,
          elevated: false,
          padding: const EdgeInsets.all(10),
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _confirmedOutsideApp,
            onChanged: (v) => setState(() => _confirmedOutsideApp = v ?? false),
            title: const Text(
              'Đã liên hệ và nhân viên đồng ý.',
              style: SpaTypography.label,
            ),
            subtitle: const Text(
              'Quản lý liên hệ xác nhận ngoài ứng dụng; không gửi lời mời nhận ca trong app (QD03).',
              style: SpaTypography.caption,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SpaButton(
                label: 'Quay lại',
                variant: SpaButtonVariant.secondary,
                onPressed: () => setState(() => _step = 0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpaButton(
                label: 'Tiếp tục',
                icon: Icons.arrow_forward_rounded,
                onPressed: _pickedStaffIds.isNotEmpty && _confirmedOutsideApp
                    ? () => setState(() => _step = 2)
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep3(SpaAppState state, String branchName) {
    final pickedNames = _pickedStaffIds
        .map(
          (id) =>
              state.staffInCurrentScope
                  .where((u) => u.id == id)
                  .map((u) => u.fullName)
                  .firstOrNull ??
              id,
        )
        .join(', ');

    return ListView(
      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
      children: [
        SpaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ca phát sinh (xem lại)',
                  style: SpaTypography.sectionTitle),
              const SizedBox(height: 10),
              _ReviewLine('Chi nhánh', branchName),
              _ReviewLine('Ngày làm', SpaFormatters.date(_date)),
              _ReviewLine('Khung giờ', '$_timeSlotLabel (${SpaFormatters.hours(_durationHours)})'),
              _ReviewLine('Vai trò', _roleLabel),
              _ReviewLine('Nhân viên được xếp', pickedNames),
              if (_bookingCtrl.text.trim().isNotEmpty)
                _ReviewLine('Liên quan lịch', _bookingCtrl.text.trim()),
              _ReviewLine('Lý do', _reasonCtrl.text.trim()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SpaNoticeBanner(
          message:
              'Phụ cấp ca phát sinh chỉ áp dụng 1 lần sau khi công được xác nhận và theo chính sách Chủ Spa đã phê duyệt (QD18).',
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SpaButton(
                label: 'Quay lại sửa',
                variant: SpaButtonVariant.secondary,
                onPressed: () => setState(() => _step = 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpaButton(
                label: _isEditing ? 'Lưu thay đổi ca' : 'Lưu ca vào bản nháp',
                onPressed: _saveExtraShift,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine(this.label, this.value);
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
            width: 120,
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
