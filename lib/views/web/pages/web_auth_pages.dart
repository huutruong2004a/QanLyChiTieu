import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../services/auth_service.dart';

class WebAuthPage extends StatefulWidget {
  const WebAuthPage({super.key});

  @override
  State<WebAuthPage> createState() => _WebAuthPageState();
}

class _WebAuthPageState extends State<WebAuthPage> {
  bool _isLogin = true; // Trạng thái: true = Đăng nhập, false = Đăng ký
  bool _isLoading = false;

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // Dành cho đăng ký

  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Row(
        children: [
          // ================= TRÁI: BANNER QUẢNG CÁO =================
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFF26DE81),
              padding: const EdgeInsets.all(60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  // Logo
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      const Text("MoneyManager", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 60),

                  // Tagline
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text("● TỰ DO TÀI CHÍNH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),

                  // Big Title
                  const Text(
                    "Làm chủ tiền bạc,\nlàm chủ cuộc đời.",
                    style: TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold, height: 1.1),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Tham gia cùng hàng nghìn nhà đầu tư thông minh quản lý tài chính của họ với những hiểu biết sâu sắc theo thời gian thực và phân tích dựa trên AI.",
                    style: TextStyle(color: Colors.white70, fontSize: 18, height: 1.5),
                  ),

                  const SizedBox(height: 60),

                  // Testimonial / Social Proof
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        // Avatar stack giả lập
                        SizedBox(
                          width: 100,
                          height: 40,
                          child: Stack(
                            children: [
                              _buildAvatar(0, 'https://i.pravatar.cc/150?img=1'),
                              _buildAvatar(25, 'https://i.pravatar.cc/150?img=2'),
                              _buildAvatar(50, 'https://i.pravatar.cc/150?img=3'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Icon(Icons.star, color: Colors.amber, size: 16),
                            ]),
                            Text("Được yêu thích bởi hơn 10.000 người dùng", style: TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Text("© 2024 MoneyManager Inc. All rights reserved.", style: TextStyle(color: Colors.white54)),
                ],
              ),
            ),
          ),

          // ================= PHẢI: FORM ĐĂNG NHẬP / ĐĂNG KÝ =================
          Expanded(
            flex: 1,
            child: Center(
              child: Container(
                width: 500,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. THANH GẠT (TOGGLE) ĐĂNG NHẬP / ĐĂNG KÝ
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _buildToggleButton("Đăng nhập", true)),
                          Expanded(child: _buildToggleButton("Đăng ký", false)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // 2. TIÊU ĐỀ
                    Text(
                      _isLogin ? "Chào mừng trở lại!" : "Tạo tài khoản mới",
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin
                          ? "Chúng tôi nhớ bạn. Vui lòng nhập thông tin để đăng nhập."
                          : "Bắt đầu hành trình quản lý tài chính của bạn ngay hôm nay.",
                      style: TextStyle(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // 3. FORM INPUT
                    if (!_isLogin) ...[
                      _buildTextField("Họ và Tên", _nameController, false),
                      const SizedBox(height: 20),
                    ],

                    _buildTextField("Địa chỉ Email", _emailController, false),
                    const SizedBox(height: 20),

                    _buildTextField("Mật khẩu", _passwordController, true),

                    if (_isLogin) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {}, // TODO: Xử lý quên mật khẩu
                          child: const Text("Quên mật khẩu?", style: TextStyle(color: Color(0xFF26DE81), fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                    ],

                    if (_isLogin) const SizedBox(height: 24),

                    // 4. BUTTON CHÍNH
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF26DE81),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_isLogin ? "Đăng nhập" : "Đăng ký ngay", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // 5. SOCIAL LOGIN
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey[300])),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text("Hoặc tiếp tục với", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        ),
                        Expanded(child: Divider(color: Colors.grey[300])),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: _buildSocialButton("Google", Icons.g_mobiledata)), // Thay icon Google thật nếu có asset
                        const SizedBox(width: 16),
                        Expanded(child: _buildSocialButton("Facebook", Icons.facebook)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS CON ---

  Widget _buildToggleButton(String text, bool isLoginBtn) {
    final isActive = _isLogin == isLoginBtn;
    return GestureDetector(
      onTap: () => setState(() => _isLogin = isLoginBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF26DE81) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isActive ? [BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, bool isPassword) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: isPassword ? "••••••••" : (label.contains("Email") ? "name@example.com" : "Nhập tên của bạn"),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFF26DE81))),
            suffixIcon: isPassword ? const Icon(Icons.remove_red_eye_outlined, color: Colors.grey) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton(String text, IconData icon) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 20, color: Colors.black87),
      label: Text(text, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  Positioned _buildAvatar(double left, String url) {
    return Positioned(
      left: left,
      child: CircleAvatar(
        radius: 16,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: 14,
          backgroundImage: NetworkImage(url),
        ),
      ),
    );
  }

  // --- LOGIC XỬ LÝ ---

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final name = _nameController.text.trim();

    try {
      if (_isLogin) {
        // ĐĂNG NHẬP
        await _authService.signIn(email: email, password: pass);
      } else {
        // ĐĂNG KÝ
        if (name.isEmpty) throw "Vui lòng nhập họ tên";
        await _authService.signUp(email: email, password: pass, displayName: name);
      }
      // Thành công -> AuthGate ở main.dart sẽ tự chuyển trang
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: ${e.toString()}")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}