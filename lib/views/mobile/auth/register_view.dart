import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../services/auth_service.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});
  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  // --- PHẦN LOGIC GỐC CỦA BẠN (GIỮ NGUYÊN) ---
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  final _auth = AuthService();

  // Thêm state cho việc ẩn/hiện mật khẩu
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _show(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pass.text != _confirm.text) {
      return _show('Mật khẩu nhập lại không khớp.');
    }
    setState(() => _loading = true);
    try {
      await _auth.signUp(
        email: _email.text.trim(),
        password: _pass.text,
        displayName: _name.text.trim(),
      );
      if (!mounted) return;
      _show('Đăng ký thành công. Vui lòng kiểm tra email để xác thực.');
      Navigator.pop(context); // quay lại Login
    } catch (e) {
      _show(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  // --- KẾT THÚC PHẦN LOGIC GỐC ---

  @override
  Widget build(BuildContext context) {
    // --- GIAO DIỆN MỚI ĐƯỢC TÍCH HỢP VÀO ĐÂY ---
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 40.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeader(),
                  const SizedBox(height: 32.0),
                  _buildRegisterForm(),
                  const SizedBox(height: 24.0),
                  _buildRegisterButton(),
                  const SizedBox(height: 16.0),
                  _buildTermsText(),
                  const SizedBox(height: 32.0),
                  _buildLoginLink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9), // Light green background
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: Color(0xFF4CAF50), // Main green color
            size: 40.0,
          ),
        ),
        const SizedBox(height: 24.0),
        const Text(
          'Tạo tài khoản mới',
          style: TextStyle(
            fontSize: 28.0,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          'Bắt đầu quản lý tài chính của bạn.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name Field
        _buildTextField(
          label: 'Họ và Tên',
          controller: _name,
          hint: 'Nhập họ và tên',
          keyboardType: TextInputType.text,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Vui lòng nhập họ và tên'
              : null,
        ),
        const SizedBox(height: 16.0),
        // Email Field
        _buildTextField(
          label: 'Email hoặc Số điện thoại',
          controller: _email,
          hint: 'Nhập email hoặc số điện thoại của bạn',
          keyboardType: TextInputType.emailAddress,
          validator: (v) =>
              (v == null || !v.contains('@')) ? 'Email không hợp lệ' : null,
        ),
        const SizedBox(height: 16.0),
        // Password Field
        _buildTextField(
          label: 'Mật khẩu',
          controller: _pass,
          hint: 'Nhập mật khẩu',
          isPassword: true,
          isPasswordVisible: _isPasswordVisible,
          onVisibilityToggle: () =>
              setState(() => _isPasswordVisible = !_isPasswordVisible),
          validator: (v) => (v == null || v.length < 6)
              ? 'Mật khẩu phải có ít nhất 6 ký tự'
              : null,
        ),
        const SizedBox(height: 16.0),
        // Confirm Password Field
        _buildTextField(
          label: 'Xác nhận mật khẩu',
          controller: _confirm,
          hint: 'Nhập lại mật khẩu của bạn',
          isPassword: true,
          isPasswordVisible: _isConfirmPasswordVisible,
          onVisibilityToggle: () => setState(
            () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
          ),
          validator: (v) => (v == null || v.length < 6)
              ? 'Mật khẩu phải có ít nhất 6 ký tự'
              : null,
        ),
      ],
    );
  }

  // Helper widget để tránh lặp code cho TextFormField
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required FormFieldValidator<String> validator,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool isPasswordVisible = false,
    VoidCallback? onVisibilityToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword && !isPasswordVisible,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey[400],
                    ),
                    onPressed: onVisibilityToggle,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return ElevatedButton(
      onPressed: _loading ? null : _register,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2E7D32), // Darker Green
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        elevation: 2,
      ),
      child: _loading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Colors.white,
              ),
            )
          : const Text(
              'Đăng ký',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
    );
  }

  Widget _buildTermsText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
          children: [
            const TextSpan(text: 'Bằng việc đăng ký, bạn đồng ý với '),
            TextSpan(
              text: 'Điều khoản dịch vụ',
              style: const TextStyle(
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  // TODO: Mở link Điều khoản dịch vụ
                },
            ),
            const TextSpan(text: ' và '),
            TextSpan(
              text: 'Chính sách bảo mật',
              style: const TextStyle(
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  // TODO: Mở link Chính sách bảo mật
                },
            ),
            const TextSpan(text: ' của chúng tôi.'),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Đã có tài khoản? ', style: TextStyle(color: Colors.grey[600])),
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Đăng nhập ngay',
            style: TextStyle(
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
