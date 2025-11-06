import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final u = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: () => AuthService().signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(u?.displayName ?? 'Không có tên'),
              subtitle: Text(u?.email ?? ''),
              trailing: Icon(
                (u?.emailVerified ?? false) ? Icons.verified : Icons.verified_outlined,
                color: (u?.emailVerified ?? false) ? Colors.teal : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _InformationSection(),
        ],
      ),
    );
  }
}

class _InformationSection extends StatefulWidget {
  const _InformationSection();

  @override
  State<_InformationSection> createState() => _InformationSectionState();
}

class _InformationSectionState extends State<_InformationSection> {
  final _auth = AuthService();
  bool _busy = false;

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _updateName() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cập nhật tên hiển thị'),
        content: TextField(controller: c, decoration: const InputDecoration(hintText: 'Tên mới')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Lưu')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _auth.updateDisplayName(name);
      await FirebaseAuth.instance.currentUser?.reload();
      if (!mounted) return;
      setState(() {}); // refresh UI
      _toast('Đã cập nhật tên.');
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendVerifyEmail() async {
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      _toast('Đã gửi email xác thực.');
    } catch (e) {
      _toast(e.toString());
    }
  }

  Future<void> _resetPassword() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return _toast('Tài khoản không có email.');
    try {
      await _auth.sendPasswordResetEmail(email);
      _toast('Đã gửi email đặt lại mật khẩu tới $email');
    } catch (e) {
      _toast(e.toString());
    }
  }

  Future<void> _changePassword() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return _toast('Tài khoản không có email.');
    final cur = TextEditingController();
    final neu = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cur, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại')),
            const SizedBox(height: 8),
            TextField(controller: neu, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu mới (>=6 ký tự)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đổi')),
        ],
      ),
    );

    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await _auth.changePasswordWithReauth(
        email: email,
        currentPassword: cur.text,
        newPassword: neu.text,
      );
      _toast('Đổi mật khẩu thành công.');
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) return _toast('Tài khoản không có email.');
    final pass = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa tài khoản'),
        content: TextField(
          controller: pass, obscureText: true,
          decoration: const InputDecoration(labelText: 'Nhập mật khẩu để xác nhận'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await _auth.deleteAccount(email: email, password: pass.text);
      _toast('Đã xóa tài khoản.');
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = FirebaseAuth.instance.currentUser;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton.tonal(
              onPressed: _busy ? null : _updateName,
              child: const Text('Cập nhật tên'),
            ),
            FilledButton.tonal(
              onPressed: _busy ? null : _resetPassword,
              child: const Text('Đặt lại mật khẩu (email)'),
            ),
            FilledButton.tonal(
              onPressed: _busy ? null : _changePassword,
              child: const Text('Đổi mật khẩu (reauth)'),
            ),
            FilledButton.tonalIcon(
              onPressed: (u?.emailVerified ?? false) || _busy ? null : _sendVerifyEmail,
              icon: const Icon(Icons.verified_outlined),
              label: const Text('Gửi email xác thực'),
            ),
            FilledButton.tonal(
              onPressed: _busy ? null : _deleteAccount,
              child: const Text('Xóa tài khoản'),
            ),
          ]),
          const SizedBox(height: 12),
          Text('UID: ${u?.uid ?? "-"}'),
          Text('Email: ${u?.email ?? "-"}'),
          Text('Đã xác thực email: ${(u?.emailVerified ?? false) ? "Có" : "Chưa"}'),
        ]),
      ),
    );
  }
}
