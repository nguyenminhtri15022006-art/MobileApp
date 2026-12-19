import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// KTV01–KTV03 – Tab Lượt phục vụ của Kỹ thuật viên (LuotVu.png & chitietluotphucvu.png)
/// Tuân thủ QD08 / NT20 / NT28:
/// - Chỉ hiển thị lượt được phân công cho KTV hiện tại.
/// - KTV KHÔNG có nút tự bấm hoàn thành; chỉ xem tiến độ & nhắn báo Lễ tân ghi bắt đầu/hoàn thành.
class TechnicianServicesTab extends StatefulWidget {
  const TechnicianServicesTab({super.key});

  @override
  State<TechnicianServicesTab> createState() => _TechnicianServicesTabState();
}

class _TechnicianServicesTabState extends State<TechnicianServicesTab> {
  int _tab = 0; // 0: Hiện tại, 1: Đã hoàn thành, 2: Sắp tới
  bool _showCalendarStrip = true;
  late DateTime _selectedCompletedDate;

  @override
  void initState() {
    super.initState();
    _selectedCompletedDate = DateTime(2026, 12, 17);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final now = state.demoNow;
    final myTurns = state.scopedBookings
        .where((b) => b.statusLabel != 'Đã hủy' && b.statusLabel != 'Không đến')
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final servingNow =
        myTurns.where((b) => b.statusLabel == 'Đang phục vụ').toList();
    final todayNext = myTurns
        .where(
          (b) =>
              _sameDay(b.startTime, now) &&
              (b.statusLabel == 'Sắp đến' ||
                  b.statusLabel == 'Sắp tới' ||
                  b.statusLabel == 'Khách đã đến'),
        )
        .toList();

    final completedOnDay = myTurns
        .where(
          (b) =>
              b.statusLabel == 'Đã hoàn thành' &&
              _sameDay(b.startTime, _selectedCompletedDate),
        )
        .toList();

    final upcomingAll = myTurns
        .where(
          (b) =>
              b.statusLabel == 'Sắp đến' ||
              b.statusLabel == 'Sắp tới' ||
              b.statusLabel == 'Khách đã đến',
        )
        .toList();

    final groupedUpcoming = <String, List<BookingRecord>>{};
    for (final b in upcomingAll) {
      final prefix = _sameDay(b.startTime, now)
          ? 'Hôm nay'
          : SpaFormatters.weekdayVi(b.startTime);
      final key = '$prefix · ${SpaFormatters.dateShort(b.startTime)}';
      groupedUpcoming.putIfAbsent(key, () => []).add(b);
    }

    // Tuần 14/12 – 20/12 cho dải lịch 7 ngày của tab Đã hoàn thành
    final weekStart = DateTime(2026, 12, 14);
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header thương hiệu + avatar KTV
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
                          'Lượt phục vụ',
                          style: SpaTypography.screenTitle.copyWith(fontSize: 19),
                        ),
                        Text(
                          '${user.fullName} · ${user.position}',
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
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: SpaColors.goldTint,
                    child: Text(
                      user.initials,
                      style: SpaTypography.caption.copyWith(
                        color: SpaColors.goldDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3 tab: Hiện tại | Đã hoàn thành | Sắp tới
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Hiện tại',
                    count: servingNow.length + todayNext.length,
                  ),
                  const SpaFilterChipItem(value: 1, label: 'Đã hoàn thành'),
                  SpaFilterChipItem(
                    value: 2,
                    label: 'Sắp tới',
                    count: upcomingAll.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: switch (_tab) {
                0 => _buildCurrentTab(
                    context,
                    now,
                    servingNow,
                    todayNext,
                    myTurns,
                  ),
                1 => _buildCompletedTab(
                    context,
                    now,
                    weekDays,
                    completedOnDay,
                    myTurns,
                  ),
                _ => _buildUpcomingTab(context, groupedUpcoming, myTurns),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab(
    BuildContext context,
    DateTime now,
    List<BookingRecord> servingNow,
    List<BookingRecord> todayNext,
    List<BookingRecord> allTurns,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        SpaCard(
          color: SpaColors.surfaceWarm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: SpaColors.goldDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hôm nay · ${SpaFormatters.date(now)}',
                  style: SpaTypography.bodyMedium,
                ),
              ),
              const SpaStatusBadge(
                label: 'Ca 1',
                tone: SpaBadgeTone.active,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Đang phục vụ
        Text(
          'Đang phục vụ',
          style: SpaTypography.sectionTitle.copyWith(color: SpaColors.goldDeep),
        ),
        const SizedBox(height: 8),
        if (servingNow.isEmpty)
          const SpaCard(
            child: Row(
              children: [
                Icon(Icons.spa_outlined, color: SpaColors.goldDeep, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hiện chưa có lượt đang phục vụ. Chờ Lễ tân ghi bắt đầu khi khách vào phòng.',
                    style: SpaTypography.bodySecondary,
                  ),
                ),
              ],
            ),
          )
        else
          for (final b in servingNow) ...[
            _KtvTurnCard(
              booking: b,
              highlight: true,
              showViewDetailButton: true,
              onTap: () => _openDetail(context, b.id, allTurns),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 17,
              color: SpaColors.goldDeep,
            ),
            const SizedBox(width: 6),
            Text(
              'Tiếp theo trong ca',
              style: SpaTypography.sectionTitle.copyWith(fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (todayNext.isEmpty)
          const SpaCard(
            child: Text(
              'Không còn lượt tiếp theo trong ca hôm nay.',
              style: SpaTypography.bodySecondary,
            ),
          )
        else
          for (final b in todayNext) ...[
            _KtvTurnCard(
              booking: b,
              onTap: () => _openDetail(context, b.id, allTurns),
            ),
            const SizedBox(height: 8),
          ],

        const SizedBox(height: 8),
        const SpaNoticeBanner(
          message:
              'Theo QD08: KTV báo Lễ tân khi làm xong để Lễ tân ghi và xác nhận hoàn thành (KTV không tự bấm hoàn thành trên app).',
        ),
      ],
    );
  }

  Widget _buildCompletedTab(
    BuildContext context,
    DateTime now,
    List<DateTime> weekDays,
    List<BookingRecord> completedOnDay,
    List<BookingRecord> allTurns,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        SpaCard(
          onTap: () =>
              setState(() => _showCalendarStrip = !_showCalendarStrip),
          color: SpaColors.surfaceWarm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: SpaColors.goldDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_sameDay(_selectedCompletedDate, now) ? 'Hôm nay' : SpaFormatters.weekdayVi(_selectedCompletedDate)} · ${SpaFormatters.date(_selectedCompletedDate)}',
                  style: SpaTypography.bodyMedium,
                ),
              ),
              Icon(
                _showCalendarStrip
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: SpaColors.goldDeep,
              ),
            ],
          ),
        ),
        if (_showCalendarStrip) ...[
          const SizedBox(height: 8),
          SpaCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              children: [
                Text(
                  'Tháng 12/2026',
                  style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final d in weekDays)
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCompletedDate = d),
                          child: Column(
                            children: [
                              Text(
                                SpaFormatters.weekdayShortVi(d),
                                style: SpaTypography.micro,
                              ),
                              const SizedBox(height: 5),
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _sameDay(d, _selectedCompletedDate)
                                      ? SpaColors.goldDeep
                                      : (_sameDay(d, now)
                                          ? SpaColors.goldTint
                                          : Colors.transparent),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${d.day}',
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: _sameDay(d, _selectedCompletedDate)
                                        ? SpaColors.textOnGold
                                        : SpaColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          '${_sameDay(_selectedCompletedDate, now) ? 'Hôm nay' : SpaFormatters.weekdayVi(_selectedCompletedDate)} · ${SpaFormatters.date(_selectedCompletedDate)} (${completedOnDay.length} lượt)',
          style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
        ),
        const SizedBox(height: 8),
        if (completedOnDay.isEmpty)
          const SpaEmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: 'Chưa có lượt hoàn thành trong ngày này',
            description:
                'Các lượt được Lễ tân xác nhận hoàn thành sẽ tự động hiển thị tại đây.',
          )
        else
          for (final b in completedOnDay) ...[
            _KtvTurnCard(
              booking: b,
              onTap: () => _openDetail(context, b.id, allTurns),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Widget _buildUpcomingTab(
    BuildContext context,
    Map<String, List<BookingRecord>> grouped,
    List<BookingRecord> allTurns,
  ) {
    if (grouped.isEmpty) {
      return const SpaEmptyState(
        icon: Icons.event_available_outlined,
        title: 'Không có lượt sắp tới',
        description: 'Khi có lịch phân công mới, hệ thống sẽ cập nhật ngay.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: SpaColors.goldDeep,
                ),
                const SizedBox(width: 6),
                Text(
                  entry.key,
                  style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
                ),
              ],
            ),
          ),
          for (final b in entry.value) ...[
            _KtvTurnCard(
              booking: b,
              onTap: () => _openDetail(context, b.id, allTurns),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 4),
        const SpaNoticeBanner(
          message: 'Chỉ hiển thị các lượt được phân công cho bạn.',
        ),
      ],
    );
  }

