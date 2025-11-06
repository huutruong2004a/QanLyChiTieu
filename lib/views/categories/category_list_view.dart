import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Đổi import theo dự án của bạn
import '../../controllers/category_controller.dart';
import '../../models/category_model.dart';
import 'category_create_view.dart';

class CategoryListView extends StatefulWidget {
  const CategoryListView({super.key});

  @override
  State<CategoryListView> createState() => _CategoryListViewState();
}

class _CategoryListViewState extends State<CategoryListView> {
  late final CategoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CategoryController();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Chưa đăng nhập')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục'),
        actions: [
          IconButton(
            tooltip: 'Thêm danh mục',
            icon: const Icon(Icons.add),
            onPressed: () async {
              final created = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => CategoryCreateView(controller: _controller)),
              );
              if (created == true && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã tạo danh mục')),
                );
              }
            },
          )
        ],
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: _controller.watchMyCategories(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) return const _EmptyView();

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final c = items[i];
              return ListTile(
                leading: CircleAvatar(child: Text(_leadingChar(c.name))),
                title: Text(c.name),
                subtitle: Text('Giới hạn: ${_fmtMoney(c.limitAmount)} • Kỳ: ${c.period}'),
                onTap: () => _openEdit(context, c),
                trailing: IconButton(
                  tooltip: 'Xoá',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, c.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Thêm danh mục'),
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => CategoryCreateView(controller: _controller)),
          );
          if (created == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã tạo danh mục')),
            );
          }
        },
      ),
    );
  }

  Future<void> _openEdit(BuildContext context, CategoryModel c) async {
    final nameCtl = TextEditingController(text: c.name);
    final limitCtl = TextEditingController(text: c.limitAmount.toString());
    String period = c.period;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 8,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Sửa danh mục', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: nameCtl,
            decoration: const InputDecoration(
              labelText: 'Tên danh mục',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: limitCtl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Giới hạn chi (VND)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Kỳ hạn', border: OutlineInputBorder()),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: period,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly (Tuần)')),
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly (Tháng)')),
                  DropdownMenuItem(value: 'quarterly', child: Text('Quarterly (Quý)')),
                  DropdownMenuItem(value: 'yearly', child: Text('Yearly (Năm)')),
                ],
                onChanged: (v) => period = v ?? period,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ'))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu'))),
          ]),
        ]),
      ),
    );

    if (ok == true) {
      final limit = num.tryParse(limitCtl.text.replaceAll(',', '').trim()) ?? 0;
      await _controller.updateCategory(
        id: c.id,
        name: nameCtl.text,
        limitAmount: limit,
        period: period,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật danh mục')));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá danh mục?'),
        content: const Text('Nếu có giao dịch đang dùng danh mục này, hãy chuyển chúng trước khi xoá.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _controller.deleteCategory(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá danh mục')));
      }
    }
  }

  String _fmtMoney(num? v) {
    if (v == null) return '0';
    final s = v.toStringAsFixed(0);
    return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  }

  String _leadingChar(String s) => (s.trim().isEmpty ? '?' : s.trim()[0]).toUpperCase();
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.category_outlined, size: 64, color: cs.onSurfaceVariant),
        const SizedBox(height: 8),
        Text('Chưa có danh mục', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text('Nhấn “+” để tạo danh mục đầu tiên.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      ]),
    );
  }
}
