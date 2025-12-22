import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../../controllers/transaction_controller.dart';
import '../../../../models/transaction_model.dart';
import '../../../../models/category_model.dart';
import '../../../../services/stats_service.dart';
// Import file report mobile để tái sử dụng Widget biểu đồ tròn
import '../../mobile/reports/report_view.dart';

class WebReportPage extends StatefulWidget {
  const WebReportPage({super.key});

  @override
  State<WebReportPage> createState() => _WebReportPageState();
}

class _WebReportPageState extends State<WebReportPage> {
  final TransactionController _controller = TransactionController();
  final Period _period = Period.month;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<List<TransactionModel>>(
        stream: _controller.watchByPeriod(_period),
        builder: (context, txSnap) {
          if (!txSnap.hasData) return const Center(child: CircularProgressIndicator());

          return StreamBuilder<List<CategoryModel>>(
            stream: _controller.watchMyCategories(),
            builder: (context, catSnap) {
              final cats = catSnap.data ?? [];
              final stats = _controller.stats.buildStats(
                  txs: txSnap.data!,
                  cats: cats,
                  period: _period
              );

              return Padding(
                padding: const EdgeInsets.all(32),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cột 1: Biểu đồ Dòng tiền (Line Chart)
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildWebTrendCard(stats),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),

                    // Cột 2: Biểu đồ Tròn (Pie Chart) - Tái sử dụng từ Mobile
                    Expanded(
                      flex: 1,
                      child: ExpensePieChartWidget(
                        stats: stats,
                        cats: cats, // <--- ĐÃ SỬA: Truyền thêm cats vào đây
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Hàm vẽ biểu đồ Line (Đã viết đầy đủ logic Thu Lên - Chi Xuống)
  Widget _buildWebTrendCard(TxStats stats) {
    final maxAmount = stats.series.fold<double>(0.0, (max, p) {
      final currentMax = p.income > p.expense ? p.income : p.expense;
      return currentMax > max ? currentMax.toDouble() : max;
    });

    final spots = List.generate(stats.series.length, (index) {
      final dataPoint = stats.series[index];
      if (dataPoint.income >= dataPoint.expense) {
        return FlSpot(index.toDouble(), dataPoint.income.toDouble());
      } else {
        return FlSpot(index.toDouble(), -dataPoint.expense.toDouble());
      }
    });

    return Container(
      height: 500,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withAlpha(20), blurRadius: 10)]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Xu hướng Dòng tiền', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: -(maxAmount * 1.2),
                maxY: maxAmount * 1.2,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => Colors.blueGrey,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        if (index >= stats.series.length) return null;

                        final isPositive = spot.y >= 0;
                        final label = isPositive ? 'Dòng tiền dương' : 'Dòng tiền âm';
                        final date = stats.series[index].x;
                        final amount = spot.y.abs();

                        return LineTooltipItem(
                          '${DateFormat('dd/MM', 'vi_VN').format(date)}\n',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(
                              text: '$label: ${NumberFormat.currency(locale: 'vi', symbol: 'đ').format(amount)}',
                              style: TextStyle(color: isPositive ? Colors.lightGreenAccent : Colors.redAccent, fontWeight: FontWeight.w500),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
                extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(y: 0, color: Colors.grey.withOpacity(0.5), strokeWidth: 1, dashArray: [5, 5])
                    ]
                ),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(sideTitles: _getBottomTitles(stats)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots.isNotEmpty ? spots : [const FlSpot(0, 0)],
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [Colors.green, Colors.green, Colors.red, Colors.red],
                      stops: [0.0, 0.5, 0.5, 1.0],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [Colors.green.withOpacity(0.3), Colors.green.withOpacity(0.0)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      cutOffY: 0,
                      applyCutOffY: true,
                    ),
                    aboveBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [Colors.red.withOpacity(0.3), Colors.red.withOpacity(0.0)],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      cutOffY: 0,
                      applyCutOffY: true,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  SideTitles _getBottomTitles(TxStats stats) {
    return SideTitles(
      showTitles: true,
      reservedSize: 30,
      getTitlesWidget: (value, meta) {
        final index = value.toInt();
        if (index < stats.series.length) {
          // Logic hiện label: Đầu, Giữa, Cuối để đỡ rối
          if (index == 0 || index == (stats.series.length / 2).floor() || index == stats.series.length - 1) {
            final dateTime = stats.series[index].x;
            // Ở Web đang fix cứng là Month, nên hiện ngày
            final textLabel = DateFormat('d/MM').format(dateTime);

            return SideTitleWidget(
              meta: meta,
              space: 4,
              child: Text(textLabel, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            );
          }
        }
        return const Text('');
      },
    );
  }
}