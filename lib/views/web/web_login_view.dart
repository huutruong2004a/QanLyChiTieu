import 'package:flutter/material.dart';
import '../mobile/auth/login_view.dart'; // Tái sử dụng logic login của mobile

class WebLoginView extends StatelessWidget {
  const WebLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // CỘT TRÁI: Ảnh & Slogan
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFF26DE81),
              padding: const EdgeInsets.all(60),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.account_balance_wallet, size: 80, color: Colors.white),
                  SizedBox(height: 40),
                  Text("Làm chủ tiền bạc,\nlàm chủ cuộc đời.", style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  Text("Tham gia cùng hàng nghìn nhà đầu tư thông minh quản lý tài chính của họ.", style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
          ),

          // CỘT PHẢI: Form Đăng nhập
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              alignment: Alignment.center,
              child: SizedBox(
                width: 400,
                // Tái sử dụng LoginView của mobile nhưng bỏ Scaffold đi (nếu cần chỉnh sửa file mobile một chút)
                // Hoặc đơn giản là copy form login sang đây.
                child: const LoginView(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}