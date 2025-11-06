import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpensePieChart extends StatelessWidget {
  const ExpensePieChart({super.key, required this.data});
  final Map<String, num> data; // categoryName -> amount

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Center(child: Text('Chưa có dữ liệu'));

    final total = data.values.fold<num>(0, (a, b) => a + b);
    final sections = <PieChartSectionData>[];
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // giá trị lớn lên trước

    for (int i = 0; i < entries.length; i++) {
      final e = entries[i];
      final percent = total == 0 ? 0 : (e.value / total * 100);
      sections.add(
        PieChartSectionData(
          value: e.value.toDouble(),
          title: '${percent.toStringAsFixed(0)}%',
          radius: 70,
          titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
          color: _colorFor(i),
          badgeWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            // ignore: deprecated_member_use
            decoration: BoxDecoration(color: Colors.black.withOpacity(.6), borderRadius: BorderRadius.circular(6)),
            child: Text(e.key, style: const TextStyle(fontSize: 9, color: Colors.white)),
          ),
          badgePositionPercentageOffset: 1.1,
        ),
      );
    }

    return PieChart(
      PieChartData(
        sections: sections,
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        pieTouchData: PieTouchData(enabled: true),
      ),
      // ignore: deprecated_member_use
      swapAnimationDuration: const Duration(milliseconds: 500),
      // ignore: deprecated_member_use
      swapAnimationCurve: Curves.easeOut,
    );
  }

  Color _colorFor(int i) {
    const palette = [
      Color(0xFF4F46E5), Color(0xFFF59E0B), Color(0xFF10B981), Color(0xFFEF4444),
      Color(0xFF06B6D4), Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFFA3E635),
    ];
    return palette[i % palette.length];
  }
}
