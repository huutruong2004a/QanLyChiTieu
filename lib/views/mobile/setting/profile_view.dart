import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../services/auth_service.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _auth = AuthService();
  final _db = FirebaseFirestore.instance;
  late User? currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text(
          'Thông tin cá nhân',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: currentUser == null
          ? const Center(child: Text('Vui lòng đăng nhập'))
          : StreamBuilder<DocumentSnapshot>(
              stream: _db.collection('users').doc(currentUser!.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final userData = snapshot.data?.data() as Map<String, dynamic>?;
                final initialBalance = userData?['initialBalance'] as num?;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Avatar & Basic Info
                      _buildProfileHeader(),
                      const SizedBox(height: 24),
                      // Profile Information Section
                      _buildProfileSection(initialBalance),
                      const SizedBox(height: 24),
                      // Account Settings Section
                      _buildAccountSection(),
                    ],
                  ),
                );
              },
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
              radius: 60,
              backgroundColor: Colors.grey[200],
              backgroundImage: currentUser?.photoURL != null
                  ? NetworkImage(currentUser!.photoURL!)
                  : null,
              child: currentUser?.photoURL == null
                  ? const Icon(Icons.person, size: 60, color: Colors.grey)
                  : null,
            ),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF26DE81),
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          currentUser?.displayName ?? 'Chưa cập nhật',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          currentUser?.email ?? 'Không có email',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildProfileSection(num? initialBalance) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionHeader('Thông tin cơ bản'),
          _buildProfileTile(
            icon: Icons.person_outline,
            label: 'Tên đầy đủ',
            value: currentUser?.displayName ?? 'Chưa cập nhật',
            onEdit: _editDisplayName,
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.email_outlined,
            label: 'Email',
            value: currentUser?.email ?? 'Không có',
            onEdit: null,
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.phone_outlined,
            label: 'Số điện thoại',
            value: currentUser?.phoneNumber ?? 'Chưa cập nhật',
            onEdit: _editPhoneNumber,
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.calendar_today_outlined,
            label: 'Ngày tạo tài khoản',
            value: currentUser?.metadata.creationTime != null
                ? DateFormat(
                    'dd/MM/yyyy',
                    'vi_VN',
                  ).format(currentUser!.metadata.creationTime!)
                : 'Không xác định',
            onEdit: null,
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Số dư',
            value: initialBalance != null
                ? NumberFormat.currency(
                    locale: 'vi_VN',
                    symbol: 'VNĐ',
                  ).format(initialBalance)
                : 'Chưa cập nhật',
            onEdit: null,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSectionHeader('Cài đặt tài khoản'),
          _buildAccountTile(
            icon: Icons.lock_outline,
            label: 'Đổi mật khẩu',
            onTap: _changePassword,
          ),
          _buildDivider(),
          _buildAccountTile(
            icon: Icons.logout_outlined,
            label: 'Đăng xuất',
            onTap: _logout,
            isDanger: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.withAlpha(51))),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.teal, size: 20),
              onPressed: onEdit,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  Widget _buildAccountTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: isDanger ? Colors.red : Colors.teal),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDanger ? Colors.red : Colors.black87,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: Colors.grey.withAlpha(51),
      indent: 56,
      endIndent: 16,
    );
  }

  // Edit Methods
  void _editDisplayName() async {
    final controller = TextEditingController(
      text: currentUser?.displayName ?? '',
    );
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cập nhật tên'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nhập tên đầy đủ',
            border: OutlineInputBorder(),
            labelText: 'Tên mới',
          ),
          keyboardType: TextInputType.text,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty) return;

    try {
      await _auth.updateDisplayName(newName);
      await currentUser?.reload();
      setState(() {
        currentUser = FirebaseAuth.instance.currentUser;
      });
      _toast('Cập nhật tên thành công');
    } catch (e) {
      _toast('Lỗi: ${e.toString()}');
    }
  }

  void _editPhoneNumber() async {
    final controller = TextEditingController(
      text: currentUser?.phoneNumber ?? '',
    );
    final newPhone = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cập nhật số điện thoại'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nhập số điện thoại',
            border: OutlineInputBorder(),
            labelText: 'Số điện thoại mới',
          ),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (newPhone == null || newPhone.isEmpty) return;

    try {
      // Cập nhật Firestore
      await _db.collection('users').doc(currentUser!.uid).update({
        'phoneNumber': newPhone,
      });
      _toast('Cập nhật số điện thoại thành công');
    } catch (e) {
      _toast('Lỗi: ${e.toString()}');
    }
  }

  void _changePassword() async {
    final email = currentUser?.email;
    if (email == null || email.isEmpty) {
      _toast('Tài khoản không có email.');
      return;
    }

    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu hiện tại',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu mới (≥ 6 ký tự)',
                border: OutlineInputBorder(),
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
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
      );
      _toast('Đổi mật khẩu thành công');
    } catch (e) {
      _toast('Lỗi: ${e.toString()}');
    }
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _auth.signOut();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
