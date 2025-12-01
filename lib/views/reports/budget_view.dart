import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

// ===== KIỂM TRA VÀ SỬA LẠI ĐƯỜNG DẪN IMPORT =====
import '../../controllers/category_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../models/category_model.dart';
import '../categories/category_create_view.dart'; // Màn hình thêm ngân sách mới
// ===============================================

class BudgetView extends StatefulWidget {
  final VoidCallback? onBack;
  const BudgetView({super.key, this.onBack});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<BudgetView> {
  late final CategoryController _categoryController = CategoryController();
  late final TransactionController _transactionController =
      TransactionController();
  final currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(),
      body: StreamBuilder<List<CategoryModel>>(
        stream: _categoryController.watchMyCategories(),
        builder: (context, categorySnapshot) {
          if (categorySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final budgets = categorySnapshot.data ?? [];
          final totalLimit = budgets.fold<num>(
            0,
            (sum, item) => sum + item.limitAmount,
          );

          return StreamBuilder<Map<String, num>>(
            stream: _transactionController.watchTotalSpentPerCategory(),
            builder: (context, spentSnapshot) {
              final totalSpentPerCategory = spentSnapshot.data ?? {};
              final totalSpent = totalSpentPerCategory.values.fold<num>(
                0,
                (sum, amount) => sum + amount,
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
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CategoryCreateView(controller: _categoryController),
            ),
          );
        },
        backgroundColor: const Color(0xFF27AE60),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Ngân sách',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () {
          if (widget.onBack != null) {
            widget.onBack!();
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () {},
          child: Text(
            'Tháng 8, 2024',
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  Widget _buildOverallCard(
    num totalSpent,
    num totalLimit,
    num remaining,
    double percent,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng chi tiêu tháng',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CircularPercentIndicator(
              radius: 60.0,
              lineWidth: 12.0,
              percent: percent.clamp(0.0, 1.0),
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${(percent * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  const Text("Đã chi", style: TextStyle(color: Colors.grey)),
                ],
              ),
              progressColor: Colors.green,
              backgroundColor: Colors.grey.shade200,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(height: 16),
            Text(
              currencyFormatter.format(totalSpent),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(
              'trên tổng ${currencyFormatter.format(totalLimit)}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Còn lại: ${currencyFormatter.format(remaining)}',
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetList(
    List<CategoryModel> budgets,
    Map<String, num> totalSpentPerCategory,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Danh sách ngân sách',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...budgets.map((budget) {
          final spent = totalSpentPerCategory[budget.id] ?? 0;
          return _buildBudgetListItem(budget, spent);
        }).toList(),
      ],
    );
  }

  Widget _buildBudgetListItem(CategoryModel budget, num spent) {
    final limit = budget.limitAmount;
    final percent = limit > 0 ? (spent / limit) : 0.0;
    final remaining = limit - spent;
    final isOverLimit = percent > 1.0;

    Color progressColor;
    if (isOverLimit) {
      progressColor = Colors.red;
    } else if (percent > 0.8) {
      progressColor = Colors.orange;
    } else if (percent > 0.5) {
      progressColor = Colors.blue;
    } else {
      progressColor = Colors.purple;
    }

    return GestureDetector(
      onLongPress: () => _showBudgetOptionsMenu(context, budget),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  // ignore: deprecated_member_use
                  CircleAvatar(
                    backgroundColor: progressColor.withOpacity(0.1),
                    child: Icon(Icons.restaurant, color: progressColor),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    budget.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editBudget(budget);
                      } else if (value == 'delete') {
                        _deleteBudget(budget);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Sửa hạn mức'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Xoá danh mục'),
                          ],
                        ),
                      ),
                    ],
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.grey[600],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(percent * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isOverLimit ? Colors.red : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: percent.clamp(0.0, 1.0),
                backgroundColor: Colors.grey.shade200,
                color: progressColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(5),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Đã chi ${NumberFormat.decimalPattern('vi_VN').format(spent)} / ${NumberFormat.decimalPattern('vi_VN').format(limit)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    isOverLimit
                        ? 'Vượt ${NumberFormat.decimalPattern('vi_VN').format(remaining.abs())}'
                        : 'Còn ${NumberFormat.decimalPattern('vi_VN').format(remaining)}',
                    style: TextStyle(
                      color: isOverLimit ? Colors.red : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editBudget(CategoryModel budget) {
    final limitController = TextEditingController(
      text: budget.limitAmount.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sửa hạn mức'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Danh mục: ${budget.name}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: limitController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Hạn mức mới (VNĐ)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Huỷ'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newLimit = num.tryParse(limitController.text);
              if (newLimit != null && newLimit > 0) {
                Navigator.pop(dialogContext);
                await _categoryController.updateCategory(
                  id: budget.id,
                  limitAmount: newLimit,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cập nhật hạn mức thành công'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vui lòng nhập số tiền hợp lệ'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              }
              limitController.dispose();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Lưu', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deleteBudget(CategoryModel budget) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xoá danh mục'),
        content: Text(
          'Bạn chắc chắn muốn xoá danh mục "${budget.name}"?\n\nCác giao dịch của danh mục này sẽ không bị xoá, chỉ mất hạn mức chi tiêu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Huỷ'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _categoryController.deleteCategory(budget.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã xoá danh mục'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xoá', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showBudgetOptionsMenu(BuildContext context, CategoryModel budget) {
    // This is now handled by PopupMenuButton, but keeping for long-press support
  }
}
