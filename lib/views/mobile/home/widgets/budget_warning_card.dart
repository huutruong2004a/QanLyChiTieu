import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BudgetWarningCard extends StatelessWidget {
  final String categoryName;
  final num totalSpent;
  final num limitAmount;
  final bool isOverLimit;
  final num exceedAmount;

  const BudgetWarningCard({
    super.key,
    required this.categoryName,
    required this.totalSpent,
    required this.limitAmount,
    required this.isOverLimit,
    required this.exceedAmount,
  });

  String _formatMoney(num value) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
    return formatter.format(value).trim();
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (totalSpent / limitAmount) * 100;
    final isWarning = percentage >= 80 && !isOverLimit;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOverLimit
              ? Colors.red.shade300
              : (isWarning ? Colors.orange.shade300 : Colors.grey.shade300),
          width: 2,
        ),
        color: isOverLimit
            ? Colors.red.shade50
            : (isWarning ? Colors.orange.shade50 : Colors.blue.shade50),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề
          Row(
            children: [
              Icon(
                isOverLimit
                    ? Icons.error_outline
                    : (isWarning
                          ? Icons.warning_outlined
                          : Icons.info_outlined),
                color: isOverLimit
                    ? Colors.red
                    : (isWarning ? Colors.orange : Colors.blue),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  categoryName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isOverLimit
                        ? Colors.red.shade700
                        : (isWarning
                              ? Colors.orange.shade700
                              : Colors.blue.shade700),
                    fontSize: 14,
                  ),
                ),
              ),
              if (isOverLimit)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Vượt mức',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                )
              else if (isWarning)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Cảnh báo',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage > 100 ? 1.0 : percentage / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverLimit
                    ? Colors.red
                    : (isWarning ? Colors.orange : Colors.green),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Thông tin chi tiết
          Text(
            '${_formatMoney(totalSpent)} / ${_formatMoney(limitAmount)} đ (${percentage.toStringAsFixed(0)}%)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),

          // Thông báo vượt mức
          if (isOverLimit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Bạn đã vượt ${_formatMoney(exceedAmount)} đ so với hạn mức!',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else if (isWarning)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Cảnh báo: Bạn đang gần tới hạn mức chi tiêu!',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
