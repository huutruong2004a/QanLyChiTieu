import 'package:flutter/material.dart';
import 'package:quan_ly_chi_tieu/widgets/app_button.dart';

// Đổi import theo dự án của bạn
import '../../controllers/category_controller.dart';

class CategoryCreateView extends StatefulWidget {
  const CategoryCreateView({super.key, required this.controller});
  final CategoryController controller;

  @override
  State<CategoryCreateView> createState() => _CategoryCreateViewState();
}

class _CategoryCreateViewState extends State<CategoryCreateView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _limit = TextEditingController();
  String _period = 'monthly';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Thêm danh mục')),
      floatingActionButton: const HomeButton(isFloating: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Tên danh mục',
                  border: OutlineInputBorder(),
                  hintText: 'Ví dụ: Ăn uống',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Không được để trống'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _limit,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Giới hạn chi (VND)',
                  border: OutlineInputBorder(),
                  hintText: 'Ví dụ: 3000000',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Nhập số tiền';
                  final n = num.tryParse(v.replaceAll(',', ''));
                  if (n == null || n < 0) return 'Số tiền không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kỳ hạn',
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _period,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: 'weekly',
                        child: Text('Weekly (Tuần)'),
                      ),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text('Monthly (Tháng)'),
                      ),
                      DropdownMenuItem(
                        value: 'quarterly',
                        child: Text('Quarterly (Quý)'),
                      ),
                      DropdownMenuItem(
                        value: 'yearly',
                        child: Text('Yearly (Năm)'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _period = v ?? 'monthly'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                onPressed: _saving ? null : _submit,
                label: const Text('Lưu danh mục'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '“Kỳ hạn” dùng cho kiểm tra vượt hạn mức theo Tuần/Tháng/Quý/Năm.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final limit = num.parse(_limit.text.replaceAll(',', '').trim());
      await widget.controller.addCategory(
        name: _name.text.trim(),
        limitAmount: limit,
        period: _period,
      );
      if (!mounted) return;
      Navigator.pop(context, true); // báo về ListView là đã tạo
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
