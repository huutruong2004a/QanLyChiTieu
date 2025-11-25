import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../setting/settings_view.dart';
import '../../../repositories/transaction_repository.dart';
import '../../../services/report_service.dart'; // <-- thêm
import 'widgets/balance_card.dart';
import 'widgets/expense_report_card.dart';
import 'widgets/recent_transactions_section.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});
  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  bool _isBalanceVisible = true;
  int _selectedChipIndex = 1; // 0: tuần này, 1: tháng này, 2: năm nay

  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VNĐ');

  late final TransactionRepository _transactionRepo;
  late final ReportService _reportService;

  @override
  void initState() {
    super.initState();
    final db = FirebaseFirestore.instance;
    _transactionRepo = TransactionRepository(db);
    _reportService = ReportService(db);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Nếu chưa đăng nhập thì trả luôn scaffold đơn giản
    if (user == null) {
      return Scaffold(
        appBar: _appBar(context),
        body: const Center(child: Text('Vui lòng đăng nhập để xem thống kê.')),
      );
    }

    return Scaffold(
      appBar: _appBar(context),
      body: StreamBuilder<Map<String, num>>(
        stream: _transactionRepo.watchSummary(user.uid),
        builder: (context, snapshot) {
          // Mặc định = 0 nếu chưa có dữ liệu
          final data = snapshot.data ?? const <String, num>{};
          final income = (data['income'] ?? 0).toDouble();
          final expense = (data['expense'] ?? 0).toDouble();
          final balance = income - expense;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ----- SỐ DƯ + THU/CHI -----
                BalanceCard(
                  formatter: formatter,
                  balance: balance,
                  income: income,
                  expense: expense,
                  isVisible: _isBalanceVisible,
                  onToggle: () =>
                      setState(() => _isBalanceVisible = !_isBalanceVisible),
                ),
                const SizedBox(height: 24),

                // ----- BÁO CÁO CHI TIÊU -----
                ExpenseReportCard(
                  formatter: formatter,
                  selectedIndex: _selectedChipIndex,
                  onChanged: (i) => setState(() => _selectedChipIndex = i),
                  userId: user.uid,
                  reportService: _reportService,
                ),

                const SizedBox(height: 24),

                // ----- GIAO DỊCH GẦN ĐÂY -----
                const RecentTransactionsSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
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
        "Tổng quan",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
      ),
      centerTitle: true,
      actions: const [
        Icon(
          Icons.notifications_none_outlined,
          color: Colors.black54,
          size: 28,
        ),
        SizedBox(width: 8),
      ],
    );
  }
}
