import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../services/report_service.dart';
import 'category_chart_item.dart'; // nếu bạn có widget này

class ExpenseReportCard extends StatelessWidget {
  final NumberFormat formatter;

  /// 0 = Tuần này, 1 = Tháng này, 2 = Năm nay
  final int selectedIndex;
  final Function(int) onChanged;

  /// uid user hiện tại
  final String userId;

  /// Inject từ ngoài để view không phụ thuộc Firestore
  final ReportService reportService;

  const ExpenseReportCard({
    super.key,
    required this.formatter,
    required this.selectedIndex,
    required this.onChanged,
    required this.userId,
    required this.reportService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _box,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Báo cáo chi tiêu',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _filter('Tuần này', 0)),
              const SizedBox(width: 8),
              Expanded(child: _filter('Tháng này', 1)),
              const SizedBox(width: 8),
              Expanded(child: _filter('Năm nay', 2)),
            ],
          ),
          const SizedBox(height: 12),

          /// Dùng FutureBuilder gọi ReportService.summaryByPeriod()
          FutureBuilder<ReportSummary>(
            future: reportService.summaryByPeriod(userId, selectedIndex),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Lỗi khi tải báo cáo chi tiêu'),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(
                    child: SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                    ),
                  ),
                );
              }

              final summary = snapshot.data!;
              final totalExpense = summary.expense.toDouble();
              final entries = summary.byCategory.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));

              final maxValue =
                  entries.isNotEmpty ? entries.first.value.toDouble() : 0.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng chi tiêu',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatter.format(totalExpense),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (entries.isEmpty)
                    const Text(
                      'Chưa có chi tiêu trong khoảng thời gian này.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    SizedBox(
                      height: 90,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: entries.take(5).map((e) {
                          final percent =
                              maxValue <= 0 ? 0.0 : e.value.toDouble() / maxValue;
                          final label = e.key.isEmpty ? 'Khác' : e.key;

                          return Expanded(
                            child: CategoryChartItem(
                              label: label,
                              percent: percent,
                              // nếu CategoryChartItem chỉ cần 2 tham số thì bỏ amount đi
                              // còn nếu cần amount, bạn thêm tham số vào class
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _filter(String text, int i) {
    final selected = selectedIndex == i;

    return GestureDetector(
      onTap: () => onChanged(i),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  BoxDecoration get _box => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      );
}
