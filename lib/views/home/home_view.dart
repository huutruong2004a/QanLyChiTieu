import 'package:flutter/material.dart';
import 'package:quan_ly_chi_tieu/controllers/transaction_controller.dart';
import '../reports/report_view.dart';
import '../setting/settings_view.dart';
import '../transactions/transaction_create_view.dart';
import '../reports/budget_view.dart';
import 'overview_tab.dart';


class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const OverviewTab(),
    ReportView(onBack: () => _onItemTapped(0)),
    BudgetView(onBack: () => _onItemTapped(0)),
    SettingsView(onBack: () => _onItemTapped(0)),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  TransactionCreateView(controller: TransactionController()),
            ),
          );
        },
        backgroundColor: const Color(0xFF26DE81),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  BottomAppBar _buildBottomNavigationBar() {
    return BottomAppBar(
      notchMargin: 6,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(child: _navItem(Icons.home_outlined, "Tổng quan", 0)),
          Expanded(child: _navItem(Icons.bar_chart_outlined, "Báo cáo", 1)),
          const SizedBox(width: 48),
          Expanded(child: _navItem(Icons.account_balance_wallet, "Ngân sách", 2)),
          Expanded(child: _navItem(Icons.person_outline, "Tài khoản", 3)),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? const Color(0xFF26DE81) : Colors.grey),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: selected ? const Color(0xFF26DE81) : Colors.grey))
          ],
        ),
      ),
    );
  }
}
