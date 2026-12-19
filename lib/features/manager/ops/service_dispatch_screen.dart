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
import '../../../models/manager_ops_models.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL08 (1/3) – Lượt cần điều phối & Chỉnh phân công (Cacluotdieuphoi.png, xacnhandieuphoi.png)
class ServiceDispatchScreen extends StatefulWidget {
  const ServiceDispatchScreen({super.key});

  @override
  State<ServiceDispatchScreen> createState() => _ServiceDispatchScreenState();
}

class _ServiceDispatchScreenState extends State<ServiceDispatchScreen> {
  int _tab = 0; // 0: Cần xử lý, 1: Đã xử lý
  String _causeFilter = 'all'; // all | room | ktv

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final needList =
        state.scopedBookings.where((b) => b.needsDispatch).toList();
    final doneList =
        state.scopedBookings.where((b) => !b.needsDispatch).toList();
    final list = _tab == 0 ? needList : doneList;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lượt cần điều phối',
              subtitle:
                  '${SpaFormatters.date(state.demoNow)} · $branchName',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Cần xử lý',
                    count: needList.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Đã phân công',
                    count: doneList.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'all', label: 'Tất cả'),
                SpaFilterChipItem(value: 'room', label: 'Phòng/giường'),
                SpaFilterChipItem(value: 'ktv', label: 'KTV'),
              ],
              selected: _causeFilter,
              onSelected: (v) => setState(() => _causeFilter = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: list.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.hub_outlined,
                      title: 'Không có lượt cần điều phối',
                      description:
                          'Tất cả lượt phục vụ hôm nay đều đã có phòng/giường và KTV hợp lệ.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final b = list[idx];
                        final end =
                            b.startTime.add(Duration(minutes: b.durationMinutes));
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _DispatchDetailScreen(bookingId: b.id),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${b.customerName} · ${b.serviceName}',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: b.needsDispatch
                                        ? 'Cần điều phối'
                                        : b.statusLabel,
                                    tone: b.needsDispatch
                                        ? SpaBadgeTone.error
                                        : SpaBadgeTone.active,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(end)} (+15p dọn) · 1 khách · ${b.code}',
                                style: SpaTypography.caption,
                              ),
                              if (b.needsDispatch) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Nguyên nhân: ${b.roomBed}; KTV ${b.technicianName} chưa vào ca',
                                  style: SpaTypography.caption
                                      .copyWith(color: SpaColors.error),
                                ),
                              ] else
                                Text(
                                  '${b.roomBed} · KTV ${b.technicianName}',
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

class _DispatchDetailScreen extends StatelessWidget {
  const _DispatchDetailScreen({required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final b = state.scopedBookings.firstWhere((e) => e.id == bookingId);
    final serviceEnd = b.startTime.add(Duration(minutes: b.durationMinutes));
    final cleanEnd = serviceEnd.add(const Duration(minutes: 15));

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết điều phối',
              subtitle: '${b.code} · ${b.sourceLabel}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.customerName, style: SpaTypography.sectionTitle),
                        Text(
                          'SĐT: ${SpaFormatters.maskPhone(b.customerPhone)} · 1 khách',
                          style: SpaTypography.caption,
                        ),
                        const Divider(height: 18),
                        _Kv('Dịch vụ', '${b.serviceName} (${b.durationMinutes} phút)'),
                        _Kv(
                          'Thời gian dự kiến',
                          '${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(serviceEnd)}',
                        ),
                        _Kv(
                          'Thời gian dọn (15p)',
                          '${SpaFormatters.time(serviceEnd)}–${SpaFormatters.time(cleanEnd)}',
                        ),
                        _Kv(
                          'Tổng khoảng giữ phòng',
                          '${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(cleanEnd)}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Phân công hiện tại',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text('Phòng/giường: ${b.roomBed}',
                                  style: SpaTypography.bodyMedium),
                            ),
                            SpaStatusBadge(
                              label: b.needsDispatch ? 'Bảo trì' : 'Hợp lệ',
                              tone: b.needsDispatch
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text('KTV: ${b.technicianName}',
                                  style: SpaTypography.bodyMedium),
                            ),
                            SpaStatusBadge(
                              label: b.needsDispatch ? 'Chưa vào ca' : 'Sẵn sàng',
                              tone: b.needsDispatch
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SpaButton(
                    label: 'Chỉnh phân công',
                    icon: Icons.swap_horiz_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _EditDispatchScreen(booking: b),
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

class _EditDispatchScreen extends StatefulWidget {
  const _EditDispatchScreen({required this.booking});
  final BookingRecord booking;

  @override
  State<_EditDispatchScreen> createState() => _EditDispatchScreenState();
}

class _EditDispatchScreenState extends State<_EditDispatchScreen> {
  String? _selectedRoom;
  String? _selectedTechId;
  final _reasonCtrl = TextEditingController(
    text: 'Phòng cũ đang bảo trì, chuyển sang phòng trống & KTV đủ kỹ năng.',
  );

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final rooms = state.scopedRoomBeds;
    final ktvs = state.staffInCurrentScope
        .where((s) => s.role == UserRole.technician)
        .toList();
    final availableRoom =
        rooms.where((r) => r.state == RoomBedState.available).firstOrNull;
    _selectedRoom ??= availableRoom?.name ?? rooms.first.name;
    _selectedTechId ??= ktvs.first.id;

    final selectedTech = ktvs.firstWhere((k) => k.id == _selectedTechId);
    final serviceEnd = widget.booking.startTime
        .add(Duration(minutes: widget.booking.durationMinutes));
    final cleanEnd = serviceEnd.add(const Duration(minutes: 15));

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chỉnh phân công',
              subtitle: widget.booking.code,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaNoticeBanner(
                    title: 'Khoảng sử dụng phòng/giường & KTV (đã gồm 15p dọn)',
                    message:
                        '${SpaFormatters.time(widget.booking.startTime)}–${SpaFormatters.time(cleanEnd)} · Hiện tại: ${widget.booking.roomBed} · ${widget.booking.technicianName}',
                    tone: SpaNoticeTone.error,
                  ),
                  const SizedBox(height: 12),
                  const Text('1. Chọn phòng / giường trống',
                      style: SpaTypography.sectionTitle),
                  const SizedBox(height: 8),
                  for (final r in rooms) ...[
                    Builder(
                      builder: (context) {
                        final disabled = r.state != RoomBedState.available;
                        final selected = _selectedRoom == r.name;
                        return SpaCard(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevated: false,
                          color: disabled
                              ? SpaColors.neutralBg
                              : selected
                                  ? SpaColors.surfaceWarm
                                  : SpaColors.cardSurface,
                          borderColor: selected
                              ? SpaColors.goldPrimary
                              : SpaColors.goldBorder,
                          onTap: disabled
                              ? null
                              : () => setState(() => _selectedRoom = r.name),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                size: 20,
                                color: disabled
                                    ? SpaColors.textMuted
                                    : SpaColors.goldDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.name, style: SpaTypography.cardTitle),
                                    Text(r.typeLabel,
                                        style: SpaTypography.caption),
                                  ],
                                ),
                              ),
                              SpaStatusBadge(
                                label: r.state.label,
                                tone: disabled
                                    ? SpaBadgeTone.error
                                    : SpaBadgeTone.active,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text('2. Chọn KTV đủ chuyên môn',
                      style: SpaTypography.sectionTitle),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTechId,
                    isExpanded: true,
                    items: ktvs
                        .map((k) => DropdownMenuItem(
                              value: k.id,
                              child: Text(
                                '${k.fullName} (${k.skills.take(2).join(', ')})',
                                overflow: TextOverflow.ellipsis,
                                style: SpaTypography.body,
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedTechId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  SpaTextField(
                    label: 'Lý do điều phối',
                    controller: _reasonCtrl,
                    requiredField: true,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    elevated: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Xem trước thay đổi',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        SpaBeforeAfterRow(
                          label: 'Phòng/giường',
                          beforeValue: widget.booking.roomBed,
                          afterValue: _selectedRoom!,
                        ),
                        SpaBeforeAfterRow(
                          label: 'KTV phụ trách',
                          beforeValue: widget.booking.technicianName,
                          afterValue: selectedTech.fullName,
                        ),
                      ],
                    ),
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
                          label: 'Kiểm tra & lưu',
                          onPressed: () =>
                              _confirmSave(context, selectedTech, cleanEnd),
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

  Future<void> _confirmSave(
    BuildContext context,
    AppAccount selectedTech,
    DateTime cleanEnd,
  ) async {
    if (_reasonCtrl.text.trim().length < 4) return;
    final ok = await showSpaConfirmDialog(
      context: context,
      title: 'Xác nhận điều phối?',
      message:
          'Phòng/giường: ${widget.booking.roomBed} → $_selectedRoom\nKTV: ${widget.booking.technicianName} → ${selectedTech.fullName}\nKhoảng sử dụng (đã gồm 15p dọn): ${SpaFormatters.time(widget.booking.startTime)}–${SpaFormatters.time(cleanEnd)}',
      confirmLabel: 'Xác nhận',
    );
    if (!ok || !context.mounted) return;
    SpaAppScope.of(context).reassignBookingDispatch(
      bookingId: widget.booking.id,
      newRoomBed: _selectedRoom!,
      newTechnicianId: selectedTech.id,
      reason: _reasonCtrl.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã điều phối thành công và giải phóng phòng cũ.'),
      ),
    );
    Navigator.of(context)
      ..pop()
      ..pop();
  }
}

/// QL08 (2/3) – Tình trạng phòng / giường theo công thức lưới 30p + 15p dọn (NT47)
class RoomBedStatusScreen extends StatelessWidget {
  const RoomBedStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final rooms = state.scopedRoomBeds;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Tình trạng phòng / giường',
              subtitle:
                  '$branchName · Lúc ${SpaFormatters.time(state.demoNow)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  const SpaNoticeBanner(
                    title: 'Quy tắc mốc 30 phút & 15 phút dọn (QD04/NT47)',
                    message:
                        'Tổng chiếm phòng = thời lượng dịch vụ + 15p dọn. Mốc đặt tiếp theo làm tròn lên bội số 30p ≥ giờ dọn xong (VD: DV 30p đặt 09:30 → dọn xong 10:15 → khóa 10:00, mở từ 10:30).',
                  ),
                  const SizedBox(height: 12),
                  for (final r in rooms)
                    SpaCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child:
                                    Text(r.name, style: SpaTypography.cardTitle),
                              ),
                              SpaStatusBadge(
                                label: r.state.label,
                                tone: switch (r.state) {
                                  RoomBedState.available => SpaBadgeTone.active,
                                  RoomBedState.serving =>
                                    SpaBadgeTone.solidGold,
                                  RoomBedState.cleaning => SpaBadgeTone.warning,
                                  RoomBedState.maintenance =>
                                    SpaBadgeTone.error,
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(r.typeLabel, style: SpaTypography.caption),
                          if (r.currentServiceName != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Lượt: ${r.currentBookingCode} · ${r.currentServiceName}',
                              style: SpaTypography.bodyMedium,
                            ),
                          ],
                          if (r.cleanupEndTime != null &&
                              r.nextAvailable30MinSlot != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Dọn xong: ${SpaFormatters.time(r.cleanupEndTime!)} · Mốc đặt kế tiếp hợp lệ: ${SpaFormatters.time(r.nextAvailable30MinSlot!)}',
                              style: SpaTypography.caption.copyWith(
                                color: SpaColors.goldDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          if (r.note != null) ...[
                            const SizedBox(height: 3),
                            Text(r.note!, style: SpaTypography.micro),
                          ],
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

/// QL08 (3/3) – Lịch phục vụ trong ngày (phucvutrongngay.png)
class DailyServiceScheduleScreen extends StatefulWidget {
  const DailyServiceScheduleScreen({super.key});

  @override
  State<DailyServiceScheduleScreen> createState() =>
      _DailyServiceScheduleScreenState();
}

class _DailyServiceScheduleScreenState
    extends State<DailyServiceScheduleScreen> {
  String _shiftChip = 'Tất cả';
  String _ktvFilter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final bookings = state.scopedBookings.where((b) {
      if (_shiftChip == 'Ca 1' && b.startTime.hour >= 14) return false;
      if (_shiftChip == 'Ca 2' && b.startTime.hour < 13) return false;
      if (_ktvFilter != 'Tất cả' && b.technicianName != _ktvFilter) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final servingCount =
        bookings.where((b) => b.statusLabel == 'Đang phục vụ').length;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch phục vụ trong ngày',
              subtitle: SpaFormatters.date(state.demoNow),
              trailing: IconButton(
                onPressed: () => _openFilterSheet(context, state),
                icon: const Icon(
                  Icons.filter_alt_outlined,
                  color: SpaColors.goldDeep,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(height: 10),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
                SpaFilterChipItem(value: 'Ca 1', label: 'Ca 1'),
                SpaFilterChipItem(value: 'Ca 2', label: 'Ca 2'),
              ],
              selected: _shiftChip,
              onSelected: (v) => setState(() => _shiftChip = v),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${bookings.length} lượt · $servingCount đang phục vụ',
                      style: SpaTypography.cardTitle,
                    ),
                  ),
                  if (_ktvFilter != 'Tất cả')
                    SpaStatusBadge(
                      label: 'KTV: $_ktvFilter',
                      tone: SpaBadgeTone.active,
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: bookings.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final b = bookings[idx];
                  final end =
                      b.startTime.add(Duration(minutes: b.durationMinutes));
                  final cleanEnd = end.add(const Duration(minutes: 15));
                  return SpaCard(
                    onTap: () => showSpaBottomSheet<void>(
                      context: context,
                      title: 'Chi tiết lượt phục vụ · ${b.code}',
                      subtitle: b.serviceName,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Kv('Khách hàng', b.customerName),
                          _Kv(
                            'Thời gian',
                            '${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(end)}',
                          ),
                          _Kv(
                            'Thời gian dọn (15p)',
                            '${SpaFormatters.time(end)}–${SpaFormatters.time(cleanEnd)}',
                          ),
                          _Kv('Phòng/giường', b.roomBed),
                          _Kv('KTV', b.technicianName),
                          _Kv('Trạng thái', b.statusLabel),
                          _Kv('Nguồn', b.sourceLabel),
                          const SizedBox(height: 10),
                          const SpaNoticeBanner(
                            message:
                                'Theo dõi lịch; điều chỉnh nguồn lực tại Lượt cần điều phối khi phát sinh vướng mắc.',
                          ),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(end)} · ${b.serviceName}',
                                style: SpaTypography.cardTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: b.statusLabel,
                              tone: b.needsDispatch
                                  ? SpaBadgeTone.error
                                  : b.statusLabel == 'Đang phục vụ'
                                      ? SpaBadgeTone.solidGold
                                      : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${b.roomBed} · KTV ${b.technicianName} · Khách ${b.customerName}',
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

  void _openFilterSheet(BuildContext context, SpaAppState state) {
    final ktvNames = [
      'Tất cả',
      ...state.staffInCurrentScope
          .where((s) => s.role == UserRole.technician)
          .map((s) => s.fullName),
    ];
    String tempKtv = _ktvFilter;
    showSpaBottomSheet<void>(
      context: context,
      title: 'Lọc lượt phục vụ',
      child: StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kỹ thuật viên', style: SpaTypography.label),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: ktvNames.contains(tempKtv) ? tempKtv : 'Tất cả',
              isExpanded: true,
              items: ktvNames
                  .map((n) => DropdownMenuItem(
                        value: n,
                        child: Text(
                          n,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpaTypography.body,
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setSheet(() => tempKtv = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SpaButton(
                    label: 'Đặt lại',
                    variant: SpaButtonVariant.secondary,
                    compact: true,
                    onPressed: () {
                      setState(() {
                        _ktvFilter = 'Tất cả';
                        _shiftChip = 'Tất cả';
                      });
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SpaButton(
                    label: 'Áp dụng',
                    compact: true,
                    onPressed: () {
                      setState(() => _ktvFilter = tempKtv);
                      Navigator.of(ctx).pop();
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
}

class _Kv extends StatelessWidget {
  const _Kv(this.k, this.v);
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
            width: 132,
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