  void _openDetail(
    BuildContext context,
    String bookingId,
    List<BookingRecord> allTurns,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TechnicianTurnDetailScreen(bookingId: bookingId),
      ),
    );
  }
}

class _KtvTurnCard extends StatelessWidget {
  const _KtvTurnCard({
    required this.booking,
    required this.onTap,
    this.highlight = false,
    this.showViewDetailButton = false,
  });

  final BookingRecord booking;
  final VoidCallback onTap;
  final bool highlight;
  final bool showViewDetailButton;

  @override
  Widget build(BuildContext context) {
    final tone = switch (booking.statusLabel) {
      'Đang phục vụ' => SpaBadgeTone.solidGold,
      'Đã hoàn thành' => SpaBadgeTone.active,
      _ => SpaBadgeTone.warning,
    };

    return SpaCard(
      onTap: onTap,
      color: highlight ? SpaColors.surfaceWarm : SpaColors.cardSurface,
      borderColor: highlight ? SpaColors.goldPrimary : SpaColors.goldBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: SpaColors.goldTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: SpaColors.goldDeep,
                  size: 21,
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
                            booking.serviceName,
                            style: SpaTypography.cardTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SpaStatusBadge(
                          label: booking.statusLabel,
                          tone: tone,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Khách: ${booking.customerName} · ${booking.code}',
                      style: SpaTypography.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${SpaFormatters.time(booking.startTime)}–${SpaFormatters.time(booking.expectedEndTime)} (${booking.durationMinutes}p) · ${booking.roomBed}',
                      style: SpaTypography.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showViewDetailButton) ...[
            const SizedBox(height: 10),
            SpaButton(
              label: 'Xem chi tiết',
              icon: Icons.chevron_right_rounded,
              variant: SpaButtonVariant.secondary,
              compact: true,
              onPressed: onTap,
            ),
          ],
        ],
      ),
    );
  }
}

