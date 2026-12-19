import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_booking_slot_helper.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/customer_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// KH04 – Tab Lịch hẹn của tôi (Đổi lịch giữ cọc, Hủy lịch mốc 2 giờ & Theo dõi hoàn tiền)
class CustomerBookingsTab extends StatefulWidget {
  const CustomerBookingsTab({super.key});

  @override
  State<CustomerBookingsTab> createState() => _CustomerBookingsTabState();
}

class _CustomerBookingsTabState extends State<CustomerBookingsTab> {
  int _tab = 0; // 0: Sắp tới, 1: Đã hoàn thành, 2: Hủy & Hoàn tiền

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final all = state.myCustomerBookings;
    final refunds = state.myCustomerRefunds;

    final upcoming = all
        .where(
          (b) =>
              b.statusLabel != 'Đã hoàn thành' &&
              b.statusLabel != 'Đã hủy' &&
              b.statusLabel != 'Không đến',
        )
        .toList();
    final completed =
        all.where((b) => b.statusLabel == 'Đã hoàn thành').toList();
    final cancelled = all
        .where((b) => b.statusLabel == 'Đã hủy' || b.statusLabel == 'Không đến')
        .toList();

    return SpaWarmWaveBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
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
                          'Lịch hẹn của tôi',
                          style:
                              SpaTypography.screenTitle.copyWith(fontSize: 19),
                        ),
                        Text(
                          'Đổi lịch giữ cọc · Hủy ≥ 2h hoàn 80% · Theo dõi hoàn tiền',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Sắp tới',
                    count: upcoming.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Hoàn thành',
                    count: completed.length,
                  ),
                  SpaFilterChipItem(
                    value: 2,
                    label: 'Hoàn tiền',
                    count: refunds.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: switch (_tab) {
                0 => _buildBookingList(context, state, upcoming),
                1 => _buildBookingList(context, state, completed),
                _ => _buildRefundAndCancelTab(context, state, refunds, cancelled),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList(
    BuildContext context,
    SpaAppState state,
    List<BookingRecord> list,
  ) {
    if (list.isEmpty) {
      return const SpaEmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'Chưa có lịch hẹn trong mục này',
        description:
            'Chuyển sang tab Khám phá để đặt dịch vụ lẻ, Combo hoặc Liệu trình.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final b = list[idx];
        return SpaCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CustomerBookingDetailScreen(bookingId: b.id),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      b.serviceName,
                      style: SpaTypography.cardTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  SpaStatusBadge(
                    label: b.statusLabel,
                    tone: b.statusLabel == 'Đang phục vụ'
                        ? SpaBadgeTone.solidGold
                        : SpaBadgeTone.active,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${b.code} · ${SpaFormatters.date(b.startTime)} · ${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(b.expectedEndTime)}',
                style: SpaTypography.bodyMedium,
              ),
              Text(
                '${state.branchNameById(b.branchId)} · ${b.roomBed} · KTV ${b.technicianName}',
                style: SpaTypography.caption,
              ),
              const Divider(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Giá chụp: ${SpaFormatters.vnd(b.priceSnapshot)} · Đã cọc: ${SpaFormatters.vnd(b.depositPaid)}',
                      style: SpaTypography.caption.copyWith(
                        color: SpaColors.goldDeep,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: SpaColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRefundAndCancelTab(
    BuildContext context,
    SpaAppState state,
    List<CustomerRefundRecord> refunds,
    List<BookingRecord> cancelled,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        const Text('Theo dõi hoàn tiền cọc', style: SpaTypography.sectionTitle),
        const SizedBox(height: 8),
        if (refunds.isEmpty)
          const SpaCard(
            child: Text(
              'Chưa có giao dịch hoàn tiền cọc.',
              style: SpaTypography.caption,
            ),
          )
        else
          for (final r in refunds) ...[
            SpaCard(
              color: SpaColors.surfaceWarm,
              borderColor: SpaColors.goldPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${r.code} · Lịch ${r.bookingCode}',
                          style: SpaTypography.cardTitle,
                        ),
                      ),
                      SpaStatusBadge(
                        label: r.statusLabel,
                        tone: r.statusLabel == 'Đã hoàn tiền'
                            ? SpaBadgeTone.active
                            : SpaBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(r.serviceName, style: SpaTypography.bodyMedium),
                  Text(
                    'Cọc đã đóng: ${SpaFormatters.vnd(r.depositPaid)} → Hoàn ${r.refundPercent}%: ${SpaFormatters.vnd(r.refundAmount)}',
                    style: SpaTypography.bodyMedium.copyWith(
                      color: SpaColors.goldDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(r.policySummary, style: SpaTypography.caption),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 10),
        Text(
          'Lịch đã hủy (${cancelled.length})',
          style: SpaTypography.sectionTitle,
        ),
        const SizedBox(height: 8),
        if (cancelled.isEmpty)
          const SpaCard(
            child: Text(
              'Bạn chưa có lịch hẹn đã hủy.',
              style: SpaTypography.caption,
            ),
          )
        else
          for (final b in cancelled) ...[
            SpaCard(
              borderColor: SpaColors.error.withValues(alpha: 0.4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${b.code} · ${b.serviceName}',
                          style: SpaTypography.cardTitle,
                        ),
                      ),
                      const SpaStatusBadge(
                        label: 'Đã hủy',
                        tone: SpaBadgeTone.error,
                      ),
                    ],
                  ),
                  Text(
                    '${SpaFormatters.dateTime(b.startTime)} · ${state.branchNameById(b.branchId)}',
                    style: SpaTypography.caption,
                  ),
                  if (b.depositPolicyResult != null)
                    Text(
                      b.depositPolicyResult!,
                      style: SpaTypography.caption.copyWith(
                        color: SpaColors.error,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

/// Chi tiết lịch hẹn của Khách hàng: Gửi yêu cầu đổi lịch & Hủy lịch mốc 2 giờ (QD07)
class CustomerBookingDetailScreen extends StatelessWidget {
  const CustomerBookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final booking = state.myCustomerBookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => state.myCustomerBookings.first,
    );
    final canModify = booking.statusLabel == 'Sắp đến' ||
        booking.statusLabel == 'Sắp tới';

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết lịch hẹn',
              subtitle:
                  '${booking.code} · ${state.branchNameById(booking.branchId)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.serviceName,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: booking.statusLabel,
                              tone: booking.statusLabel == 'Đã hủy'
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow('Mã lịch hẹn', booking.code),
                        _KvRow(
                          'Chi nhánh',
                          state.branchNameById(booking.branchId),
                        ),
                        _KvRow(
                          'Thời gian',
                          '${SpaFormatters.date(booking.startTime)} · ${SpaFormatters.time(booking.startTime)}–${SpaFormatters.time(booking.expectedEndTime)}',
                        ),
                        _KvRow('Phòng / giường', booking.roomBed),
                        _KvRow('KTV phụ trách', booking.technicianName),
                        _KvRow('Số khách', '${booking.guestCount} khách'),
                        _KvRow(
                          'Giá chụp (snapshot)',
                          SpaFormatters.vnd(booking.priceSnapshot),
                        ),
                        _KvRow(
                          'Đã cọc online',
                          SpaFormatters.vnd(booking.depositPaid),
                        ),
                        _KvRow(
                          'Còn thanh toán tại Spa',
                          SpaFormatters.vnd(
                            (booking.priceSnapshot - booking.depositPaid)
                                .clamp(0, booking.priceSnapshot),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (canModify) ...[
                    SpaButton(
                      label: 'Gửi yêu cầu đổi lịch (giữ nguyên cọc)',
                      icon: Icons.swap_horiz_rounded,
                      variant: SpaButtonVariant.secondary,
                      onPressed: () =>
                          _openRescheduleSheet(context, state, booking),
                    ),
                    const SizedBox(height: 10),
                    SpaButton(
                      label: 'Hủy lịch hẹn',
                      icon: Icons.cancel_outlined,
                      variant: SpaButtonVariant.danger,
                      onPressed: () =>
                          _openCancelSheet(context, state, booking),
                    ),
                  ] else
                    SpaNoticeBanner(
                      message: booking.depositPolicyResult ??
                          'Lịch hẹn ở trạng thái "${booking.statusLabel}". Liên hệ quầy lễ tân nếu cần hỗ trợ thêm.',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openRescheduleSheet(
    BuildContext context,
    SpaAppState state,
    BookingRecord booking,
  ) {
    var pickedDate = DateTime(2026, 12, 18);
    DateTime? pickedStart;
    final reasonCtrl = TextEditingController(text: 'Bận việc đột xuất giờ cũ');

    showSpaBottomSheet<void>(
      context: context,
      title: 'Yêu cầu đổi lịch ${booking.code}',
      subtitle: 'Gửi Lễ tân kiểm tra & xác nhận · giữ nguyên tiền cọc (QD07)',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final slots = SpaBookingSlotHelper.generateSlots(
            date: pickedDate,
            now: state.demoNow,
            durationMinutes: booking.durationMinutes,
            guestCount: booking.guestCount,
            roomBeds: state.roomBedsForBranch(booking.branchId),
            existingBookings: state.bookingsForBranch(booking.branchId),
            branchTechnicians: state.techniciansForBranch(booking.branchId),
            ignoreBookingId: booking.id,
          ).where((s) => s.isAvailable).take(6).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpaFilterChips<DateTime>(
                items: [
                  for (var i = 1; i <= 4; i++)
                    SpaFilterChipItem(
                      value: DateTime(2026, 12, 17).add(Duration(days: i)),
                      label: SpaFormatters.dateShort(
                        DateTime(2026, 12, 17).add(Duration(days: i)),
                      ),
                    ),
                ],
                selected: pickedDate,
                onSelected: (d) => setSheet(() {
                  pickedDate = d;
                  pickedStart = null;
                }),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in slots)
                    ChoiceChip(
                      label: Text(
                        SpaFormatters.time(s.startTime),
                        style: SpaTypography.caption.copyWith(
                          color: pickedStart == s.startTime
                              ? SpaColors.textOnGold
                              : SpaColors.textPrimary,
                        ),
                      ),
                      selected: pickedStart == s.startTime,
                      selectedColor: SpaColors.goldDeep,
                      onSelected: (_) =>
                          setSheet(() => pickedStart = s.startTime),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Lý do đổi lịch',
                controller: reasonCtrl,
                requiredField: true,
              ),
              const SizedBox(height: 14),
              SpaButton(
                label: 'Gửi yêu cầu đổi lịch',
                onPressed: pickedStart == null
                    ? null
                    : () {
                        final err = state.submitCustomerRescheduleRequest(
                          bookingId: booking.id,
                          requestedStartTime: pickedStart!,
                          reason: reasonCtrl.text,
                        );
                        if (err != null) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Đã gửi yêu cầu đổi lịch tới Lễ tân (giữ nguyên tiền cọc).',
                            ),
                          ),
                        );
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openCancelSheet(
    BuildContext context,
    SpaAppState state,
    BookingRecord booking,
  ) {
    final (pct, refundAmt, policyText) =
        SpaDepositPolicyHelper.calculateCustomerCancelRefund(
      appointmentStart: booking.startTime,
      now: state.demoNow,
      depositPaid: booking.depositPaid,
    );
    final reasonCtrl = TextEditingController(text: 'Thay đổi kế hoạch cá nhân');

    showSpaBottomSheet<void>(
      context: context,
      title: 'Xác nhận hủy lịch ${booking.code}',
      subtitle: 'Tự động tính chính sách hoàn cọc mốc 2 giờ (QD07)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaNoticeBanner(
            title: pct > 0
                ? 'Dự kiến hoàn $pct% cọc: ${SpaFormatters.vnd(refundAmt)}'
                : 'Không hoàn cọc (0đ)',
            message:
                '$policyText ${pct > 0 ? 'Khoản hoàn sẽ chuyển sang trạng thái Đã duyệt hoàn · chờ thực chi (NT31).' : ''}',
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Lý do hủy lịch',
            controller: reasonCtrl,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SpaButton(
                  label: 'Giữ lại lịch',
                  variant: SpaButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SpaButton(
                  label: 'Xác nhận hủy',
                  variant: SpaButtonVariant.danger,
                  onPressed: () {
                    final (refundRec, err) = state.cancelBookingByCustomer(
                      bookingId: booking.id,
                      reason: reasonCtrl.text,
                    );
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ??
                              (refundRec != null
                                  ? 'Đã hủy lịch & tạo yêu cầu hoàn tiền ${refundRec.code} (${SpaFormatters.vnd(refundRec.refundAmount)}).'
                                  : 'Đã hủy lịch hẹn ${booking.code}.'),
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
