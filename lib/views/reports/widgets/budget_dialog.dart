import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../controllers/category_controller.dart';
import '../../../controllers/budget_controller.dart';
import '../../../models/budget_model.dart';

class BudgetDialog extends StatefulWidget {
  final CategoryController categoryController;
  final BudgetController budgetController;
  final BudgetModel? budget;
  final String? categoryName;
  final VoidCallback onAdded;

  const BudgetDialog({
    required this.categoryController,
    required this.budgetController,
    this.budget,
    this.categoryName,
    required this.onAdded,
  });

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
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
        // Delay để Firestore kịp sync dữ liệu
        await Future.delayed(const Duration(milliseconds: 500));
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
