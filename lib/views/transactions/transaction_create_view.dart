import 'package:flutter/material.dart';

// ====== ĐỔI IMPORT CHO ĐÚNG ======
import '../../controllers/transaction_controller.dart';
import '../../models/category_model.dart';

class TransactionCreateView extends StatefulWidget {
  const TransactionCreateView({super.key, required this.controller});
  final TransactionController controller;

  @override
  State<TransactionCreateView> createState() => _TransactionCreateViewState();
}

enum _TxType { expense, income }

class _TransactionCreateViewState extends State<TransactionCreateView> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  _TxType _type = _TxType.expense;
  String? _categoryId;
  bool _saving = false;

  @override
  void dispose() { _amount.dispose(); _note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm giao dịch')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_TxType>(
                segments: const [
                  ButtonSegment(value: _TxType.expense, label: Text('Chi'), icon: Icon(Icons.call_made)),
                  ButtonSegment(value: _TxType.income, label: Text('Thu'), icon: Icon(Icons.call_received)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() {
                  _type = s.first;
                  if (_type == _TxType.income) _categoryId = null;
                }),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Số tiền', border: OutlineInputBorder(), hintText: 'VD: 150000'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Nhập số tiền';
                  final n = num.tryParse(v.replaceAll(',', ''));
                  if (n == null || n <= 0) return 'Số tiền không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              ListTile(
                leading: const Icon(Icons.event), contentPadding: EdgeInsets.zero,
                title: const Text('Ngày'), subtitle: Text(_fmtDate(_date)),
                onTap: () async {
                  final p = await showDatePicker(
                    context: context, initialDate: _date,
                    firstDate: DateTime(DateTime.now().year - 3),
                    lastDate: DateTime(DateTime.now().year + 3),
                  );
                  if (p != null) setState(() => _date = p);
                },
              ),

              if (_type == _TxType.expense) const SizedBox(height: 8),

              if (_type == _TxType.expense)
                StreamBuilder<List<CategoryModel>>(
                  stream: widget.controller.watchMyCategories(),
                  builder: (context, snap) {
                    final cats = snap.data ?? [];
                    return InputDecorator(
                      decoration: const InputDecoration(labelText: 'Danh mục (bắt buộc)', border: OutlineInputBorder()),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _categoryId, isExpanded: true,
                          items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
                          onChanged: (v) => setState(() => _categoryId = v),
                          hint: const Text('Chọn danh mục'),
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _note, maxLines: 2,
                decoration: const InputDecoration(labelText: 'Ghi chú', border: OutlineInputBorder()),
              ),

              const SizedBox(height: 20),
              FilledButton.icon(
                icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
                label: const Text('Lưu'),
                onPressed: _saving ? null : _submit,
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
      final amount = num.parse(_amount.text.replaceAll(',', '').trim());
      if (_type == _TxType.income) {
        await widget.controller.addIncome(amount: amount, date: _date, note: _note.text.trim().isEmpty ? null : _note.text.trim());
        if (!mounted) return; Navigator.pop(context, true);
      } else {
        if (_categoryId == null || _categoryId!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn danh mục')));
          setState(() => _saving = false);
          return;
        }
        final result = await widget.controller.addExpenseAndCheck(
          amount: amount, date: _date, categoryId: _categoryId!, note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
        if (!mounted) return;
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(result.isOverLimit ? 'Vượt hạn mức!' : 'Đã lưu'),
            content: Text(result.isOverLimit
                ? 'Danh mục "${result.categoryName}" đã vượt hạn mức.\n'
                  'Giới hạn: ${_fmtMoney(result.limitAmount)}\n'
                  'Đã chi: ${_fmtMoney(result.totalSpent)}\n'
                  'Vượt: ${_fmtMoney(result.exceedAmount)}'
                : 'Đã ghi nhận chi tiêu "${result.categoryName}".\n'
                  'Kỳ hiện tại: ${_fmtMoney(result.totalSpent)} / ${_fmtMoney(result.limitAmount)}'),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
          ),
        );
        // ignore: use_build_context_synchronously
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  String _fmtMoney(num v) => v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
}
