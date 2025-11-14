import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quan_ly_chi_tieu/controllers/transaction_controller.dart';
import 'package:quan_ly_chi_tieu/views/reports/report_view.dart';
import 'package:quan_ly_chi_tieu/views/setting/settings_view.dart'; // Sửa lại đường dẫn nếu cần
import 'package:quan_ly_chi_tieu/views/transactions/transaction_create_view.dart';
import 'package:quan_ly_chi_tieu/views/transactions/transaction_history_view.dart';
import '../reports/budget_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = <Widget>[
      const OverviewTab(),
      ReportView(onBack: () => _onItemTapped(0)),
      BudgetView(onBack: () => _onItemTapped(0)), // <-- SỬA DÒNG NÀY
      SettingsView(onBack: () => _onItemTapped(0)),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_home',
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
        child: const Icon(Icons.add, color: Colors.white, size: 32),
        shape: const CircleBorder(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  BottomAppBar _buildBottomNavigationBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(child: _buildNavItem(Icons.home_outlined, 'Tổng quan', 0)),
          Expanded(
            child: _buildNavItem(Icons.bar_chart_outlined, 'Báo cáo', 1),
          ),
          const SizedBox(width: 48),
          Expanded(
            child: _buildNavItem(
              Icons.account_balance_wallet_outlined,
              'Ngân sách',
              2,
            ),
          ),
          Expanded(child: _buildNavItem(Icons.person_outline, 'Tài khoản', 3)),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    // THAY ĐỔI 2: XÓA LOGIC isEnabled, TẤT CẢ CÁC NÚT ĐỀU DÙNG ĐƯỢC

    return InkWell(
      onTap: () => _onItemTapped(index), // Luôn có thể nhấn
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF26DE81) : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF26DE81) : Colors.grey,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});
  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

// Lớp State bây giờ đã có StatefulWidget tương ứng
class _OverviewTabState extends State<OverviewTab> {
  bool _isBalanceVisible = true;
  final currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
  );
  int _selectedChipIndex = 1;

  @override
  Widget build(BuildContext context) {
    // ... (Toàn bộ code còn lại của _OverviewTabState giữ nguyên)
    final double balance = 15000000;
    final double income = 25000000;
    final double expense = 10000000;

    return Scaffold(
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(balance, income, expense),
              const SizedBox(height: 24),
              _buildExpenseReportCard(expense),
              const SizedBox(height: 24),
              _buildRecentTransactions(context),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsView()),
            );
          },
          child: const CircleAvatar(
            backgroundColor: Color(0xFFFDECDA),
            child: Icon(Icons.person, color: Color(0xFFF57C00)),
          ),
        ),
      ),
      title: const Text(
        'Tổng quan',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.notifications_none_outlined,
            color: Colors.black54,
            size: 28,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBalanceCard(double balance, double income, double expense) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Số dư hiện tại',
                style: TextStyle(color: Colors.grey),
              ),
              IconButton(
                onPressed: () =>
                    setState(() => _isBalanceVisible = !_isBalanceVisible),
                icon: Icon(
                  _isBalanceVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _isBalanceVisible
                ? currencyFormatter.format(balance)
                : '•••••••••• VNĐ',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildIncomeExpenseItem(
                Icons.arrow_upward,
                'Thu nhập',
                income,
                Colors.green,
              ),
              _buildIncomeExpenseItem(
                Icons.arrow_downward,
                'Chi tiêu',
                expense,
                Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseItem(
    IconData icon,
    String label,
    double amount,
    Color color,
  ) {
    return Row(
      children: [
        // ignore: deprecated_member_use
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(
              NumberFormat.decimalPattern('vi_VN').format(amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpenseReportCard(double totalExpense) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        // ignore: deprecated_member_use
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Báo cáo chi tiêu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTimeFilterChip('Tuần này', 0),
              _buildTimeFilterChip('Tháng này', 1),
              _buildTimeFilterChip('Năm nay', 2),
            ],
          ),
          const SizedBox(height: 20),
          Text('Tổng chi tiêu', style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(
            currencyFormatter.format(totalExpense),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCategoryChartItem('Ăn uống', 0.4),
              _buildCategoryChartItem('Di chuyển', 0.2),
              _buildCategoryChartItem('Mua sắm', 0.25),
              _buildCategoryChartItem('Hóa đơn', 0.1),
              _buildCategoryChartItem('Khác', 0.05),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeFilterChip(String label, int index) {
    bool isSelected = _selectedChipIndex == index;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _selectedChipIndex = index;
          });
        }
      },
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black54,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: const Color(0xFFF0F2F5),
      selectedColor: const Color(0xFF2C3A47),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildCategoryChartItem(String label, double percentage) {
    return Column(
      children: [
        Container(
          height: 60,
          width: 30,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 60 * percentage,
            decoration: BoxDecoration(
              color: const Color(0xFFD5F5E3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildRecentTransactions(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Giao dịch gần đây',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TransactionHistoryView(),
                  ),
                );
              },
              child: const Text('Xem tất cả'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildTransactionTile(
          Icons.restaurant,
          'Ăn trưa bạn bè',
          'Ăn uống',
          -350000,
          'Hôm nay',
        ),
        _buildTransactionTile(
          Icons.shopping_bag_outlined,
          'Mua sắm cuối tuần',
          'Mua sắm',
          -1250000,
          'Hôm qua',
        ),
        _buildTransactionTile(
          Icons.receipt_long,
          'Lương tháng 10',
          'Thu nhập',
          25000000,
          '01/11/2023',
        ),
      ],
    );
  }

  Widget _buildTransactionTile(
    IconData icon,
    String title,
    String category,
    double amount,
    String date,
  ) {
    final bool isIncome = amount > 0;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          child: Icon(icon, color: Colors.black54),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(category),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormatter.format(amount).replaceAll('VNĐ', '').trim(),
              style: TextStyle(
                color: isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              date,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
