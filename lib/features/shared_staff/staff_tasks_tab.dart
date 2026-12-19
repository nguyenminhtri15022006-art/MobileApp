import 'package:flutter/services.dart';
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
import '../../models/manager_hr_policy_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import 'payroll_screen.dart';

/// B06 – Tác vụ dùng chung (theo tacvu.png, chuyển sang hệ vàng–kem)
class StaffTasksTab extends StatelessWidget {
  const StaffTasksTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final unreadNotices = state.internalContents
        .where((c) => c.kind == InternalContentKind.notice && c.isUnread)
        .length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          SpaSpacing.pagePadding,
          12,
          SpaSpacing.pagePadding,
          24,
        ),
        children: [
          Text('Tác vụ', style: SpaTypography.screenTitle),
          const SizedBox(height: 2),
          Text(
            '${user.fullName} · ${state.branchNameById(user.branchId)}',
            style: SpaTypography.caption,
          ),
          const SizedBox(height: 14),
          _MenuGroupCard(
            title: 'Lịch làm việc',
            items: [
              _MenuRow(
                icon: Icons.groups_2_outlined,
                label: 'Lịch làm việc chung',
                subtitle: 'Xem nhân sự Ca 1, Ca 2 & Ca phát sinh kèm chức vụ, SĐT',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _BranchWorkScheduleScreen(),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.edit_calendar_outlined,
                label: 'Đăng ký lịch làm việc',
                subtitle: 'Gửi nguyện vọng ca tuần tới (chờ Quản lý xếp)',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _ShiftRegistrationScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MenuGroupCard(
            title: 'Lương',
            items: [
              _MenuRow(
                icon: Icons.receipt_long_outlined,
                label: 'Phiếu lương',
                subtitle: 'Thu nhập, phụ cấp và chi tiết các loại phạt tháng hiện tại',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PayrollScreen(),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Ứng lương',
                subtitle: 'Tạo đề nghị ứng lương & theo dõi lịch sử ứng lương',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SalaryAdvanceScreen(),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.bar_chart_rounded,
                label: 'Thống kê lương',
                subtitle: 'Biểu đồ cột + đường biến động thu nhập qua các tháng',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SalaryStatisticsScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MenuGroupCard(
            title: 'Thông tin tuyển dụng',
            items: [
              _MenuRow(
                icon: Icons.work_outline_rounded,
                label: 'Vị trí đang tuyển',
                subtitle:
                    '${state.recruitments.length} vị trí đang mở tại Spa Bảo Thy',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _RecruitmentScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MenuGroupCard(
            title: 'Thông báo nội bộ',
            items: [
              _MenuRow(
                icon: Icons.campaign_outlined,
                label: 'Thông báo',
                badgeCount: unreadNotices,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _InternalContentScreen(
                      title: 'Thông báo nội bộ',
                      kind: InternalContentKind.notice,
                    ),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.newspaper_outlined,
                label: 'Tin tức',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _InternalContentScreen(
                      title: 'Tin tức Spa Bảo Thy',
                      kind: InternalContentKind.news,
                    ),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.mark_chat_unread_outlined,
                label: 'Thông điệp',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _InternalContentScreen(
                      title: 'Thông điệp từ Quản lý',
                      kind: InternalContentKind.messageFromManager,
                    ),
                  ),
                ),
              ),
              _MenuRow(
                icon: Icons.gavel_rounded,
                label: 'Nội quy',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _InternalContentScreen(
                      title: 'Nội quy vận hành',
                      kind: InternalContentKind.policyRule,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuGroupCard extends StatelessWidget {
  const _MenuGroupCard({required this.title, required this.items});

  final String title;
  final List<_MenuRow> items;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              title,
              style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            items[i],
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: SpaColors.goldTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: SpaColors.goldDeep),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: SpaTypography.bodyMedium),
                  if (subtitle != null)
                    Text(subtitle!, style: SpaTypography.caption),
                ],
              ),
            ),
            if (badgeCount > 0) ...[
              SpaStatusBadge(
                label: '$badgeCount mới',
                tone: SpaBadgeTone.error,
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: SpaColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

// === Màn con 1A: Lịch làm việc chung (CHỈ xem lịch Ca 1, Ca 2 & Ca phát sinh; hiện chức vụ + SĐT; KHÔNG có đăng ký lịch) ===
class _BranchWorkScheduleScreen extends StatefulWidget {
  const _BranchWorkScheduleScreen();

  @override
  State<_BranchWorkScheduleScreen> createState() =>
      _BranchWorkScheduleScreenState();
}

class _BranchWorkScheduleScreenState extends State<_BranchWorkScheduleScreen> {
  int _selectedDayIndex = 3; // Thứ Năm 17/12

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final selectedDate =
        DateTime(2026, 12, 14).add(Duration(days: _selectedDayIndex));

    final dayRecords = state.branchAttendanceRecords
        .where((a) => _sameDay(a.date, selectedDate))
        .toList();
    final ca1 = dayRecords.where((a) => a.shiftType == ShiftType.ca1).toList();
    final ca2 = dayRecords.where((a) => a.shiftType == ShiftType.ca2).toList();
    final extras = state.scopedExtraShifts
        .where((e) => _sameDay(e.date, selectedDate))
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch làm việc chung',
              subtitle: '$branchName · Tuần 14/12 – 20/12/2026',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  SpaSpacing.pagePadding,
                  12,
                  SpaSpacing.pagePadding,
                  20,
                ),
                children: [
                  SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 7,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final d =
                            DateTime(2026, 12, 14).add(Duration(days: idx));
                        final active = idx == _selectedDayIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDayIndex = idx),
                          child: Container(
                            width: 56,
                            decoration: BoxDecoration(
                              gradient:
                                  active ? SpaColors.goldButtonGradient : null,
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
                                  '${d.day}/12',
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
                  const SizedBox(height: 12),
                  _TeamShiftCard(
                    title: 'Ca 1 · 08:30–14:00',
                    records: ca1,
                    accounts: state.allAccounts,
                  ),
                  const SizedBox(height: 10),
                  _TeamShiftCard(
                    title: 'Ca 2 · 13:30–19:00',
                    records: ca2,
                    accounts: state.allAccounts,
                  ),
                  const SizedBox(height: 10),
                  _ExtraShiftsTeamCard(
                    extras: extras,
                    accounts: state.allAccounts,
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

class _TeamShiftCard extends StatelessWidget {
  const _TeamShiftCard({
    required this.title,
    required this.records,
    required this.accounts,
  });

  final String title;
  final List<AttendanceRecord> records;
  final List<AppAccount> accounts;

  AppAccount? _findAccount(String staffId) {
    for (final a in accounts) {
      if (a.id == staffId) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: SpaTypography.cardTitle)),
              SpaStatusBadge(
                label: '${records.length} nhân viên',
                tone: records.isEmpty
                    ? SpaBadgeTone.neutral
                    : SpaBadgeTone.active,
              ),
            ],
          ),
          if (records.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Chưa có nhân viên được xếp ca này.',
              style: SpaTypography.caption,
            ),
          ] else ...[
            const SizedBox(height: 8),
            for (var i = 0; i < records.length; i++) ...[
              if (i > 0) const Divider(height: 12),
              _StaffScheduleMemberRow(
                name: records[i].staffName,
                account: _findAccount(records[i].staffId),
                trailingText: records[i].checkIn != null
                    ? 'Vào ${SpaFormatters.time(records[i].checkIn!)}'
                    : 'Chưa vào',
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ExtraShiftsTeamCard extends StatelessWidget {
  const _ExtraShiftsTeamCard({
    required this.extras,
    required this.accounts,
  });

  final List<ExtraShiftDefinition> extras;
  final List<AppAccount> accounts;

  AppAccount? _findAccount(String staffId) {
    for (final a in accounts) {
      if (a.id == staffId) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 17,
                color: SpaColors.warning,
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text('Ca phát sinh', style: SpaTypography.cardTitle),
              ),
              SpaStatusBadge(
                label: '${extras.length} ca',
                tone: extras.isEmpty
                    ? SpaBadgeTone.neutral
                    : SpaBadgeTone.warning,
              ),
            ],
          ),
          if (extras.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Không có ca phát sinh trong ngày này.',
              style: SpaTypography.caption,
            ),
          ] else ...[
            const SizedBox(height: 10),
            for (final ex in extras)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: SpaColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SpaColors.goldBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${ex.id} · ${SpaFormatters.time(ex.startTime)}–${SpaFormatters.time(ex.endTime)} (${ex.roleLabel})',
                            style: SpaTypography.label.copyWith(
                              color: SpaColors.goldDeep,
                            ),
                          ),
                        ),
                        SpaStatusBadge(
                          label: '${ex.staffIds.length} người',
                          tone: SpaBadgeTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < ex.staffIds.length; i++) ...[
                      if (i > 0) const Divider(height: 10),
                      Builder(
                        builder: (_) {
                          final acc = _findAccount(ex.staffIds[i]);
                          return _StaffScheduleMemberRow(
                            name: acc?.fullName ?? ex.staffIds[i],
                            account: acc,
                            trailingText:
                                '${SpaFormatters.time(ex.startTime)}–${SpaFormatters.time(ex.endTime)}',
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StaffScheduleMemberRow extends StatelessWidget {
  const _StaffScheduleMemberRow({
    required this.name,
    required this.account,
    required this.trailingText,
  });

  final String name;
  final AppAccount? account;
  final String trailingText;

  @override
  Widget build(BuildContext context) {
    final position = account?.position ?? 'Nhân viên';
    final phone = account?.phone ?? 'Chưa cập nhật SĐT';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: SpaColors.goldTint,
            child: Text(
              name.isNotEmpty ? name.substring(0, 1) : '?',
              style: SpaTypography.micro.copyWith(
                color: SpaColors.goldDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.bodyMedium,
                ),
                Text(
                  '$position · $phone',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            trailingText,
            style: SpaTypography.caption.copyWith(color: SpaColors.goldDeep),
          ),
        ],
      ),
    );
  }
}

// === Màn con 1B: Đăng ký lịch làm việc (TÁCH RIÊNG hoàn toàn, không nằm trong Lịch làm việc chung) ===
class _ShiftRegistrationScreen extends StatefulWidget {
  const _ShiftRegistrationScreen();

  @override
  State<_ShiftRegistrationScreen> createState() =>
      _ShiftRegistrationScreenState();
}

class _ShiftRegistrationScreenState extends State<_ShiftRegistrationScreen> {
  final Set<String> _pickedSlots = {
    'Thứ Hai (21/12) · Ca 1',
    'Thứ Ba (22/12) · Ca 1',
    'Thứ Tư (23/12) · Ca 2',
  };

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
              title: 'Đăng ký lịch làm việc',
              subtitle: 'Tuần tới 21/12 – 27/12/2026 · $branchName',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  const SpaNoticeBanner(
                    message:
                        'Đăng ký lịch chỉ là nguyện vọng gửi Quản lý, không tự động trở thành ca đã công bố (CH02 / NT50).',
                  ),
                  const SizedBox(height: 12),
                  for (final dayLabel in const [
                    'Thứ Hai (21/12)',
                    'Thứ Ba (22/12)',
                    'Thứ Tư (23/12)',
                    'Thứ Năm (24/12)',
                    'Thứ Sáu (25/12)',
                  ]) ...[
                    SpaCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dayLabel, style: SpaTypography.cardTitle),
                          const SizedBox(height: 6),
                          for (final shift in const ['Ca 1', 'Ca 2'])
                            CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: _pickedSlots.contains('$dayLabel · $shift'),
                              title: Text(
                                shift == 'Ca 1'
                                    ? 'Ca 1 · 08:30–14:00'
                                    : 'Ca 2 · 13:30–19:00',
                                style: SpaTypography.body,
                              ),
                              onChanged: (checked) {
                                setState(() {
                                  final key = '$dayLabel · $shift';
                                  if (checked == true) {
                                    _pickedSlots.add(key);
                                  } else {
                                    _pickedSlots.remove(key);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  SpaButton(
                    label: 'Gửi đăng ký nguyện vọng (${_pickedSlots.length} ca)',
                    icon: Icons.send_rounded,
                    onPressed: _pickedSlots.isEmpty
                        ? null
                        : () {
                            state.submitShiftPreference(
                              weekLabel: '21/12 – 27/12/2026',
                              selectedSlots: _pickedSlots.toList(),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Đã gửi nguyện vọng lịch tuần tới cho Quản lý.',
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

// === Màn con 2A: Ứng lương (2 tab: Tạo yêu cầu ứng | Lịch sử ứng lương — ĐÃ TÁCH Thống kê lương ra riêng) ===
class SalaryAdvanceScreen extends StatefulWidget {
  const SalaryAdvanceScreen({super.key});

  @override
  State<SalaryAdvanceScreen> createState() => _SalaryAdvanceScreenState();
}

class _SalaryAdvanceScreenState extends State<SalaryAdvanceScreen> {
  int _tab = 0; // 0: Tạo yêu cầu ứng, 1: Lịch sử ứng lương
  String _selectedMonth = 'Tháng 12/2026';
  String _paymentMethod = 'Chuyển khoản'; // 'Tiền mặt' | 'Chuyển khoản'
  DateTime _advanceDate = DateTime(2026, 12, 17);
  final _amountCtrl = TextEditingController(text: '500000');
  final _bankCtrl = TextEditingController(text: 'Vietcombank · 0071001238842');
  final _reasonCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _bankCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final branchName = state.branchNameById(user.branchId);
    final advances = state.mySalaryAdvances;
    final monthlySalary = state.estimatedMonthlySalaryFor(_selectedMonth);
    final alreadyAdvanced = state.advancedAmountForMonth(_selectedMonth);
    final remainingCap = (monthlySalary - alreadyAdvanced - 1).clamp(0, monthlySalary);
    final parsedInput = int.tryParse(_amountCtrl.text.trim()) ?? 0;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Ứng lương',
              subtitle: '$branchName · ${user.fullName}',
            ),
            Padding(
              padding: const EdgeInsets.all(SpaSpacing.pagePadding),
              child: SpaSegmentedTabs<int>(
                items: [
                  const SpaFilterChipItem(value: 0, label: 'Ứng lương'),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Lịch sử ứng lương',
                    count: advances.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: _tab == 0
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(
                        SpaSpacing.pagePadding,
                        0,
                        SpaSpacing.pagePadding,
                        20,
                      ),
                      children: [
                        // Thẻ hiển thị mức lương tháng muốn ứng & chi nhánh đang làm
                        SpaCard(
                          color: SpaColors.surfaceWarm,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.storefront_outlined,
                                    size: 16,
                                    color: SpaColors.goldDeep,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Chi nhánh đang làm: $branchName',
                                      style: SpaTypography.label.copyWith(
                                        color: SpaColors.goldDeep,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Lương $_selectedMonth (dự kiến)',
                                          style: SpaTypography.caption,
                                        ),
                                        Text(
                                          SpaFormatters.vnd(monthlySalary),
                                          style: SpaTypography.kpiValue
                                              .copyWith(fontSize: 20),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Đã ứng trong tháng',
                                        style: SpaTypography.caption,
                                      ),
                                      Text(
                                        SpaFormatters.vnd(alreadyAdvanced),
                                        style: SpaTypography.cardTitle.copyWith(
                                          color: alreadyAdvanced > 0
                                              ? SpaColors.warning
                                              : SpaColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Chỉ được ứng dưới mức lương tháng hiện tại (tối đa còn lại: < ${SpaFormatters.vnd(monthlySalary - alreadyAdvanced)}).',
                                style: SpaTypography.micro,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SpaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Tháng muốn ứng *',
                                  style: SpaTypography.label),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedMonth,
                                isExpanded: true,
                                items: const ['Tháng 12/2026']
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(m,
                                              style: SpaTypography.body),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedMonth = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              SpaTextField(
                                label: 'Ngày ứng lương',
                                requiredField: true,
                                readOnly: true,
                                controller: TextEditingController(
                                  text: SpaFormatters.date(_advanceDate),
                                ),
                                suffixIcon: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: SpaColors.goldDeep,
                                ),
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _advanceDate,
                                    firstDate: DateTime(2026, 12, 1),
                                    lastDate: DateTime(2026, 12, 31),
                                  );
                                  if (picked != null) {
                                    setState(() => _advanceDate = picked);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              SpaTextField(
                                label: 'Số tiền muốn ứng (nhập số liền, không dấu chấm)',
                                controller: _amountCtrl,
                                requiredField: true,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                hintText: 'VD: 500000',
                                onChanged: (_) => setState(() => _error = null),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                parsedInput > 0
                                    ? 'Bằng số: ${SpaFormatters.vnd(parsedInput)}'
                                    : 'Nhập số nguyên không dấu chấm (VD: 500000).',
                                style: SpaTypography.caption.copyWith(
                                  color: (parsedInput + alreadyAdvanced >=
                                              monthlySalary &&
                                          parsedInput > 0)
                                      ? SpaColors.error
                                      : SpaColors.goldDeep,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text('Phương thức muốn ứng *',
                                  style: SpaTypography.label),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  for (final method in const [
                                    'Tiền mặt',
                                    'Chuyển khoản',
                                  ]) ...[
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(
                                            () => _paymentMethod = method),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _paymentMethod == method
                                                ? SpaColors.surfaceWarm
                                                : SpaColors.cardSurface,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: _paymentMethod == method
                                                  ? SpaColors.goldPrimary
                                                  : SpaColors.goldBorder,
                                              width: _paymentMethod == method
                                                  ? 1.5
                                                  : 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                method == 'Tiền mặt'
                                                    ? Icons.payments_outlined
                                                    : Icons
                                                        .account_balance_outlined,
                                                size: 16,
                                                color: _paymentMethod == method
                                                    ? SpaColors.goldDeep
                                                    : SpaColors.textSecondary,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  method,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: SpaTypography.label
                                                      .copyWith(
                                                    color: _paymentMethod ==
                                                            method
                                                        ? SpaColors.goldDeep
                                                        : SpaColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (method == 'Tiền mặt')
                                      const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                              if (_paymentMethod == 'Chuyển khoản') ...[
                                const SizedBox(height: 10),
                                SpaTextField(
                                  label: 'Thông tin tài khoản nhận',
                                  controller: _bankCtrl,
                                  hintText: 'Tên ngân hàng · Số tài khoản',
                                ),
                              ],
                              const SizedBox(height: 12),
                              SpaTextField(
                                label: 'Lý do ứng lương',
                                controller: _reasonCtrl,
                                requiredField: true,
                                maxLines: 2,
                                hintText: 'Nhập lý do ứng lương...',
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 10),
                                SpaNoticeBanner(
                                  message: _error!,
                                  tone: SpaNoticeTone.error,
                                ),
                              ],
                              const SizedBox(height: 12),
                              const SpaNoticeBanner(
                                message:
                                    'Yêu cầu ứng lương chỉ là đề nghị gửi duyệt, chỉ được phép ứng dưới mức lương tháng hiện tại (LG02).',
                              ),
                              const SizedBox(height: 12),
                              SpaButton(
                                label: 'Gửi yêu cầu ứng lương',
                                icon: Icons.send_rounded,
                                onPressed: () {
                                  setState(() => _error = null);
                                  final amt =
                                      int.tryParse(_amountCtrl.text.trim()) ??
                                          0;
                                  if (amt <= 0) {
                                    setState(() => _error =
                                        'Vui lòng nhập số tiền ứng hợp lệ (chỉ nhập chữ số, không dấu chấm).');
                                    return;
                                  }
                                  if (amt > remainingCap) {
                                    setState(() => _error =
                                        'Số tiền ứng (${SpaFormatters.vnd(amt)}) vượt hạn mức: tổng ứng phải nhỏ hơn lương $_selectedMonth (${SpaFormatters.vnd(monthlySalary)}).');
                                    return;
                                  }
                                  if (_reasonCtrl.text.trim().length < 4) {
                                    setState(() => _error =
                                        'Vui lòng nhập lý do ứng lương rõ ràng.');
                                    return;
                                  }
                                  final err = state.submitSalaryAdvance(
                                    amount: amt,
                                    reason: _reasonCtrl.text,
                                    paymentMethod: _paymentMethod,
                                    advanceDate: _advanceDate,
                                    targetMonthLabel: _selectedMonth,
                                    bankNote: _paymentMethod == 'Chuyển khoản'
                                        ? _bankCtrl.text
                                        : null,
                                  );
                                  if (err != null) {
                                    setState(() => _error = err);
                                    return;
                                  }
                                  _reasonCtrl.clear();
                                  setState(() => _tab = 1);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Đã gửi đề nghị ứng lương và lưu vào Lịch sử ứng lương.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : advances.isEmpty
                      ? const SpaEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Chưa có lịch sử ứng lương',
                          description:
                              'Các đề nghị ứng lương đã gửi sẽ hiển thị chi tiết tại đây.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            SpaSpacing.pagePadding,
                            0,
                            SpaSpacing.pagePadding,
                            20,
                          ),
                          itemCount: advances.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            final a = advances[idx];
                            return SpaCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${a.id} · ${SpaFormatters.vnd(a.amount)}',
                                          style: SpaTypography.cardTitle,
                                        ),
                                      ),
                                      SpaStatusBadge(
                                        label: a.status.label,
                                        tone: a.status == RequestStatus.approved
                                            ? SpaBadgeTone.solidGold
                                            : a.status == RequestStatus.rejected
                                                ? SpaBadgeTone.error
                                                : SpaBadgeTone.warning,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${a.paymentMethod} · Ngày ứng ${SpaFormatters.date(a.effectiveAdvanceDate)} · ${a.targetMonthLabel}',
                                    style: SpaTypography.caption.copyWith(
                                      color: SpaColors.goldDeep,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Chi nhánh: ${a.branchName}${a.bankNote != null ? ' · ${a.bankNote}' : ''}',
                                    style: SpaTypography.micro,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Lý do: ${a.reason}',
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

// === Màn con 2B: Thống kê lương (TÁCH RIÊNG khỏi Ứng lương, có Biểu đồ cột + đường qua các tháng) ===
class SalaryStatisticsScreen extends StatelessWidget {
  const SalaryStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final branchName = state.branchNameById(user.branchId);

    const months = [
      ('T7', 'Tháng 07/2026', '21 ca · Đã chốt'),
      ('T8', 'Tháng 08/2026', '23 ca · Đã chốt'),
      ('T9', 'Tháng 09/2026', '22 ca · Đã chốt'),
      ('T10', 'Tháng 10/2026', '23 ca · Đã chốt'),
      ('T11', 'Tháng 11/2026', '24 ca · Đã chốt'),
      ('T12', 'Tháng 12/2026', 'Đang tổng hợp'),
    ];

    final points = months
        .map(
          (m) => _MonthlySalaryPoint(
            shortLabel: m.$1,
            monthLabel: m.$2,
            note: m.$3,
            amount: state.estimatedMonthlySalaryFor(m.$2),
          ),
        )
        .toList();

    final avg =
        (points.fold<int>(0, (s, p) => s + p.amount) / points.length).round();
    final highest = points.reduce((a, b) => a.amount >= b.amount ? a : b);
    final prev = points[points.length - 2].amount;
    final curr = points.last.amount;
    final diffPct = prev > 0 ? ((curr - prev) / prev * 100) : 0.0;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Thống kê lương',
              subtitle: '${user.fullName} · $branchName · 6 tháng gần nhất',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  // 2 KPI tóm tắt
                  Row(
                    children: [
                      Expanded(
                        child: SpaCard(
                          color: SpaColors.surfaceWarm,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Trung bình / tháng',
                                  style: SpaTypography.caption),
                              const SizedBox(height: 4),
                              Text(
                                SpaFormatters.vnd(avg),
                                style: SpaTypography.kpiValue
                                    .copyWith(fontSize: 17),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cao nhất (${highest.shortLabel})',
                                  style: SpaTypography.caption),
                              const SizedBox(height: 4),
                              Text(
                                SpaFormatters.vnd(highest.amount),
                                style: SpaTypography.kpiValue.copyWith(
                                  fontSize: 17,
                                  color: SpaColors.goldDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Biểu đồ cột + đường mức độ thay đổi lương qua các tháng
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Biểu đồ biến động lương (Cột + Đường)',
                                style: SpaTypography.sectionTitle,
                              ),
                            ),
                            SpaStatusBadge(
                              label:
                                  '${diffPct >= 0 ? '+' : ''}${diffPct.toStringAsFixed(1)}%',
                              tone: diffPct >= 0
                                  ? SpaBadgeTone.active
                                  : SpaBadgeTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Đơn vị: Triệu đồng (T7/2026 → T12/2026)',
                          style: SpaTypography.caption,
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 210,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SalaryComboChartPainter(points: points),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: SpaColors.goldSoft,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: SpaColors.goldPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Cột: Lương thực nhận từng tháng',
                                style: SpaTypography.micro,
                              ),
                            ),
                            Container(
                              width: 16,
                              height: 3,
                              color: SpaColors.goldDeep,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Đường: Xu hướng thay đổi',
                                style: SpaTypography.micro,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Chi tiết theo từng tháng',
                    style: SpaTypography.sectionTitle,
                  ),
                  const SizedBox(height: 8),
                  for (final p in points.reversed)
                    SpaCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.monthLabel,
                                    style: SpaTypography.cardTitle),
                                Text(p.note, style: SpaTypography.caption),
                              ],
                            ),
                          ),
                          Text(
                            SpaFormatters.vnd(p.amount),
                            style: SpaTypography.cardTitle.copyWith(
                              color: SpaColors.goldDeep,
                            ),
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

class _MonthlySalaryPoint {
  const _MonthlySalaryPoint({
    required this.shortLabel,
    required this.monthLabel,
    required this.note,
    required this.amount,
  });

  final String shortLabel;
  final String monthLabel;
  final String note;
  final int amount;
}

class _SalaryComboChartPainter extends CustomPainter {
  const _SalaryComboChartPainter({required this.points});
  final List<_MonthlySalaryPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPad = 24.0;
    const bottomPad = 28.0;
    const leftPad = 36.0;
    const rightPad = 12.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    if (chartW <= 0 || chartH <= 0) return;

    final maxVal = points
        .map((p) => p.amount)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();
    final minVal = (points
                .map((p) => p.amount)
                .reduce((a, b) => a < b ? a : b)
                .toDouble() *
            0.75)
        .clamp(0.0, maxVal);
    final ceiling = maxVal * 1.08;
    final span = (ceiling - minVal) <= 0 ? 1.0 : (ceiling - minVal);

    // Đường lưới ngang + nhãn trục Y (triệu đ)
    final gridPaint = Paint()
      ..color = SpaColors.divider
      ..strokeWidth = 1;
    const gridSteps = 3;
    for (var i = 0; i <= gridSteps; i++) {
      final frac = i / gridSteps;
      final y = topPad + chartH * (1 - frac);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final valM = (minVal + span * frac) / 1000000.0;
      final tp = TextPainter(
        text: TextSpan(
          text: '${valM.toStringAsFixed(1)}tr',
          style: const TextStyle(
            fontSize: 9,
            color: SpaColors.textSecondary,
            fontFamily: 'BeVietnamPro',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final slotW = chartW / points.length;
    final barW = (slotW * 0.48).clamp(14.0, 30.0);

    final barFill = Paint()..color = SpaColors.goldSoft;
    final barActiveFill = Paint()..color = SpaColors.goldPrimary.withValues(alpha: 0.45);
    final barBorder = Paint()
      ..color = SpaColors.goldPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final linePoints = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final norm = ((p.amount - minVal) / span).clamp(0.05, 1.0);
      final barH = chartH * norm;
      final cx = leftPad + slotW * (i + 0.5);
      final topY = topPad + chartH - barH;

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, topY, barW, barH),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        i == points.length - 1 ? barActiveFill : barFill,
      );
      canvas.drawRRect(rect, barBorder);

      linePoints.add(Offset(cx, topY));

      // Nhãn trục X (T7 -> T12)
      final xLabel = TextPainter(
        text: TextSpan(
          text: p.shortLabel,
          style: TextStyle(
            fontSize: 10,
            fontWeight:
                i == points.length - 1 ? FontWeight.w700 : FontWeight.w500,
            color: i == points.length - 1
                ? SpaColors.goldDeep
                : SpaColors.textSecondary,
            fontFamily: 'BeVietnamPro',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xLabel.paint(
        canvas,
        Offset(cx - xLabel.width / 2, topPad + chartH + 8),
      );
    }

    // Vẽ đường xu hướng nối đỉnh các cột
    final linePaint = Paint()
      ..color = SpaColors.goldDeep
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(linePoints.first.dx, linePoints.first.dy);
    for (var i = 1; i < linePoints.length; i++) {
      path.lineTo(linePoints[i].dx, linePoints[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Chấm tròn & giá trị trên từng đỉnh
    final dotFill = Paint()..color = SpaColors.cardSurface;
    final dotStroke = Paint()
      ..color = SpaColors.goldDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    for (var i = 0; i < linePoints.length; i++) {
      final pt = linePoints[i];
      canvas.drawCircle(pt, 4.2, dotFill);
      canvas.drawCircle(pt, 4.2, dotStroke);

      final valM = points[i].amount / 1000000.0;
      final valLabel = TextPainter(
        text: TextSpan(
          text: valM.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: SpaColors.textPrimary,
            fontFamily: 'BeVietnamPro',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valLabel.paint(
        canvas,
        Offset(pt.dx - valLabel.width / 2, pt.dy - 16),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SalaryComboChartPainter oldDelegate) =>
      oldDelegate.points != points;
}

// === Màn con 3: Tuyển dụng ===
class _RecruitmentScreen extends StatelessWidget {
  const _RecruitmentScreen();

  @override
  Widget build(BuildContext context) {
    final items = SpaAppScope.of(context).recruitments;
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Thông tin tuyển dụng',
              subtitle: 'Các vị trí đang tuyển tại hệ thống Spa Bảo Thy',
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final r = items[idx];
                  return SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child:
                                  Text(r.title, style: SpaTypography.cardTitle),
                            ),
                            const SpaStatusBadge(
                              label: 'Đang tuyển',
                              tone: SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(r.branchName, style: SpaTypography.caption),
                        const SizedBox(height: 6),
                        Text(
                          r.salaryRange,
                          style: SpaTypography.bodyMedium.copyWith(
                            color: SpaColors.goldDeep,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(r.requirements, style: SpaTypography.bodySecondary),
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

// === Màn con 4: Thông báo / Tin tức / Thông điệp / Nội quy ===
class _InternalContentScreen extends StatelessWidget {
  const _InternalContentScreen({required this.title, required this.kind});

  final String title;
  final InternalContentKind kind;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final items =
        state.internalContents.where((c) => c.kind == kind).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(title: title, subtitle: 'Spa Bảo Thy · Nội bộ'),
            Expanded(
              child: items.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.article_outlined,
                      title: 'Chưa có nội dung',
                      description: 'Các bài viết mới sẽ hiển thị tại đây.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final item = items[idx];
                        return SpaCard(
                          onTap: () {
                            if (item.isUnread) {
                              state.markInternalContentRead(item.id);
                            }
                            showSpaBottomSheet<void>(
                              context: context,
                              title: item.title,
                              subtitle: SpaFormatters.date(item.date),
                              child: Text(item.body, style: SpaTypography.body),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: SpaTypography.cardTitle,
                                    ),
                                  ),
                                  if (item.isUnread)
                                    const SpaStatusBadge(
                                      label: 'Mới',
                                      tone: SpaBadgeTone.error,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.summary,
                                style: SpaTypography.bodySecondary,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                SpaFormatters.date(item.date),
                                style: SpaTypography.micro,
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
