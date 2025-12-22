import 'package:flutter/material.dart';

import '../../../../controllers/category_controller.dart';
import '../../../../models/budget_model.dart';

class BudgetIndexCard extends StatelessWidget {
  final List<BudgetModel> budgets;
  final Map<String, num> totalSpentPerCategory;
  final CategoryController categoryController;

  const BudgetIndexCard({
    required this.budgets,
    required this.totalSpentPerCategory,
    required this.categoryController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Danh sách Định mức',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (budgets.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Chưa có định mức',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: budgets.map((budget) {
                  final spent = totalSpentPerCategory[budget.categoryId] ?? 0;
                  final percent = budget.limitAmount > 0
                      ? (spent / budget.limitAmount).clamp(0.0, 1.0)
                      : 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FutureBuilder<String>(
                      future: _getCategoryName(budget.categoryId),
                      builder: (context, nameSnap) {
                        final categoryName = nameSnap.data ?? '...';

                        return Container(
                          width: 110,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: percent >= 1.0
                                ? Colors.red.withValues(alpha: 0.1)
                                : percent >= 0.8
                                ? Colors.orange.withValues(alpha: 0.1)
                                : Colors.teal.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: percent >= 1.0
                                  ? Colors.red
                                  : percent >= 0.8
                                  ? Colors.orange
                                  : Colors.teal,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                categoryName,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(percent * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: percent >= 1.0
                                      ? Colors.red
                                      : percent >= 0.8
                                      ? Colors.orange
                                      : Colors.teal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: percent,
                                  minHeight: 4,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    percent >= 1.0
                                        ? Colors.red
                                        : percent >= 0.8
                                        ? Colors.orange
                                        : Colors.teal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Future<String> _getCategoryName(String categoryId) async {
    final cat = await categoryController.getCategoryById(categoryId);
    return cat?.name ?? 'Không xác định';
  }
}
