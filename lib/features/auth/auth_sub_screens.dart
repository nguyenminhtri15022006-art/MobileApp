import 'package:material_ui/material_ui.dart';
import '../../core/theme/spa_colors.dart';
import '../../core/theme/spa_spacing.dart';
import '../../core/theme/spa_typography.dart';
import '../../core/widgets/spa_button.dart';
import '../../core/widgets/spa_card.dart';
import '../../core/widgets/spa_empty_state.dart';
import '../../core/widgets/spa_mobile_shell.dart';
import '../../core/widgets/spa_text_field.dart';
import '../../state/spa_app_state.dart';

/// TC03 – Khách hàng tự đăng ký tài khoản (luôn gán vai trò Khách hàng)
class RegisterCustomerScreen extends StatefulWidget {
  const RegisterCustomerScreen({super.key});

  @override
  State<RegisterCustomerScreen> createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends State<RegisterCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_phoneCtrl.text.trim().length < 9) {
      setState(() => _error = 'Vui lòng nhập số điện thoại hợp lệ để xác minh.');
      return;
    }
    setState(() {
      _error = null;
      _otpSent = true;
      _otpCtrl.text = '123456';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã gửi mã xác minh mô phỏng: 123456'),
      ),
    );
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (!_otpSent || _otpCtrl.text.trim() != '123456') {
      setState(() => _error = 'Vui lòng xác minh mã OTP (mô phỏng: 123456).');
      return;
    }
    final err = SpaAppScope.of(context).registerCustomer(
      fullName: _nameCtrl.text,
      username: _userCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            const SpaSubHeader(
              title: 'Đăng ký tài khoản khách',
              subtitle: 'Tự động cấp vai trò Khách hàng sau xác minh',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: SpaCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Họ và tên',
                          controller: _nameCtrl,
                          requiredField: true,
                          hintText: 'Nguyễn Thị Lan',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Vui lòng nhập họ và tên'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Tên đăng nhập',
                          controller: _userCtrl,
                          requiredField: true,
                          hintText: 'lannguyen',
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Tối thiểu 4 ký tự'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Số điện thoại',
                          controller: _phoneCtrl,
                          requiredField: true,
                          keyboardType: TextInputType.phone,
                          hintText: '0908xxxxxx',
                          validator: (v) => (v == null || v.trim().length < 9)
                              ? 'Nhập số điện thoại hợp lệ'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Email liên hệ',
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          hintText: 'email@example.com',
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Mật khẩu',
                          controller: _passCtrl,
                          requiredField: true,
                          obscureText: true,
                          hintText: 'Tối thiểu 6 ký tự',
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Mật khẩu tối thiểu 6 ký tự'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: SpaTextField(
                                label: 'Mã xác minh (OTP)',
                                controller: _otpCtrl,
                                requiredField: true,
                                keyboardType: TextInputType.number,
                                hintText: '123456',
                              ),
                            ),
                            const SizedBox(width: 8),
                            SpaButton(
                              label: _otpSent ? 'Gửi lại' : 'Lấy mã',
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              expand: false,
                              onPressed: _sendOtp,
                            ),
                          ],
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          SpaNoticeBanner(
                            message: _error!,
                            tone: SpaNoticeTone.error,
                          ),
                        ],
                        const SizedBox(height: 14),
                        const SpaNoticeBanner(
                          message:
                              'Tài khoản tự đăng ký chỉ có quyền Khách hàng. Tài khoản nhân viên do Quản trị viên cấp.',
                        ),
                        const SizedBox(height: 14),
                        SpaButton(
                          label: 'Xác minh & tạo tài khoản',
                          onPressed: _submit,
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

/// TC04 – Quên mật khẩu (xác minh kênh liên hệ đã đăng ký trước khi đặt lại)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _codeSent = false;
  String? _error;

  @override
  void dispose() {
    _idCtrl.dispose();
    _codeCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (_idCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Nhập tên đăng nhập, SĐT hoặc email đã đăng ký.');
      return;
    }
    setState(() {
      _error = null;
      _codeSent = true;
      _codeCtrl.text = '654321';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mã xác minh đặt lại mật khẩu (mô phỏng): 654321')),
    );
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (!_codeSent || _codeCtrl.text.trim() != '654321') {
      setState(() => _error = 'Mã xác minh sai hoặc đã hết hạn (mô phỏng: 654321).');
      return;
    }
    final err = SpaAppScope.of(context)
        .resetPasswordByUsername(_idCtrl.text, _newPassCtrl.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đặt lại mật khẩu thành công. Vui lòng đăng nhập lại.'),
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
              title: 'Quên mật khẩu',
              subtitle: 'Xác minh kênh liên hệ trước khi đặt lại mật khẩu',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: SpaCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SpaTextField(
                          label: 'Tên đăng nhập / SĐT / Email',
                          controller: _idCtrl,
                          requiredField: true,
                          hintText: 'ngocanh hoặc 0908123248',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Vui lòng nhập thông tin tài khoản'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: SpaTextField(
                                label: 'Mã xác minh',
                                controller: _codeCtrl,
                                requiredField: true,
                                hintText: '654321',
                              ),
                            ),
                            const SizedBox(width: 8),
                            SpaButton(
                              label: _codeSent ? 'Gửi lại' : 'Gửi mã',
                              variant: SpaButtonVariant.secondary,
                              compact: true,
                              expand: false,
                              onPressed: _sendCode,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Mật khẩu mới',
                          controller: _newPassCtrl,
                          requiredField: true,
                          obscureText: true,
                          hintText: 'Tối thiểu 6 ký tự',
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Mật khẩu mới tối thiểu 6 ký tự'
                              : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          SpaNoticeBanner(
                            message: _error!,
                            tone: SpaNoticeTone.error,
                          ),
                        ],
                        const SizedBox(height: 14),
                        const SpaNoticeBanner(
                          message:
                              'Đặt lại mật khẩu không thay đổi vai trò hoặc trạng thái khóa tài khoản (QD16).',
                        ),
                        const SizedBox(height: 14),
                        SpaButton(
                          label: 'Đặt lại mật khẩu',
                          onPressed: _submit,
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

/// TC05 – Đổi mật khẩu (dùng cả khi đã đăng nhập lẫn bắt buộc đổi MK tạm lần đầu)
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({
    super.key,
    this.isForcedFirstLogin = false,
  });

  final bool isForcedFirstLogin;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (_newCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Xác nhận mật khẩu mới chưa khớp.');
      return;
    }
    final err = SpaAppScope.of(context).changePassword(
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đổi mật khẩu thành công.')),
    );
    if (!widget.isForcedFirstLogin) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SpaAppScope.of(context).currentUser;
    return Scaffold(
      backgroundColor: SpaColors.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            if (widget.isForcedFirstLogin)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: SpaColors.divider)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Đổi mật khẩu lần đầu',
                            style: SpaTypography.screenTitle.copyWith(fontSize: 18),
                          ),
                          Text(
                            'Tài khoản ${user?.fullName ?? ''} đang dùng mật khẩu tạm',
                            style: SpaTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => SpaAppScope.of(context).logout(),
                      child: Text(
                        'Đăng xuất',
                        style: SpaTypography.label.copyWith(color: SpaColors.error),
                      ),
                    ),
                  ],
                ),
              )
            else
              const SpaSubHeader(
                title: 'Đổi mật khẩu',
                subtitle: 'Xác minh mật khẩu hiện tại trước khi lưu mật khẩu mới',
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaSpacing.pagePadding),
                child: SpaCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.isForcedFirstLogin) ...[
                          const SpaNoticeBanner(
                            title: 'Bắt buộc bảo mật (TC01/TC05)',
                            message:
                                'Nhân viên đăng nhập bằng mật khẩu tạm (temp123) phải đổi mật khẩu mới trước khi vào màn hình nghiệp vụ.',
                            tone: SpaNoticeTone.warning,
                          ),
                          const SizedBox(height: 14),
                        ],
                        SpaTextField(
                          label: widget.isForcedFirstLogin
                              ? 'Mật khẩu tạm hiện tại'
                              : 'Mật khẩu hiện tại',
                          controller: _currentCtrl,
                          requiredField: true,
                          obscureText: true,
                          hintText: widget.isForcedFirstLogin ? 'temp123' : '••••••',
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Vui lòng nhập mật khẩu hiện tại'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Mật khẩu mới',
                          controller: _newCtrl,
                          requiredField: true,
                          obscureText: true,
                          hintText: 'Tối thiểu 6 ký tự',
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Mật khẩu mới phải từ 6 ký tự'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SpaTextField(
                          label: 'Nhập lại mật khẩu mới',
                          controller: _confirmCtrl,
                          requiredField: true,
                          obscureText: true,
                          hintText: 'Nhập lại mật khẩu mới',
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Vui lòng xác nhận mật khẩu mới'
                              : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          SpaNoticeBanner(
                            message: _error!,
                            tone: SpaNoticeTone.error,
                          ),
                        ],
                        const SizedBox(height: 16),
                        SpaButton(
                          label: 'Lưu mật khẩu mới',
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: _submit,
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
