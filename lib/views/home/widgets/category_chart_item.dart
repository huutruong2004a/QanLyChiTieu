import 'package:flutter/material.dart';

class CategoryChartItem extends StatelessWidget {
  final String label;
  final double percent; // 0.0 -> 1.0

  const CategoryChartItem({
    super.key,
    required this.label,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    // Giới hạn max chiều cao bar
    const double maxBarHeight = 60;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Phần cột (bar)
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 24,
              height: maxBarHeight * percent.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFB2F1D8), // tùy bạn chỉnh màu
              ),
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Phần text dưới cột
        SizedBox(
          height: 18,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}
