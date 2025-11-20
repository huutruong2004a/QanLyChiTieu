import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'category_chart_item.dart';

class ExpenseReportCard extends StatelessWidget {
  final NumberFormat formatter;
  final double totalExpense;
  final int selectedIndex;
  final Function(int) onChanged;

  const ExpenseReportCard({
    super.key,
    required this.formatter,
    required this.totalExpense,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Báo cáo chi tiêu",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _filter("Tuần này", 0),
              _filter("Tháng này", 1),
              _filter("Năm nay", 2),
            ],
          ),
          const SizedBox(height: 20),
          Text("Tổng chi tiêu", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(
            formatter.format(totalExpense),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              CategoryChartItem(label: "Ăn uống", percent: 0.4),
              CategoryChartItem(label: "Di chuyển", percent: 0.2),
              CategoryChartItem(label: "Mua sắm", percent: 0.25),
              CategoryChartItem(label: "Hóa đơn", percent: 0.1),
              CategoryChartItem(label: "Khác", percent: 0.05),
            ],
          )
        ],
      ),
    );
  }

  Widget _filter(String text, int i) {
    final selected = selectedIndex == i;
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => onChanged(i),
      selectedColor: const Color(0xFF2C3A47),
      backgroundColor: const Color(0xFFF0F2F5),
      labelStyle:
          TextStyle(color: selected ? Colors.white : Colors.black54),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  BoxDecoration get _box => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 10,
              spreadRadius: 1)
        ],
      );
}
