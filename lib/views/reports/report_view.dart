import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../controllers/transaction_controller.dart';
import '../../models/transaction_model.dart';
import '../../models/category_model.dart';
import '../../services/stats_service.dart';

class ReportView extends StatefulWidget {
  final VoidCallback? onBack;

  const ReportView({super.key, this.onBack});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  late final TransactionController _controller;
  int _selectedFilterIndex = 1;
  final List<Period> _periods = [Period.week, Period.month, Period.year, Period.year];

  @override
  void initState() {
    super.initState();
    _controller = TransactionController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(),
      body: StreamBuilder<List<TransactionModel>>(
        stream: _controller.watchByPeriod(_periods[_selectedFilterIndex]),
        builder: (context, txSnap) {
          if (txSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final txs = txSnap.data ?? [];

          return StreamBuilder<List<CategoryModel>>(
            stream: _controller.watchMyCategories(),
            builder: (context, catSnap) {
              final cats = catSnap.data ?? [];
              final stats = _controller.stats.buildStats(
                  txs: txs,
                  cats: cats,
                  period: _periods[_selectedFilterIndex]
              );

              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildFilterBar(),
                  const SizedBox(height: 24),
                  _buildTrendCard(stats),
                  const SizedBox(height: 24),
                  _buildStructureCard(stats),
                  const SizedBox(height: 24),
                  _buildCategoryList(stats),
                ],
              );
            },
          );
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Báo cáo Chi tiêu', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      backgroundColor: Colors.transparent,
      elevation: 0,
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
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.calendar_today_outlined, color: Colors.black54),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFilterBar() {
    final filters = ['Tuần', 'Tháng', 'Năm', 'Tùy chỉnh'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(filters.length, (index) {
          return _buildFilterChip(filters[index], index);
        }),
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    bool isSelected = _selectedFilterIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilterIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              // ignore: deprecated_member_use
              ? [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 1, blurRadius: 5)]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black87 : Colors.green.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTrendCard(TxStats stats) {
    // Dữ liệu giả cho biểu đồ đường
    final List<FlSpot> dummySpots = List.generate(28, (index) {
      return FlSpot(index.toDouble(), (sin(index * 0.5) * 10 + 15) * 100000);
    });

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Xu hướng chi tiêu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              '${_fmtMoney(stats.totalExpense, short: false)}đ',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Tháng này ', style: TextStyle(color: Colors.grey)),
                  TextSpan(
                    text: '-15% so với tháng trước',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 150,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),

                  // ===== PHẦN CẬP NHẬT CÚ PHÁP NẰM Ở ĐÂY =====
                  titlesData: FlTitlesData(
                    // Chỉ hiển thị trục dưới cùng (bottom)
                    bottomTitles: AxisTitles(sideTitles: _bottomTitles),

                    // Để ẩn các trục khác, chỉ cần không cung cấp chúng
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  // ===========================================

                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: dummySpots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          // ignore: deprecated_member_use
                          colors: [Colors.green.withOpacity(0.3), Colors.green.withOpacity(0.0)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  SideTitles get _bottomTitles => SideTitles(
    showTitles: true,
    interval: 1,
    getTitlesWidget: (value, meta) {
      String text = '';
      switch (value.toInt()) {
        case 3: text = 'Tuần 1'; break;
        case 10: text = 'Tuần 2'; break;
        case 17: text = 'Tuần 3'; break;
        case 24: text = 'Tuần 4'; break;
      }
      // SỬA LẠI CÁCH GỌI SideTitleWidget CHO ĐÚNG
      return SideTitleWidget(
        meta: meta,
        space: 4,
        child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      );
    },
  );

  Widget _buildStructureCard(TxStats stats) {
    // Lấy dữ liệu từ logic có sẵn của bạn
    final pieData = stats.expenseByCategoryName;
    final List<Color> colors = [Colors.green, Colors.red, Colors.orange, Colors.blue, Colors.purple];
    int colorIndex = 0;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cơ cấu chi tiêu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sections: pieData.entries.map((entry) {
                        final color = colors[colorIndex++ % colors.length];
                        return PieChartSectionData(
                          color: color,
                          value: entry.value.toDouble(),
                          title: '',
                          radius: 30,
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Tổng chi', style: TextStyle(color: Colors.grey)),
                      Text(
                        _fmtMoney(stats.totalExpense, short: true),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(TxStats stats) {
    final categoryExpenses = stats.expenseByCategoryName;
    final totalExpense = stats.totalExpense;
    final List<Color> colors = [Colors.green, Colors.blue, Colors.orange, Colors.red, Colors.purple];
    int colorIndex = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Chi tiêu theo Danh mục', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...categoryExpenses.entries.map((entry) {
          final categoryName = entry.key;
          final amount = entry.value;
          final percentage = totalExpense > 0 ? (amount / totalExpense) : 0.0;
          final color = colors[colorIndex++ % colors.length];
          // TODO: Lấy icon thật từ CategoryModel
          final iconData = {
            'Ăn uống': Icons.restaurant,
            'Di chuyển': Icons.directions_bus,
            'Mua sắm': Icons.shopping_bag_outlined,
          }[categoryName] ?? Icons.receipt_long;

          return _buildCategoryListItem(iconData, color, categoryName, amount, percentage);
        }).toList()
      ],
    );
  }

  Widget _buildCategoryListItem(IconData icon, Color color, String name, num amount, double percentage) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                // ignore: deprecated_member_use
                CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${_fmtMoney(amount, short: false)}đ', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: Colors.grey.shade200,
                    color: color,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 12),
                Text('${(percentage * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.grey)),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Helper để format tiền
  String _fmtMoney(num v, {bool short = false}) {
    if (short && v >= 1000000) {
      return '${(v / 1000000).toStringAsFixed(2)}M';
    }
    return NumberFormat.decimalPattern('vi_VN').format(v);
  }
}