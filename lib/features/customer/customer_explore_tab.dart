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
import '../../models/customer_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// KH01–KH03 – Tab Khám phá & Đặt lịch Online của Khách hàng (hệ vàng–kem)
/// - KH01: Tìm kiếm có dấu/không dấu, lọc Dịch vụ lẻ / Combo / Liệu trình.
/// - KH02: Đặt dịch vụ lẻ + lưới 30p & 15p dọn + giữ chỗ 10 phút + cọc 30% sau giảm (QD09/QD12).
/// - KH03: Đặt Combo (1 giá gói) & Liệu trình nhiều buổi (≥ 2 buổi, cách nhau ≥ 1 ngày — QD13/QD14).
class CustomerExploreTab extends StatefulWidget {
  const CustomerExploreTab({super.key, this.onBookedSuccess});

  final VoidCallback? onBookedSuccess;

  @override
  State<CustomerExploreTab> createState() => _CustomerExploreTabState();
}

class _CustomerExploreTabState extends State<CustomerExploreTab> {
  String _category = 'Tất cả';
  String _selectedBranchId = 'cn_q3';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final activeBranches = state.branches.where((b) => b.isActive).toList();
    if (!activeBranches.any((b) => b.id == _selectedBranchId) &&
        activeBranches.isNotEmpty) {
      _selectedBranchId = activeBranches.first.id;
    }

    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);
    final activeServices = state.ownerServiceMetas
        .where((m) => m.isActive)
        .map((m) => m.service)
        .where((s) {
      if (_category == 'Dịch vụ lẻ' && (s.isCombo || s.sessionsCount > 1)) {
        return false;
      }
      if (_category == 'Combo' && !s.isCombo) return false;
      if (_category == 'Liệu trình' && s.sessionsCount <= 1) return false;
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch('${s.name} ${s.category} ${s.code}')
          .contains(q);
    }).toList();

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Header thương hiệu + chào khách hàng
            Row(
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
                        'Khám phá dịch vụ',
                        style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                      ),
                      Text(
                        'Xin chào, ${user.fullName}',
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
                const SpaStatusBadge(
                  label: 'VIP · -10%',
                  tone: SpaBadgeTone.solidGold,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Banner chính sách đặt online minh bạch (QD07/QD09)
            SpaCard(
              color: SpaColors.surfaceWarm,
              borderColor: SpaColors.goldPrimary,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: SpaColors.goldButtonGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: SpaColors.textOnGold,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Đặt online giữ chỗ 10 phút · Cọc 30%',
                          style: SpaTypography.cardTitle,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Hủy trước ≥ 2 giờ hoàn 80% cọc · Lưới khung giờ 30 phút (đã tính +15 phút dọn phòng chuẩn Spa).',
                          style: SpaTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Chọn chi nhánh đang mở bán
            DropdownButtonFormField<String>(
              initialValue: _selectedBranchId,
              isExpanded: true,
              items: [
                for (final b in activeBranches)
                  DropdownMenuItem(
                    value: b.id,
                    child: Text(
                      '${b.name} (${b.openHours})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpaTypography.body,
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedBranchId = v);
              },
            ),
            const SizedBox(height: 8),

            // Ô tìm kiếm tiếng Việt không dấu/có dấu (KH01)
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: SpaTypography.body,
              decoration: InputDecoration(
                hintText: 'Tìm dịch vụ (có dấu hoặc không dấu)...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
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
            const SizedBox(height: 8),

            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
                SpaFilterChipItem(value: 'Dịch vụ lẻ', label: 'Dịch vụ lẻ'),
                SpaFilterChipItem(value: 'Combo', label: 'Combo'),
                SpaFilterChipItem(value: 'Liệu trình', label: 'Liệu trình'),
              ],
              selected: _category,
              onSelected: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 10),

            if (activeServices.isEmpty)
              const SpaEmptyState(
                icon: Icons.spa_outlined,
                title: 'Không tìm thấy dịch vụ phù hợp',
                description:
                    'Thử gõ không dấu như "goi dau", "massage", "combo", "lieu trinh".',
              )
            else
              for (final svc in activeServices) ...[
                _CustomerServiceCard(
                  service: svc,
                  onTap: () async {
                    final booked = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => CustomerBookingFlowScreen(
                          service: svc,
                          initialBranchId: _selectedBranchId,
                        ),
                      ),
                    );
                    if (booked == true) {
                      widget.onBookedSuccess?.call();
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _CustomerServiceCard extends StatelessWidget {
  const _CustomerServiceCard({
    required this.service,
    required this.onTap,
  });

  final ServiceCatalogItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final deposit30 = SpaDepositPolicyHelper.calculateDeposit30(service.price);
    return SpaCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                            service.name,
                            style: SpaTypography.cardTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (service.isCombo)
                          const SpaStatusBadge(
                            label: 'Combo',
                            tone: SpaBadgeTone.solidGold,
                          )
                        else if (service.sessionsCount > 1)
                          SpaStatusBadge(
                            label: '${service.sessionsCount} buổi',
                            tone: SpaBadgeTone.active,
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${service.durationMinutes} phút (+${service.cleanupMinutes}p dọn) · ${service.category}',
                      style: SpaTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SpaFormatters.vnd(service.price),
                      style: SpaTypography.cardTitle.copyWith(
                        color: SpaColors.goldDeep,
                      ),
                    ),
                    Text(
                      'Cọc online 30% từ ${SpaFormatters.vnd(deposit30)}',
                      style: SpaTypography.caption,
                    ),
                  ],
                ),
              ),
              SpaButton(
                label: 'Đặt lịch',
                compact: true,
                expand: false,
                onPressed: onTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// KH02 & KH03 – Chọn ngày, lưới giờ 30p (+15p dọn), Combo / Liệu trình & áp ưu đãi
class CustomerBookingFlowScreen extends StatefulWidget {
  const CustomerBookingFlowScreen({
    super.key,
    required this.service,
    required this.initialBranchId,
  });

  final ServiceCatalogItem service;
  final String initialBranchId;

  @override
  State<CustomerBookingFlowScreen> createState() =>
      _CustomerBookingFlowScreenState();
}

class _CustomerBookingFlowScreenState extends State<CustomerBookingFlowScreen> {
  late String _branchId;
  int _guestCount = 1;
  DateTime _selectedDate = DateTime(2026, 12, 17);
  BookingSlotAvailability? _selectedSlot;
  bool _applyMemberDiscount = true; // -10% Thành viên VIP
  int _courseSessionsToSchedule = 2;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _branchId = widget.initialBranchId;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final activeBranches = state.branches.where((b) => b.isActive).toList();
    final dateOptions = List.generate(
      6,
      (i) => DateTime(2026, 12, 17).add(Duration(days: i)),
    );

    final rooms = state.roomBedsForBranch(_branchId);
    final techs = state.techniciansForBranch(_branchId);
    final bookings = state.bookingsForBranch(_branchId);

    final slots = SpaBookingSlotHelper.generateSlots(
      date: _selectedDate,
      now: state.demoNow,
      durationMinutes: widget.service.durationMinutes,
      guestCount: _guestCount,
      roomBeds: rooms,
      existingBookings: bookings,
      branchTechnicians: techs,
    );

    final gross = widget.service.price * _guestCount;
    final discount = _applyMemberDiscount ? (gross * 0.10).round() : 0;
    final netTotal = gross - discount;
    final deposit30 = SpaDepositPolicyHelper.calculateDeposit30(netTotal);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Đặt lịch online',
              subtitle:
                  '${widget.service.name} (${widget.service.durationMinutes}p + 15p dọn)',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chi nhánh', style: SpaTypography.label),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _branchId,
                          isExpanded: true,
                          items: [
                            for (final b in activeBranches)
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
                            if (v != null) {
                              setState(() {
                                _branchId = v;
                                _selectedSlot = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Số khách (tối đa 2 khách)',
                          style: SpaTypography.label,
                        ),
                        const SizedBox(height: 6),
                        SpaSegmentedTabs<int>(
                          items: const [
                            SpaFilterChipItem(value: 1, label: '1 khách'),
                            SpaFilterChipItem(value: 2, label: '2 khách'),
                          ],
                          selected: _guestCount,
                          onSelected: (v) => setState(() {
                            _guestCount = v;
                            _selectedSlot = null;
                          }),
                        ),
                      ],
                    ),
                  ),

                  if (widget.service.isCombo) ...[
                    const SizedBox(height: 8),
                    const SpaNoticeBanner(
                      message:
                          'Gói Combo gồm: Gội đầu dưỡng sinh (45p) + Massage cổ vai gáy (45p). Tính 1 dòng giá gói, phục vụ liên tục (QD13).',
                    ),
                  ],

                  if (widget.service.sessionsCount > 1) ...[
                    const SizedBox(height: 8),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Đặt chuỗi liệu trình (≥ 2 buổi, cách nhau ≥ 1 ngày · QD14)',
                            style: SpaTypography.label,
                          ),
                          const SizedBox(height: 6),
                          SpaFilterChips<int>(
                            items: const [
                              SpaFilterChipItem(
                                value: 2,
                                label: 'Đặt 2 buổi (cách 3 ngày)',
                              ),
                              SpaFilterChipItem(
                                value: 3,
                                label: 'Đặt 3 buổi (cách 3 ngày)',
                              ),
                            ],
                            selected: _courseSessionsToSchedule,
                            onSelected: (v) =>
                                setState(() => _courseSessionsToSchedule = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  const Text('Chọn ngày phục vụ', style: SpaTypography.label),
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
                    'Chọn khung giờ (mốc 30 phút · đã cộng 15 phút dọn phòng)',
                    style: SpaTypography.label,
                  ),
                  const SizedBox(height: 8),
                  if (rooms.isEmpty || techs.isEmpty)
                    const SpaNoticeBanner(
                      message:
                          'Chi nhánh này hiện chưa có đủ KTV mở ca trong dữ liệu demo. Vui lòng chọn CN Quận 3 để trải nghiệm đầy đủ.',
                    )
                  else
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
                                    : (_selectedSlot?.startTime ==
                                            slot.startTime
                                        ? SpaColors.textOnGold
                                        : SpaColors.textPrimary),
                                decoration: !slot.isAvailable
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            selected:
                                _selectedSlot?.startTime == slot.startTime,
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
                  const SizedBox(height: 12),

                  // Ưu đãi & Tính cọc 30%
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    borderColor: SpaColors.goldPrimary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeThumbColor: SpaColors.goldDeep,
                          title: const Text(
                            'Áp dụng ưu đãi Thành viên VIP (-10%)',
                            style: SpaTypography.bodyMedium,
                          ),
                          value: _applyMemberDiscount,
                          onChanged: (v) =>
                              setState(() => _applyMemberDiscount = v),
                        ),
                        const Divider(height: 12),
                        _KvRow('Giá gốc', SpaFormatters.vnd(gross)),
                        if (discount > 0)
                          _KvRow(
                            'Ưu đãi thành viên (-10%)',
                            '-${SpaFormatters.vnd(discount)}',
                          ),
                        _KvRow(
                          'Tổng sau giảm (chụp giá)',
                          SpaFormatters.vnd(netTotal),
                          bold: true,
                        ),
                        _KvRow(
                          'Tiền cọc bắt buộc (30%)',
                          SpaFormatters.vnd(deposit30),
                          bold: true,
                          highlight: true,
                        ),
                        _KvRow(
                          'Thanh toán tại Spa (70%)',
                          SpaFormatters.vnd(netTotal - deposit30),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SpaTextField(
                    label: 'Ghi chú cho KTV (tùy chọn)',
                    controller: _noteCtrl,
                    hintText: 'VD: Da đầu nhạy cảm, thích lực massage nhẹ...',
                  ),
                  const SizedBox(height: 16),

                  SpaButton(
                    label:
                        'Giữ chỗ 10 phút & cọc ${SpaFormatters.vnd(deposit30)}',
                    icon: Icons.lock_clock_outlined,
                    onPressed: _selectedSlot == null
                        ? null
                        : () async {
                            final sessionTimes =
                                widget.service.sessionsCount > 1
                                    ? List.generate(
                                        _courseSessionsToSchedule,
                                        (i) => _selectedSlot!.startTime.add(
                                          Duration(days: i * 3),
                                        ),
                                      )
                                    : [_selectedSlot!.startTime];
                            final ok = await Navigator.of(context).push<bool>(
                              MaterialPageRoute<bool>(
                                builder: (_) => CustomerDepositPaymentScreen(
                                  branchId: _branchId,
                                  service: widget.service,
                                  guestCount: _guestCount,
                                  sessionStartTimes: sessionTimes,
                                  slot: _selectedSlot!,
                                  netTotalPrice: netTotal,
                                  deposit30: deposit30,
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

/// Màn mô phỏng giữ chỗ 10 phút & thanh toán cọc 30% (QD09 / QD12 / NT02 / NT07)
class CustomerDepositPaymentScreen extends StatefulWidget {
  const CustomerDepositPaymentScreen({
    super.key,
    required this.branchId,
    required this.service,
    required this.guestCount,
    required this.sessionStartTimes,
    required this.slot,
    required this.netTotalPrice,
    required this.deposit30,
    required this.serviceNote,
  });

  final String branchId;
  final ServiceCatalogItem service;
  final int guestCount;
  final List<DateTime> sessionStartTimes;
  final BookingSlotAvailability slot;
  final int netTotalPrice;
  final int deposit30;
  final String serviceNote;

  @override
  State<CustomerDepositPaymentScreen> createState() =>
      _CustomerDepositPaymentScreenState();
}

class _CustomerDepositPaymentScreenState
    extends State<CustomerDepositPaymentScreen> {
  bool _holdExpired = false;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(widget.branchId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Thanh toán cọc 30%',
              subtitle: 'Giữ đủ phòng/giường & KTV trong 10 phút (QD09)',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  SpaCard(
                    color: _holdExpired
                        ? SpaColors.errorBg
                        : SpaColors.surfaceWarm,
                    borderColor: _holdExpired
                        ? SpaColors.error
                        : SpaColors.goldPrimary,
                    child: Row(
                      children: [
                        Icon(
                          _holdExpired
                              ? Icons.timer_off_outlined
                              : Icons.timer_outlined,
                          color: _holdExpired
                              ? SpaColors.error
                              : SpaColors.goldDeep,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _holdExpired
                                    ? 'Hết thời gian giữ chỗ 10 phút'
                                    : 'Đang giữ chỗ: 09:58 còn lại',
                                style: SpaTypography.cardTitle.copyWith(
                                  color: _holdExpired
                                      ? SpaColors.error
                                      : SpaColors.goldDeep,
                                ),
                              ),
                              Text(
                                _holdExpired
                                    ? 'Tài nguyên đã được trả lại lịch chung. Tiền chuyển khoản về muộn chỉ ghi nhận đối soát, không tự hồi sinh lịch hết hạn (NT07).'
                                    : 'Đã khóa tạm ${widget.slot.assignedRoomBed} & KTV ${widget.slot.assignedTechnicians.first.fullName} (gồm +15p dọn).',
                                style: SpaTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _KvRow('Chi nhánh', branchName),
                        _KvRow('Dịch vụ', widget.service.name),
                        _KvRow('Số khách', '${widget.guestCount} khách'),
                        _KvRow(
                          'Lịch phục vụ',
                          widget.sessionStartTimes
                              .map(
                                (t) =>
                                    '${SpaFormatters.dateShort(t)} · ${SpaFormatters.time(t)}',
                              )
                              .join(', '),
                        ),
                        _KvRow('Phòng/giường', widget.slot.assignedRoomBed ?? ''),
                        const Divider(height: 16),
                        _KvRow(
                          'Giá sau giảm (snapshot)',
                          SpaFormatters.vnd(widget.netTotalPrice),
                        ),
                        _KvRow(
                          'Số tiền cọc 30%',
                          SpaFormatters.vnd(widget.deposit30),
                          bold: true,
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (!_holdExpired) ...[
                    SpaButton(
                      label:
                          'Xác nhận thanh toán cọc ${SpaFormatters.vnd(widget.deposit30)}',
                      icon: Icons.check_circle_outline_rounded,
                      onPressed: () {
                        final (created, err) =
                            state.createOnlineBookingWithDeposit(
                          branchId: widget.branchId,
                          service: widget.service,
                          guestCount: widget.guestCount,
                          sessionStartTimes: widget.sessionStartTimes,
                          roomBed: widget.slot.assignedRoomBed!,
                          technician: widget.slot.assignedTechnicians.first,
                          netTotalPrice: widget.netTotalPrice,
                          depositPaid: widget.deposit30,
                          serviceNote: widget.serviceNote,
                        );
                        if (err != null) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đặt lịch thành công (${created.first.code}) · Đã cọc ${SpaFormatters.vnd(widget.deposit30)} và gửi lịch tới Lễ tân & KTV.',
                            ),
                          ),
                        );
                        Navigator.of(context).pop(true);
                      },
                    ),
                    const SizedBox(height: 10),
                    SpaButton(
                      label: 'Mô phỏng hết 10 phút giữ chỗ (NT07)',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () => setState(() => _holdExpired = true),
                    ),
                  ] else ...[
                    SpaButton(
                      label: 'Quay lại chọn khung giờ mới',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(false),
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

class _KvRow extends StatelessWidget {
  const _KvRow(
    this.label,
    this.value, {
    this.bold = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? SpaTypography.bodyMedium : SpaTypography.caption,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: (bold ? SpaTypography.cardTitle : SpaTypography.bodyMedium)
                .copyWith(
              color: highlight ? SpaColors.goldDeep : SpaColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
