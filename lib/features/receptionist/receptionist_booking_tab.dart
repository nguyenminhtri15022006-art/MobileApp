import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_booking_slot_helper.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/manager_ops_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'receptionist_appointments_section.dart';
import 'receptionist_bills_section.dart';

/// LT01–LT08 – Tab Đặt lịch trung tâm của Lễ tân (3 phần: Dịch vụ | Lịch hẹn | Bill)
/// Tham chiếu dichvu.png, lichhen.png, bill.png, phieuchotca.png (hệ vàng–kem)
class ReceptionistBookingTab extends StatefulWidget {
  const ReceptionistBookingTab({super.key});

  @override
  State<ReceptionistBookingTab> createState() => _ReceptionistBookingTabState();
}

class _ReceptionistBookingTabState extends State<ReceptionistBookingTab> {
  int _topTab = 0; // 0: Dịch vụ, 1: Lịch hẹn, 2: Bill
  String _categoryFilter = 'Tất cả';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final unpaidBillCount = state.scopedBills
        .where((b) => !b.isDeleted && !b.isPaid)
        .length;

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header thương hiệu + Lễ tân + chi nhánh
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
                          'Đặt lịch',
                          style:
                              SpaTypography.screenTitle.copyWith(fontSize: 19),
                        ),
                        Text(
                          'Lễ tân · $branchName',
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
                  SpaStatusBadge(
                    label: branchName,
                    tone: SpaBadgeTone.active,
                  ),
                ],
              ),
            ),

            // 3 tab chính: Dịch vụ | Lịch hẹn | Bill
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaSegmentedTabs<int>(
                items: [
                  const SpaFilterChipItem(value: 0, label: 'Dịch vụ'),
                  const SpaFilterChipItem(value: 1, label: 'Lịch hẹn'),
                  SpaFilterChipItem(
                    value: 2,
                    label: 'Bill',
                    count: unpaidBillCount > 0 ? unpaidBillCount : null,
                  ),
                ],
                selected: _topTab,
                onSelected: (v) => setState(() => _topTab = v),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: switch (_topTab) {
                0 => _buildServicesTab(context, state),
                1 => const ReceptionistAppointmentsSection(),
                _ => const ReceptionistBillsSection(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesTab(BuildContext context, SpaAppState state) {
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);
    final services = state.services.where((s) {
      if (_categoryFilter == 'Dịch vụ lẻ' &&
          (s.isCombo || s.sessionsCount > 1)) {
        return false;
      }
      if (_categoryFilter == 'Combo' && !s.isCombo) return false;
      if (_categoryFilter == 'Liệu trình' && s.sessionsCount <= 1) return false;
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch('${s.name} ${s.category} ${s.code}')
          .contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            style: SpaTypography.body,
            decoration: InputDecoration(
              hintText: 'Tìm dịch vụ, combo, liệu trình...',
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
        SpaFilterChips<String>(
          items: const [
            SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
            SpaFilterChipItem(value: 'Dịch vụ lẻ', label: 'Dịch vụ lẻ'),
            SpaFilterChipItem(value: 'Combo', label: 'Combo'),
            SpaFilterChipItem(value: 'Liệu trình', label: 'Liệu trình'),
          ],
          selected: _categoryFilter,
          onSelected: (v) => setState(() => _categoryFilter = v),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: services.isEmpty
              ? const SpaEmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Không tìm thấy dịch vụ phù hợp',
                  description:
                      'Thử tìm không dấu (VD: "goi dau", "combo", "lieu trinh").',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: services.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final s = services[idx];
                    return SpaCard(
                      onTap: () async {
                        final booked = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) =>
                                CounterBookingFormScreen(service: s),
                          ),
                        );
                        if (booked == true && mounted) {
                          setState(() => _topTab = 1);
                        }
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: SpaColors.goldTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: SpaLotusIcon(size: 24, filled: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        s.name,
                                        style: SpaTypography.cardTitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (s.isCombo)
                                      const SpaStatusBadge(
                                        label: 'Combo',
                                        tone: SpaBadgeTone.solidGold,
                                      )
                                    else if (s.sessionsCount > 1)
                                      SpaStatusBadge(
                                        label: '${s.sessionsCount} buổi',
                                        tone: SpaBadgeTone.active,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${s.durationMinutes} phút (+${s.cleanupMinutes}p dọn) · ${SpaFormatters.vnd(s.price)}/người',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.goldDeep,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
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

/// Bước 2 dichvu.png + LT03 – Phiếu đặt lịch tại quầy (lưới mốc 30p + 15p dọn, hỗ trợ Dịch vụ lẻ / Combo / Liệu trình)
class CounterBookingFormScreen extends StatefulWidget {
  const CounterBookingFormScreen({super.key, required this.service});

  final ServiceCatalogItem service;

  @override
  State<CounterBookingFormScreen> createState() =>
      _CounterBookingFormScreenState();
}

class _CounterBookingFormScreenState extends State<CounterBookingFormScreen> {
  final _nameCtrl = TextEditingController(text: 'Nguyễn Thu An');
  final _phoneCtrl = TextEditingController(text: '0988456218');
  final _noteCtrl = TextEditingController();
  int _guestCount = 1;
  DateTime _selectedDate = DateTime(2026, 12, 17);
  String? _preferredRoomId;
  BookingSlotAvailability? _selectedSlot;
  int _courseScheduleSessions = 2; // số buổi đặt trước trong chuỗi liệu trình (cách nhau >= 1 ngày)

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final rooms = state.scopedRoomBeds;
    final dateOptions = List.generate(
      6,
      (i) => DateTime(2026, 12, 17).add(Duration(days: i)),
    );

    final slots = SpaBookingSlotHelper.generateSlots(
      date: _selectedDate,
      now: state.demoNow,
      durationMinutes: widget.service.durationMinutes,
      guestCount: _guestCount,
      roomBeds: rooms,
      existingBookings: state.scopedBookings,
      branchTechnicians: state.branchTechnicians,
      preferredRoomBedId: _preferredRoomId,
    );

    // Nếu chọn phòng cụ thể (VD P.đơn 2 đang dọn đến 10:15), hiển thị rõ lý do khóa mốc 10:00!
    final lockedSample = slots.where((s) => !s.isAvailable && s.unavailableReason != 'Đã qua giờ hiện tại').toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Phiếu đặt lịch',
              subtitle:
                  '${widget.service.durationMinutes} phút (+15p dọn) · ${SpaFormatters.vnd(widget.service.price)}/người',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: SpaColors.goldTint,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Center(
                            child: SpaLotusIcon(size: 22, filled: true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.service.name,
                                style: SpaTypography.cardTitle,
                              ),
                              Text(
                                '${widget.service.durationMinutes} phút · ${SpaFormatters.vnd(widget.service.price)}/người',
                                style: SpaTypography.caption.copyWith(
                                  color: SpaColors.goldDeep,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (widget.service.isCombo) ...[
                    const SizedBox(height: 8),
                    const SpaNoticeBanner(
                      message:
                          'Combo gồm 2 thành phần (Gội đầu dưỡng sinh 45p + Massage cổ vai gáy 45p): 1 dòng giá gói trong bill, theo dõi hoàn thành từng thành phần (QD13).',
                    ),
                  ],

                  if (widget.service.sessionsCount > 1) ...[
                    const SizedBox(height: 8),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chuỗi liệu trình ${widget.service.sessionsCount} buổi (cách nhau ≥ 1 ngày · QD14)',
                            style: SpaTypography.label,
                          ),
                          const SizedBox(height: 6),
                          SpaFilterChips<int>(
                            items: const [
                              SpaFilterChipItem(value: 2, label: 'Đặt 2 buổi'),
                              SpaFilterChipItem(value: 3, label: 'Đặt 3 buổi'),
                            ],
                            selected: _courseScheduleSessions,
                            onSelected: (v) =>
                                setState(() => _courseScheduleSessions = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Khách hàng',
                          controller: _nameCtrl,
                          requiredField: true,
                        ),
                        const SizedBox(height: 10),
                        SpaTextField(
                          label: 'Số điện thoại',
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Số khách',
                                      style: SpaTypography.label),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      _StepBtn(
                                        icon: Icons.remove,
                                        onTap: _guestCount > 1
                                            ? () => setState(() {
                                                  _guestCount--;
                                                  _selectedSlot = null;
                                                })
                                            : null,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        child: Text(
                                          '$_guestCount',
                                          style: SpaTypography.cardTitle,
                                        ),
                                      ),
                                      _StepBtn(
                                        icon: Icons.add,
                                        onTap: _guestCount < 2
                                            ? () => setState(() {
                                                  _guestCount++;
                                                  _preferredRoomId = null;
                                                  _selectedSlot = null;
                                                })
                                            : null,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Ưu tiên phòng/giường',
                                      style: SpaTypography.label),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String?>(
                                    initialValue: _preferredRoomId,
                                    isExpanded: true,
                                    items: [
                                      const DropdownMenuItem<String?>(
                                        value: null,
                                        child: Text(
                                          'Tự động chọn',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: SpaTypography.body,
                                        ),
                                      ),
                                      for (final r in rooms.where(
                                        (r) =>
                                            r.state != RoomBedState.maintenance,
                                      ))
                                        DropdownMenuItem<String?>(
                                          value: r.id,
                                          child: Text(
                                            r.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: SpaTypography.body,
                                          ),
                                        ),
                                    ],
                                    onChanged: _guestCount > 1
                                        ? null
                                        : (v) => setState(() {
                                              _preferredRoomId = v;
                                              _selectedSlot = null;
                                            }),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Ngày phục vụ', style: SpaTypography.label),
                  const SizedBox(height: 6),
                  SpaFilterChips<DateTime>(
                    items: [
                      for (final d in dateOptions)
                        SpaFilterChipItem(
                          value: d,
                          label: SpaFormatters.dateShort(d),
                        ),
                    ],
                    selected: _selectedDate,
                    onSelected: (d) => setState(() {
                      _selectedDate = d;
                      _selectedSlot = null;
                    }),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Khung giờ (lưới 30 phút · đã tính +15 phút dọn phòng)',
                    style: SpaTypography.label,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final slot in slots)
                        ChoiceChip(
                          label: Text(
                            '${SpaFormatters.time(slot.startTime)}–${SpaFormatters.time(slot.serviceEndTime)}',
                            style: SpaTypography.caption.copyWith(
                              color: !slot.isAvailable
                                  ? SpaColors.textMuted
                                  : (_selectedSlot?.startTime == slot.startTime
                                      ? SpaColors.textOnGold
                                      : SpaColors.textPrimary),
                              decoration: !slot.isAvailable
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          selected: _selectedSlot?.startTime == slot.startTime,
                          selectedColor: SpaColors.goldDeep,
                          backgroundColor: slot.isAvailable
                              ? SpaColors.cardSurface
                              : SpaColors.neutralBg,
                          onSelected: !slot.isAvailable
                              ? null
                              : (_) => setState(() => _selectedSlot = slot),
                        ),
                    ],
                  ),
                  if (lockedSample.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.cleaning_services_outlined,
                            size: 16,
                            color: SpaColors.goldDeep,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Mốc ${SpaFormatters.time(lockedSample.first.startTime)} bị khóa: ${lockedSample.first.unavailableReason}.',
                              style: SpaTypography.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_selectedSlot != null) ...[
                    const SizedBox(height: 10),
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      borderColor: SpaColors.goldPrimary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Phòng & kỹ thuật viên (đã tính 15 phút dọn dẹp)',
                            style: SpaTypography.label,
                          ),
                          const SizedBox(height: 6),
                          _CheckResource(
                            '${_selectedSlot!.assignedRoomBed} · Còn trống đến ${SpaFormatters.time(_selectedSlot!.cleanupEndTime)}',
                          ),
                          for (final ktv in _selectedSlot!.assignedTechnicians)
                            _CheckResource('KTV ${ktv.fullName} · Còn trống'),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Ghi chú dịch vụ (tùy chọn)',
                    controller: _noteCtrl,
                    hintText: 'VD: Da đầu nhạy cảm, ưu tiên nước ấm...',
                  ),
                  const SizedBox(height: 16),

                  SpaButton(
                    label: 'Xem lại lịch →',
                    onPressed: _selectedSlot == null
                        ? null
                        : () async {
                            final sessionTimes =
                                widget.service.sessionsCount > 1
                                    ? List.generate(
                                        _courseScheduleSessions,
                                        (i) => _selectedSlot!.startTime.add(
                                          Duration(days: i * 3),
                                        ),
                                      )
                                    : [_selectedSlot!.startTime];
                            final ok = await Navigator.of(context).push<bool>(
                              MaterialPageRoute<bool>(
                                builder: (_) => CounterBookingReviewScreen(
                                  service: widget.service,
                                  customerName: _nameCtrl.text,
                                  customerPhone: _phoneCtrl.text,
                                  guestCount: _guestCount,
                                  sessionStartTimes: sessionTimes,
                                  slot: _selectedSlot!,
                                  serviceNote: _noteCtrl.text,
                                ),
                              ),
                            );
                            if (ok == true && context.mounted) {
                              Navigator.of(context).pop(true);
                            }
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
}

/// Bước 3 dichvu.png – Kiểm tra lịch đặt & Xác nhận tạo lịch tại quầy
class CounterBookingReviewScreen extends StatelessWidget {
  const CounterBookingReviewScreen({
    super.key,
    required this.service,
    required this.customerName,
    required this.customerPhone,
    required this.guestCount,
    required this.sessionStartTimes,
    required this.slot,
    required this.serviceNote,
  });

  final ServiceCatalogItem service;
  final String customerName;
  final String customerPhone;
  final int guestCount;
  final List<DateTime> sessionStartTimes;
  final BookingSlotAvailability slot;
  final String serviceNote;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final total = service.price * guestCount;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Kiểm tra lịch đặt',
              subtitle: 'Vui lòng rà soát thông tin trước khi xác nhận',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ReviewRow('Khách hàng', customerName),
                        _ReviewRow(
                          'Số điện thoại',
                          SpaFormatters.maskPhone(customerPhone),
                        ),
                        _ReviewRow('Số khách', '$guestCount khách'),
                        _ReviewRow('Dịch vụ', service.name),
                        _ReviewRow(
                          'Ngày phục vụ',
                          sessionStartTimes
                              .map(SpaFormatters.date)
                              .join(', '),
                        ),
                        _ReviewRow(
                          'Khung giờ',
                          '${SpaFormatters.time(slot.startTime)}–${SpaFormatters.time(slot.serviceEndTime)} (${service.durationMinutes}p + 15p dọn)',
                        ),
                        _ReviewRow('Bố trí phòng', slot.assignedRoomBed ?? ''),
                        _ReviewRow(
                          'KTV phụ trách',
                          slot.assignedTechnicians
                              .map((k) => k.fullName)
                              .join(', '),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    borderColor: SpaColors.goldPrimary,
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Tạm tính', style: SpaTypography.cardTitle),
                        ),
                        Text(
                          SpaFormatters.vnd(total),
                          style: SpaTypography.kpiValue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const SpaNoticeBanner(
                    message:
                        'Đặt tại quầy · Thanh toán sau phục vụ (giá & thời lượng được chụp tại thời điểm xác nhận).',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Chỉnh sửa',
                          variant: SpaButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaButton(
                          label: 'Xác nhận đặt lịch',
                          icon: Icons.event_available_rounded,
                          onPressed: () {
                            final err = state.createCounterBooking(
                              service: service,
                              customerName: customerName,
                              customerPhone: customerPhone,
                              guestCount: guestCount,
                              sessionStartTimes: sessionStartTimes,
                              roomBed: slot.assignedRoomBed!,
                              technician: slot.assignedTechnicians.first,
                              serviceNote: serviceNote,
                            );
                            if (err != null) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(err)));
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Đã xác nhận đặt lịch thành công · đồng bộ sang Lịch hẹn & KTV.',
                                ),
                              ),
                            );
                            Navigator.of(context).pop(true);
                          },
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
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: onTap == null ? SpaColors.neutralBg : SpaColors.goldTint,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: SpaColors.goldBorder),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? SpaColors.textMuted : SpaColors.goldDeep,
        ),
      ),
    );
  }
}

class _CheckResource extends StatelessWidget {
  const _CheckResource(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 15,
            color: SpaColors.goldDeep,
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: SpaTypography.body)),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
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
