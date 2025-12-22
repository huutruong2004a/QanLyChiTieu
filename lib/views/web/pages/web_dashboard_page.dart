import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

// Import Controllers & Models
import '../../../../controllers/transaction_controller.dart';
import '../../../../controllers/category_controller.dart';
import '../../../../models/transaction_model.dart';
import '../../../../services/stats_service.dart';
import '../../mobile/transactions/transaction_create_view.dart';

class WebDashboardPage extends StatefulWidget {
  const WebDashboardPage({super.key});

  @override
  State<WebDashboardPage> createState() => _WebDashboardPageState();
}

class _WebDashboardPageState extends State<WebDashboardPage> {
  final TransactionController _txController = TransactionController();
  final CategoryController _catController = CategoryController();
  final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            // 1. HEADER (Đã có trong WebLayout, nhưng nếu cần nút thêm ở đây thì thêm)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddTransactionDialog(context),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text('Thêm giao dịch mới', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF26DE81),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. SUMMARY CARDS (THẺ TÓM TẮT)
            StreamBuilder<List<TransactionModel>>(
              stream: _txController.watchByPeriod(Period.month),
              builder: (context, snapshot) {
                final txs = snapshot.data ?? [];
                double income = 0;
                double expense = 0;
                for (var t in txs) {
                  if (t.type == 'income') income += t.amount;
                  else expense += t.amount;
                }
                return Row(
                  children: [
                    _summaryCard('Tổng số dư', income - expense, Icons.account_balance_wallet, Colors.blue),
                    const SizedBox(width: 24),
                    _summaryCard('Tổng thu', income, Icons.arrow_upward, Colors.green),
                    const SizedBox(width: 24),
                    _summaryCard('Tổng chi', expense, Icons.arrow_downward, Colors.red),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            // 3. BIỂU ĐỒ & GIAO DỊCH GẦN ĐÂY
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cột trái: Biểu đồ (Chiếm 2/3)
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 500,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Dòng tiền tháng này', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        Expanded(child: _buildRealChart()), // Hàm vẽ biểu đồ thật
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 32),

                // Cột phải: Giao dịch gần đây (Chiếm 1/3)
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 500,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Giao dịch mới nhất', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Expanded(child: _buildRecentTransactionsList()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS CON ---

  Widget _summaryCard(String title, double value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                const SizedBox(height: 4),
                Text(currencyFormatter.format(value), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealChart() {
    return StreamBuilder<List<TransactionModel>>(
      stream: _txController.watchByPeriod(Period.month),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        // Sử dụng StatsService để tính toán dữ liệu
        final stats = _txController.stats.buildStats(
            txs: snapshot.data!,
            cats: [],
            period: Period.month
        );

        // Logic vẽ biểu đồ (Thu lên, Chi xuống)
        final spots = List.generate(stats.series.length, (index) {
          final dataPoint = stats.series[index];
          if (dataPoint.income >= dataPoint.expense) {
            return FlSpot(index.toDouble(), dataPoint.income.toDouble());
          } else {
            return FlSpot(index.toDouble(), -dataPoint.expense.toDouble());
          }
        });

        // Tính max Y
        double maxVal = 0;
        for(var s in spots) { if(s.y.abs() > maxVal) maxVal = s.y.abs(); }
        if (maxVal == 0) maxVal = 1000000; // Tránh lỗi chia cho 0

        return LineChart(
          LineChartData(
            minY: -maxVal * 1.2,
            maxY: maxVal * 1.2,
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(horizontalLines: [HorizontalLine(y: 0, color: Colors.grey[300]!, strokeWidth: 1, dashArray: [5,5])]),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                barWidth: 4,
                dotData: const FlDotData(show: false),
                gradient: const LinearGradient(
                  colors: [Colors.green, Colors.green, Colors.red, Colors.red],
                  stops: [0.0, 0.5, 0.5, 1.0],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [Colors.green.withOpacity(0.3), Colors.green.withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter), cutOffY: 0, applyCutOffY: true),
                aboveBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [Colors.red.withOpacity(0.3), Colors.red.withOpacity(0.0)], begin: Alignment.bottomCenter, end: Alignment.topCenter), cutOffY: 0, applyCutOffY: true),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentTransactionsList() {
    return StreamBuilder<List<TransactionModel>>(
      stream: _txController.watchByPeriod(Period.month),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final txs = snapshot.data!.take(6).toList(); // Lấy 6 cái mới nhất
        if (txs.isEmpty) return const Center(child: Text("Chưa có giao dịch"));

        return ListView.separated(
          itemCount: txs.length,
          separatorBuilder: (_,__) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final t = txs[index];
            final isIncome = t.type == 'income';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: (isIncome ? Colors.green : Colors.red).withOpacity(0.1),
                child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? Colors.green : Colors.red, size: 18),
              ),
              title: Text(t.note?.isNotEmpty == true ? t.note! : (isIncome ? 'Thu nhập' : 'Chi tiêu'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(DateFormat('dd/MM HH:mm').format(t.date), style: const TextStyle(fontSize: 12)),
              trailing: Text(
                '${isIncome ? '+' : '-'}${currencyFormatter.format(t.amount)}',
                style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          width: 500,
          height: 700,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TransactionCreateView(controller: _txController),
          ),
        ),
      ),
    );
  }
}