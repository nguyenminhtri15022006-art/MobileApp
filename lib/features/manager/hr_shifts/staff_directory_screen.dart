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
import '../../../models/spa_models.dart';
import '../../../state/spa_app_state.dart';

/// QL02 – Danh sách nhân viên, Hồ sơ nhân viên & Chỉnh sửa hồ sơ
/// Tham chiếu bố cục: dsnv.png, hosonhanvien.png, chinhsuanv.png (chuyển sang vàng–kem)
/// Ràng buộc QD22/NT46: "Tất cả" chỉ gồm nhân viên thuộc chi nhánh được phân quyền (CN Quận 3).
class StaffDirectoryScreen extends StatefulWidget {
  const StaffDirectoryScreen({
    super.key,
    this.initialStatusFilter = 'all',
  });

  final String initialStatusFilter;

  @override
  State<StaffDirectoryScreen> createState() => _StaffDirectoryScreenState();
}

class _StaffDirectoryScreenState extends State<StaffDirectoryScreen> {
  String _search = '';
  String _roleFilter = 'all'; // all | ktv | lt | ql
  late String _statusFilter; // all | working | upcoming | not_in | off

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatusFilter;
  }

  String _liveStatusOf(AppAccount staff, SpaAppState state) {
    final now = state.demoNow;
    final todayShifts = state.branchAttendanceRecords.where(
      (a) =>
          a.staffId == staff.id &&
          a.date.year == now.year &&
          a.date.month == now.month &&
          a.date.day == now.day,
    );
    if (todayShifts.isEmpty) return 'Nghỉ hôm nay';
    if (todayShifts.any((a) => a.isInProgressAt(now))) return 'Đang làm';
    if (todayShifts.any((a) => !now.isBefore(a.scheduledStart) && a.checkIn == null)) {
      return 'Chưa vào ca';
    }
    if (todayShifts.any((a) => now.isBefore(a.scheduledStart))) {
      return 'Sắp vào ca';
    }
    return 'Đã ra ca';
  }

  String _todayShiftSummary(AppAccount staff, SpaAppState state) {
    final now = state.demoNow;
    final shifts = state.branchAttendanceRecords
        .where(
          (a) =>
              a.staffId == staff.id &&
              a.date.year == now.year &&
              a.date.month == now.month &&
              a.date.day == now.day,
        )
        .toList()
      ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    if (shifts.isEmpty) return 'Không được xếp ca hôm nay';
    return shifts
        .map(
          (s) =>
              '${s.shiftType.label} (${SpaFormatters.time(s.scheduledStart)}–${SpaFormatters.time(s.scheduledEnd)})',
        )
        .join(' · ');
  }

  SpaBadgeTone _toneForStatus(String status) {
    switch (status) {
      case 'Đang làm':
        return SpaBadgeTone.active;
      case 'Sắp vào ca':
        return SpaBadgeTone.warning;
      case 'Chưa vào ca':
        return SpaBadgeTone.error;
      default:
        return SpaBadgeTone.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final manager = state.currentUser!;
    final branchName = state.branchNameById(manager.branchId);
    final allBranchStaff = state.staffInCurrentScope;

    final filtered = allBranchStaff.where((s) {
      if (_roleFilter == 'ktv' && s.role != UserRole.technician) return false;
      if (_roleFilter == 'lt' && s.role != UserRole.receptionist) return false;
      if (_roleFilter == 'ql' && s.role != UserRole.manager) return false;

      final liveStatus = _liveStatusOf(s, state);
      if (_statusFilter == 'working' && liveStatus != 'Đang làm') return false;
      if (_statusFilter == 'upcoming' && liveStatus != 'Sắp vào ca') {
        return false;
      }
      if (_statusFilter == 'not_in' && liveStatus != 'Chưa vào ca') {
        return false;
      }
      if (_statusFilter == 'off' && liveStatus != 'Nghỉ hôm nay') return false;

      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        final matchName = SpaFormatters.normalizeSearch(s.fullName).contains(q);
        final matchPhone = s.phone.contains(q);
        final matchCode = s.employeeCode.toLowerCase().contains(q);
        return matchName || matchPhone || matchCode;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpaSubHeader(
              title: 'Danh sách nhân viên',
              subtitle: 'Điều hành > Nhân sự & ca làm',
              trailing: const SpaStatusBadge(
                label: 'MANAGER',
                tone: SpaBadgeTone.solidGold,
              ),
            ),
            // Banner phạm vi chi nhánh khóa cố định (dsnv.png)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpaSpacing.pagePadding,
                10,
                SpaSpacing.pagePadding,
                8,
              ),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: SpaColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SpaColors.goldBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: SpaColors.goldDeep,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$branchName · Chi nhánh được phân quyền',
                        style: SpaTypography.label.copyWith(
                          color: SpaColors.goldDeep,
                        ),
                      ),
                    ),
                    Text(
                      SpaFormatters.time(state.demoNow),
                      style: SpaTypography.micro,
                    ),
                  ],
                ),
              ),
            ),
            // Ô tìm kiếm tên hoặc SĐT
            Padding(
              padding: SpaSpacing.pageHorizontal,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm tên hoặc số điện thoại...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: SpaColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Hàng filter vai trò
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'all', label: 'Tất cả'),
                SpaFilterChipItem(value: 'ktv', label: 'Kỹ thuật viên'),
                SpaFilterChipItem(value: 'lt', label: 'Lễ tân'),
                SpaFilterChipItem(value: 'ql', label: 'Quản lý'),
              ],
              selected: _roleFilter,
              onSelected: (v) => setState(() => _roleFilter = v),
            ),
            const SizedBox(height: 8),
            // Hàng filter trạng thái theo giờ xem thực tế (QD02/CH04)
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'all', label: 'Mọi trạng thái'),
                SpaFilterChipItem(value: 'working', label: 'Đang làm'),
                SpaFilterChipItem(value: 'upcoming', label: 'Sắp vào ca'),
                SpaFilterChipItem(value: 'not_in', label: 'Chưa vào ca'),
                SpaFilterChipItem(value: 'off', label: 'Nghỉ hôm nay'),
              ],
              selected: _statusFilter,
              onSelected: (v) => setState(() => _statusFilter = v),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SpaSpacing.pagePadding,
                10,
                SpaSpacing.pagePadding,
                6,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Nhân viên (${filtered.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpaTypography.cardTitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Phạm vi: $branchName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpaTypography.micro,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.person_search_outlined,
                      title: 'Không tìm thấy nhân viên',
                      description:
                          'Thử đổi từ khóa hoặc bộ lọc vai trò/trạng thái trong chi nhánh.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        SpaSpacing.pagePadding,
                        2,
                        SpaSpacing.pagePadding,
                        20,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final staff = filtered[idx];
                        final liveStatus = _liveStatusOf(staff, state);
                        return SpaCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  StaffProfileDetailScreen(staffId: staff.id),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 21,
                                backgroundColor: SpaColors.goldSoft,
                                child: Text(
                                  staff.initials,
                                  style: SpaTypography.cardTitle.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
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
                                            staff.fullName,
                                            style: SpaTypography.cardTitle,
                                          ),
                                        ),
                                        SpaStatusBadge(
                                          label: liveStatus,
                                          tone: _toneForStatus(liveStatus),
                                          showDot: true,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${staff.position} · ${staff.employeeCode}',
                                      style: SpaTypography.caption,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _todayShiftSummary(staff, state),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.micro.copyWith(
                                        color: SpaColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 19,
                                color: SpaColors.textSecondary,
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

/// Màn hình Hồ sơ nhân viên (hosonhanvien.png)
class StaffProfileDetailScreen extends StatelessWidget {
  const StaffProfileDetailScreen({super.key, required this.staffId});

  final String staffId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final staff = state.staffInCurrentScope.firstWhere((s) => s.id == staffId);
    final now = state.demoNow;
    final staffShifts = state.attendanceForStaff(staff.id);
    final todayShifts = staffShifts.where(
      (a) =>
          a.date.year == now.year &&
          a.date.month == now.month &&
          a.date.day == now.day,
    );
    final todayShiftText = todayShifts.isEmpty
        ? 'Không được xếp ca hôm nay'
        : todayShifts
            .map(
              (s) =>
                  '${s.shiftType.label} (${SpaFormatters.time(s.scheduledStart)}–${SpaFormatters.time(s.scheduledEnd)})',
            )
            .join(', ');
    final liveStatus = todayShifts.isEmpty
        ? 'Nghỉ hôm nay'
        : todayShifts.any((a) => a.isInProgressAt(now))
            ? 'Đang làm'
            : todayShifts.any((a) => !now.isBefore(a.scheduledStart) && a.checkIn == null)
                ? 'Chưa vào ca'
                : 'Sắp vào ca';

    final staffRequests = state.requestsForStaff(staff.id);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Hồ sơ nhân viên',
              trailing: SpaStatusBadge(
                label: 'MANAGER',
                tone: SpaBadgeTone.solidGold,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  // Header avatar + tên + chức vụ + trạng thái
                  SpaCard(
                    color: SpaColors.surfaceWarm,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: SpaColors.goldSoft,
                          child: Text(
                            staff.initials,
                            style: SpaTypography.sectionTitle.copyWith(
                              color: SpaColors.goldDeep,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(staff.fullName,
                                  style: SpaTypography.sectionTitle),
                              Text(
                                '${staff.position} · ${state.branchNameById(staff.branchId)}',
                                style: SpaTypography.bodySecondary,
                              ),
                              const SizedBox(height: 6),
                              SpaStatusBadge(
                                label: liveStatus,
                                tone: liveStatus == 'Đang làm'
                                    ? SpaBadgeTone.active
                                    : liveStatus == 'Chưa vào ca'
                                        ? SpaBadgeTone.error
                                        : SpaBadgeTone.warning,
                                showDot: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Thông tin cơ bản
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thông tin cơ bản',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _ProfileLine('Họ và tên', staff.fullName),
                        _ProfileLine('Mã nhân viên', staff.employeeCode),
                        _ProfileLine(
                          'Số điện thoại',
                          SpaFormatters.maskPhone(staff.phone),
                        ),
                        _ProfileLine('Email', staff.email),
                        _ProfileLine(
                          'Ngày vào làm',
                          SpaFormatters.date(staff.joinedDate),
                        ),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Trạng thái tài khoản',
                                  style: SpaTypography.bodySecondary),
                            ),
                            SpaStatusBadge(
                              label: staff.isLocked ? 'Đã khóa' : 'Hoạt động',
                              tone: staff.isLocked
                                  ? SpaBadgeTone.error
                                  : SpaBadgeTone.active,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Công việc
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Công việc',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _ProfileLine('Chức vụ', staff.position),
                        _ProfileLine('Trạng thái làm việc', staff.workStatus),
                        _ProfileLine('Ca hôm nay', todayShiftText),
                        if (staff.skills.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          const Text('Chuyên môn',
                              style: SpaTypography.bodySecondary),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: staff.skills
                                .map(
                                  (sk) => SpaStatusBadge(
                                    label: sk,
                                    tone: SpaBadgeTone.neutral,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Theo dõi (Lịch làm việc, Lịch sử chấm công, Yêu cầu đã gửi)
                  SpaCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 4),
                          child: Text('Theo dõi',
                              style: SpaTypography.sectionTitle),
                        ),
                        _TrackRow(
                          icon: Icons.calendar_month_outlined,
                          label: 'Lịch làm việc',
                          countLabel: '${staffShifts.length} ca',
                          onTap: () => _showStaffShiftsSheet(
                            context,
                            staff,
                            staffShifts,
                            now,
                          ),
                        ),
                        const Divider(height: 1),
                        _TrackRow(
                          icon: Icons.history_rounded,
                          label: 'Lịch sử chấm công',
                          countLabel:
                              '${staffShifts.where((s) => !s.scheduledStart.isAfter(now)).length} bản ghi',
                          onTap: () => _showStaffShiftsSheet(
                            context,
                            staff,
                            staffShifts
                                .where((s) => !s.scheduledStart.isAfter(now))
                                .toList(),
                            now,
                          ),
                        ),
                        const Divider(height: 1),
                        _TrackRow(
                          icon: Icons.assignment_outlined,
                          label: 'Yêu cầu đã gửi',
                          countLabel: '${staffRequests.length}',
                          onTap: () => _showStaffRequestsSheet(
                            context,
                            staff,
                            staffRequests,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SpaButton(
                    label: 'Chỉnh sửa hồ sơ',
                    icon: Icons.edit_outlined,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StaffProfileEditScreen(staff: staff),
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

  void _showStaffShiftsSheet(
    BuildContext context,
    AppAccount staff,
    List<AttendanceRecord> shifts,
    DateTime now,
  ) {
    showSpaBottomSheet<void>(
      context: context,
      title: 'Ca làm & chấm công · ${staff.fullName}',
      subtitle: '${shifts.length} bản ghi',
      child: shifts.isEmpty
          ? const SpaEmptyState(
              icon: Icons.calendar_today_outlined,
              title: 'Chưa có ca làm',
              description: 'Nhân viên chưa có lịch ca trong kỳ này.',
            )
          : Column(
              children: shifts.take(8).map((s) {
                return SpaCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  elevated: false,
                  color: SpaColors.backgroundCream,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${SpaFormatters.date(s.date)} · ${s.shiftType.label}',
                              style: SpaTypography.cardTitle,
                            ),
                            Text(
                              'Vào ${s.checkIn != null ? SpaFormatters.time(s.checkIn!) : '--'} · Ra ${s.checkOut != null ? SpaFormatters.time(s.checkOut!) : '--'}',
                              style: SpaTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      SpaStatusBadge(
                        label: s.statusAt(now),
                        tone: s.isMissingCheckOutAt(now)
                            ? SpaBadgeTone.error
                            : SpaBadgeTone.active,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  void _showStaffRequestsSheet(
    BuildContext context,
    AppAccount staff,
    List<StaffRequest> reqs,
  ) {
    showSpaBottomSheet<void>(
      context: context,
      title: 'Yêu cầu đã gửi · ${staff.fullName}',
      child: reqs.isEmpty
          ? const SpaEmptyState(
              icon: Icons.assignment_outlined,
              title: 'Chưa có yêu cầu',
              description: 'Nhân viên chưa gửi yêu cầu nào.',
            )
          : Column(
              children: reqs.map((r) {
                return SpaCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  elevated: false,
                  color: SpaColors.backgroundCream,
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${r.type.label} · ${SpaFormatters.date(r.targetDate)}',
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
                      Text(r.reason, style: SpaTypography.caption),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

/// Màn hình Chỉnh sửa hồ sơ nhân viên (chinhsuanv.png)
class StaffProfileEditScreen extends StatefulWidget {
  const StaffProfileEditScreen({super.key, required this.staff});

  final AppAccount staff;

  @override
  State<StaffProfileEditScreen> createState() => _StaffProfileEditScreenState();
}

class _StaffProfileEditScreenState extends State<StaffProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late String _position;
  late String _workStatus;
  late List<String> _skills;

  static const _availableSkills = [
    'Gội đầu dưỡng sinh',
    'Massage cổ vai gáy',
    'Massage toàn thân',
    'Chăm sóc da cơ bản',
    'Triệt lông công nghệ cao',
    'Phun xăm thẩm mỹ',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.staff.fullName);
    _phoneCtrl = TextEditingController(text: widget.staff.phone);
    _emailCtrl = TextEditingController(text: widget.staff.email);
    _position = widget.staff.position;
    _workStatus = widget.staff.workStatus;
    _skills = List<String>.from(widget.staff.skills);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _addSkillSheet() {
    final remaining =
        _availableSkills.where((s) => !_skills.contains(s)).toList();
    if (remaining.isEmpty) return;
    showSpaBottomSheet<void>(
      context: context,
      title: 'Thêm chuyên môn',
      child: Column(
        children: remaining
            .map(
              (sk) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(sk, style: SpaTypography.bodyMedium),
                trailing: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: SpaColors.goldDeep,
                ),
                onTap: () {
                  setState(() => _skills.add(sk));
                  Navigator.of(context).pop();
                },
              ),
            )
            .toList(),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = SpaAppScope.of(context);
    final updated = widget.staff.copyWith(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      position: _position,
      workStatus: _workStatus,
      skills: _skills,
    );
    final err = state.updateStaffByManager(updated);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã lưu thay đổi hồ sơ ${updated.fullName}.'),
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
              title: 'Chỉnh sửa hồ sơ',
              subtitle: 'Quản lý cập nhật hồ sơ nhân viên trong chi nhánh',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header avatar
                      SpaCard(
                        color: SpaColors.surfaceWarm,
                        elevated: false,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: SpaColors.goldSoft,
                              child: Text(
                                widget.staff.initials,
                                style: SpaTypography.cardTitle.copyWith(
                                  color: SpaColors.goldDeep,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(widget.staff.fullName,
                                      style: SpaTypography.cardTitle),
                                  Text(
                                    '${widget.staff.position} · ${widget.staff.employeeCode}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Thông tin cá nhân
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Thông tin cá nhân',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 10),
                            SpaTextField(
                              label: 'Họ và tên',
                              controller: _nameCtrl,
                              requiredField: true,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Vui lòng nhập họ và tên'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            SpaTextField(
                              label: 'Số điện thoại',
                              controller: _phoneCtrl,
                              requiredField: true,
                              keyboardType: TextInputType.phone,
                              validator: (v) =>
                                  (v == null || v.trim().length < 9)
                                      ? 'Nhập số điện thoại hợp lệ'
                                      : null,
                            ),
                            const SizedBox(height: 10),
                            SpaTextField(
                              label: 'Email',
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 10),
                            SpaTextField(
                              label: 'Ngày vào làm',
                              readOnly: true,
                              controller: TextEditingController(
                                text:
                                    SpaFormatters.date(widget.staff.joinedDate),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Thông tin công việc
                      SpaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Thông tin công việc',
                                style: SpaTypography.sectionTitle),
                            const SizedBox(height: 10),
                            const Text('Chức vụ', style: SpaTypography.label),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: [
                                'Kỹ thuật viên',
                                'Lễ tân',
                                'Quản lý chi nhánh',
                              ].contains(_position)
                                  ? _position
                                  : 'Kỹ thuật viên',
                              items: const [
                                'Kỹ thuật viên',
                                'Lễ tân',
                                'Quản lý chi nhánh',
                              ]
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(p, style: SpaTypography.body),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _position = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text('Chuyên môn',
                                      style: SpaTypography.label),
                                ),
                                TextButton.icon(
                                  onPressed: _addSkillSheet,
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                  label: const Text('Thêm'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: SpaColors.goldDeep,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _skills
                                  .map(
                                    (sk) => InputChip(
                                      label: Text(sk,
                                          style: SpaTypography.caption.copyWith(
                                            color: SpaColors.textPrimary,
                                          )),
                                      backgroundColor: SpaColors.goldTint,
                                      side: const BorderSide(
                                        color: SpaColors.goldBorder,
                                      ),
                                      deleteIconColor: SpaColors.goldDeep,
                                      onDeleted: () =>
                                          setState(() => _skills.remove(sk)),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 12),
                            const Text('Trạng thái làm việc',
                                style: SpaTypography.label),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: _workStatus,
                              items: const [
                                'Đang làm việc',
                                'Tạm nghỉ',
                                'Đã nghỉ việc',
                              ]
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s, style: SpaTypography.body),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _workStatus = v);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const SpaNoticeBanner(
                        message:
                            'Thay đổi chức vụ cập nhật quyền truy cập sau khi lưu. Mức lương cơ bản và chi nhánh thuộc quyền cấu hình của Chủ Spa (QL02).',
                      ),
                      const SizedBox(height: 16),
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
                              label: 'Lưu thay đổi',
                              onPressed: _save,
                            ),
                          ),
                        ],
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

class _ProfileLine extends StatelessWidget {
  const _ProfileLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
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

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.icon,
    required this.label,
    required this.countLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 19, color: SpaColors.goldDeep),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: SpaTypography.bodyMedium)),
            Text(countLabel, style: SpaTypography.caption),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: SpaColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
