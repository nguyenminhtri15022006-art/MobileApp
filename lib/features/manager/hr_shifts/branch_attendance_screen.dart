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
import '../../../core/widgets/spa_kpi_card.dart';
import '../../../core/widgets/spa_mobile_shell.dart';
import '../../../core/widgets/spa_status_badge.dart';
import '../../../core/widgets/spa_text_field.dart';
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL04 & QL05 – Bảng công toàn spa (realtime ca đang chạy & ngày cũ) + Sửa công có lý do
/// Tham chiếu 7 ảnh: congtoanca.png, congtoanca2.png, chitiet1cong.png,
/// suacong.png, dasuacong.png, daxacnhan.png, yecau.png (chuyển sang vàng–kem)
class BranchAttendanceScreen extends StatefulWidget {
  const BranchAttendanceScreen({super.key});

  @override
  State<BranchAttendanceScreen> createState() => _BranchAttendanceScreenState();
}

class _BranchAttendanceScreenState extends State<BranchAttendanceScreen> {
  // Mặc định hôm nay 17/12/2026 (10:00 realtime), có thể bấm < sang 16/12, 15/12, 14/12
  DateTime _selectedDate = DateTime(2026, 12, 17);
  String _deptFilter = 'Tất cả bộ phận';
  String _shiftFilter = 'Tất cả ca';
  String _statusPill = 'all'; // all | ok | attention
  bool _showSearch = false;
  String _search = '';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final now = state.demoNow;
    final isToday = _sameDay(_selectedDate, now);

