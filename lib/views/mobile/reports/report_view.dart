import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../controllers/transaction_controller.dart';
import '../../../models/transaction_model.dart';
import '../../../models/category_model.dart';
import '../../../core/utils/category_icon_helper.dart';
import '../../../services/stats_service.dart';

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
  DateTime? _selectedDate; // Ngày được chọn từ date picker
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
    _selectedDate = DateTime.now(); // Mặc định là hôm nay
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
              // Lọc giao dịch theo khoảng thời gian được chọn
              final range = _controller.stats.rangeOf(
                _periods[_selectedFilterIndex],
                pivot: _selectedDate,
              );
              final filteredTxs = txs.where((tx) {
                return tx.date.isAfter(range.start) &&
                    tx.date.isBefore(range.end);
              }).toList();

              final filteredStats = _controller.stats.buildStats(
                txs: filteredTxs,
                cats: cats,
                period: _periods[_selectedFilterIndex],
              );

              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildFilterBar(),
                  const SizedBox(height: 24),
                  _buildTrendCard(filteredStats),
                  const SizedBox(height: 24),
                  ExpensePieChartWidget(stats: filteredStats, cats: cats),
                  const SizedBox(height: 24),
                  _buildCategoryList(filteredStats),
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
          onPressed: _showDatePicker,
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
    final now = DateTime.now();
    final isCurrentPeriod =
        _selectedDate != null &&
        _selectedDate!.year == now.year &&
        _selectedDate!.month == now.month &&
        _selectedDate!.day == now.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
        ),
        if (!isCurrentPeriod && _selectedDate != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Text(
                  'Xem thống kê từ ${DateFormat('dd/MM/yyyy', 'vi_VN').format(_selectedDate!)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.orange[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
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

  void _showDatePicker() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chọn ngày xem thống kê',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 320,
                width: double.maxFinite,
                child: CalendarDatePicker(
                  initialDate: _selectedDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  onDateChanged: (date) {
                    setState(() => _selectedDate = date);
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendCard(TxStats stats) {
    if (stats.series.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Xu hướng Dòng tiền',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: Center(child: Text('Chưa có dữ liệu')),
              ),
            ],
          ),
        ),
      );
    }

    // Tạo danh sách BarChartGroupData
    final barGroups = <BarChartGroupData>[];
    final maxAmount = stats.series.fold<double>(0.0, (max, p) {
      final currentMax = p.income > p.expense ? p.income : p.expense;
      return currentMax > max ? currentMax.toDouble() : max;
    });

    for (int i = 0; i < stats.series.length; i++) {
      final dataPoint = stats.series[i];
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: dataPoint.income.toDouble(),
              width: 8,
              borderRadius: BorderRadius.zero,
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green],
              ),
            ),
            BarChartRodData(
              toY: dataPoint.expense.toDouble(),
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

    final labels = stats.series.map((p) {
      final d = p.x;
      return '${d.day}/${d.month}';
    }).toList();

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
            const SizedBox(height: 8),
            Text(
              'Xanh: Thu nhập  |  Đỏ: Chi tiêu',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            // SingleChildScrollView cho phép kéo qua kéo lại
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                height: 280,
                width: _calculateChartWidth(stats.series.length),
                child: BarChart(
                  BarChartData(
                    maxY: (maxAmount == 0 ? 1 : maxAmount) * 1.2,
                    groupsSpace: 16,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => Colors.blueGrey,
                        tooltipMargin: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final index = group.x;
                          if (index >= stats.series.length) return null;
                          final date = stats.series[index].x;
                          final income = stats.series[index].income;
                          final expense = stats.series[index].expense;
                          final label = rodIndex == 0 ? 'Thu' : 'Chi';
                          final amount = rodIndex == 0 ? income : expense;
                          final color = rodIndex == 0
                              ? Colors.lightGreenAccent
                              : Colors.redAccent;
                          return BarTooltipItem(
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
                                  color: color,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= labels.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Transform.rotate(
                                angle: -0.5,
                                child: Text(
                                  labels[idx],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 60,
                          interval: (maxAmount == 0 ? 1 : maxAmount) / 4,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                _fmtMoney(value.toInt(), short: true),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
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
                      horizontalInterval: (maxAmount == 0 ? 1 : maxAmount) / 4,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withAlpha(51),
                          strokeWidth: 0.8,
                        );
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: barGroups,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tính width động cho biểu đồ dựa trên số data points
  /// Đảm bảo mỗi nhóm cột có đủ không gian để hiển thị
  double _calculateChartWidth(int dataPointCount) {
    // Base width = 60 (cho trục Y) + (mỗi nhóm cột = ~80px)
    const baseWidth = 60.0;
    const groupWidth = 80.0; // width cho mỗi nhóm (2 cột + khoảng cách)

    final calculatedWidth = baseWidth + (dataPointCount * groupWidth);

    // Tối thiểu = chiều rộng màn hình để không bị scroll nếu ít dữ liệu
    // Tối đa = cho phép cuộn thoải mái nếu nhiều dữ liệu
    return calculatedWidth.clamp(320.0, double.infinity);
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
          final entry = indexedEntry.value;
          final categoryName = entry.key;
          final amount = entry.value;
          final percentage = totalExpense > 0 ? (amount / totalExpense) : 0.0;
          final color = CategoryIconHelper.getColorByName(categoryName);
          final iconData = CategoryIconHelper.getIconByName(categoryName);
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
