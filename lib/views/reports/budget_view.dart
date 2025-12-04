import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/budget_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../models/budget_model.dart';
import '../categories/category_create_view.dart';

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

  final currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
  );

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: const Center(child: Text('Chưa đăng nhập')),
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
                    'Chưa có định mức nào',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _showAddBudgetDialog,
                    child: const Text('Thêm Định mức'),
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
                  _buildOverallCard(
                    totalSpent,
                    totalLimit,
                    remaining,
                    overallPercent,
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
        heroTag: 'fab_budget',
        onPressed: _showAddBudgetDialog,
        backgroundColor: const Color(0xFF27AE60),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Quản lý Định mức'),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () {
          widget.onBack?.call();
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Colors.black87),
          tooltip: 'Thêm danh mục',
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
              ).showSnackBar(const SnackBar(content: Text('Đã tạo danh mục')));
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildOverallCard(
    num totalSpent,
    num totalLimit,
    num remaining,
    double percent,
  ) {
    final color = percent >= 1.0
        ? Colors.red
        : percent >= 0.8
        ? Colors.orange
        : Colors.teal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.15),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng Định mức',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đã chi tiêu',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormatter.format(totalSpent),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Định mức',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormatter.format(totalLimit),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Còn lại: ${currencyFormatter.format(remaining.clamp(0, totalLimit))}',
            style: TextStyle(
              color: remaining < 0 ? Colors.red : Colors.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
          'Chi tiết Định mức',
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
            return _buildBudgetItem(budget, spent);
          },
        ),
      ],
    );
  }

  Widget _buildBudgetItem(BudgetModel budget, num spent) {
    final percent = budget.limitAmount > 0
        ? (spent / budget.limitAmount).clamp(0.0, 1.0)
        : 0.0;
    final isOverLimit = spent > budget.limitAmount;
    final color = isOverLimit ? Colors.red : Colors.teal;

    return FutureBuilder<String>(
      future: _getCategoryName(budget.categoryId),
      builder: (context, nameSnap) {
        final categoryName = nameSnap.data ?? 'Đang tải...';

        return Container(
          padding: const EdgeInsets.all(12),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          budget.period,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editBudget(budget, categoryName);
                      } else if (value == 'delete') {
                        _deleteBudget(budget, categoryName);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Chỉnh sửa'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Xóa', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    currencyFormatter.format(spent),
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                  Text(
                    '/ ${currencyFormatter.format(budget.limitAmount)}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: percent,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String> _getCategoryName(String categoryId) async {
    final cat = await _categoryController.getCategoryById(categoryId);
    return cat?.name ?? 'Không xác định';
  }

  void _showAddBudgetDialog() {
    showDialog(
      context: context,
      builder: (context) => _BudgetDialog(
        categoryController: _categoryController,
        budgetController: _budgetController,
        onAdded: () {
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }

  void _editBudget(BudgetModel budget, String categoryName) {
    showDialog(
      context: context,
      builder: (context) => _BudgetDialog(
        categoryController: _categoryController,
        budgetController: _budgetController,
        budget: budget,
        categoryName: categoryName,
        onAdded: () {
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }

  void _deleteBudget(BudgetModel budget, String categoryName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa Định mức'),
        content: Text('Xóa định mức của "$categoryName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              _budgetController.deleteBudget(budget.id);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _BudgetDialog extends StatefulWidget {
  final CategoryController categoryController;
  final BudgetController budgetController;
  final BudgetModel? budget;
  final String? categoryName;
  final VoidCallback onAdded;

  const _BudgetDialog({
    required this.categoryController,
    required this.budgetController,
    this.budget,
    this.categoryName,
    required this.onAdded,
  });

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _limitController = TextEditingController();
  late String _selectedPeriod;
  String? _selectedCategoryId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      _limitController.text = widget.budget!.limitAmount.toString();
      _selectedPeriod = widget.budget!.period;
      _selectedCategoryId = widget.budget!.categoryId;
    } else {
      _selectedPeriod = 'monthly';
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.budget != null;

    return AlertDialog(
      title: Text(isEdit ? 'Chỉnh sửa Định mức' : 'Thêm Định mức'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEdit)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  'Danh mục: ${widget.categoryName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: StreamBuilder<List>(
                  stream: widget.categoryController.watchMyCategories(),
                  builder: (context, snapshot) {
                    final categories = snapshot.data ?? [];
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      hint: const Text('Chọn Danh mục'),
                      items: categories
                          .map(
                            (cat) => DropdownMenuItem<String>(
                              value: cat.id,
                              child: Text(cat.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedCategoryId = value);
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            TextField(
              controller: _limitController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Định mức (VNĐ)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedPeriod,
              items: const [
                DropdownMenuItem(value: 'weekly', child: Text('Hàng tuần')),
                DropdownMenuItem(value: 'monthly', child: Text('Hàng tháng')),
                DropdownMenuItem(value: 'quarterly', child: Text('Hàng quý')),
                DropdownMenuItem(value: 'yearly', child: Text('Hàng năm')),
              ],
              onChanged: (value) {
                setState(() => _selectedPeriod = value ?? 'monthly');
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: _loading ? null : _submit,
          child: Text(isEdit ? 'Cập nhật' : 'Thêm'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (widget.budget == null && _selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Danh mục')));
      return;
    }

    if (_limitController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập Định mức')));
      return;
    }

    setState(() => _loading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw 'Chưa đăng nhập';

      final limitAmount = num.parse(_limitController.text);

      if (widget.budget != null) {
        // Update
        await widget.budgetController.updateBudget(
          id: widget.budget!.id,
          limitAmount: limitAmount,
          period: _selectedPeriod,
        );
      } else {
        // Create
        await widget.budgetController.addBudget(
          categoryId: _selectedCategoryId!,
          limitAmount: limitAmount,
          period: _selectedPeriod,
        );
      }

      widget.onAdded();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
