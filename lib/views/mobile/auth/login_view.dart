import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/auth_service.dart';
import 'register_view.dart';
import 'forgot_password_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // --- PHẦN LOGIC GỐC CỦA BẠN (GIỮ NGUYÊN) ---
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  final _auth = AuthService();

  // State cho việc ẩn/hiện mật khẩu
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.signIn(email: _email.text.trim(), password: _pass.text);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đăng nhập thành công')));
    } on String catch (e) {
      _showErr(e);
    } on FirebaseAuthException catch (e) {
      _showErr(e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Hàm điều hướng đến màn hình quên mật khẩu
  void _goToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordView()),
    );
  }

  void _showErr(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  // --- KẾT THÚC PHẦN LOGIC GỐC ---

  @override
  Widget build(BuildContext context) {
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
                  const SizedBox(height: 48.0),

                  _buildLoginForm(),
                  const SizedBox(height: 16.0),

                  _buildLoginButton(),
                  const SizedBox(height: 24.0),

                  _buildDivider(),
                  const SizedBox(height: 24.0),

                  _buildSocialLoginButtons(),
                  const SizedBox(height: 48.0),

                  // ĐÂY LÀ PHẦN ĐĂNG KÝ NẰM Ở CUỐI CÙNG
                  _buildSignUpLink(),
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
            // ignore: deprecated_member_use
            color: Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: Colors.green,
            size: 40.0,
          ),
        ),
        const SizedBox(height: 24.0),
        const Text(
          'Chào mừng trở lại!',
          style: TextStyle(
            fontSize: 28.0,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          'Đăng nhập để tiếp tục quản lý chi tiêu của bạn.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Email hoặc số điện thoại',
          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            hintText: 'Nhập email hoặc số điện thoại',
            prefixIcon: Icon(Icons.person_outline, color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: (v) =>
              (v == null || !v.contains('@')) ? 'Email không hợp lệ' : null,
        ),
        const SizedBox(height: 16.0),
        const Text(
          'Mật khẩu',
          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _pass,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Nhập mật khẩu của bạn',
            prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[400]),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.grey[400],
              ),
              onPressed: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: (v) =>
              (v == null || v.length < 6) ? 'Tối thiểu 6 ký tự' : null,
        ),
        const SizedBox(height: 8.0),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _loading ? null : _goToForgotPassword,
            child: const Text('Quên mật khẩu?'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return ElevatedButton(
      onPressed: _loading ? null : _doLogin,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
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
              'Đăng nhập',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[300])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Hoặc', style: TextStyle(color: Colors.grey[500])),
        ),
        Expanded(child: Divider(color: Colors.grey[300])),
      ],
    );
  }

  Widget _buildSocialLoginButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _socialButton(
          label: 'Đăng nhập với Google',
          icon: Image.asset('assets/google_logo.png', height: 24, width: 24),
          onPressed: _loading ? null : _doGoogleLogin,
        ),
        const SizedBox(height: 12.0),
        _socialButton(
          label: 'Đăng nhập với Facebook',
          icon: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 24),
          onPressed: _loading ? null : _doFacebookLogin,
        ),
      ],
    );
  }

  Future<void> _doGoogleLogin() async {
    setState(() => _loading = true);
    try {
      await _auth.signInWithGoogle();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập Google thành công')),
      );
    } on String catch (e) {
      _showErr(e);
    } catch (e) {
      _showErr('Lỗi đăng nhập Google: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _doFacebookLogin() async {
    setState(() => _loading = true);
    try {
      await _auth.signInWithFacebook();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập Facebook thành công')),
      );
    } on String catch (e) {
      _showErr(e);
    } catch (e) {
      _showErr('Lỗi đăng nhập Facebook: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _socialButton({
    required String label,
    required Widget icon,
    required VoidCallback? onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 20.0),
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        backgroundColor: Colors.white,
      ),
      child: Stack(
        children: [
          Align(alignment: Alignment.centerLeft, child: icon),
          Align(
            alignment: Alignment.center,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 16, // Tăng nhẹ cỡ chữ
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Chưa có tài khoản? ', style: TextStyle(color: Colors.grey[600])),
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterView()),
                ),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Đăng ký ngay',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
