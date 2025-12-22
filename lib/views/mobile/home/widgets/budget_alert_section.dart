import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../controllers/transaction_controller.dart';
import '../../../../models/category_model.dart';
import '../../../../services/budget_service.dart';
import 'budget_warning_card.dart';

class BudgetAlertSection extends StatelessWidget {
  final TransactionController controller;

  const BudgetAlertSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<List<CategoryModel>>(
      stream: controller.watchMyCategories(),
      builder: (context, catSnapshot) {
        final categories = catSnapshot.data ?? [];
        if (categories.isEmpty) return const SizedBox.shrink();

        return FutureBuilder<List<BudgetCheckResult>>(
          future: _checkAllCategoryBudgets(categories),
          builder: (context, budgetSnapshot) {
            if (budgetSnapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              );
            }

            final budgets = budgetSnapshot.data ?? [];

            // Filter chỉ những category có cảnh báo (vượt mức hoặc gần mức)
            final warnings = budgets.where((b) {
              final percentage = (b.totalSpent / b.limitAmount) * 100;
              return b.isOverLimit || percentage >= 80;
            }).toList();

            if (warnings.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Cảnh báo chi tiêu',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: warnings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final budget = warnings[index];
                      return BudgetWarningCard(
                        categoryName: budget.categoryName,
                        totalSpent: budget.totalSpent,
                        limitAmount: budget.limitAmount,
                        isOverLimit: budget.isOverLimit,
                        exceedAmount: budget.exceedAmount,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<List<BudgetCheckResult>> _checkAllCategoryBudgets(
    List<CategoryModel> categories,
  ) async {
    final results = <BudgetCheckResult>[];
    final db = FirebaseFirestore.instance;
    final budgetService = BudgetService(db);

    for (final category in categories) {
      try {
        final result = await budgetService.checkAfterExpense(
          userId: category.userId,
          categoryId: category.id,
          newExpenseAmount: 0,
          date: DateTime.now(),
        );
        results.add(result);
      } catch (e) {
        // Skip categories with errors
        continue;
      }
    }

    return results;
  }
}
