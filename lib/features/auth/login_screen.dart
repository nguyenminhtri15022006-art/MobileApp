import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_lotus_motif.dart';
import '../../core/widgets/spa_status_badge.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../models/spa_models.dart';
import '../../state/spa_app_state.dart';
import '../ui_kit_showcase/ui_kit_showcase_screen.dart';
import 'auth_sub_screens.dart';

/// TC01 – Đăng nhập & chọn vai trò trình diễn FE
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController(text: 'ngocanh');
  final _passwordCtrl = TextEditingController(text: '123456');
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final state = SpaAppScope.of(context);
    final err = state.login(_usernameCtrl.text, _passwordCtrl.text);
    if (err != null) {
      setState(() => _error = err);
    }
  }

  void _quickLogin(String user, String pass) {
    _usernameCtrl.text = user;
    _passwordCtrl.text = pass;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SpaWarmWaveBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              SpaSpacing.pagePadding,
              18,
              SpaSpacing.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 6),
                const SpaBrandLogo(),
                const SizedBox(height: 8),
                Text('Spa Bảo Thy', style: SpaTypography.screenTitle),
                const SizedBox(height: 3),
                Text(
                  'Bảo Thy – Đẹp là cuộc sống',
                  style: SpaTypography.bodySecondary,
                ),
                const SizedBox(height: 16),
                SpaCard(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đăng nhập', style: SpaTypography.sectionTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Nhập tài khoản nhân viên hoặc khách hàng để tiếp tục.',
                          style: SpaTypography.caption,
                        ),
                        const SizedBox(height: 14),
                        SpaTextField(
                          label: 'Tên đăng nhập',
                          controller: _usernameCtrl,
                          hintText: 'Nhập tên đăng nhập...',
                          requiredField: true,
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Vui lòng nhập tên đăng nhập'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Mật khẩu',
                          controller: _passwordCtrl,
                          hintText: 'Nhập mật khẩu...',
                          requiredField: true,
                          obscureText: _obscure,
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: SpaColors.textSecondary,
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Vui lòng nhập mật khẩu'
                              : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          SpaNoticeBanner(
                            message: _error!,
                            tone: SpaNoticeTone.error,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: SpaColors.goldDeep,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Quên mật khẩu?',
                              style: SpaTypography.label.copyWith(
                                color: SpaColors.goldDeep,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SpaButton(
                          label: 'Đăng nhập',
                          icon: Icons.login_rounded,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 10),
                        SpaButton(
                          label: 'Khách hàng đăng ký mới',
                          variant: SpaButtonVariant.secondary,
                          icon: Icons.person_add_alt_1_rounded,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const RegisterCustomerScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SpaCard(
                  color: SpaColors.surfaceWarm,
                  elevated: false,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SpaLotusIcon(size: 18, filled: true),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Vào nhanh theo vai trò (Bản FE Demo)',
                              style: SpaTypography.cardTitle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bấm chọn vai trò bất kỳ để kiểm tra giao diện & luồng dữ liệu mô phỏng trong phiên.',
                        style: SpaTypography.caption,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _QuickRoleChip(
                            role: UserRole.receptionist,
                            name: 'Ngọc Anh',
                            onTap: () => _quickLogin('ngocanh', '123456'),
                          ),
                          _QuickRoleChip(
                            role: UserRole.technician,
                            name: 'Mai Linh',
                            onTap: () => _quickLogin('mailinh', '123456'),
                          ),
                          _QuickRoleChip(
                            role: UserRole.manager,
                            name: 'Mai Anh',
                            onTap: () => _quickLogin('maianh', '123456'),
                          ),
                          _QuickRoleChip(
                            role: UserRole.owner,
                            name: 'Bảo Thy',
                            onTap: () => _quickLogin('chuspa', '123456'),
                          ),
                          _QuickRoleChip(
                            role: UserRole.customer,
                            name: 'Thu An',
                            onTap: () => _quickLogin('khachhang', '123456'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () => _quickLogin('hoanganh', 'temp123'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: SpaColors.cardSurface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: SpaColors.warningBorder),
                          ),
                          child: Row(
                            children: [
                              const SpaStatusBadge(
                                label: 'TC01/TC05',
                                tone: SpaBadgeTone.warning,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Thử tài khoản MK tạm: hoanganh / temp123',
                                  style: SpaTypography.caption.copyWith(
                                    color: SpaColors.textPrimary,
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
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SpaButton(
                  label: 'Xem UI Kit & Design System Spa Bảo Thy',
                  variant: SpaButtonVariant.ghost,
                  icon: Icons.palette_outlined,
                  compact: true,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const UiKitShowcaseScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickRoleChip extends StatelessWidget {
  const _QuickRoleChip({
    required this.role,
    required this.name,
    required this.onTap,
  });

  final UserRole role;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: SpaColors.cardSurface,
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          border: Border.all(color: SpaColors.goldBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role.shortLabel,
              style: SpaTypography.label.copyWith(color: SpaColors.goldDeep),
            ),
            Text(name, style: SpaTypography.caption),
          ],
        ),
      ),
    );
  }
}