/// KTV02–KTV03 – Chi tiết lượt phục vụ (3 trạng thái: Sắp tới / Đang phục vụ / Đã hoàn thành)
/// Theo chitietluotphucvu.png & QD08: tuyệt đối KHÔNG có nút KTV tự bấm hoàn thành!
class TechnicianTurnDetailScreen extends StatelessWidget {
  const TechnicianTurnDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final booking = state.scopedBookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => state.scopedBookings.first,
    );

    final isServing = booking.statusLabel == 'Đang phục vụ';
    final isDone = booking.statusLabel == 'Đã hoàn thành';
    final tone = isDone
        ? SpaBadgeTone.solidGold
        : (isServing ? SpaBadgeTone.active : SpaBadgeTone.neutral);

    // Tìm lượt tiếp theo trong ca
    final nextTurns = state.scopedBookings
        .where(
          (b) =>
              b.id != booking.id &&
              b.startTime.isAfter(booking.startTime) &&
              b.statusLabel != 'Đã hủy',
        )
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final nextTurn = nextTurns.isNotEmpty ? nextTurns.first : null;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết lượt phục vụ',
              subtitle: 'Mã lượt: ${booking.code}',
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: SpaColors.goldTint,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.spa_outlined,
                                color: SpaColors.goldDeep,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.serviceName,
                                    style: SpaTypography.cardTitle,
                                  ),
                                  Text(
                                    'Mã lượt: ${booking.code}${booking.courseSessionIndex != null ? ' · Buổi ${booking.courseSessionIndex}/${booking.courseTotalSessions}' : ''}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            SpaStatusBadge(
                              label: booking.statusLabel,
                              tone: tone,
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _InfoRow(
                          Icons.calendar_today_outlined,
                          'Ngày phục vụ',
                          SpaFormatters.date(booking.startTime),
                        ),
                        _InfoRow(
                          Icons.schedule_rounded,
                          'Thời gian dự kiến',
                          '${SpaFormatters.time(booking.startTime)}–${SpaFormatters.time(booking.expectedEndTime)} (${booking.durationMinutes} phút)',
                        ),
                        if (isServing || isDone)
                          _InfoRow(
                            Icons.play_circle_outline_rounded,
                            'Bắt đầu thực tế',
                            booking.actualStartTime != null
                                ? '${SpaFormatters.time(booking.actualStartTime!)} (${booking.confirmedByReceptionist ?? 'Lễ tân'})'
                                : 'Đang cập nhật',
                          ),
                        if (isServing)
                          const _InfoRow(
                            Icons.stop_circle_outlined,
                            'Kết thúc thực tế',
                            '— (Chờ Lễ tân xác nhận)',
                          ),
                        if (isDone && booking.actualEndTime != null)
                          _InfoRow(
                            Icons.verified_outlined,
                            'Hoàn thành thực tế',
                            '${SpaFormatters.time(booking.actualEndTime!)} · ${booking.confirmedByReceptionist ?? 'Lễ tân'}',
                          ),
                        _InfoRow(
                          Icons.person_outline_rounded,
                          'Khách hàng',
                          '${booking.customerName} (${booking.guestCount} khách)',
                        ),
                        _InfoRow(
                          Icons.meeting_room_outlined,
                          'Phòng / giường',
                          booking.roomBed,
                        ),
                        _InfoRow(
                          Icons.badge_outlined,
                          'KTV thực hiện',
                          booking.technicianName,
                        ),
                        if (booking.serviceNote != null)
                          _InfoRow(
                            Icons.sticky_note_2_outlined,
                            'Ghi chú dịch vụ',
                            booking.serviceNote!,
                          ),
                      ],
                    ),
                  ),

                  // Nếu là Combo: KTV xem tiến độ từng dịch vụ thành phần (chỉ đọc — Lễ tân xác nhận!)
                  if (booking.comboComponents.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thành phần Combo (Lễ tân xác nhận)',
                            style: SpaTypography.cardTitle,
                          ),
                          const SizedBox(height: 8),
                          for (final c in booking.comboComponents)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    c.isCompleted
                                        ? Icons.check_circle_rounded
                                        : (c.isStarted
                                            ? Icons.timelapse_rounded
                                            : Icons.radio_button_unchecked),
                                    size: 18,
                                    color: c.isCompleted
                                        ? SpaColors.goldDeep
                                        : SpaColors.warning,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      c.name,
                                      style: SpaTypography.bodyMedium,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: c.isCompleted
                                        ? 'Xong ${c.completedAtLabel ?? ''}'
                                        : (c.isStarted
                                            ? 'Đang làm'
                                            : 'Chưa làm'),
                                    tone: c.isCompleted
                                        ? SpaBadgeTone.active
                                        : SpaBadgeTone.neutral,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Trạng thái & hành động theo QD08 (KHÔNG có nút tự hoàn thành!)
                  if (!isDone) ...[
                    SpaNoticeBanner(
                      message: isServing
                          ? 'KTV báo Lễ tân khi làm xong; Lễ tân ghi và xác nhận hoàn thành.'
                          : 'Chờ Lễ tân xác nhận khách đến và ghi bắt đầu phục vụ.',
                    ),
                    const SizedBox(height: 12),
                    SpaButton(
                      label: isServing
                          ? 'Nhắn Lễ tân (Báo tiến độ / đã làm xong)'
                          : 'Liên hệ Lễ tân',
                      icon: Icons.chat_outlined,
                      variant: SpaButtonVariant.secondary,
                      onPressed: () {
                        final rec = state.branchReceptionist;
                        if (rec != null) {
                          final conv = state.openDirectChat(rec);
                          state.sendMessage(
                            conv.id,
                            isServing
                                ? 'Chị ơi, em đã làm xong lượt ${booking.code} (${booking.serviceName} - ${booking.customerName}), nhờ Lễ tân ghi hoàn thành giúp em nhé.'
                                : 'Chị ơi, em hỏi thông tin chuẩn bị cho lượt ${booking.code} (${booking.customerName} lúc ${SpaFormatters.time(booking.startTime)}).',
                          );
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Đã gửi tin nhắn báo Lễ tân trong mục Tin nhắn.',
                            ),
                          ),
                        );
                      },
                    ),
                    if (nextTurn != null) ...[
                      const SizedBox(height: 12),
                      SpaCard(
                        color: SpaColors.surfaceWarm,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event_note_outlined,
                              size: 16,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Lượt tiếp theo (dự kiến): ${SpaFormatters.time(nextTurn.startTime)}–${SpaFormatters.time(nextTurn.expectedEndTime)} · ${nextTurn.serviceName}',
                                style: SpaTypography.caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ] else ...[
                    // Lịch sử lượt phục vụ (Bước 3 chitietluotphucvu.png)
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lịch sử lượt phục vụ',
                            style: SpaTypography.cardTitle,
                          ),
                          const SizedBox(height: 8),
                          for (final ev in booking.timelineEvents)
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
                                    child: Text(ev, style: SpaTypography.body),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SpaButton(
                      label: 'Quay lại lượt phục vụ',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: SpaColors.goldDeep),
          const SizedBox(width: 8),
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
