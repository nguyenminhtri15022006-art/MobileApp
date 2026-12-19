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
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/reception_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'receptionist_bills_section.dart';

/// LT04, LT05, LT08 – Tab Lịch hẹn của Lễ tân (tham chiếu lichhen.png, hệ vàng–kem)
/// - 3 sub-tab: Sắp tới (gồm Đang phục vụ) | Đã hủy | Yêu cầu đổi lịch
/// - LT04: Xác nhận khách đến (tạo Bill nháp), Trễ 15p nhắc liên hệ, Không đến từ phút 30, Đổi lịch qua ĐT, Hủy lịch (QD07)
/// - LT05: Lễ tân ghi bắt đầu & xác nhận hoàn thành thay KTV (QD08), theo dõi thành phần Combo (QD13)
/// - LT08: Chuyển ngoại lệ lịch vượt quyền lên Quản lý (QL07)
class ReceptionistAppointmentsSection extends StatefulWidget {
  const ReceptionistAppointmentsSection({super.key});

  @override
  State<ReceptionistAppointmentsSection> createState() =>
      _ReceptionistAppointmentsSectionState();
}

class _ReceptionistAppointmentsSectionState
    extends State<ReceptionistAppointmentsSection> {
  int _subTab = 0; // 0: Sắp tới, 1: Đã hủy, 2: Yêu cầu đổi lịch

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final all = state.scopedBookings;

    final activeList = all
        .where(
          (b) => b.statusLabel != 'Đã hủy' && b.statusLabel != 'Không đến',
        )
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final cancelledList = all
        .where(
          (b) => b.statusLabel == 'Đã hủy' || b.statusLabel == 'Không đến',
        )
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    final rescheduleReqs = state.scopedRescheduleRequests;
    final pendingReschedule =
        rescheduleReqs.where((r) => r.status == RequestStatus.pending).length;

    return Column(
      children: [
        SpaFilterChips<int>(
          items: [
            SpaFilterChipItem(
              value: 0,
              label: 'Sắp tới & phục vụ',
              count: activeList.length,
            ),
            SpaFilterChipItem(
              value: 1,
              label: 'Đã hủy',
              count: cancelledList.length,
            ),
            SpaFilterChipItem(
              value: 2,
              label: 'Yêu cầu đổi lịch',
              count: pendingReschedule > 0
                  ? pendingReschedule
                  : rescheduleReqs.length,
            ),
          ],
          selected: _subTab,
          onSelected: (v) => setState(() => _subTab = v),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: switch (_subTab) {
            0 => _buildBookingList(context, activeList, isCancelled: false),
            1 => _buildBookingList(context, cancelledList, isCancelled: true),
            _ => _buildRescheduleList(context, rescheduleReqs),
          },
        ),
      ],
    );
  }

  Widget _buildBookingList(
    BuildContext context,
    List<BookingRecord> list, {
    required bool isCancelled,
  }) {
    if (list.isEmpty) {
      return SpaEmptyState(
        icon: Icons.event_note_outlined,
        title: isCancelled ? 'Chưa có lịch đã hủy' : 'Chưa có lịch hẹn sắp tới',
        description: isCancelled
            ? 'Các lịch hủy hoặc khách không đến sẽ được lưu vết chính sách cọc tại đây.'
            : 'Chuyển sang tab Dịch vụ để tạo lịch hẹn mới cho khách.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final b = list[idx];
        final tone = switch (b.statusLabel) {
          'Đang phục vụ' => SpaBadgeTone.solidGold,
          'Đã hoàn thành' => SpaBadgeTone.active,
          'Cần điều phối' || 'Đã hủy' || 'Không đến' => SpaBadgeTone.error,
          _ => SpaBadgeTone.warning,
        };

        return SpaCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AppointmentDetailScreen(bookingId: b.id),
            ),
          ),
          borderColor: b.needsDispatch || isCancelled
              ? SpaColors.error.withValues(alpha: 0.4)
              : SpaColors.goldBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${b.customerName} · ${b.code}',
                      style: SpaTypography.cardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  SpaStatusBadge(label: b.statusLabel, tone: tone),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${b.serviceName}${b.courseSessionIndex != null ? ' (Buổi ${b.courseSessionIndex}/${b.courseTotalSessions})' : ''}',
                style: SpaTypography.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                '${SpaFormatters.date(b.startTime)} · ${SpaFormatters.time(b.startTime)}–${SpaFormatters.time(b.expectedEndTime)} · ${b.guestCount} khách',
                style: SpaTypography.caption,
              ),
              Text(
                '${b.roomBed} · KTV ${b.technicianName}',
                style: SpaTypography.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isCancelled
                          ? (b.depositPolicyResult ?? b.cancelReason ?? '')
                          : (b.depositPaid > 0
                              ? 'Đã cọc: ${SpaFormatters.vnd(b.depositPaid)} · ${b.sourceLabel}'
                              : b.sourceLabel),
                      style: SpaTypography.caption.copyWith(
                        color: isCancelled
                            ? SpaColors.error
                            : SpaColors.goldDeep,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildRescheduleList(
    BuildContext context,
    List<RescheduleRequestRecord> reqs,
  ) {
    if (reqs.isEmpty) {
      return const SpaEmptyState(
        icon: Icons.swap_horiz_rounded,
        title: 'Chưa có yêu cầu đổi lịch từ ứng dụng',
        description:
            'Khi khách hàng gửi yêu cầu đổi lịch qua app, yêu cầu sẽ hiển thị để Lễ tân kiểm tra nguồn lực và xử lý.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: reqs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final r = reqs[idx];
        final tone = switch (r.status) {
          RequestStatus.pending => SpaBadgeTone.warning,
          RequestStatus.approved => SpaBadgeTone.active,
          RequestStatus.rejected => SpaBadgeTone.error,
        };
        return SpaCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RescheduleRequestDetailScreen(requestId: r.id),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r.customerName} · ${r.bookingCode}',
                      style: SpaTypography.cardTitle,
                    ),
                  ),
                  SpaStatusBadge(
                    label: r.status == RequestStatus.pending
                        ? 'Chờ xử lý'
                        : (r.status == RequestStatus.approved
                            ? 'Đã chấp nhận'
                            : 'Đã từ chối'),
                    tone: tone,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${r.oldSlotLabel} → ${r.requestedSlotLabel}',
                style: SpaTypography.bodyMedium.copyWith(
                  color: SpaColors.goldDeep,
                ),
              ),
              const SizedBox(height: 2),
              Text('Lý do: ${r.reason}', style: SpaTypography.caption),
            ],
          ),
        );
      },
    );
  }
}

