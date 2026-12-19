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
import '../../../models/manager_ops_models.dart';
import '../../../state/spa_app_state.dart';

/// QL14 (1/2) – Danh sách mẫu công việc & Lịch sử cấu hình (dscv.png)
class WorkTemplatesScreen extends StatefulWidget {
  const WorkTemplatesScreen({super.key});

  @override
  State<WorkTemplatesScreen> createState() => _WorkTemplatesScreenState();
}

class _WorkTemplatesScreenState extends State<WorkTemplatesScreen> {
  int _tab = 0; // 0: Công việc (chỉ mẫu đang áp dụng), 1: Lịch sử cấu hình
  String _search = '';
  String _roleFilter = 'Tất cả';
  String _logFilter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    // Chỉ hiển thị mẫu đang áp dụng ở tab Công việc; mẫu ngừng áp dụng xem trong Lịch sử cấu hình
    final activeAll =
        state.scopedWorkTemplates.where((t) => t.isActive).toList();
    final templates = activeAll.where((t) {
      if (_roleFilter != 'Tất cả' && !t.roles.contains(_roleFilter)) {
        return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = SpaFormatters.normalizeSearch(_search);
        return SpaFormatters.normalizeSearch(t.name).contains(q);
      }
      return true;
    }).toList();

    final logs = state.workTemplateLogs.where((l) {
      if (_logFilter == 'Tất cả') return true;
      return l.actionType == _logFilter;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Danh sách công việc',
              subtitle: '$branchName · Chi nhánh được phân công',
              trailing: SpaButton(
                label: '+ Tạo',
                compact: true,
                expand: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WorkTemplateFormScreen(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Công việc',
                    count: activeAll.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Lịch sử cấu hình',
                    count: state.workTemplateLogs.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            if (_tab == 0) ...[
              Padding(
                padding: SpaSpacing.pageHorizontal,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        onChanged: (v) => setState(() => _search = v),
                        style: SpaTypography.body,
                        decoration: const InputDecoration(
                          hintText: 'Tìm tên công việc...',
                          prefixIcon: Icon(Icons.search_rounded, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _roleFilter,
                        isExpanded: true,
                        items: const ['Tất cả', 'Lễ tân', 'Kỹ thuật viên']
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s,
                                    overflow: TextOverflow.ellipsis,
                                    style: SpaTypography.caption.copyWith(
                                      color: SpaColors.textPrimary,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _roleFilter = v);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: templates.isEmpty
                    ? const SpaEmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'Chưa có mẫu công việc đang áp dụng',
                        description:
                            'Các mẫu đã ngừng áp dụng được lưu trong tab Lịch sử cấu hình. Bấm + Tạo để thêm mẫu mới.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        itemCount: templates.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final t = templates[idx];
                          return SpaCard(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    WorkTemplateDetailScreen(templateId: t.id),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t.name,
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const SpaStatusBadge(
                                      label: 'Đang áp dụng',
                                      tone: SpaBadgeTone.active,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${t.roles.join(' · ')} · Yêu cầu ${t.requiredPhotos} ảnh bằng chứng · ${t.samplePhotoLabels.length} ảnh mẫu',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.goldDeep,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  t.instructions,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SpaTypography.bodySecondary,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ] else ...[
              SpaFilterChips<String>(
                items: const [
                  SpaFilterChipItem(value: 'Tất cả', label: 'Tất cả'),
                  SpaFilterChipItem(value: 'Tạo mẫu', label: 'Tạo mẫu'),
                  SpaFilterChipItem(value: 'Sửa', label: 'Sửa'),
                  SpaFilterChipItem(
                    value: 'Ngừng áp dụng',
                    label: 'Ngừng áp dụng',
                  ),
                  SpaFilterChipItem(value: 'Kích hoạt', label: 'Kích hoạt'),
                ],
                selected: _logFilter,
                onSelected: (v) => setState(() => _logFilter = v),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: logs.isEmpty
                    ? const SpaEmptyState(
                        icon: Icons.history_rounded,
                        title: 'Chưa có lịch sử cấu hình',
                        description:
                            'Các thao tác tạo, sửa và ngừng áp dụng mẫu công việc sẽ hiển thị tại đây.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        itemCount: logs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final l = logs[idx];
                          return SpaCard(
                            padding: const EdgeInsets.all(12),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    WorkTemplateLogDetailScreen(log: l),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SpaStatusBadge(
                                      label: l.actionType,
                                      tone: l.actionType == 'Ngừng áp dụng'
                                          ? SpaBadgeTone.warning
                                          : SpaBadgeTone.active,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l.templateName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: SpaTypography.cardTitle,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: SpaColors.textSecondary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(l.description,
                                    style: SpaTypography.bodySecondary),
                                const SizedBox(height: 3),
                                Text(
                                  '${l.actorName} · ${SpaFormatters.dateTime(l.timestamp)} · Chạm để xem chi tiết',
                                  style: SpaTypography.micro,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class WorkTemplateLogDetailScreen extends StatelessWidget {
  const WorkTemplateLogDetailScreen({super.key, required this.log});
  final WorkTemplateLog log;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    WorkTemplate? linked;
    for (final t in state.scopedWorkTemplates) {
      if (log.templateId != null && t.id == log.templateId) {
        linked = t;
        break;
      }
      if (t.name == log.templateName) {
        linked = t;
        break;
      }
    }

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết lịch sử cấu hình',
              subtitle: log.id,
              trailing: SpaStatusBadge(
                label: log.actionType,
                tone: log.actionType == 'Ngừng áp dụng'
                    ? SpaBadgeTone.warning
                    : SpaBadgeTone.active,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(log.templateName, style: SpaTypography.sectionTitle),
                        const SizedBox(height: 8),
                        _LineKV('Thao tác', log.actionType),
                        _LineKV('Người thực hiện', log.actorName),
                        _LineKV('Thời điểm', SpaFormatters.dateTime(log.timestamp)),
                        const Divider(height: 18),
                        const Text('Mô tả thay đổi',
                            style: SpaTypography.caption),
                        const SizedBox(height: 4),
                        Text(log.description, style: SpaTypography.body),
                      ],
                    ),
                  ),
                  if (linked != null) ...[
                    const SizedBox(height: 12),
                    SpaCard(
                      color: SpaColors.surfaceWarm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Thông tin mẫu công việc hiện tại',
                                  style: SpaTypography.sectionTitle,
                                ),
                              ),
                              SpaStatusBadge(
                                label: linked.isActive
                                    ? 'Đang áp dụng'
                                    : 'Ngừng áp dụng',
                                tone: linked.isActive
                                    ? SpaBadgeTone.active
                                    : SpaBadgeTone.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(linked.instructions, style: SpaTypography.body),
                          const Divider(height: 18),
                          _LineKV(
                            'Ảnh bằng chứng bắt buộc',
                            '${linked.requiredPhotos} ảnh',
                          ),
                          _LineKV('Chức vụ áp dụng', linked.roles.join(' · ')),
                          _LineKV(
                            'Hạn trước hết ca',
                            '${linked.deadlineBeforeShiftEndMinutes} phút',
                          ),
                          _LineKV(
                            'Quản lý duyệt kết quả',
                            linked.requiresManagerApproval
                                ? 'Bắt buộc duyệt'
                                : 'Tự ghi nhận',
                          ),
                          if (linked.samplePhotoLabels.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text('Ảnh mẫu đính kèm',
                                style: SpaTypography.label),
                            const SizedBox(height: 6),
                            _SamplePhotosWrap(labels: linked.samplePhotoLabels),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!linked.isActive)
                      SpaButton(
                        label: 'Áp dụng lại mẫu công việc này',
                        icon: Icons.restart_alt_rounded,
                        onPressed: () {
                          state.toggleWorkTemplateStatus(linked!.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Đã kích hoạt lại mẫu công việc — hiển thị lại ở tab Công việc.',
                              ),
                            ),
                          );
                          Navigator.of(context).pop();
                        },
                      )
                    else
                      SpaButton(
                        label: 'Mở trang chi tiết mẫu công việc',
                        variant: SpaButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WorkTemplateDetailScreen(
                              templateId: linked!.id,
                            ),
                          ),
                        ),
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

class WorkTemplateDetailScreen extends StatelessWidget {
  const WorkTemplateDetailScreen({super.key, required this.templateId});
  final String templateId;

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final t = state.scopedWorkTemplates.firstWhere((e) => e.id == templateId);
    final branchName = state.branchNameById(t.branchId);

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Chi tiết công việc',
              trailing: SpaStatusBadge(
                label: t.isActive ? 'Đang áp dụng' : 'Ngừng áp dụng',
                tone: t.isActive ? SpaBadgeTone.active : SpaBadgeTone.neutral,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name, style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        const Text('Hướng dẫn thực hiện',
                            style: SpaTypography.caption),
                        const SizedBox(height: 4),
                        Text(t.instructions, style: SpaTypography.body),
                        const Divider(height: 20),
                        _LineKV('Ảnh bằng chứng bắt buộc', '${t.requiredPhotos} ảnh'),
                        _LineKV('Chức vụ áp dụng', t.roles.join(' · ')),
                        _LineKV('Chi nhánh áp dụng', '$branchName (cố định)'),
                        _LineKV(
                          'Thời hạn trước hết ca',
                          '${t.deadlineBeforeShiftEndMinutes} phút',
                        ),
                        _LineKV(
                          'Quản lý duyệt kết quả',
                          t.requiresManagerApproval ? 'Bắt buộc duyệt' : 'Tự ghi nhận',
                        ),
                        if (t.samplePhotoLabels.isNotEmpty) ...[
                          const Divider(height: 20),
                          Text(
                            'Ảnh mẫu minh họa (${t.samplePhotoLabels.length})',
                            style: SpaTypography.label,
                          ),
                          const SizedBox(height: 8),
                          _SamplePhotosWrap(labels: t.samplePhotoLabels),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SpaButton(
                          label: 'Chỉnh sửa',
                          variant: SpaButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  WorkTemplateFormScreen(existing: t),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SpaButton(
                          label: t.isActive ? 'Ngừng áp dụng' : 'Áp dụng lại',
                          variant: t.isActive
                              ? SpaButtonVariant.danger
                              : SpaButtonVariant.primary,
                          onPressed: () {
                            final wasActive = t.isActive;
                            state.toggleWorkTemplateStatus(t.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  wasActive
                                      ? 'Đã ngừng áp dụng — mẫu công việc đã chuyển sang tab Lịch sử cấu hình.'
                                      : 'Đã kích hoạt lại mẫu công việc.',
                                ),
                              ),
                            );
                            if (wasActive) {
                              Navigator.of(context).pop();
                            }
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

class WorkTemplateFormScreen extends StatefulWidget {
  const WorkTemplateFormScreen({super.key, this.existing});
  final WorkTemplate? existing;

  @override
  State<WorkTemplateFormScreen> createState() => _WorkTemplateFormScreenState();
}

class _WorkTemplateFormScreenState extends State<WorkTemplateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _instCtrl;
  late int _photos;
  late int _deadlineMins;
  late bool _requiresApproval;
  late Set<String> _roles;
  late List<String> _samplePhotos;

  static const _photoPresets = [
    'Ảnh mẫu: Toàn cảnh giường sạch',
    'Ảnh mẫu: Quầy lễ tân chuẩn',
    'Ảnh mẫu: Khay tinh dầu ngăn nắp',
    'Ảnh mẫu: Tủ hấp khăn chuẩn nhiệt độ',
    'Ảnh mẫu: Khu vực gội đầu dưỡng sinh',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _instCtrl = TextEditingController(text: e?.instructions ?? '');
    _photos = e?.requiredPhotos ?? 2;
    _deadlineMins = e?.deadlineBeforeShiftEndMinutes ?? 30;
    _requiresApproval = e?.requiresManagerApproval ?? true;
    _roles = Set<String>.from(e?.roles ?? const ['Lễ tân', 'Kỹ thuật viên']);
    _samplePhotos = List<String>.from(e?.samplePhotoLabels ?? const []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _instCtrl.dispose();
    super.dispose();
  }

  void _openAddPhotoPicker() {
    final customCtrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Thêm ảnh mẫu hướng dẫn',
      subtitle: 'Chụp ảnh minh họa hoặc chọn từ thư viện mẫu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpaButton(
            label: 'Chụp ảnh trực tiếp (Camera mô phỏng)',
            icon: Icons.camera_alt_outlined,
            compact: true,
            onPressed: () {
              final nextNum = _samplePhotos.length + 1;
              setState(() {
                _samplePhotos.add('Ảnh chụp trực tiếp #$nextNum');
              });
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
          const Text('Hoặc chọn nhanh từ thư viện mẫu:',
              style: SpaTypography.label),
          const SizedBox(height: 6),
          for (final preset in _photoPresets)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.photo_library_outlined,
                size: 18,
                color: SpaColors.goldDeep,
              ),
              title: Text(preset, style: SpaTypography.body),
              trailing: const Icon(Icons.add_circle_outline_rounded, size: 18),
              onTap: () {
                if (!_samplePhotos.contains(preset)) {
                  setState(() => _samplePhotos.add(preset));
                }
                Navigator.of(context).pop();
              },
            ),
          const Divider(height: 18),
          SpaTextField(
            label: 'Hoặc đặt tên ảnh tự nhập',
            controller: customCtrl,
            hintText: 'VD: Góc kệ mỹ phẩm sau khi lau dọn',
          ),
          const SizedBox(height: 10),
          SpaButton(
            label: 'Thêm ảnh từ mô tả',
            variant: SpaButtonVariant.secondary,
            compact: true,
            onPressed: () {
              final label = customCtrl.text.trim();
              if (label.isNotEmpty) {
                setState(() => _samplePhotos.add('Ảnh mẫu: $label'));
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _roles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nhập đủ thông tin và chọn ít nhất 1 chức vụ.'),
        ),
      );
      return;
    }
    SpaAppScope.of(context).saveWorkTemplate(
      existing: widget.existing,
      name: _nameCtrl.text,
      instructions: _instCtrl.text,
      requiredPhotos: _photos,
      roles: _roles.toList(),
      deadlineBeforeShiftEndMinutes: _deadlineMins,
      requiresManagerApproval: _requiresApproval,
      samplePhotoLabels: _samplePhotos,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu mẫu công việc vào chi nhánh.')),
    );
    Navigator.of(context).pop();
  }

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
              title: widget.existing == null
                  ? 'Tạo công việc'
                  : 'Chỉnh sửa công việc',
              subtitle: '$branchName · Khóa chi nhánh',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: Form(
                  key: _formKey,
                  child: SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Tên mẫu công việc',
                          controller: _nameCtrl,
                          requiredField: true,
                          hintText: 'VD: Chụp ảnh vệ sinh phòng cuối ca',
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Vui lòng nhập tên công việc'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Hướng dẫn thực hiện',
                          controller: _instCtrl,
                          requiredField: true,
                          maxLines: 3,
                          maxLength: 500,
                          validator: (v) => (v == null || v.trim().length < 6)
                              ? 'Nhập hướng dẫn chi tiết'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        const Text('Ảnh bằng chứng bắt buộc *',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: _photos,
                          isExpanded: true,
                          items: const [0, 1, 2, 3]
                              .map((n) => DropdownMenuItem(
                                    value: n,
                                    child: Text(
                                      n == 0 ? 'Không bắt buộc' : '$n ảnh',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.body,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _photos = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Ảnh mẫu minh họa (${_samplePhotos.length})',
                                style: SpaTypography.label,
                              ),
                            ),
                            SpaButton(
                              label: '+ Thêm ảnh',
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              expand: false,
                              icon: Icons.add_a_photo_outlined,
                              onPressed: _openAddPhotoPicker,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_samplePhotos.isEmpty)
                          Text(
                            'Chưa đính kèm ảnh mẫu. Bấm "+ Thêm ảnh" để chụp hoặc chọn ảnh minh họa cho nhân viên.',
                            style: SpaTypography.caption,
                          )
                        else
                          _SamplePhotosWrap(
                            labels: _samplePhotos,
                            onRemove: (idx) =>
                                setState(() => _samplePhotos.removeAt(idx)),
                          ),
                        const SizedBox(height: 12),
                        const Text('Chức vụ áp dụng *',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: ['Lễ tân', 'Kỹ thuật viên'].map((r) {
                            final selected = _roles.contains(r);
                            return FilterChip(
                              label: Text(r, style: SpaTypography.caption),
                              selected: selected,
                              selectedColor: SpaColors.goldSoft,
                              checkmarkColor: SpaColors.goldDeep,
                              onSelected: (v) {
                                setState(() {
                                  if (v) {
                                    _roles.add(r);
                                  } else {
                                    _roles.remove(r);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Chi nhánh áp dụng (không thể đổi)',
                          readOnly: true,
                          controller: TextEditingController(text: branchName),
                        ),
                        const SizedBox(height: 12),
                        const Text('Thời hạn trước khi hết ca *',
                            style: SpaTypography.label),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: _deadlineMins,
                          isExpanded: true,
                          items: const [15, 30, 45, 60]
                              .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(
                                      '$m phút',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpaTypography.body,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _deadlineMins = v);
                          },
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Quản lý duyệt kết quả',
                              style: SpaTypography.bodyMedium),
                          value: _requiresApproval,
                          onChanged: (v) =>
                              setState(() => _requiresApproval = v),
                        ),
                        const SizedBox(height: 12),
                        SpaButton(
                          label: 'Lưu công việc',
                          onPressed: _save,
                        ),
                      ],
                    ),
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

/// QL14 (2/2) – Giao việc tự động & Kết quả thực hiện (giaoviectudong.png)
class _SamplePhotosWrap extends StatelessWidget {
  const _SamplePhotosWrap({required this.labels, this.onRemove});

  final List<String> labels;
  final void Function(int index)? onRemove;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(labels.length, (i) {
        return Container(
          constraints: const BoxConstraints(maxWidth: 164),
          padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
          decoration: BoxDecoration(
            color: SpaColors.surfaceWarm,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: SpaColors.goldBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_outlined,
                size: 16,
                color: SpaColors.goldDeep,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  labels[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.micro.copyWith(
                    color: SpaColors.textPrimary,
                  ),
                ),
              ),
              if (onRemove != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => onRemove!(i),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: SpaColors.error,
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class AutoAssignScreen extends StatefulWidget {
  const AutoAssignScreen({super.key});

  @override
  State<AutoAssignScreen> createState() => _AutoAssignScreenState();
}

class _AutoAssignScreenState extends State<AutoAssignScreen> {
  int _tab = 0; // 0: Lịch giao việc, 1: Kết quả thực hiện
  String _execStatusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final branchName = state.branchNameById(state.currentUser!.branchId);
    final schedules = state.scopedAutoAssignSchedules;
    final results = state.scopedTaskExecutions.where((r) {
      if (_execStatusFilter == 'pending') {
        return r.status == TaskExecStatus.pendingReview;
      }
      if (_execStatusFilter == 'approved') {
        return r.status == TaskExecStatus.approved;
      }
      if (_execStatusFilter == 'not_done') {
        return r.status == TaskExecStatus.notDone ||
            r.status == TaskExecStatus.redoRequested;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            SpaSubHeader(
              title: 'Giao việc tự động',
              subtitle: 'Điều hành > Công việc · $branchName',
              trailing: _tab == 0
                  ? SpaButton(
                      label: '+ Lịch giao',
                      compact: true,
                      expand: false,
                      onPressed: () => _openCreateScheduleFlow(context),
                    )
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SpaSegmentedTabs<int>(
                items: [
                  SpaFilterChipItem(
                    value: 0,
                    label: 'Lịch giao việc',
                    count: schedules.length,
                  ),
                  SpaFilterChipItem(
                    value: 1,
                    label: 'Kết quả thực hiện',
                    count: state.scopedTaskExecutions.length,
                  ),
                ],
                selected: _tab,
                onSelected: (v) => setState(() => _tab = v),
              ),
            ),
            if (_tab == 0)
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: schedules.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    if (idx == schedules.length) {
                      return const SpaNoticeBanner(
                        message:
                            'Hệ thống tự chống trùng việc khi 1 nhân viên đảm nhận 2 vai trò trong cùng ca (QL14).',
                      );
                    }
                    final s = schedules[idx];
                    return SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.templateName,
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              SpaStatusBadge(
                                label: s.isRunning ? 'Đang chạy' : 'Tạm dừng',
                                tone: s.isRunning
                                    ? SpaBadgeTone.active
                                    : SpaBadgeTone.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${s.rolesLabel} · ${s.assigneeCount} người · ${s.frequencyLabel}',
                            style: SpaTypography.caption,
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: SpaButton(
                              label: s.isRunning ? 'Tạm dừng' : 'Kích hoạt',
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              expand: false,
                              onPressed: () =>
                                  state.toggleAutoAssignSchedule(s.id),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            else ...[
              SpaFilterChips<String>(
                items: const [
                  SpaFilterChipItem(value: 'all', label: 'Tất cả'),
                  SpaFilterChipItem(value: 'pending', label: 'Chờ duyệt'),
                  SpaFilterChipItem(value: 'approved', label: 'Đã duyệt'),
                  SpaFilterChipItem(value: 'not_done', label: 'Chưa làm/Làm lại'),
                ],
                selected: _execStatusFilter,
                onSelected: (v) => setState(() => _execStatusFilter = v),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final r = results[idx];
                    return SpaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${r.staffName} (${r.staffRole})',
                                  style: SpaTypography.cardTitle,
                                ),
                              ),
                              SpaStatusBadge(
                                label: r.status.label,
                                tone: r.status == TaskExecStatus.approved
                                    ? SpaBadgeTone.solidGold
                                    : r.status == TaskExecStatus.pendingReview
                                        ? SpaBadgeTone.warning
                                        : SpaBadgeTone.error,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${r.templateName} · ${r.shiftLabel}',
                            style: SpaTypography.bodySecondary,
                          ),
                          if (r.submittedAtLabel != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(
                                r.photoCount,
                                (i) => Container(
                                  width: 66,
                                  height: 48,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: SpaColors.surfaceWarm,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: SpaColors.goldBorder),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.photo_camera_outlined,
                                        size: 16,
                                        color: SpaColors.goldDeep,
                                      ),
                                      Text('Ảnh ${i + 1}',
                                          style: SpaTypography.micro),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Đã gửi lúc ${r.submittedAtLabel}',
                              style: SpaTypography.micro,
                            ),
                          ],
                          if (r.redoReason != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Lý do làm lại: ${r.redoReason}',
                              style: SpaTypography.caption
                                  .copyWith(color: SpaColors.error),
                            ),
                          ],
                          if (r.status == TaskExecStatus.pendingReview) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: SpaButton(
                                    label: 'Yêu cầu làm lại',
                                    variant: SpaButtonVariant.danger,
                                    compact: true,
                                    onPressed: () =>
                                        _openRedoReasonSheet(context, r),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SpaButton(
                                    label: 'Duyệt',
                                    compact: true,
                                    onPressed: () {
                                      state.reviewTaskExecution(
                                        resultId: r.id,
                                        approve: true,
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Đã duyệt kết quả của ${r.staffName}.',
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
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openRedoReasonSheet(BuildContext context, TaskExecutionResult r) {
    final ctrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Yêu cầu làm lại',
      subtitle: '${r.staffName} · ${r.templateName}',
      child: Column(
        children: [
          SpaTextField(
            label: 'Lý do yêu cầu làm lại',
            controller: ctrl,
            requiredField: true,
            maxLines: 2,
            hintText: 'VD: Ảnh 2 bị mờ, cần chụp rõ góc giường gội...',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Gửi yêu cầu làm lại',
            variant: SpaButtonVariant.danger,
            onPressed: () {
              if (ctrl.text.trim().length < 4) return;
              SpaAppScope.of(context).reviewTaskExecution(
                resultId: r.id,
                approve: false,
                redoReason: ctrl.text,
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _openCreateScheduleFlow(BuildContext context) {
    final state = SpaAppScope.of(context);
    final activeTemplates =
        state.scopedWorkTemplates.where((t) => t.isActive).toList();
    if (activeTemplates.isEmpty) return;

    WorkTemplate selectedTpl = activeTemplates.first;
    String freq = 'Mỗi ca được xếp';
    bool previewMode = false;

    showSpaBottomSheet<void>(
      context: context,
      title: 'Tạo lịch giao việc tự động',
      subtitle: 'Chọn mẫu → Xem trước & kích hoạt',
      child: StatefulBuilder(
        builder: (ctx, setSheet) {
          if (previewMode) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpaCard(
                  color: SpaColors.surfaceWarm,
                  elevated: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selectedTpl.name, style: SpaTypography.cardTitle),
                      Text(
                        'Vai trò: ${selectedTpl.roles.join(' + ')} · $freq',
                        style: SpaTypography.caption,
                      ),
                      Text(
                        'Tạo việc ${selectedTpl.deadlineBeforeShiftEndMinutes}p trước hết ca · Yêu cầu ${selectedTpl.requiredPhotos} ảnh',
                        style: SpaTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const SpaNoticeBanner(
                  message:
                      'Chống trùng việc tự động: mỗi nhân viên chỉ nhận tối đa 1 việc cho cùng mẫu trong 1 ca.',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SpaButton(
                        label: 'Quay lại',
                        variant: SpaButtonVariant.secondary,
                        compact: true,
                        onPressed: () => setSheet(() => previewMode = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SpaButton(
                        label: 'Lưu & kích hoạt',
                        compact: true,
                        onPressed: () {
                          state.createAutoAssignSchedule(
                            template: selectedTpl,
                            rolesLabel: selectedTpl.roles.join(' + '),
                            assigneeCount: 4,
                            frequencyLabel: freq,
                          );
                          Navigator.of(ctx).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Chọn mẫu công việc *', style: SpaTypography.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<WorkTemplate>(
                initialValue: selectedTpl,
                isExpanded: true,
                items: activeTemplates
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.name,
                            overflow: TextOverflow.ellipsis,
                            style: SpaTypography.body,
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheet(() => selectedTpl = v);
                },
              ),
              const SizedBox(height: 12),
              const Text('Tần suất giao việc *', style: SpaTypography.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: freq,
                isExpanded: true,
                items: const ['Mỗi ca được xếp', 'Mỗi ca sáng (Ca 1)', 'Mỗi ca chiều (Ca 2)']
                    .map((f) => DropdownMenuItem(
                          value: f,
                          child: Text(
                            f,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpaTypography.body,
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheet(() => freq = v);
                },
              ),
              const SizedBox(height: 14),
              SpaButton(
                label: 'Xem trước',
                onPressed: () => setSheet(() => previewMode = true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LineKV extends StatelessWidget {
  const _LineKV(this.k, this.v);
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