    final dayRecords = state.branchAttendanceRecords.where((a) {
      if (!_sameDay(a.date, _selectedDate)) return false;
      if (_shiftFilter == 'Ca 1' && a.shiftType != ShiftType.ca1) return false;
      if (_shiftFilter == 'Ca 2' && a.shiftType != ShiftType.ca2) return false;
      if (_shiftFilter == 'Ca phát sinh' && a.shiftType != ShiftType.extra) {
        return false;
      }
      if (_deptFilter != 'Tất cả bộ phận') {
        final staff = state.staffInCurrentScope
            .where((u) => u.id == a.staffId)
            .firstOrNull;
        if (staff == null || staff.department != _deptFilter) return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        if (!SpaFormatters.normalizeSearch(a.staffName).contains(q)) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));

    int okCount;
    int attentionCount;
    if (isToday) {
      okCount = dayRecords.where((r) => r.checkIn != null).length;
      attentionCount = dayRecords
          .where((r) => r.checkIn == null && !now.isBefore(r.scheduledStart))
          .length;
    } else {
      okCount = dayRecords
          .where((r) =>
              r.checkIn != null &&
              r.checkOut != null &&
              r.lateMinutes == 0 &&
              r.earlyLeaveMinutes == 0)
          .length;
      attentionCount = dayRecords
          .where((r) =>
              r.isMissingCheckOutAt(now) ||
              r.lateMinutes > 0 ||
              r.earlyLeaveMinutes > 0 ||
              r.checkIn == null)
          .length;
    }

    final filtered = dayRecords.where((r) {
      if (_statusPill == 'ok') {
        return isToday
            ? r.checkIn != null
            : (r.checkIn != null &&
                r.checkOut != null &&
                r.lateMinutes == 0 &&
                r.earlyLeaveMinutes == 0);
      }
      if (_statusPill == 'attention') {
        return isToday
            ? (r.checkIn == null && !now.isBefore(r.scheduledStart))
            : (r.isMissingCheckOutAt(now) ||
                r.lateMinutes > 0 ||
                r.earlyLeaveMinutes > 0 ||
                r.checkIn == null);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Bảng công toàn spa',
              subtitle: 'Điều hành > Nhân sự & ca làm · $branchName',
              trailing: IconButton(
                onPressed: () => setState(() => _showSearch = !_showSearch),
                icon: Icon(
                  _showSearch ? Icons.close_rounded : Icons.search_rounded,
                  size: 20,
                  color: SpaColors.goldDeep,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
            // Thanh chọn ngày + badge realtime (congtoanca.png & congtoanca2.png)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                children: [
                  SpaCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    color: SpaColors.surfaceWarm,
                    elevated: false,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() {
                            _selectedDate =
                                _selectedDate.subtract(const Duration(days: 1));
                            _statusPill = 'all';
                          }),
                          icon: const Icon(Icons.chevron_left_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '${isToday ? 'Hôm nay · ' : ''}${SpaFormatters.weekdayVi(_selectedDate)}, ${SpaFormatters.date(_selectedDate)}',
                                textAlign: TextAlign.center,
                                style: SpaTypography.cardTitle,
                              ),
                              if (isToday) ...[
                                const SizedBox(height: 3),
                                SpaStatusBadge(
                                  label:
                                      '${SpaFormatters.time(now)} · Đang diễn ra',
                                  tone: SpaBadgeTone.active,
                                  showDot: true,
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _selectedDate.isBefore(DateTime(2026, 12, 19))
                              ? () => setState(() {
                                    _selectedDate = _selectedDate
                                        .add(const Duration(days: 1));
                                    _statusPill = 'all';
                                  })
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  if (_showSearch) ...[
                    const SizedBox(height: 8),
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: SpaTypography.body,
                      decoration: const InputDecoration(
                        hintText: 'Tìm tên nhân viên...',
                        prefixIcon: Icon(Icons.search_rounded, size: 18),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Dropdown bộ phận & ca
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _deptFilter,
                          isExpanded: true,
                          items: const [
                            'Tất cả bộ phận',
                            'Kỹ thuật viên',
                            'Lễ tân',
                            'Điều hành',
                          ]
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(
                                    d,
                                    overflow: TextOverflow.ellipsis,
                                    style: SpaTypography.caption.copyWith(
                                      color: SpaColors.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _deptFilter = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _shiftFilter,
                          isExpanded: true,
                          items: const [
                            'Tất cả ca',
                            'Ca 1',
                            'Ca 2',
                            'Ca phát sinh',
                          ]
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s,
                                    overflow: TextOverflow.ellipsis,
                                    style: SpaTypography.caption.copyWith(
                                      color: SpaColors.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _shiftFilter = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 3 thẻ KPI
                  Row(
                    children: [
                      SpaKpiCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'Ca đã xếp',
                        value: '${dayRecords.length}',
                      ),
                      const SizedBox(width: 8),
                      SpaKpiCard(
                        icon: Icons.check_circle_outline_rounded,
                        label: isToday ? 'Đã vào ca' : 'Đủ công',
                        value: '$okCount',
                      ),
                      const SizedBox(width: 8),
                      SpaKpiCard(
                        icon: Icons.warning_amber_rounded,
                        label: isToday ? 'Chưa chấm' : 'Cần kiểm tra',
                        value: '$attentionCount',
                        valueColor: attentionCount > 0
                            ? SpaColors.error
                            : SpaColors.goldDeep,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 3 filter pills
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                  value: 'all',
                  label: 'Tất cả',
                  count: dayRecords.length,
                ),
                SpaFilterChipItem(
                  value: 'ok',
                  label: isToday ? 'Đã vào' : 'Đủ công',
                  count: okCount,
                ),
                SpaFilterChipItem(
                  value: 'attention',
                  label: isToday ? 'Chưa chấm công' : 'Cần kiểm tra',
                  count: attentionCount,
                ),
              ],
              selected: _statusPill,
              onSelected: (v) => setState(() => _statusPill = v),
            ),
            const SizedBox(height: 8),

            // Header bảng 4 cột (congtoanca.png)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text('Nhân viên / Ca', style: SpaTypography.micro),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text('Chấm công thực tế', style: SpaTypography.micro),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Trạng thái',
                      textAlign: TextAlign.right,
                      style: SpaTypography.micro,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.fact_check_outlined,
                      title: 'Không có bản công phù hợp',
                      description:
                          'Chuyển sang ngày 16/12 hoặc 17/12 để xem dữ liệu công chi nhánh CN Quận 3.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filtered.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        if (idx == filtered.length) {
                          return const SpaNoticeBanner(
                            message:
                                'Nhấn vào từng ca để xem chi tiết, bổ sung giờ vào (ca đang chạy) hoặc sửa công có lý do (ngày cũ). Ca chưa kết thúc không báo Thiếu giờ ra (QD02/NT19).',
                          );
                        }
                        final rec = filtered[idx];
                        final status = rec.statusAt(now);
                        final tone = _statusTone(rec, now);
                        final actualText =
                            '${rec.checkIn != null ? SpaFormatters.time(rec.checkIn!) : '--'} → ${rec.checkOut != null ? SpaFormatters.time(rec.checkOut!) : '--'}';

                        return SpaCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ManagerAttendanceDetailScreen(
                                attendanceId: rec.id,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rec.staffName,
                                      style: SpaTypography.cardTitle,
                                    ),
                                    Text(
                                      '${rec.shiftType.label} · ${SpaFormatters.time(rec.scheduledStart)}–${SpaFormatters.time(rec.scheduledEnd)}',
                                      style: SpaTypography.micro,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      actualText,
                                      style: SpaTypography.bodyMedium.copyWith(
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    if (rec.editLogs.isNotEmpty)
                                      Text(
                                        'QL đã sửa',
                                        style: SpaTypography.micro.copyWith(
                                          color: SpaColors.goldDeep,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: SpaStatusBadge(
                                        label: _shortStatus(status),
                                        tone: tone,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 17,
                                      color: SpaColors.textSecondary,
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
          ],
        ),
      ),
    );
  }

  String _shortStatus(String status) {
    if (status == 'Thiếu giờ ra · Cần kiểm tra') return 'Thiếu giờ ra';
    if (status == 'Chưa ghi nhận vào ca') return 'Chưa vào ca';
    return status;
  }

  SpaBadgeTone _statusTone(AttendanceRecord rec, DateTime now) {
    if (rec.isMissingCheckOutAt(now)) return SpaBadgeTone.error;
    if (!now.isBefore(rec.scheduledStart) && rec.checkIn == null) {
      return SpaBadgeTone.error;
    }
    if (rec.lateMinutes > 0 || rec.earlyLeaveMinutes > 0) {
      return SpaBadgeTone.warning;
    }
    if (rec.isInProgressAt(now)) return SpaBadgeTone.active;
    if (now.isBefore(rec.scheduledStart)) return SpaBadgeTone.neutral;
    return SpaBadgeTone.solidGold;
  }
}

/// QL05 – Chi tiết công & 4 trạng thái (chitiet1cong, suacong, dasuacong, daxacnhan, congtoanca2, yecau)
class ManagerAttendanceDetailScreen extends StatefulWidget {
  const ManagerAttendanceDetailScreen({super.key, required this.attendanceId});

  final String attendanceId;

  @override
  State<ManagerAttendanceDetailScreen> createState() =>
      _ManagerAttendanceDetailScreenState();
}

class _ManagerAttendanceDetailScreenState
    extends State<ManagerAttendanceDetailScreen> {
  // Bản nháp chờ bấm "Xác nhận" (theo đúng luồng suacong.png -> dasuacong.png -> daxacnhan.png)
  DateTime? _pendingIn;
  DateTime? _pendingOut;
  String? _pendingReason;
  bool _justConfirmed = false;

  bool get _hasPendingEdit =>
      (_pendingIn != null || _pendingOut != null) && _pendingReason != null;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final rec = state.branchAttendanceRecords
        .firstWhere((a) => a.id == widget.attendanceId);
    final now = state.demoNow;
    final isRunning =
        !now.isBefore(rec.scheduledStart) && !now.isAfter(rec.scheduledEnd);
    final isFuture = now.isBefore(rec.scheduledStart);
    final missingInRunning = isRunning && rec.checkIn == null;
    final missingOutPast = rec.isMissingCheckOutAt(now);

    final previewIn = _pendingIn ?? rec.checkIn;
    final previewOut = _pendingOut ?? rec.checkOut;

    double previewHours = 0;
    int previewPay = 0;
    if (previewIn != null && previewOut != null) {
      final start =
          previewIn.isBefore(rec.scheduledStart) ? rec.scheduledStart : previewIn;
      final end =
          previewOut.isAfter(rec.scheduledEnd) ? rec.scheduledEnd : previewOut;
      final mins = end.difference(start).inMinutes;
      previewHours = mins > 0 ? mins / 60.0 : 0;
      previewPay = (previewHours * rec.hourlyRateSnapshot).round();
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết công',
              subtitle:
                  '${rec.staffName} · ${state.branchNameById(rec.branchId)}',
              trailing: isRunning
                  ? SpaStatusBadge(
                      label: '${SpaFormatters.time(now)} · Đang diễn ra',
                      tone: SpaBadgeTone.active,
                      showDot: true,
                    )
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  // Header nhân viên & ca
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    elevated: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rec.staffName, style: SpaTypography.sectionTitle),
                        const SizedBox(height: 3),
                        Text(
                          '${SpaFormatters.weekdayVi(rec.date)}, ${SpaFormatters.date(rec.date)} | ${rec.shiftType.label} • ${SpaFormatters.time(rec.scheduledStart)} – ${SpaFormatters.time(rec.scheduledEnd)}',
                          style: SpaTypography.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Banner trạng thái tương ứng 4 ảnh (chitiet1cong, dasuacong, daxacnhan, congtoanca2)
                  if (_hasPendingEdit)
                    SpaNoticeBanner(
                      title: '1 thay đổi chờ xác nhận',
                      message:
                          'Mốc đề xuất: Vào ${previewIn != null ? SpaFormatters.time(previewIn) : '--'} · Ra ${previewOut != null ? SpaFormatters.time(previewOut) : '--'}. Bấm Xác nhận bên dưới để lưu lịch sử.',
                      tone: SpaNoticeTone.warning,
                    )
                  else if (_justConfirmed)
                    const SpaNoticeBanner(
                      title: 'Đã xác nhận điều chỉnh công',
                      message:
                          'Mốc hiệu lực và lịch sử xử lý đã được đồng bộ sang Bảng công & Kỳ lương nhân viên.',
                    )
                  else if (missingInRunning)
                    const SpaNoticeBanner(
                      title: 'Chưa chấm công vào',
                      message:
                          'Nhân viên chưa có mốc vào ca lúc 10:00. Vui lòng xác minh thực tế trước khi bổ sung giờ vào; chưa cho nhập giờ ra tương lai (NT34).',
                      tone: SpaNoticeTone.error,
                    )
                  else if (missingOutPast)
                    const SpaNoticeBanner(
                      title: 'Thiếu giờ ra • Chưa tính lương',
                      message:
                          'Ca đã kết thúc nhưng chưa có giờ ra. Nhấn Chỉnh sửa để bổ sung mốc ra kèm lý do bắt buộc.',
                      tone: SpaNoticeTone.warning,
                    ),
                  const SizedBox(height: 12),

                  // Mốc chấm công
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Mốc chấm công',
                                  style: SpaTypography.sectionTitle),
                            ),
                            if (!isRunning && !isFuture)
                              SpaButton(
                                label: 'Chỉnh sửa',
                                variant: SpaButtonVariant.secondary,
                                compact: true,
                                expand: false,
                                icon: Icons.edit_outlined,
                                onPressed: () => _openEditPastSheet(rec),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _PunchRow(
                          label: 'Giờ vào',
                          value: previewIn != null
                              ? SpaFormatters.time(previewIn)
                              : 'Chưa ghi nhận',
                          badgeLabel: _pendingIn != null
                              ? 'Quản lý sửa'
                              : previewIn != null
                                  ? 'Đã ghi nhận'
                                  : 'Chưa có',
                          badgeTone: _pendingIn != null
                              ? SpaBadgeTone.warning
                              : previewIn != null
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.error,
                        ),
                        const Divider(height: 16),
                        _PunchRow(
                          label: 'Giờ ra',
                          value: isRunning
                              ? '— Chưa phát sinh'
                              : previewOut != null
                                  ? SpaFormatters.time(previewOut)
                                  : 'Chưa ghi nhận',
                          badgeLabel: _pendingOut != null
                              ? 'Quản lý sửa'
                              : isRunning
                                  ? 'Đang trong ca'
                                  : previewOut != null
                                      ? 'Đã ghi nhận'
                                      : 'Chưa có',
                          badgeTone: _pendingOut != null
                              ? SpaBadgeTone.warning
                              : isRunning
                                  ? SpaBadgeTone.neutral
                                  : previewOut != null
                                      ? SpaBadgeTone.active
                                      : SpaBadgeTone.error,
                        ),
                        if (_pendingReason != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Lý do chờ xác nhận: $_pendingReason',
                            style: SpaTypography.caption.copyWith(
                              color: SpaColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        // Nút đặc thù của ca đang chạy (congtoanca2.png màn 2)
                        if (isRunning) ...[
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: SpaButton(
                                  label: rec.checkIn == null
                                      ? '+ Bổ sung giờ vào'
                                      : 'Sửa giờ vào',
                                  compact: true,
                                  onPressed: () => _openAddCheckInSheet(rec),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: SpaButton(
                                  label: 'Điều chỉnh giờ ra',
                                  variant: SpaButtonVariant.secondary,
                                  compact: true,
                                  onPressed: null, // Khóa theo QD01/NT34
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Chỉ xử lý giờ ra sau khi nhân viên chấm ra hoặc ca kết thúc (QD01).',
                            style: SpaTypography.micro,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Đối chiếu tính công & lương tạm
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đối chiếu', style: SpaTypography.sectionTitle),
                        const SizedBox(height: 8),
                        _RowKV(
                          _hasPendingEdit
                              ? 'Giờ tính công tạm'
                              : 'Giờ tính công',
                          previewIn != null && previewOut != null
                              ? SpaFormatters.hours(previewHours)
                              : 'Chưa tính',
                        ),
                        _RowKV(
                          _hasPendingEdit ? 'Lương tạm tính' : 'Lương ca này',
                          previewIn != null && previewOut != null
                              ? '${SpaFormatters.vnd(previewPay)} (${SpaFormatters.vnd(rec.hourlyRateSnapshot)}/giờ)'
                              : 'Chưa tính',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lịch sử xử lý
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Lịch sử xử lý',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 8),
                        if (rec.editLogs.isEmpty)
                          Text(
                            'Chưa có điều chỉnh đã lưu (chỉ hiển thị thay đổi đã xác nhận).',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final log in rec.editLogs) ...[
                            SpaBeforeAfterRow(
                              label: log.fieldLabel,
                              beforeValue: log.beforeValue,
                              afterValue: log.afterValue,
                            ),
                            Text(
                              '${SpaFormatters.dateTime(log.editedAt)} • ${log.editorName}',
                              style: SpaTypography.micro,
                            ),
                            Text(
                              'Lý do: ${log.reason}',
                              style: SpaTypography.bodySecondary,
                            ),
                            const Divider(height: 14),
                          ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Thanh nút đáy: Xem yêu cầu | Xác nhận (chitiet1cong, dasuacong, daxacnhan)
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
                      label: 'Xem yêu cầu',
                      variant: SpaButtonVariant.secondary,
                      compact: true,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _RelatedRequestsScreen(record: rec),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpaButton(
                      label: 'Xác nhận',
                      compact: true,
                      onPressed: _hasPendingEdit
                          ? () => _confirmPendingEdit(rec)
                          : null,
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

  /// Bottom sheet Bổ sung giờ vào cho ca đang diễn ra (congtoanca2.png màn 3)
  void _openAddCheckInSheet(AttendanceRecord rec) {
    final hourCtrl = TextEditingController(text: '08:45');
    final reasonCtrl = TextEditingController(
      text: 'Có mặt từ 08:45, quên chấm công vào.',
    );

    showSpaBottomSheet<void>(
      context: context,
      title: 'Bổ sung giờ vào',
      subtitle:
          '${rec.staffName} · ${rec.shiftType.label} · ${SpaFormatters.date(rec.date)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaTextField(
            label: 'Giờ vào thực tế (HH:mm)',
            controller: hourCtrl,
            requiredField: true,
            hintText: '08:45',
          ),
          const SizedBox(height: 8),
          Text(
            'Giờ ghi nhận gốc: ${rec.originalCheckIn != null ? SpaFormatters.time(rec.originalCheckIn!) : 'Chưa có'} (giữ nguyên mốc gốc)',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 10),
          SpaTextField(
            label: 'Lý do bổ sung giờ vào',
            controller: reasonCtrl,
            requiredField: true,
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          Row(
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
                child: SpaButton(
                  label: 'Xác nhận bổ sung',
                  compact: true,
                  onPressed: () {
                    final parsed = _parseTime(rec.date, hourCtrl.text);
                    if (parsed == null || reasonCtrl.text.trim().length < 4) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Nhập đúng giờ (HH:mm) và lý do bắt buộc.',
                          ),
                        ),
                      );
                      return;
                    }
                    final err = SpaAppScope.of(context).managerUpdateAttendance(
                      attendanceId: rec.id,
                      newCheckIn: parsed,
                      reason: reasonCtrl.text,
                    );
                    if (err != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(err)));
                      return;
                    }
                    Navigator.of(context).pop();
                    setState(() => _justConfirmed = true);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Bottom sheet Chỉnh sửa chấm công cho ca đã qua (suacong.png)
  void _openEditPastSheet(AttendanceRecord rec) {
    final inCtrl = TextEditingController(
      text: _pendingIn != null
          ? SpaFormatters.time(_pendingIn!)
          : rec.checkIn != null
              ? SpaFormatters.time(rec.checkIn!)
              : '08:30',
    );
    final outCtrl = TextEditingController(
      text: _pendingOut != null
          ? SpaFormatters.time(_pendingOut!)
          : rec.checkOut != null
              ? SpaFormatters.time(rec.checkOut!)
              : SpaFormatters.time(rec.scheduledEnd),
    );
    final reasonCtrl = TextEditingController(
      text: _pendingReason ??
          'Quên chấm công ra; đã bàn giao ca đúng giờ.',
    );

    showSpaBottomSheet<void>(
      context: context,
      title: 'Chỉnh sửa chấm công',
      subtitle:
          '${rec.staffName} • ${rec.shiftType.label} • ${SpaFormatters.date(rec.date)}',
      child: StatefulBuilder(
        builder: (ctx, setSheetState) {
          final pIn = _parseTime(rec.date, inCtrl.text);
          final pOut = _parseTime(rec.date, outCtrl.text);
          final valid = pIn != null && pOut != null && pOut.isAfter(pIn);
          double hrs = 0;
          int pay = 0;
          if (valid) {
            final s = pIn.isBefore(rec.scheduledStart) ? rec.scheduledStart : pIn;
            final e = pOut.isAfter(rec.scheduledEnd) ? rec.scheduledEnd : pOut;
            final mins = e.difference(s).inMinutes;
            hrs = mins > 0 ? mins / 60.0 : 0;
            pay = (hrs * rec.hourlyRateSnapshot).round();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SpaTextField(
                      label: 'Giờ vào',
                      controller: inCtrl,
                      onChanged: (_) => setSheetState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpaTextField(
                      label: 'Giờ ra',
                      controller: outCtrl,
                      onChanged: (_) => setSheetState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Gốc: Vào ${rec.originalCheckIn != null ? SpaFormatters.time(rec.originalCheckIn!) : 'Chưa có'} · Ra ${rec.originalCheckOut != null ? SpaFormatters.time(rec.originalCheckOut!) : 'Chưa có'}',
                style: SpaTypography.micro,
              ),
              const SizedBox(height: 4),
              Text(
                'Chỉ được nhập giờ ra khi đã có giờ vào; giờ ra phải sau giờ vào.',
                style: SpaTypography.micro,
              ),
              const SizedBox(height: 10),
              SpaTextField(
                label: 'Lý do điều chỉnh',
                controller: reasonCtrl,
                requiredField: true,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              SpaCard(
                color: SpaColors.surfaceWarm,
                elevated: false,
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    _RowKV(
                      'Giờ tính công tạm',
                      valid ? SpaFormatters.hours(hrs) : 'Mốc giờ không hợp lệ',
                    ),
                    _RowKV(
                      'Lương tạm tính',
                      valid ? SpaFormatters.vnd(pay) : '—',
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
                      compact: true,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpaButton(
                      label: 'Áp dụng thay đổi',
                      compact: true,
                      onPressed: () {
                        if (!valid || reasonCtrl.text.trim().length < 4) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Kiểm tra lại giờ vào/ra hợp lệ và nhập lý do bắt buộc.',
                              ),
                            ),
                          );
                          return;
                        }
                        Navigator.of(ctx).pop();
                        setState(() {
                          _pendingIn = pIn;
                          _pendingOut = pOut;
                          _pendingReason = reasonCtrl.text.trim();
                          _justConfirmed = false;
                        });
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

  void _confirmPendingEdit(AttendanceRecord rec) {
    final err = SpaAppScope.of(context).managerUpdateAttendance(
      attendanceId: rec.id,
      newCheckIn: _pendingIn,
      newCheckOut: _pendingOut,
      reason: _pendingReason!,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    setState(() {
      _pendingIn = null;
      _pendingOut = null;
      _pendingReason = null;
      _justConfirmed = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xác nhận điều chỉnh chấm công.')),
    );
  }

  DateTime? _parseTime(DateTime date, String raw) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(raw.trim());
    if (m == null) return null;
    final h = int.tryParse(m.group(1)!);
    final min = int.tryParse(m.group(2)!);
    if (h == null || min == null || h < 0 || h > 23 || min < 0 || min > 59) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, h, min);
  }
}

/// Màn Yêu cầu liên quan (yecau.png — luôn hoạt động kể cả khi trống)
class _RelatedRequestsScreen extends StatelessWidget {
  const _RelatedRequestsScreen({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final related = state.requestsForStaff(record.staffId).where(
          (r) =>
              r.targetDate.year == record.date.year &&
              r.targetDate.month == record.date.month &&
              r.targetDate.day == record.date.day,
        ).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(title: 'Yêu cầu liên quan'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaCard(
                color: SpaColors.surfaceWarm,
                elevated: false,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.badge_outlined,
                      size: 18,
                      color: SpaColors.goldDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${record.staffName} • ${record.shiftType.label} • ${SpaFormatters.date(record.date)}',
                        style: SpaTypography.cardTitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: related.isEmpty
                  ? SpaEmptyState(
                      icon: Icons.description_outlined,
                      title: 'Không có yêu cầu',
                      description:
                          'Nhân viên chưa gửi yêu cầu điều chỉnh công cho ca này.',
                      actionLabel: 'Quay lại chi tiết công',
                      onAction: () => Navigator.of(context).pop(),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final r = related[idx];
                        return SpaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${r.type.label} · ${r.id}',
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: r.status.label,
                                    tone: r.status == RequestStatus.approved
                                        ? SpaBadgeTone.solidGold
                                        : r.status == RequestStatus.rejected
                                            ? SpaBadgeTone.error
                                            : SpaBadgeTone.warning,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(r.reason, style: SpaTypography.bodySecondary),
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

class _PunchRow extends StatelessWidget {
  const _PunchRow({
    required this.label,
    required this.value,
    required this.badgeLabel,
    required this.badgeTone,
  });

  final String label;
  final String value;
  final String badgeLabel;
  final SpaBadgeTone badgeTone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: SpaTypography.caption),
              const SizedBox(height: 2),
              Text(value, style: SpaTypography.cardTitle),
            ],
          ),
        ),
        SpaStatusBadge(label: badgeLabel, tone: badgeTone),
      ],
    );
  }
}

class _RowKV extends StatelessWidget {
  const _RowKV(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(k, style: SpaTypography.bodySecondary)),
          Text(v, style: SpaTypography.bodyMedium),
        ],
      ),
    );
  }
}