/// Chi tiết lịch hẹn của Lễ tân (LT04 + LT05 + LT08 + lichhen.png bước 2–3)
class AppointmentDetailScreen extends StatelessWidget {
  const AppointmentDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final booking = state.scopedBookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => state.scopedBookings.first,
    );

    final isCancelled =
        booking.statusLabel == 'Đã hủy' || booking.statusLabel == 'Không đến';
    final isServing = booking.statusLabel == 'Đang phục vụ';
    final isDone = booking.statusLabel == 'Đã hoàn thành';

    BillRecord? linkedBill;
    for (final b in state.scopedBills) {
      if (b.bookingCode == booking.code && !b.isDeleted) {
        linkedBill = b;
        break;
      }
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết lịch hẹn',
              subtitle: '${booking.code} · ${booking.sourceLabel}',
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
                                booking.customerName,
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label: booking.statusLabel,
                              tone: isCancelled
                                  ? SpaBadgeTone.error
                                  : (isServing
                                      ? SpaBadgeTone.solidGold
                                      : (isDone
                                          ? SpaBadgeTone.active
                                          : SpaBadgeTone.warning)),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow(
                          'Số điện thoại',
                          SpaFormatters.maskPhone(booking.customerPhone),
                        ),
                        _KvRow('Dịch vụ', booking.serviceName),
                        if (booking.courseSessionIndex != null)
                          _KvRow(
                            'Buổi liệu trình',
                            'Buổi ${booking.courseSessionIndex}/${booking.courseTotalSessions}',
                          ),
                        _KvRow('Số khách', '${booking.guestCount} khách'),
                        _KvRow(
                          'Khung giờ',
                          '${SpaFormatters.date(booking.startTime)} · ${SpaFormatters.time(booking.startTime)}–${SpaFormatters.time(booking.expectedEndTime)} (${booking.durationMinutes}p)',
                        ),
                        _KvRow(
                          'Dọn xong (+15p)',
                          '${SpaFormatters.time(booking.cleanupEndTime)} → mở từ ${SpaFormatters.time(SpaBookingSlotHelper.nextGridSlotFrom(booking.cleanupEndTime))}',
                        ),
                        _KvRow('Phòng / giường', booking.roomBed),
                        _KvRow('KTV phụ trách', booking.technicianName),
                        _KvRow(
                          'Giá chụp (snapshot)',
                          SpaFormatters.vnd(booking.priceSnapshot),
                        ),
                        _KvRow(
                          'Tiền cọc',
                          booking.depositPaid > 0
                              ? 'Đã cọc ${SpaFormatters.vnd(booking.depositPaid)} · Còn ${SpaFormatters.vnd((booking.priceSnapshot - booking.depositPaid).clamp(0, booking.priceSnapshot))}'
                              : 'Chưa cọc (đặt tại quầy)',
                        ),
                        if (booking.customerArrivedAt != null)
                          _KvRow(
                            'Giờ khách đến',
                            SpaFormatters.time(booking.customerArrivedAt!),
                          ),
                        if (booking.actualStartTime != null)
                          _KvRow(
                            'Bắt đầu phục vụ',
                            SpaFormatters.time(booking.actualStartTime!),
                          ),
                        if (booking.actualEndTime != null)
                          _KvRow(
                            'Hoàn thành thực tế',
                            '${SpaFormatters.time(booking.actualEndTime!)} (${booking.confirmedByReceptionist ?? 'Lễ tân'})',
                          ),
                      ],
                    ),
                  ),

                  // Nếu là Combo: Lễ tân tick từng dịch vụ thành phần (QD13 / LT05)
                  if (booking.comboComponents.isNotEmpty && !isCancelled) ...[
                    const SizedBox(height: 12),
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Theo dõi thành phần Combo (Lễ tân xác nhận)',
                            style: SpaTypography.cardTitle,
                          ),
                          const SizedBox(height: 6),
                          for (var i = 0;
                              i < booking.comboComponents.length;
                              i++)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              activeColor: SpaColors.goldDeep,
                              value: booking.comboComponents[i].isCompleted,
                              title: Text(
                                booking.comboComponents[i].name,
                                style: SpaTypography.bodyMedium,
                              ),
                              subtitle: Text(
                                booking.comboComponents[i].isCompleted
                                    ? 'Hoàn thành lúc ${booking.comboComponents[i].completedAtLabel ?? ''}'
                                    : 'Chưa hoàn thành',
                                style: SpaTypography.caption,
                              ),
                              onChanged: isDone
                                  ? null
                                  : (_) => state.toggleComboComponentCompleted(
                                        booking.id,
                                        i,
                                      ),
                            ),
                        ],
                      ),
                    ),
                  ],

                  if (isCancelled) ...[
                    const SizedBox(height: 12),
                    SpaCard(
                      color: SpaColors.errorBg,
                      borderColor: SpaColors.error.withValues(alpha: 0.45),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _KvRow(
                            'Lý do hủy',
                            booking.cancelReason ?? 'Không có',
                          ),
                          _KvRow(
                            'Xử lý tiền cọc',
                            booking.depositPolicyResult ?? 'Theo quy định QD07',
                          ),
                          _KvRow(
                            'Người thực hiện',
                            booking.cancelledBy ?? 'Lễ tân',
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),

                    // Nhóm thao tác phục vụ & xác nhận thay KTV (LT04 + LT05 / QD08)
                    if (booking.customerArrivedAt == null && !isDone) ...[
                      SpaButton(
                        label: 'Xác nhận khách đến',
                        icon: Icons.login_rounded,
                        onPressed: () {
                          final bill =
                              state.markBookingCustomerArrived(booking.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Đã ghi khách đến & tạo Bill nháp ${bill?.code ?? ''}.',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (!isServing && !isDone) ...[
                      SpaButton(
                        label: 'Ghi bắt đầu phục vụ (thay KTV)',
                        icon: Icons.play_arrow_rounded,
                        variant: booking.customerArrivedAt != null
                            ? SpaButtonVariant.primary
                            : SpaButtonVariant.secondary,
                        onPressed: () {
                          final err = state.startBookingService(booking.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    'Đã ghi bắt đầu phục vụ cho ${booking.code} · đồng bộ sang KTV ${booking.technicianName}.',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (isServing) ...[
                      SpaButton(
                        label: 'Xác nhận hoàn thành dịch vụ (QD08)',
                        icon: Icons.check_circle_outline_rounded,
                        onPressed: () {
                          state.completeBookingService(booking.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Đã xác nhận hoàn thành ${booking.code} · đồng bộ sang tab Đã hoàn thành của KTV.',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (linkedBill != null) ...[
                      SpaButton(
                        label: 'Mở Bill ${linkedBill.code}',
                        icon: Icons.receipt_long_outlined,
                        variant: SpaButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                BillDetailScreen(billId: linkedBill!.id),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (!isDone) ...[
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: SpaButton(
                              label: 'Đổi lịch qua ĐT',
                              icon: Icons.phone_callback_outlined,
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => RescheduleByPhoneScreen(
                                    booking: booking,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SpaButton(
                              label: 'Chuyển ngoại lệ QL',
                              icon: Icons.escalator_warning_rounded,
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              onPressed: () =>
                                  _openEscalateSheet(context, booking),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SpaButton(
                              label: 'Trễ 15p / Không đến',
                              icon: Icons.schedule_send_outlined,
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              onPressed: () =>
                                  _openLateNoShowSheet(context, booking),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SpaButton(
                              label: 'Hủy lịch',
                              icon: Icons.cancel_outlined,
                              variant: SpaButtonVariant.danger,
                              compact: true,
                              onPressed: () =>
                                  _openCancelSheet(context, booking),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openLateNoShowSheet(BuildContext context, BookingRecord booking) {
    final state = SpaAppScope.of(context);
    var contactedCustomer = false;

    showSpaBottomSheet<void>(
      context: context,
      title: 'Xử lý khách đến trễ (QD06)',
      subtitle:
          'Sau 15 phút: nhắc liên hệ · Từ phút 30 (đã liên hệ): mới được ghi Không đến',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SpaNoticeBanner(
                message:
                    'Hệ thống không tự gán Không đến sau 15 phút. Lễ tân cần gọi xác nhận với khách trước khi đánh dấu Không đến từ phút 30.',
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: SpaColors.goldDeep,
                value: contactedCustomer,
                title: const Text(
                  'Đã gọi điện liên hệ khách sau phút 15 và quá phút 30 khách không đến',
                  style: SpaTypography.bodyMedium,
                ),
                onChanged: (v) =>
                    setSheet(() => contactedCustomer = v ?? false),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SpaButton(
                      label: 'Ghi chú trễ 15p',
                      variant: SpaButtonVariant.secondary,
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã ghi nhận nhắc liên hệ trễ 15p cho ${booking.code}.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpaButton(
                      label: 'Ghi Không đến (30p)',
                      variant: SpaButtonVariant.danger,
                      onPressed: !contactedCustomer
                          ? null
                          : () {
                              state.cancelBooking(
                                bookingId: booking.id,
                                cancelType: 'no_show',
                                reason:
                                    'Khách không đến (No-show từ phút 30 sau khi đã liên hệ)',
                              );
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Đã ghi Không đến (giữ 100% cọc theo QD07).',
                                  ),
                                ),
                              );
                            },
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _openCancelSheet(BuildContext context, BookingRecord booking) {
    final state = SpaAppScope.of(context);
    var cancelBy = 'customer'; // customer | spa
    final reasonCtrl = TextEditingController(text: 'Khách báo hủy qua điện thoại');

    showSpaBottomSheet<void>(
      context: context,
      title: 'Hủy lịch hẹn ${booking.code}',
      subtitle: 'Áp dụng chính sách hoàn/giữ cọc QD07',
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final minsBefore = booking.startTime.difference(state.demoNow).inMinutes;
          final policyHint = booking.depositPaid <= 0
              ? 'Lịch không có cọc.'
              : (cancelBy == 'spa'
                  ? 'Spa hủy: hoàn 100% cọc (${SpaFormatters.vnd(booking.depositPaid)}) hoặc đổi giờ giữ cọc.'
                  : (minsBefore >= 120
                      ? 'Hủy trước ≥ 2 giờ: hoàn 80% cọc (${SpaFormatters.vnd((booking.depositPaid * 0.8).round())}), giữ 20%.'
                      : 'Hủy trước < 2 giờ: giữ 100% cọc (${SpaFormatters.vnd(booking.depositPaid)}).'));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpaSegmentedTabs<String>(
                items: const [
                  SpaFilterChipItem(value: 'customer', label: 'Khách hủy'),
                  SpaFilterChipItem(value: 'spa', label: 'Spa hủy'),
                ],
                selected: cancelBy,
                onSelected: (v) => setSheet(() => cancelBy = v),
              ),
              const SizedBox(height: 10),
              SpaNoticeBanner(message: policyHint),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Lý do hủy',
                controller: reasonCtrl,
                requiredField: true,
              ),
              const SizedBox(height: 14),
              SpaButton(
                label: 'Xác nhận hủy lịch',
                variant: SpaButtonVariant.danger,
                onPressed: () {
                  state.cancelBooking(
                    bookingId: booking.id,
                    cancelType: cancelBy,
                    reason: reasonCtrl.text,
                  );
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openEscalateSheet(BuildContext context, BookingRecord booking) {
    final state = SpaAppScope.of(context);
    final slotCtrl = TextEditingController(text: '17/12 · 14:00–14:45');
    final checkedCtrl = TextEditingController(
      text: 'Đã kiểm tra toàn bộ phòng/giường & KTV đủ chuyên môn trong ca — kín lịch.',
    );
    final reasonCtrl = TextEditingController();

    showSpaBottomSheet<void>(
      context: context,
      title: 'Chuyển ngoại lệ lên Quản lý (LT08)',
      subtitle: 'Gửi sang mục Cần xử lý của Quản lý chi nhánh (QL07)',
      child: Column(
        children: [
          SpaTextField(
            label: 'Khung giờ khách đề xuất',
            controller: slotCtrl,
            requiredField: true,
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Nguồn lực Lễ tân đã kiểm tra',
            controller: checkedCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Lý do chuyển Quản lý',
            controller: reasonCtrl,
            requiredField: true,
            hintText: 'VD: Thiếu KTV hoặc cần Quản lý xếp thêm ca phát sinh...',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Gửi ngoại lệ cho Quản lý',
            onPressed: () {
              final err = state.escalateBookingExceptionToManager(
                bookingId: booking.id,
                exceptionType: 'Thiếu nguồn lực vượt quyền Lễ tân',
                requestedSlotLabel: slotCtrl.text,
                checkedResourcesSummary: checkedCtrl.text,
                reason: reasonCtrl.text,
              );
              if (err != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(err)));
                return;
              }
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Đã chuyển ngoại lệ ${booking.code} sang mục Cần xử lý của Quản lý.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Bước 3 lichhen.png – Đổi lịch qua điện thoại (kiểm tra lưới 30p + 15p dọn, giữ nguyên cọc)
class RescheduleByPhoneScreen extends StatefulWidget {
  const RescheduleByPhoneScreen({super.key, required this.booking});

  final BookingRecord booking;

  @override
  State<RescheduleByPhoneScreen> createState() =>
      _RescheduleByPhoneScreenState();
}

class _RescheduleByPhoneScreenState extends State<RescheduleByPhoneScreen> {
  late DateTime _selectedDate;
  BookingSlotAvailability? _selectedSlot;
  String _reason = 'Khách gọi điện đổi giờ';

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(2026, 12, 18);
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final slots = SpaBookingSlotHelper.generateSlots(
      date: _selectedDate,
      now: state.demoNow,
      durationMinutes: widget.booking.durationMinutes,
      guestCount: widget.booking.guestCount,
      roomBeds: state.scopedRoomBeds,
      existingBookings: state.scopedBookings,
      branchTechnicians: state.branchTechnicians,
      ignoreBookingId: widget.booking.id,
    );
    final dateOptions = List.generate(
      7,
      (i) => DateTime(2026, 12, 17).add(Duration(days: i)),
    );

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Đổi lịch qua điện thoại',
              subtitle:
                  '${widget.booking.customerName} · ${widget.booking.code}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.booking.serviceName} · ${widget.booking.guestCount} khách',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lịch cũ: ${SpaFormatters.date(widget.booking.startTime)} · ${SpaFormatters.time(widget.booking.startTime)}–${SpaFormatters.time(widget.booking.expectedEndTime)}',
                          style: SpaTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Chọn ngày mới (trong 14 ngày)',
                      style: SpaTypography.label),
                  const SizedBox(height: 8),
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
                    'Chọn khung giờ trống (lưới 30p · đã tính +15p dọn)',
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
                            SpaFormatters.time(slot.startTime),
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
                  if (_selectedSlot != null) ...[
                    const SizedBox(height: 10),
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Phòng/Giường: ${_selectedSlot!.assignedRoomBed} (Trống)',
                            style: SpaTypography.bodyMedium,
                          ),
                          Text(
                            'KTV: ${_selectedSlot!.assignedTechnicians.map((k) => k.fullName).join(', ')} · Dọn xong ${SpaFormatters.time(_selectedSlot!.cleanupEndTime)}',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  const Text('Lý do đổi lịch *', style: SpaTypography.label),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _reason,
                    isExpanded: true,
                    items: const [
                      'Khách gọi điện đổi giờ',
                      'Khách bận việc đột xuất',
                      'Điều chỉnh giờ thuận tiện cho khách',
                    ]
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SpaTypography.body,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _reason = v);
                    },
                  ),
                  const SizedBox(height: 16),

                  SpaButton(
                    label: 'Kiểm tra & lưu lịch mới (giữ nguyên cọc)',
                    icon: Icons.event_available_rounded,
                    onPressed: _selectedSlot == null
                        ? null
                        : () {
                            final err = state.rescheduleBookingByPhone(
                              bookingId: widget.booking.id,
                              newStartTime: _selectedSlot!.startTime,
                              newRoomBed: _selectedSlot!.assignedRoomBed!,
                              newTechnician:
                                  _selectedSlot!.assignedTechnicians.first,
                              reason: _reason,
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
                                  'Đã lưu lịch hẹn mới, giữ nguyên tiền cọc.',
                                ),
                              ),
                            );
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

/// Bước 6 lichhen.png – Xử lý yêu cầu đổi lịch từ ứng dụng khách hàng
class RescheduleRequestDetailScreen extends StatelessWidget {
  const RescheduleRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final req = state.scopedRescheduleRequests.firstWhere(
      (r) => r.id == requestId,
      orElse: () => state.scopedRescheduleRequests.first,
    );

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết yêu cầu đổi lịch',
              subtitle: '${req.bookingCode} · Từ ứng dụng khách',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _KvRow('Khách hàng', req.customerName),
                        _KvRow(
                          'Số điện thoại',
                          SpaFormatters.maskPhone(req.customerPhone),
                        ),
                        _KvRow(
                          'Dịch vụ',
                          '${req.serviceName} · ${req.guestCount} khách',
                        ),
                        _KvRow('Lịch cũ', req.oldSlotLabel),
                        _KvRow('Lịch mới đề xuất', req.requestedSlotLabel),
                        _KvRow('Lý do khách gửi', req.reason),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    borderColor: SpaColors.goldPrimary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.resourceCheckOk
                              ? 'Kiểm tra lịch mới: Phù hợp'
                              : 'Kiểm tra lịch mới: Thiếu nguồn lực',
                          style: SpaTypography.cardTitle.copyWith(
                            color: SpaColors.goldDeep,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(req.resourceCheckSummary, style: SpaTypography.caption),
                        const SizedBox(height: 6),
                        const Text(
                          'Tiền cọc: Giữ nguyên (hợp lệ theo chính sách QD07).',
                          style: SpaTypography.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (req.status == RequestStatus.pending)
                    Row(
                      children: [
                        Expanded(
                          child: SpaButton(
                            label: 'Từ chối',
                            variant: SpaButtonVariant.danger,
                            onPressed: () {
                              final ctrl = TextEditingController();
                              showSpaBottomSheet<void>(
                                context: context,
                                title: 'Từ chối yêu cầu đổi lịch',
                                child: Column(
                                  children: [
                                    SpaTextField(
                                      label: 'Lý do từ chối',
                                      controller: ctrl,
                                      requiredField: true,
                                    ),
                                    const SizedBox(height: 12),
                                    SpaButton(
                                      label: 'Xác nhận từ chối',
                                      variant: SpaButtonVariant.danger,
                                      onPressed: () {
                                        final err =
                                            state.decideRescheduleRequest(
                                          requestId: req.id,
                                          approve: false,
                                          rejectReason: ctrl.text,
                                        );
                                        if (err != null) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(content: Text(err)),
                                          );
                                          return;
                                        }
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpaButton(
                            label: 'Chấp nhận đổi lịch',
                            onPressed: () {
                              state.decideRescheduleRequest(
                                requestId: req.id,
                                approve: true,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Đã chấp nhận đổi lịch, giữ nguyên tiền cọc.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  else
                    SpaNoticeBanner(
                      message:
                          'Trạng thái: ${req.status.label} · ${req.decisionReason ?? ''}',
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
            width: 124,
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
