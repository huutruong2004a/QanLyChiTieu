import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class IncomeExpenseItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;
  final Color color;

  const IncomeExpenseItem({
    super.key,
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
            // ignore: deprecated_member_use
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(
              NumberFormat.decimalPattern("vi_VN").format(amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        )
      ],
    );
  }
}
