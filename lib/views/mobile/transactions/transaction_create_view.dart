import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:dotted_border/dotted_border.dart';

import '../../../controllers/transaction_controller.dart';
import '../../../models/category_model.dart';
import '../../../core/utils/category_icon_helper.dart';

class TransactionCreateView extends StatefulWidget {
  const TransactionCreateView({super.key, required this.controller});
  final TransactionController controller;

  @override
  State<TransactionCreateView> createState() => _TransactionCreateViewState();
}

enum _TxType { expense, income }

class _TransactionCreateViewState extends State<TransactionCreateView> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController(text: '0');
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  _TxType _type = _TxType.expense; // Mặc định là "Chi"
  CategoryModel? _selectedCategory;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text(
          'Thêm Giao Dịch Mới',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTypeSelector(),
              const SizedBox(height: 24),
              _buildAmountField(),
              const SizedBox(height: 24),
              _buildDescriptionField(),
              const SizedBox(height: 16),
              _buildOptionsSection(),
              const SizedBox(height: 24),
              _buildImagePicker(),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildSaveButton(),
    );
  }

  Widget _buildTypeSelector() {
    return SegmentedButton<_TxType>(
      // ĐẢO NGƯỢC THỨ TỰ: CHI TRƯỚC, THU SAU
      segments: const [
        ButtonSegment(
          value: _TxType.expense,
          label: Text('Chi'),
          icon: Icon(Icons.arrow_downward),
        ),
        ButtonSegment(
          value: _TxType.income,
          label: Text('Thu'),
          icon: Icon(Icons.arrow_upward),
        ),
      ],
      selected: {_type},
      onSelectionChanged: (newSelection) {
        setState(() {
          _type = newSelection.first;
          if (_type == _TxType.income) {
            _selectedCategory = null;
          }
        });
      },
      style: SegmentedButton.styleFrom(
        foregroundColor: Colors.grey,
        selectedForegroundColor: Colors.white,
        selectedBackgroundColor: _type == _TxType.expense
            ? Colors.red.shade400
            : Colors.green.shade400,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Số tiền'),
        TextFormField(
          controller: _amount,
          textAlign: TextAlign.right,
          keyboardType: const TextInputType.numberWithOptions(decimal: false),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            _CurrencyInputFormatter(),
          ],
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: _type == _TxType.income
                ? const Color(0xFFD5F5E3)
                : const Color(0xFFFEE2E2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            suffixIcon: const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Text(
                'đ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Nhập số tiền';
            final n = num.tryParse(v.replaceAll('.', ''));
            if (n == null || n <= 0) return 'Số tiền không hợp lệ';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Mô tả'),
        TextFormField(
          controller: _note,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            hintText: 'Nhập mô tả (VD: Ăn trưa)',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          // LOGIC ẨN/HIỆN DANH MỤC KHI CHỌN THU/CHI VẪN GIỮ NGUYÊN
          if (_type == _TxType.expense) ...[
            StreamBuilder<List<CategoryModel>>(
              stream: widget.controller.watchMyCategories(),
              builder: (context, snap) {
                final cats = snap.data ?? [];
                return _buildOptionTile(
                  icon: Icons.category_outlined,
                  label: _selectedCategory?.name ?? 'Chọn danh mục',
                  onTap: () async {
                    final CategoryModel? selected = await showModalBottomSheet(
                      context: context,
                      builder: (ctx) => _CategoryPicker(categories: cats),
                    );
                    if (selected != null) {
                      setState(() => _selectedCategory = selected);
                    }
                  },
                );
              },
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
          ],
          _buildOptionTile(
            icon: Icons.calendar_today_outlined,
            label: DateFormat('dd/MM/yyyy').format(_date),
            onTap: () async {
              final p = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(DateTime.now().year - 3),
                lastDate: DateTime(DateTime.now().year + 3),
              );
              if (p != null) setState(() => _date = p);
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildOptionTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Tiền mặt',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Thêm ảnh hóa đơn'),
        DottedBorder(
          borderType: BorderType.RRect,
          radius: const Radius.circular(15),
          dashPattern: const [8, 4],
          color: Colors.grey.shade400,
          strokeWidth: 1.5,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Thêm ảnh', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _saving ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF26DE81),
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _saving
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Lưu',
                style: TextStyle(
                  fontSize: 18.0,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final amount = num.parse(_amount.text.replaceAll('.', '').trim());
      if (_type == _TxType.income) {
        await widget.controller.addIncome(
          amount: amount,
          date: _date,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
        if (!mounted) return;
        Navigator.pop(context, true);
      } else {
        if (_selectedCategory == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vui lòng chọn danh mục')),
          );
          setState(() => _saving = false);
          return;
        }
        final result = await widget.controller.addExpenseAndCheck(
          amount: amount,
          date: _date,
          categoryId: _selectedCategory!.id,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
        if (!mounted) return;
        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(
                  result.isOverLimit
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_rounded,
                  color: result.isOverLimit ? Colors.orange : Colors.green,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.isOverLimit ? 'Vượt hạn mức!' : 'Đã lưu',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: result.isOverLimit ? Colors.orange : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.categoryName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoRow('Danh mục:', result.categoryName, Colors.blue),
                const SizedBox(height: 8),
                _buildInfoRow(
                  'Giới hạn:',
                  _fmtMoney(result.limitAmount),
                  Colors.purple,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  'Đã chi:',
                  _fmtMoney(result.totalSpent),
                  Colors.orange,
                ),
                if (result.isOverLimit) ...[
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Vượt:',
                    _fmtMoney(result.exceedAmount),
                    Colors.red,
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
        if (!mounted) return;
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _fmtMoney(num v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
}

class _CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.selection.baseOffset == 0) return newValue;
    if (newValue.text.isEmpty) return const TextEditingValue(text: '0');
    final value = int.parse(newValue.text.replaceAll('.', ''));
    final formatter = NumberFormat.decimalPattern('vi_VN');
    final newText = formatter.format(value);
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.categories});
  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Chọn danh mục',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final icon = CategoryIconHelper.getIconByName(category.name);
                final color = CategoryIconHelper.getColorByName(category.name);
                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withAlpha(51),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  title: Text(category.name),
                  onTap: () {
                    Navigator.pop(context, category);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
