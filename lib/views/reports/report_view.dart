import 'package:flutter/material.dart';

// ====== ĐỔI IMPORT CHO ĐÚNG ======
import '../../controllers/transaction_controller.dart';
import '../../models/transaction_model.dart';
import '../../models/category_model.dart';
import '../../services/stats_service.dart';
import '../../widgets/charts/income_expense_bar_chart.dart';
import '../../widgets/charts/expense_pie_chart.dart';

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  late final TransactionController _controller;
  Period _period = Period.month;

  @override
  void initState() {
    super.initState();
    _controller = TransactionController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo'),
        actions: [
          PopupMenuButton<Period>(
            onSelected: (p) => setState(() => _period = p),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Period.week, child: Text('Tuần')),
              PopupMenuItem(value: Period.month, child: Text('Tháng')),
              PopupMenuItem(value: Period.quarter, child: Text('Quý')),
              PopupMenuItem(value: Period.year, child: Text('Năm')),
            ],
            icon: const Icon(Icons.filter_alt_outlined),
          ),
        ],
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: _controller.watchByPeriod(_period),
        builder: (context, txSnap) {
          if (txSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final txs = txSnap.data ?? [];

          return StreamBuilder<List<CategoryModel>>(
            stream: _controller.watchMyCategories(),
            builder: (context, catSnap) {
              final cats = catSnap.data ?? [];
              final stats = _controller.stats.buildStats(txs: txs, cats: cats, period: _period);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Summary(stats: stats),
                  const SizedBox(height: 16),

                  Text('Thu & Chi theo thời gian', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(height: 260, child: IncomeExpenseBarChart(points: stats.series)),
                  const SizedBox(height: 20),

                  Text('Phân bổ Chi theo danh mục', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(height: 300, child: ExpensePieChart(data: stats.expenseByCategoryName)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stats});
  final TxStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: _card('Thu', stats.totalIncome, Colors.green)),
        const SizedBox(width: 12),
        Expanded(child: _card('Chi', stats.totalExpense, Colors.red)),
        const SizedBox(width: 12),
        Expanded(child: _card('Chênh lệch', stats.net, cs.primary)),
      ],
    );
  }

  Widget _card(String title, num v, Color c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Text(_fmtMoney(v), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: c)),
        ],
      ),
    );
  }

  String _fmtMoney(num v) =>
      v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
}
