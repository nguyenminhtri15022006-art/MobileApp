import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/utils/spa_formatters.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_confirm_sheet.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../state/spa_app_state.dart';
import '../auth/auth_sub_screens.dart';
import '../ui_kit_showcase/ui_kit_showcase_screen.dart';

/// B08 – Cá nhân, bảo mật và phiên (theo CaNhan.png, chuyển sang hệ vàng–kem)
class StaffProfileTab extends StatelessWidget {
  const StaffProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;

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
          const Text('Cá nhân', style: SpaTypography.screenTitle),
          const SizedBox(height: 12),
          SpaCard(
            color: SpaColors.surfaceWarm,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: SpaColors.goldSoft,
                  child: Text(
                    user.initials,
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
                      Text(user.fullName, style: SpaTypography.sectionTitle),
                      const SizedBox(height: 2),
                      Text(
                        '${user.position} · ${state.branchNameById(user.branchId)}',
                        style: SpaTypography.bodySecondary,
                      ),
                      const SizedBox(height: 4),
                      SpaStatusBadge(
                        label: 'Mã ${user.employeeCode}',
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
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.badge_outlined,
                  label: 'Thông tin cá nhân và công việc',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _PersonalProfileScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.security_rounded,
                  label: 'Tài khoản và bảo mật',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _AccountSecurityScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Cài đặt thông báo',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _NotificationSettingsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SpaCard(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.language_rounded,
                  label: 'Ngôn ngữ',
                  trailingText: 'Tiếng Việt',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ứng dụng hiện sử dụng Tiếng Việt.'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.feedback_outlined,
                  label: 'Góp ý, báo lỗi',
                  onTap: () => _openFeedbackSheet(context),
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.palette_outlined,
                  label: 'UI Kit & Design System',
                  trailingText: 'Vàng–Kem',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const UiKitShowcaseScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SpaButton(
            label: 'Đăng xuất',
            variant: SpaButtonVariant.danger,
            icon: Icons.logout_rounded,
            onPressed: () async {
              final ok = await showSpaConfirmDialog(
                context: context,
                title: 'Đăng xuất tài khoản?',
                message:
                    'Phiên làm việc hiện tại sẽ kết thúc và quay về màn hình đăng nhập (TC06).',
                confirmLabel: 'Đăng xuất',
                danger: true,
              );
              if (ok && context.mounted) {
                SpaAppScope.of(context).logout();
              }
            },
          ),
        ],
      ),
    );
  }

  void _openFeedbackSheet(BuildContext context) {
    final ctrl = TextEditingController();
    showSpaBottomSheet<void>(
      context: context,
      title: 'Góp ý, báo lỗi',
      subtitle: 'Gửi phản hồi cải thiện ứng dụng Spa Bảo Thy',
      child: Column(
        children: [
          SpaTextField(
            label: 'Nội dung góp ý / mô tả lỗi',
            controller: ctrl,
            requiredField: true,
            maxLines: 3,
            hintText: 'Nhập mô tả chi tiết...',
          ),
          const SizedBox(height: 14),
          SpaButton(
            label: 'Gửi phản hồi',
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã ghi nhận góp ý của bạn.')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: SpaColors.goldDeep),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: SpaTypography.bodyMedium)),
            if (trailingText != null) ...[
              Text(trailingText!, style: SpaTypography.caption),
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

class _PersonalProfileScreen extends StatelessWidget {
  const _PersonalProfileScreen();

  @override
  Widget build(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;

    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Hồ sơ cá nhân',
              subtitle: 'Chỉ được chỉnh sửa thông tin liên hệ cho phép (QD23)',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thông tin cá nhân',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _Line('Họ và tên', user.fullName),
                        _Line('Số điện thoại', SpaFormatters.maskPhone(user.phone)),
                        _Line('Email liên hệ', user.email),
                        const SizedBox(height: 12),
                        SpaButton(
                          label: 'Chỉnh sửa liên hệ',
                          variant: SpaButtonVariant.secondary,
                          compact: true,
                          icon: Icons.edit_outlined,
                          onPressed: () => _openEditContact(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thông tin công việc (chỉ xem)',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _Line('Mã hồ sơ', user.employeeCode),
                        _Line('Bộ phận', user.department),
                        _Line('Chức vụ', user.position),
                        _Line('Cơ sở', state.branchNameById(user.branchId)),
                        _Line('Ngày vào làm', SpaFormatters.date(user.joinedDate)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SpaNoticeBanner(
                    message:
                        'Nhân viên không thể tự thay đổi vai trò, chi nhánh, chức vụ hoặc mức lương (NT52).',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditContact(BuildContext context) {
    final state = SpaAppScope.of(context);
    final user = state.currentUser!;
    final phoneCtrl = TextEditingController(text: user.phone);
    final emailCtrl = TextEditingController(text: user.email);

    showSpaBottomSheet<void>(
      context: context,
      title: 'Cập nhật thông tin liên hệ',
      child: Column(
        children: [
          SpaTextField(
            label: 'Số điện thoại',
            controller: phoneCtrl,
            requiredField: true,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          SpaTextField(
            label: 'Email liên hệ',
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          SpaButton(
            label: 'Lưu thay đổi',
            onPressed: () {
              if (phoneCtrl.text.trim().length < 9) return;
              state.updatePersonalContact(
                phone: phoneCtrl.text,
                email: emailCtrl.text,
              );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã cập nhật thông tin liên hệ.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AccountSecurityScreen extends StatelessWidget {
  const _AccountSecurityScreen();

  @override
  Widget build(BuildContext context) {
    final user = SpaAppScope.of(context).currentUser!;
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Tài khoản và bảo mật',
              subtitle: 'Quản lý đăng nhập & phiên thiết bị',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Đăng nhập', style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _Line('Tên đăng nhập', user.username),
                        _Line('SĐT xác minh', SpaFormatters.maskPhone(user.phone)),
                        const Divider(height: 18),
                        _ProfileRow(
                          icon: Icons.lock_reset_rounded,
                          label: 'Đổi mật khẩu',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ChangePasswordScreen(),
                            ),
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
                        const Text('Thiết bị và phiên',
                            style: SpaTypography.sectionTitle),
                        const SizedBox(height: 10),
                        _Line('Thiết bị hiện tại', 'Flutter Demo · Đang hoạt động'),
                        const SizedBox(height: 10),
                        SpaButton(
                          label: 'Đăng xuất thiết bị khác',
                          variant: SpaButtonVariant.secondary,
                          compact: true,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Đã kết thúc các phiên khác (mô phỏng FE).',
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
          ],
        ),
      ),
    );
  }
}

class _NotificationSettingsScreen extends StatefulWidget {
  const _NotificationSettingsScreen();

  @override
  State<_NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<_NotificationSettingsScreen> {
  late bool _schedule;
  late bool _requests;
  late bool _messages;
  late bool _system;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = SpaAppScope.of(context).currentUser!;
      _schedule = user.notifySchedule;
      _requests = user.notifyRequests;
      _messages = user.notifyMessages;
      _system = user.notifySystem;
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Cài đặt thông báo',
              subtitle: 'Tắt thông báo đẩy không xóa việc hay hội thoại nguồn',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                children: [
                  SpaCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Lịch hẹn và ca làm',
                              style: SpaTypography.bodyMedium),
                          value: _schedule,
                          onChanged: (v) => setState(() => _schedule = v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Yêu cầu cần xử lý',
                              style: SpaTypography.bodyMedium),
                          value: _requests,
                          onChanged: (v) => setState(() => _requests = v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Tin nhắn',
                              style: SpaTypography.bodyMedium),
                          value: _messages,
                          onChanged: (v) => setState(() => _messages = v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Thông báo hệ thống',
                              style: SpaTypography.bodyMedium),
                          value: _system,
                          onChanged: (v) => setState(() => _system = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SpaButton(
                    label: 'Lưu thay đổi',
                    onPressed: () {
                      SpaAppScope.of(context).updateNotificationSettings(
                        schedule: _schedule,
                        requests: _requests,
                        messages: _messages,
                        system: _system,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã lưu cài đặt thông báo.'),
                        ),
                      );
                      Navigator.of(context).pop();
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

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 112,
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
