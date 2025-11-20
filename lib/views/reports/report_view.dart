import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../controllers/transaction_controller.dart';
import '../../models/transaction_model.dart';
import '../../models/category_model.dart';
import '../../services/stats_service.dart';

const List<Color> _colorPalette = [
  Colors.green,
  Colors.blue,
  Colors.orange,
  Colors.red,
  Colors.purple,
  Colors.teal,
  Colors.pink,
  Colors.amber,
];

class ReportView extends StatefulWidget {
  final VoidCallback? onBack;
  const ReportView({super.key, this.onBack});
  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  late final TransactionController _controller;
  int _selectedFilterIndex = 1;
  final List<Period> _periods = [
    Period.week,
    Period.month,
    Period.year,
    Period.year,
  ];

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
                period: _periods[_selectedFilterIndex],
              );

              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildFilterBar(),
                  const SizedBox(height: 24),
                  _buildTrendCard(stats),
                  const SizedBox(height: 24),
                  ExpensePieChartWidget(stats: stats, cats: cats),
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
      title: const Text(
        'Báo cáo Chi tiêu',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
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
          icon: const Icon(
            Icons.calendar_today_outlined,
            color: Colors.black54,
          ),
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
      onTap: () => setState(() => _selectedFilterIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    // SỬA LẠI ĐÚNG Ở ĐÂY
                    color: Colors.grey.withAlpha(51),
                    spreadRadius: 1,
                    blurRadius: 5,
                  ),
                ]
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

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Xu hướng Dòng tiền',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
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
                          final label = isPositive ? 'Tổng Thu' : 'Tổng Chi';
                          final date = stats.series[index].x;
                          final amount = spot.y.abs();
                          return LineTooltipItem(
                            '${DateFormat('dd/MM', 'vi_VN').format(date)}\n',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    '$label: ${_fmtMoney(amount, short: false)}',
                                style: TextStyle(
                                  color: isPositive
                                      ? Colors.lightGreenAccent
                                      : Colors.redAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        }).toList();
                      },
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 0,
                        color: Colors.grey.withAlpha(128),
                        strokeWidth: 1,
                        dashArray: [5, 5],
                      ),
                    ],
                  ),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: _getBottomTitles(stats),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots.isNotEmpty ? spots : [const FlSpot(0, 0)],
                      isCurved: true,
                      gradient: const LinearGradient(
                        colors: [
                          Colors.green,
                          Colors.green,
                          Colors.red,
                          Colors.red,
                        ],
                        stops: [0.0, 0.5, 0.5, 1.0],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.withAlpha(77),
                            Colors.green.withAlpha(0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        cutOffY: 0,
                        applyCutOffY: true,
                      ),
                      aboveBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.withAlpha(77),
                            Colors.red.withAlpha(0),
                          ],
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
            ),
          ],
        ),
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
          if (index == 0 ||
              index == (stats.series.length / 2).floor() ||
              index == stats.series.length - 1) {
            final dateTime = stats.series[index].x;
            final period = _periods[_selectedFilterIndex];
            String textLabel;
            if (period == Period.week) {
              textLabel = DateFormat('E', 'vi_VN').format(dateTime);
            } else if (period == Period.month) {
              textLabel = DateFormat('d').format(dateTime);
            } else {
              textLabel = 'T${DateFormat('M').format(dateTime)}';
            }
            return SideTitleWidget(
              meta: meta,
              space: 4,
              child: Text(
                textLabel,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            );
          }
        }
        return const Text('');
      },
    );
  }

  Widget _buildCategoryList(TxStats stats) {
    final categoryExpenses = stats.expenseByCategoryName;
    final totalExpense = stats.totalExpense;

    final sortedEntries = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chi tiêu theo Danh mục',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...sortedEntries.asMap().entries.map((indexedEntry) {
          final index = indexedEntry.key;
          final entry = indexedEntry.value;
          final categoryName = entry.key;
          final amount = entry.value;
          final percentage = totalExpense > 0 ? (amount / totalExpense) : 0.0;
          final color = _colorPalette[index % _colorPalette.length];
          final iconData =
              {
                'Ăn uống': Icons.restaurant,
                'Di chuyển': Icons.directions_bus,
                'Mua sắm': Icons.shopping_bag_outlined,
              }[categoryName] ??
              Icons.receipt_long;
          return _buildCategoryListItem(
            iconData,
            color,
            categoryName,
            amount,
            percentage,
          );
          // ignore: unnecessary_to_list_in_spreads
        }).toList(),
      ],
    );
  }

  Widget _buildCategoryListItem(
    IconData icon,
    Color color,
    String name,
    num amount,
    double percentage,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(26),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(
                  '${_fmtMoney(amount, short: false)}đ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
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
                Text(
                  '${(percentage * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtMoney(num v, {bool short = false}) {
    if (short && v >= 1000000) {
      return '${(v / 1000000).toStringAsFixed(2)}M';
    }
    return NumberFormat.decimalPattern('vi_VN').format(v);
  }
}

class ExpensePieChartWidget extends StatefulWidget {
  final TxStats stats;
  final List<CategoryModel> cats;

  const ExpensePieChartWidget({
    super.key,
    required this.stats,
    required this.cats,
  });

  @override
  State<ExpensePieChartWidget> createState() => _ExpensePieChartWidgetState();
}

class _ExpensePieChartWidgetState extends State<ExpensePieChartWidget> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final pieData = widget.stats.expenseByCategoryName;

    // 👉 FIX 1: Nếu không có dữ liệu => không vẽ PieChart
    if (pieData.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cơ cấu chi tiêu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Hiện chưa có dữ liệu chi tiêu để hiển thị biểu đồ.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Nếu có dữ liệu thì tiếp tục như cũ
    final totalExpense = widget.stats.totalExpense > 0
        ? widget.stats.totalExpense
        : 1;

    final sortedEntries = pieData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cơ cấu chi tiêu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          _touchedPieIndex = -1;
                          return;
                        }
                        _touchedPieIndex = pieTouchResponse
                            .touchedSection!
                            .touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 60,
                  sections: List.generate(sortedEntries.length, (i) {
                    final isTouched = i == _touchedPieIndex;
                    final fontSize = isTouched ? 16.0 : 12.0;
                    final radius = isTouched ? 40.0 : 30.0;
                    final entry = sortedEntries[i];
                    final percentage = (entry.value / totalExpense * 100);
                    final percentageText = percentage.toStringAsFixed(1);
                    final color = _colorPalette[i % _colorPalette.length];

                    return PieChartSectionData(
                      color: color,
                      value: entry.value.toDouble(),
                      title: percentage < 4 && !isTouched
                          ? ''
                          : isTouched
                          ? '${entry.key}\n$percentageText%'
                          : '$percentageText%',
                      radius: radius,
                      titleStyle: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 2),
                        ],
                      ),
                      titlePositionPercentageOffset: 0.55,
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
