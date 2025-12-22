import 'package:flutter/material.dart';

class SideMenu extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const SideMenu({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          // 1. LOGO
          Container(
            height: 100,
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF26DE81), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                const Text('MoneyManager', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 20),

          // 2. MENU ITEMS
          _buildItem(0, 'Tổng quan', Icons.grid_view),
          _buildItem(1, 'Giao dịch', Icons.swap_horiz),
          _buildItem(2, 'Ngân sách', Icons.savings_outlined),
          _buildItem(3, 'Báo cáo', Icons.bar_chart),
          _buildItem(4, 'Cài đặt', Icons.settings_outlined),

          const Spacer(),

          // 3. LOGOUT
          _buildItem(5, 'Đăng xuất', Icons.logout, isLogout: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildItem(int index, String title, IconData icon, {bool isLogout = false}) {
    final isSelected = selectedIndex == index && !isLogout;
    final color = isLogout ? Colors.red : (isSelected ? const Color(0xFF26DE81) : Colors.grey[600]);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF26DE81).withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        onTap: () => onItemSelected(index),
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black87 : color,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}