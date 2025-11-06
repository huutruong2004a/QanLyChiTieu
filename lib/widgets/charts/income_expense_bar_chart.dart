import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

// ====== ĐỔI IMPORT CHO ĐÚNG ======
import '../../services/stats_service.dart'; // TxPoint

class IncomeExpenseBarChart extends StatelessWidget {
  const IncomeExpenseBarChart({super.key, required this.points});
  final List<TxPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu'));
    }

    // map -> groups
    final barGroups = <BarChartGroupData>[];
    for (int i = 0; i < points.length; i++) {
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: points[i].income.toDouble(),
              width: 8,
              borderRadius: BorderRadius.zero,
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green],
              ),
            ),
            BarChartRodData(
              toY: points[i].expense.toDouble(),
              width: 8,
              borderRadius: BorderRadius.zero,
              gradient: LinearGradient(
                colors: [Colors.red.shade400, Colors.red],
              ),
            ),
          ],
          barsSpace: 6,
        ),
      );
    }

    final maxY = points
        .map(
          (e) =>
              e.income > e.expense ? e.income.toDouble() : e.expense.toDouble(),
        )
        .fold<double>(0, (p, c) => c > p ? c : p);
    final labels = points.map((e) {
      final d = e.x;
      return '${d.day}/${d.month}';
    }).toList();

    return BarChart(
      BarChartData(
        maxY: (maxY == 0 ? 1 : maxY) * 1.2,
        groupsSpace: 10,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= labels.length) {
                  return const SizedBox.shrink();
                }
                return Transform.rotate(
                  angle: -0.6,
                  child: Text(
                    labels[idx],
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (maxY == 0 ? 1 : maxY) / 4,
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          horizontalInterval: (maxY == 0 ? 1 : maxY) / 4,
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
      // ignore: deprecated_member_use
      swapAnimationDuration: const Duration(milliseconds: 500),
      // ignore: deprecated_member_use
      swapAnimationCurve: Curves.easeOut,
    );
  }
}
