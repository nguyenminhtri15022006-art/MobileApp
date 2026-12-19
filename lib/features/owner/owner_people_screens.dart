import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_before_after_card.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_filter_chips.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/owner_models.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';

/// CS05 (1/7) – Nhân sự toàn spa của Chủ Spa (nhansu1.png & nhansu2.png)
class OwnerStaffManagementScreen extends StatefulWidget {
  const OwnerStaffManagementScreen({super.key});

  @override
  State<OwnerStaffManagementScreen> createState() =>
      _OwnerStaffManagementScreenState();
}

class _OwnerStaffManagementScreenState
    extends State<OwnerStaffManagementScreen> {
  String _branchId = 'all';
  String _statusFilter = 'Tất cả';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);

    final staffAll = state.staffInCurrentScope;
    final filtered = staffAll.where((s) {
      if (_branchId != 'all' && s.branchId != _branchId) return false;
      if (_statusFilter == 'Đang làm' && s.workStatus != 'Đang làm việc') {
        return false;
      }
      if (_statusFilter == 'Tạm nghỉ' && s.workStatus != 'Tạm nghỉ') {
        return false;
      }
      if (_statusFilter == 'Đã nghỉ' && s.workStatus != 'Đã nghỉ') return false;
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch(
        '${s.fullName} ${s.employeeCode} ${s.phone} ${s.position}',
      ).contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Nhân sự toàn spa',
              subtitle: 'OWNER · Tất cả chi nhánh',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: DropdownButtonFormField<String>(
                initialValue: _branchId,
                isExpanded: true,
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text(
                      'Tất cả chi nhánh',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpaTypography.body,
                    ),
                  ),
                  for (final b in state.branches)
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
                  if (v != null) setState(() => _branchId = v);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên, SĐT hoặc mã NV...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SpaFilterChips<String>(
              items: [
                SpaFilterChipItem(
                  value: 'Tất cả',
                  label: 'Tất cả',
                  count: staffAll.length,
                ),
                const SpaFilterChipItem(value: 'Đang làm', label: 'Đang làm'),
                const SpaFilterChipItem(value: 'Tạm nghỉ', label: 'Tạm nghỉ'),
                const SpaFilterChipItem(value: 'Đã nghỉ', label: 'Đã nghỉ'),
              ],
              selected: _statusFilter,
              onSelected: (v) => setState(() => _statusFilter = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'Không tìm thấy nhân sự phù hợp',
                      description: 'Thử đổi chi nhánh hoặc từ khóa tìm kiếm.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final s = filtered[idx];
                        return SpaCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OwnerStaffProfileScreen(staffId: s.id),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: SpaColors.goldTint,
                                child: Text(
                                  s.initials,
                                  style: SpaTypography.bodyMedium.copyWith(
                                    color: SpaColors.goldDeep,
                                    fontWeight: FontWeight.w700,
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
                                            '${s.fullName} · ${s.employeeCode}',
                                            style: SpaTypography.cardTitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SpaStatusBadge(
                                          label: s.workStatus == 'Đang làm việc'
                                              ? 'Đang làm'
                                              : s.workStatus,
                                          tone: s.workStatus == 'Đang làm việc'
                                              ? SpaBadgeTone.active
                                              : SpaBadgeTone.warning,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${s.position} · ${state.branchNameById(s.branchId)} · ${SpaFormatters.vnd(s.hourlyRate)}/giờ',
                                      style: SpaTypography.caption,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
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

class OwnerStaffProfileScreen extends StatelessWidget {
  const OwnerStaffProfileScreen({super.key, required this.staffId});

  final String staffId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final staff = state.allAccounts.firstWhere(
      (a) => a.id == staffId,
      orElse: () => state.staffInCurrentScope.first,
    );
    final history = state
        .ownerChangeLogsByDomain('staff')
        .where((l) => l.targetId == staff.id)
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Hồ sơ nhân viên',
              subtitle: '${staff.employeeCode} · ${state.branchNameById(staff.branchId)}',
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
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: SpaColors.goldTint,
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
                                  Text(
                                    staff.fullName,
                                    style: SpaTypography.sectionTitle,
                                  ),
                                  Text(
                                    '${staff.position} · ${state.branchNameById(staff.branchId)}',
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            SpaStatusBadge(
                              label: staff.workStatus == 'Đang làm việc'
                                  ? 'Đang làm'
                                  : staff.workStatus,
                              tone: SpaBadgeTone.active,
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow('Số điện thoại', staff.phone),
                        _KvRow('Email', staff.email),
                        _KvRow('Ngày vào làm', SpaFormatters.date(staff.joinedDate)),
                        _KvRow('Chuyên môn', staff.skills.join(', ')),
                        _KvRow(
                          'Mức lương hiện tại',
                          '${SpaFormatters.vnd(staff.hourlyRate)}/giờ',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Chỉnh sửa hồ sơ',
                          icon: Icons.edit_outlined,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OwnerStaffEditScreen(staff: staff),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaButton(
                          label: 'Lịch sử (${history.length})',
                          icon: Icons.history_rounded,
                          variant: SpaButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _OwnerStaffHistoryScreen(
                                staff: staff,
                                logs: history,
                              ),
                            ),
                          ),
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

/// nhansu2.png – Chỉnh sửa hồ sơ nhân viên -> Xem trước thay đổi -> Lưu
class OwnerStaffEditScreen extends StatefulWidget {
  const OwnerStaffEditScreen({super.key, required this.staff});

  final AppAccount staff;

  @override
  State<OwnerStaffEditScreen> createState() => _OwnerStaffEditScreenState();
}

class _OwnerStaffEditScreenState extends State<OwnerStaffEditScreen> {
  late String _branchId;
  late String _position;
  late String _workStatus;
  late TextEditingController _rateCtrl;
  final _effectiveCtrl = TextEditingController(text: '01/01/2027');
  final _reasonCtrl = TextEditingController();
  bool _previewMode = false;

  @override
  void initState() {
    super.initState();
    _branchId = widget.staff.branchId;
    _position = widget.staff.position;
    _workStatus = widget.staff.workStatus;
    _rateCtrl = TextEditingController(text: '${widget.staff.hourlyRate}');
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _effectiveCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final newRate =
        int.tryParse(_rateCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            widget.staff.hourlyRate;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: _previewMode ? 'Xem trước thay đổi' : 'Chỉnh sửa hồ sơ',
              subtitle: '${widget.staff.fullName} · ${widget.staff.employeeCode}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  if (!_previewMode) ...[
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
                              for (final b in state.branches)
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
                              if (v != null) setState(() => _branchId = v);
                            },
                          ),
                          const SizedBox(height: 10),
                          const Text('Chức vụ', style: SpaTypography.label),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _position,
                            isExpanded: true,
                            items: const [
                              'Kỹ thuật viên',
                              'Kỹ thuật viên trưởng',
                              'Lễ tân',
                              'Quản lý chi nhánh',
                            ]
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.body,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _position = v);
                            },
                          ),
                          const SizedBox(height: 10),
                          SpaTextField(
                            label: 'Mức lương theo giờ (đ)',
                            controller: _rateCtrl,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 10),
                          const Text('Trạng thái làm việc',
                              style: SpaTypography.label),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _workStatus,
                            isExpanded: true,
                            items: const ['Đang làm việc', 'Tạm nghỉ', 'Đã nghỉ']
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      s,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.body,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _workStatus = v);
                            },
                          ),
                          const SizedBox(height: 10),
                          SpaTextField(
                            label: 'Hiệu lực từ',
                            controller: _effectiveCtrl,
                            requiredField: true,
                          ),
                          const SizedBox(height: 10),
                          SpaTextField(
                            label: 'Lý do chỉnh sửa',
                            controller: _reasonCtrl,
                            requiredField: true,
                            hintText: 'VD: Điều chỉnh theo đánh giá tay nghề...',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SpaButton(
                      label: 'Xem trước thay đổi',
                      icon: Icons.visibility_outlined,
                      onPressed: () {
                        if (_reasonCtrl.text.trim().length < 4) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng nhập lý do chỉnh sửa.'),
                            ),
                          );
                          return;
                        }
                        setState(() => _previewMode = true);
                      },
                    ),
                  ] else ...[
                    SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SpaBeforeAfterRow(
                            label: 'Chức vụ',
                            beforeValue: widget.staff.position,
                            afterValue: _position,
                          ),
                          const SizedBox(height: 8),
                          SpaBeforeAfterRow(
                            label: 'Mức lương',
                            beforeValue:
                                '${SpaFormatters.vnd(widget.staff.hourlyRate)}/giờ',
                            afterValue: '${SpaFormatters.vnd(newRate)}/giờ',
                          ),
                          const Divider(height: 16),
                          _KvRow('Hiệu lực từ', _effectiveCtrl.text),
                          _KvRow('Lý do', _reasonCtrl.text.trim()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const SpaNoticeBanner(
                      message:
                          'Thay đổi này không áp dụng hồi tố cho các kỳ lương đã chốt. Vui lòng kiểm tra lại ca làm tương lai nếu đổi chi nhánh/chức vụ.',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: SpaButton(
                            label: 'Quay lại sửa',
                            variant: SpaButtonVariant.secondary,
                            onPressed: () =>
                                setState(() => _previewMode = false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpaButton(
                            label: 'Lưu thay đổi',
                            icon: Icons.save_outlined,
                            onPressed: () {
                              final err = state.ownerUpdateStaffProfile(
                                updatedStaff: widget.staff.copyWith(
                                  branchId: _branchId,
                                  position: _position,
                                  hourlyRate: newRate,
                                  workStatus: _workStatus,
                                ),
                                effectiveDateLabel: _effectiveCtrl.text,
                                reason: _reasonCtrl.text,
                              );
                              if (err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                                return;
                              }
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Đã lưu hồ sơ nhân viên & ghi nhận lịch sử thay đổi.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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

class _OwnerStaffHistoryScreen extends StatelessWidget {
  const _OwnerStaffHistoryScreen({required this.staff, required this.logs});

  final AppAccount staff;
  final List<OwnerChangeHistoryLog> logs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Lịch sử thay đổi',
              subtitle: '${staff.fullName} · ${staff.employeeCode}',
            ),
            Expanded(
              child: logs.isEmpty
                  ? const SpaEmptyState(
                      icon: Icons.history_rounded,
                      title: 'Chưa có lịch sử chỉnh sửa',
                      description: 'Mọi thay đổi hồ sơ sẽ được lưu vết tại đây.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: logs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final l = logs[idx];
                        return SpaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${l.actorName} · ${SpaFormatters.dateTime(l.timestamp)}',
                                      style: SpaTypography.caption,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: l.actionLabel,
                                    tone: SpaBadgeTone.active,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(l.summary, style: SpaTypography.bodyMedium),
                              if (l.beforeSummary != null &&
                                  l.afterSummary != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '${l.beforeSummary} → ${l.afterSummary}',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                              ],
                              if (l.reason != null)
                                Text(
                                  'Lý do: ${l.reason}',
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
}

/// CS05 (2/7) – Quản lý khách hàng toàn spa (khachhang.png)
class OwnerCustomersScreen extends StatefulWidget {
  const OwnerCustomersScreen({super.key});

  @override
  State<OwnerCustomersScreen> createState() => _OwnerCustomersScreenState();
}

class _OwnerCustomersScreenState extends State<OwnerCustomersScreen> {
  String _segment = 'Tất cả';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final q = SpaFormatters.normalizeSearch(_searchCtrl.text);
    final list = state.customers.where((c) {
      if (_segment == 'VIP' && !c.isVip) return false;
      if (_segment == 'Thành viên' && !c.isMember) return false;
      if (_segment == 'Khách thường' && (c.isVip || c.isMember)) return false;
      if (q.isEmpty) return true;
      return SpaFormatters.normalizeSearch('${c.fullName} ${c.phone}')
          .contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Khách hàng',
              subtitle: 'Danh sách toàn spa · VIP & Thành viên',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: SpaTypography.body,
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên hoặc số điện thoại...',
                  prefixIcon: Icon(Icons.search_rounded, size: 18),
                  isDense: true,
                ),
              ),
            ),
            SpaFilterChips<String>(
              items: const [
                SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
                SpaFilterChipItem(value: 'Khách thường', label: 'Khách thường'),
                SpaFilterChipItem(value: 'VIP', label: 'VIP'),
                SpaFilterChipItem(value: 'Thành viên', label: 'Thành viên'),
              ],
              selected: _segment,
              onSelected: (v) => setState(() => _segment = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final c = list[idx];
                  return SpaCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OwnerCustomerProfileScreen(customer: c),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: SpaColors.goldTint,
                          child: Text(
                            c.initials,
                            style: SpaTypography.bodyMedium.copyWith(
                              color: SpaColors.goldDeep,
                              fontWeight: FontWeight.w700,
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
                                      c.fullName,
                                      style: SpaTypography.cardTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (c.isVip) ...[
                                    const SpaStatusBadge(
                                      label: 'VIP',
                                      tone: SpaBadgeTone.solidGold,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  if (c.isMember)
                                    const SpaStatusBadge(
                                      label: 'Thành viên',
                                      tone: SpaBadgeTone.active,
                                    ),
                                ],
                              ),
                              Text(
                                '${SpaFormatters.maskPhone(c.phone)} · ${c.visitCount} lượt · ${SpaFormatters.vnd(c.totalSpent)}',
                                style: SpaTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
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

class OwnerCustomerProfileScreen extends StatelessWidget {
  const OwnerCustomerProfileScreen({super.key, required this.customer});

  final CustomerProfileRecord customer;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final custBookings = state.scopedBookings
        .where((b) => b.customerName == customer.fullName)
        .toList();
    final custBills = state.scopedBills
        .where((b) => b.customerName == customer.fullName && !b.isDeleted)
        .toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Hồ sơ khách hàng',
              subtitle: 'Chủ Spa · Chi tiết lịch sử & thành viên',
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
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: SpaColors.goldTint,
                              child: Text(
                                customer.initials,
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
                                  Text(
                                    customer.fullName,
                                    style: SpaTypography.sectionTitle,
                                  ),
                                  Text(
                                    SpaFormatters.maskPhone(customer.phone),
                                    style: SpaTypography.caption,
                                  ),
                                ],
                              ),
                            ),
                            if (customer.isVip)
                              const SpaStatusBadge(
                                label: 'VIP',
                                tone: SpaBadgeTone.solidGold,
                              ),
                          ],
                        ),
                        const Divider(height: 16),
                        _KvRow(
                          'Lần đến gần nhất',
                          SpaFormatters.date(customer.lastVisitDate),
                        ),
                        _KvRow('Tổng lượt đến', '${customer.visitCount} lượt'),
                        _KvRow(
                          'Tổng chi tiêu',
                          SpaFormatters.vnd(customer.totalSpent),
                        ),
                      ],
                    ),
                  ),
                  if (customer.isMember) ...[
                    const SizedBox(height: 12),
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
                                  'Chi tiết thành viên (${customer.memberCode ?? ''})',
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                              const SpaStatusBadge(
                                label: 'Đang hiệu lực',
                                tone: SpaBadgeTone.active,
                              ),
                            ],
                          ),
                          const Divider(height: 14),
                          _KvRow('Gói thành viên', customer.memberPackage ?? ''),
                          if (customer.memberStartDate != null &&
                              customer.memberExpiryDate != null)
                            _KvRow(
                              'Thời hạn',
                              '${SpaFormatters.date(customer.memberStartDate!)} → ${SpaFormatters.date(customer.memberExpiryDate!)}',
                            ),
                          const SizedBox(height: 6),
                          const Text('Quyền lợi còn lại',
                              style: SpaTypography.label),
                          for (final b in customer.remainingBenefits)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text('• $b', style: SpaTypography.body),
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
                        Text(
                          'Lịch hẹn & dịch vụ (${custBookings.length})',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 6),
                        if (custBookings.isEmpty)
                          const Text(
                            'Chưa có lịch hẹn mới trong phiên demo.',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final b in custBookings)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${SpaFormatters.dateShort(b.startTime)} · ${b.serviceName}',
                                      style: SpaTypography.body,
                                    ),
                                  ),
                                  SpaStatusBadge(
                                    label: b.statusLabel,
                                    tone: SpaBadgeTone.active,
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
                        Text(
                          'Lịch sử thanh toán (${custBills.length})',
                          style: SpaTypography.cardTitle,
                        ),
                        const SizedBox(height: 6),
                        if (custBills.isEmpty)
                          const Text(
                            'Đã ghi nhận chi tiêu trong kỳ trước.',
                            style: SpaTypography.caption,
                          )
                        else
                          for (final bill in custBills)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${bill.code} · ${bill.serviceSummary}',
                                      style: SpaTypography.body,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    SpaFormatters.vnd(bill.netTotal),
                                    style: SpaTypography.bodyMedium.copyWith(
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
