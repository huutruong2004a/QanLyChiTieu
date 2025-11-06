import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quan_ly_chi_tieu/controllers/transaction_controller.dart';
import 'package:quan_ly_chi_tieu/views/categories/category_list_view.dart';
import 'package:quan_ly_chi_tieu/views/reports/report_view.dart';
import 'package:quan_ly_chi_tieu/views/transactions/transaction_create_view.dart';
import 'package:quan_ly_chi_tieu/views/transactions/transaction_history_view.dart';
import '../../services/auth_service.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _auth = AuthService();
  int _selected = 0;

  String get _userName {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return 'User';
    if ((u.displayName ?? '').trim().isNotEmpty) return u.displayName!.trim();
    return u.email ?? 'User';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ===== 1) TOP: Username + lịch sử + hamburger (auth menu) =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(bottom: BorderSide(color: cs.outlineVariant)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // 🔹 Icon lịch sử (đặt kế bên menu)
                  IconButton.filledTonal(
                    tooltip: 'Xem lịch sử giao dịch',
                    onPressed: _openHistory,
                    icon: const Icon(Icons.history_outlined),
                  ),
                  const SizedBox(width: 6),
                  // 🔹 Icon menu
                  IconButton.filledTonal(
                    tooltip: 'Tài khoản',
                    onPressed: _openAuthMenu,
                    icon: const Icon(Icons.menu),
                  ),
                ],
              ),
            ),

            // ===== 2) MIDDLE: Khu thống kê (để trống) =====
            Expanded(
              child: Container(
                width: double.infinity,
                color: cs.surface,
                alignment: Alignment.center,
                child: Text(
                  'Khu vực thống kê (Thu / Chi / Biểu đồ)\n— sẽ gắn sau —',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ),

            /// ===== 3) BOTTOM: 4 nút chức năng (có Trang chủ) =====
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(top: BorderSide(color: cs.outlineVariant)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CircleAction(
                    icon: Icons.home_outlined,
                    label: 'Trang chủ',
                    selected: _selected == 0,
                    onTap: () {
                      setState(() => _selected = 0);
                    },
                  ),
                  _CircleAction(
                    icon: Icons.add,
                    label: 'Thêm giao dịch',
                    selected: _selected == 1,
                    onTap: () {
                      setState(() => _selected = 1);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TransactionCreateView(
                            controller: TransactionController(),
                          ),
                        ),
                      ).then((_) {
                        if (mounted) {
                          setState(() => _selected = 0); // <- về Home
                        }
                      });
                    },
                  ),
                  _CircleAction(
                    icon: Icons.category_outlined,
                    label: 'Danh mục',
                    selected: _selected == 2,
                    onTap: () {
                      setState(() => _selected = 2);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CategoryListView(),
                        ),
                      ).then((_) {
                        if (mounted) {
                          setState(() => _selected = 0); // <- về Home
                        }
                      });
                    },
                  ),
                  _CircleAction(
                    icon: Icons.insights_outlined,
                    label: 'Báo cáo',
                    selected: _selected == 3,
                    onTap: () {
                      setState(() => _selected = 3);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReportView()),
                      ).then((_) {
                        if (mounted) {
                          setState(() => _selected = 0); // <- về Home
                        }
                      });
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

  // ====== ACTIONS ======

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransactionHistoryView()),
    ).then((_) {
      if (mounted) setState(() => _selected = 0); // luôn trả về Home
    });
  }

  // ===== Menu các chức năng Authentication =====
  void _openAuthMenu() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final u = FirebaseAuth.instance.currentUser;
        final email = u?.email ?? '';
        return SafeArea(
          child: ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Cập nhật tên hiển thị'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final controller = TextEditingController(
                    text: u?.displayName ?? '',
                  );
                  final newName = await showDialog<String>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Cập nhật tên'),
                      content: TextField(
                        controller: controller,
                        decoration: const InputDecoration(hintText: 'Tên mới'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Hủy'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(context, controller.text.trim()),
                          child: const Text('Lưu'),
                        ),
                      ],
                    ),
                  );
                  if (newName == null || newName.isEmpty) return;
                  await _auth.updateDisplayName(newName);
                  await FirebaseAuth.instance.currentUser?.reload();
                  if (mounted) setState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.mark_email_read_outlined),
                title: const Text('Gửi email xác thực'),
                enabled: !(u?.emailVerified ?? false),
                onTap: () async {
                  Navigator.pop(ctx);
                  await FirebaseAuth.instance.currentUser
                      ?.sendEmailVerification();
                  _toast('Đã gửi email xác thực');
                },
              ),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Đặt lại mật khẩu (qua email)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (email.isEmpty) return _toast('Tài khoản không có email.');
                  await _auth.sendPasswordResetEmail(email);
                  _toast('Đã gửi email đặt lại mật khẩu tới $email');
                },
              ),
              ListTile(
                leading: const Icon(Icons.password_outlined),
                title: const Text('Đổi mật khẩu (yêu cầu re-auth)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (email.isEmpty) return _toast('Tài khoản không có email.');
                  final cur = TextEditingController();
                  final neu = TextEditingController();
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Đổi mật khẩu'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            obscureText: true,
                            controller: cur,
                            decoration: const InputDecoration(
                              labelText: 'Mật khẩu hiện tại',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            obscureText: true,
                            controller: neu,
                            decoration: const InputDecoration(
                              labelText: 'Mật khẩu mới (≥ 6 ký tự)',
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Hủy'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Đổi'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true) return;
                  await _auth.changePasswordWithReauth(
                    email: email,
                    currentPassword: cur.text,
                    newPassword: neu.text,
                  );
                  _toast('Đổi mật khẩu thành công');
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Xóa tài khoản'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (email.isEmpty) return _toast('Tài khoản không có email.');
                  final pass = TextEditingController();
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Xóa tài khoản'),
                      content: TextField(
                        controller: pass,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Nhập mật khẩu để xác nhận',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Hủy'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Xóa'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true) return;
                  await _auth.deleteAccount(email: email, password: pass.text);
                  _toast('Đã xóa tài khoản');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Đăng xuất'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _auth.signOut();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkResponse(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? cs.primary : cs.surface,
              border: Border.all(
                color: selected ? cs.primary : cs.outlineVariant,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: selected ? cs.onPrimary : cs.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
