import 'package:flutter/material.dart';
import '../../services/auth_service.dart'; // Đảm bảo đường dẫn này đúng

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _email = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  final _auth = AuthService();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _show(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _sendResetRequest() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.sendPasswordResetEmail(_email.text.trim());
      _show('Đã gửi email đặt lại mật khẩu. Vui lòng kiểm tra hộp thư của bạn.');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _show('Đã xảy ra lỗi: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHeader(),
                    const SizedBox(height: 48.0),
                    _buildEmailField(),
                    const SizedBox(height: 24.0),
                    _buildSubmitButton(),
                    const SizedBox(height: 16.0),
                    _buildBackButton(),
                  ],
                ),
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
        const Text(
          'Đặt lại mật khẩu',
          style: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8.0),
        Text(
          'Chúng tôi sẽ gửi một liên kết đặt lại mật khẩu đến email hoặc số điện thoại của bạn.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Email hoặc Số điện thoại', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Nhập email hoặc số điện thoại',
            prefixIcon: Icon(Icons.alternate_email, color: Colors.grey[400]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: (v) => (v == null || !v.contains('@')) ? 'Email không hợp lệ' : null,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _loading ? null : _sendResetRequest,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2E7D32), // Darker Green
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      ),
      child: _loading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
      )
          : const Text('Gửi yêu cầu', style: TextStyle(fontSize: 18.0, color: Colors.white)),
    );
  }

  Widget _buildBackButton() {
    return TextButton(
      onPressed: _loading ? null : () => Navigator.pop(context),
      child: Text(
        'Quay lại Đăng nhập',
        style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
      ),
    );
  }
}