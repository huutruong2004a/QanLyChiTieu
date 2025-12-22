import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quan_ly_chi_tieu/views/mobile/categories/category_list_view.dart';
import 'package:quan_ly_chi_tieu/views/mobile/setting/profile_view.dart';
import '../../../../services/auth_service.dart';

class SettingsView extends StatefulWidget {
  final VoidCallback? onBack;

  const SettingsView({super.key, this.onBack});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _auth = AuthService();
  bool _isDarkMode = false;
  bool _isBiometric = true;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ...
      appBar: AppBar(
        // ...
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildSettingsGroup("TÀI KHOẢN", [
                _buildSettingsTile(
                  Icons.person_outline,
                  'Thông tin cá nhân',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileView()),
                    );
                  },
                ),
                _buildSettingsTile(
                  Icons.category_outlined,
                  'Quản lý danh mục',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CategoryListView(),
                      ),
                    );
                  },
                ),
                _buildSettingsTile(
                  Icons.lock_outline,
                  'Đổi mật khẩu',
                  onTap: _changePassword,
                ),
              ]),
              const SizedBox(height: 16),
              _buildSettingsGroup("CHUNG", [
                _buildSettingsTile(
                  Icons.notifications_none_outlined,
                  'Thông báo',
                ),
                _buildSettingsTile(
                  Icons.language_outlined,
                  'Ngôn ngữ',
                  trailing: const Text('Tiếng Việt'),
                ),
                _buildSwitchTile(
                  Icons.brightness_4_outlined,
                  'Chế độ tối',
                  _isDarkMode,
                  (val) => setState(() => _isDarkMode = val),
                ),
              ]),
              const SizedBox(height: 16),
              _buildSettingsGroup("DỮ LIỆU & BẢO MẬT", [
                _buildSettingsTile(Icons.sync_outlined, 'Đồng bộ hóa dữ liệu'),
                _buildSwitchTile(
                  Icons.fingerprint,
                  'Mở khóa bằng sinh trắc học',
                  _isBiometric,
                  (val) => setState(() => _isBiometric = val),
                ),
              ]),
              const SizedBox(height: 32),
              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: const NetworkImage(
                'https://i.pravatar.cc/150?img=3',
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF26DE81),
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.edit, color: Colors.white, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          currentUser?.displayName ?? 'Chưa có tên',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          currentUser?.email ?? 'Không có email',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(
    IconData icon,
    String title, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title),
      trailing:
          trailing ??
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      secondary: Icon(icon, color: Colors.grey[600]),
      title: Text(title),
      value: value,
      onChanged: onChanged,
      activeThumbColor: const Color(0xFF26DE81),
    );
  }

  Widget _buildLogoutButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.logout, color: Colors.red),
      label: const Text(
        'Đăng xuất',
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      ),
      onPressed: () async {
        await _auth.signOut();
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0,
      ),
    );
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void _changePassword() async {
    final email = currentUser?.email;
    if (email == null || email.isEmpty)
      return _toast('Tài khoản không có email.');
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
              decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại'),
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

    try {
      await _auth.changePasswordWithReauth(
        email: email,
        currentPassword: cur.text,
        newPassword: neu.text,
      );
      _toast('Đổi mật khẩu thành công');
    } catch (e) {
      _toast('Lỗi: ${e.toString()}');
    }
  }
}
