import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

// --- CONFIG & SERVICES ---
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/app_notification_service.dart';
import 'models/user_model.dart';

// --- VIEWS (MOBILE) ---
// Đảm bảo bạn đã di chuyển HomeView vào thư mục này
import 'views/mobile/home/home_view.dart';
import 'views/mobile/auth/login_view.dart';
import 'views/mobile/auth/initial_balance_view.dart';

// --- VIEWS (WEB & LAYOUT) ---
import 'views/responsive_layout.dart';
// QUAN TRỌNG: Import WebLayout chứ không phải WebDashboardPage
import 'views/web/web_layout.dart';
import 'views/web/pages/web_auth_pages.dart'; // Import bộ màn hình login Web

final auth = AuthService();
final notificationService = NotificationService();
final appNotificationService = AppNotificationService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('vi_VN', null);
  await notificationService.initialize();
  await appNotificationService.initPrefs();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appNotificationService,
      child: MaterialApp(
        title: 'Quản lý chi tiêu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF26DE81)
        ),
        locale: const Locale('vi', 'VN'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('vi', 'VN'), Locale('en', '')],
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: auth.authState,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 1. CHƯA ĐĂNG NHẬP
        if (auth.currentUser == null) {
          // Responsive: Mobile hiện Login cũ, Web hiện Login 2 cột mới
          return const ResponsiveLayout(
            mobileBody: LoginView(),
            webBody: WebAuthPage(),
          );
        }

        // 2. ĐÃ ĐĂNG NHẬP -> KIỂM TRA USER DATA
        return StreamBuilder<UserModel?>(
          stream: auth.watchCurrentUser(),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final user = userSnap.data;

            // Trường hợp hy hữu user auth có nhưng firestore chưa có
            if (user == null) {
              return const ResponsiveLayout(
                mobileBody: LoginView(),
                webBody: WebAuthPage(),
              );
            }

            // 3. CHƯA CÓ SỐ DƯ ĐẦU KỲ
            if (user.initialBalance == null) {
              return const InitialBalanceView();
            }

            // 4. ĐÃ ĐỦ THÔNG TIN -> VÀO APP CHÍNH
            // SỬA LỖI Ở ĐÂY:
            // 1. Xóa từ khóa 'const' trước ResponsiveLayout vì HomeView/WebLayout có thể không const
            // 2. Thay WebDashboardView bằng WebLayout (để có menu bên trái)
            return const ResponsiveLayout(
              mobileBody: HomeView(),
              webBody: WebLayout(),
            );
          },
        );
      },
    );
  }
}