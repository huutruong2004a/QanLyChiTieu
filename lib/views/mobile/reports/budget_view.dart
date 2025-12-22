import "package:flutter/material.dart";
import "package:firebase_auth/firebase_auth.dart";

import "../../../controllers/category_controller.dart";
import "../../../controllers/budget_controller.dart";
import "../../../controllers/transaction_controller.dart";
import "../../../models/budget_model.dart";
import "../categories/category_create_view.dart";
import "widgets/budget_dialog.dart";
import "widgets/budget_overall_card.dart";
import "widgets/budget_index_card.dart";
import "widgets/budget_item.dart";

class BudgetView extends StatefulWidget {
  final VoidCallback? onBack;
  const BudgetView({super.key, this.onBack});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<BudgetView> {
  late final CategoryController _categoryController = CategoryController();
  late final BudgetController _budgetController = BudgetController();
  late final TransactionController _transactionController =
      TransactionController();

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: const Center(child: Text("Chưa đăng nhập")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(),
      body: StreamBuilder<List<BudgetModel>>(
        stream: _budgetController.watchMyBudgets(),
        builder: (context, budgetSnapshot) {
          if (budgetSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final budgets = budgetSnapshot.data ?? [];

          if (budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Chưa có định mức nào",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _showAddBudgetDialog,
                    child: const Text("Thêm định mức"),
                  ),
                ],
              ),
            );
          }

          final totalLimit = budgets.fold<num>(
            0,
            (total, item) => total + item.limitAmount,
          );

          return StreamBuilder<Map<String, num>>(
            stream: _transactionController.watchTotalSpentPerCategory(),
            builder: (context, spentSnapshot) {
              final totalSpentPerCategory = spentSnapshot.data ?? {};
              final totalSpent = totalSpentPerCategory.values.fold<num>(
                0,
                (total, amount) => total + amount,
              );
              final overallPercent = totalLimit > 0
                  ? (totalSpent / totalLimit)
                  : 0.0;
              final remaining = totalLimit - totalSpent;

              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  BudgetOverallCard(
                    totalSpent: totalSpent,
                    totalLimit: totalLimit,
                    remaining: remaining,
                    percent: overallPercent,
                  ),
                  const SizedBox(height: 24),
                  BudgetIndexCard(
                    budgets: budgets,
                    totalSpentPerCategory: totalSpentPerCategory,
                    categoryController: _categoryController,
                  ),
                  const SizedBox(height: 24),
                  _buildBudgetList(budgets, totalSpentPerCategory),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab_budget",
        onPressed: _showAddBudgetDialog,
        backgroundColor: const Color(0xFF27AE60),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("Quản ký định mức"),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => widget.onBack?.call(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Colors.black87),
          tooltip: "Thêm danh mục",
          onPressed: () async {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CategoryCreateView(controller: _categoryController),
              ),
            );
            if (created == true && mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Đã tạo danh mục")));
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBudgetList(
    List<BudgetModel> budgets,
    Map<String, num> totalSpentPerCategory,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Chi tiết định mức",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: budgets.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, index) {
            final budget = budgets[index];
            final spent = totalSpentPerCategory[budget.categoryId] ?? 0;
            return BudgetItem(
              budget: budget,
              spent: spent,
              categoryController: _categoryController,
              onEdit: () => _editBudget(budget),
              onDelete: () => _deleteBudget(budget),
            );
          },
        ),
      ],
    );
  }

  void _showAddBudgetDialog() {
    showDialog(
      context: context,
      builder: (context) => BudgetDialog(
        categoryController: _categoryController,
        budgetController: _budgetController,
        onAdded: () {
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }

  void _editBudget(BudgetModel budget) {
    showDialog(
      context: context,
      builder: (context) => FutureBuilder<String>(
        future: _getCategoryName(budget.categoryId),
        builder: (context, nameSnap) {
          return BudgetDialog(
            categoryController: _categoryController,
            budgetController: _budgetController,
            budget: budget,
            categoryName: nameSnap.data ?? "Đang tải...",
            onAdded: () {
              Navigator.pop(context);
              setState(() {});
            },
          );
        },
      ),
    );
  }

  void _deleteBudget(BudgetModel budget) {
    _getCategoryName(budget.categoryId).then((categoryName) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Xoá định mức"),
          content: Text("Xoá định mức của \"$categoryName\"?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Huỷ"),
            ),
            TextButton(
              onPressed: () {
                _budgetController.deleteBudget(budget.id);
                Navigator.pop(context);
                setState(() {});
              },
              child: const Text("Xoá", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    });
  }

  Future<String> _getCategoryName(String categoryId) async {
    final cat = await _categoryController.getCategoryById(categoryId);
    return cat?.name ?? "Không xác định";
  }
}
