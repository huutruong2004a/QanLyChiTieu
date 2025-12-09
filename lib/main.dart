import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/app_notification_service.dart';
import 'models/user_model.dart';
import 'views/auth/login_view.dart';
import 'views/auth/initial_balance_view.dart';
import 'views/home/home_view.dart';
import 'package:intl/date_symbol_data_local.dart';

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
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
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

/// Nếu đã đăng nhập + có initialBalance -> Home, chưa -> InitialBalanceView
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
        if (auth.currentUser == null) {
          return const LoginView();
        }

        // User đã login, check initialBalance
        return StreamBuilder<UserModel?>(
          stream: auth.watchCurrentUser(),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final user = userSnap.data;
            if (user == null) {
              return const LoginView();
            }

            // Nếu chưa có initialBalance, chuyển đến màn hình nhập
            if (user.initialBalance == null) {
              return const InitialBalanceView();
            }

            // Có initialBalance, vào home
            return const HomeView();
          },
        );
      },
    );
  }
}
