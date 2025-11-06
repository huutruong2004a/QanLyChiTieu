import 'package:flutter/material.dart';

// ==== ĐỔI IMPORT CHO ĐÚNG DỰ ÁN CỦA BẠN ====
import '../../controllers/transaction_controller.dart';
import '../../models/transaction_model.dart';
import '../../models/category_model.dart';
import '../../services/stats_service.dart'; // Period

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key});

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  late final TransactionController _controller;
  Period _period = Period.month;
  _TypeFilter _type = _TypeFilter.all;

  @override
  void initState() {
    super.initState();
    _controller = TransactionController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử thu/chi'),
        actions: [
          // bộ lọc thời gian
          PopupMenuButton<Period>(
            onSelected: (p) => setState(() => _period = p),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Period.week, child: Text('Tuần')),
              PopupMenuItem(value: Period.month, child: Text('Tháng')),
              PopupMenuItem(value: Period.quarter, child: Text('Quý')),
              PopupMenuItem(value: Period.year, child: Text('Năm')),
            ],
            icon: const Icon(Icons.filter_alt_outlined),
            tooltip: 'Chọn khoảng thời gian',
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: Column(
        children: [
          // Segmented Thu/Chi/Tất cả
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SegmentedButton<_TypeFilter>(
              segments: const [
                ButtonSegment(
                  value: _TypeFilter.all,
                  icon: Icon(Icons.list_alt),
                  label: Text('Tất cả'),
                ),
                ButtonSegment(
                  value: _TypeFilter.income,
                  icon: Icon(Icons.call_received),
                  label: Text('Thu'),
                ),
                ButtonSegment(
                  value: _TypeFilter.expense,
                  icon: Icon(Icons.call_made),
                  label: Text('Chi'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
          ),
          const SizedBox(height: 8),

          // Danh sách realtime
          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: _controller.watchByPeriod(_period),
              builder: (context, txSnap) {
                if (txSnap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var txs = txSnap.data ?? [];

                // Lọc theo type
                if (_type == _TypeFilter.income) {
                  txs = txs.where((t) => t.type == 'income').toList();
                } else if (_type == _TypeFilter.expense) {
                  txs = txs.where((t) => t.type == 'expense').toList();
                }

                if (txs.isEmpty) {
                  return const _Empty();
                }

                // Lấy categories để map tên
                return StreamBuilder<List<CategoryModel>>(
                  stream: _controller.watchMyCategories(),
                  builder: (context, catSnap) {
                    final cats = catSnap.data ?? [];
                    final nameById = {for (final c in cats) c.id: c.name};

                    // nhóm theo ngày (yyyy-mm-dd)
                    final groups = <String, List<TransactionModel>>{};
                    for (final t in txs) {
                      final k = _keyDate(t.date);
                      (groups[k] ??= []).add(t);
                    }
                    final keys = groups.keys.toList()
                      ..sort((a, b) => b.compareTo(a)); // mới -> cũ

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      itemCount: keys.length,
                      itemBuilder: (context, i) {
                        final k = keys[i];
                        final list = groups[k]!
                          ..sort((a, b) => b.date.compareTo(a.date));
                        return _DaySection(
                          label: _prettyDate(list.first.date),
                          children: [
                            for (final t in list)
                              _TxDismissibleTile(
                                tx: t,
                                categoryName: t.type == 'expense'
                                    ? (nameById[t.categoryId] ?? 'Khác')
                                    : 'Thu nhập',
                                onDelete: () async {
                                  final ok = await _confirmDelete(context);
                                  if (ok == true)
                                    await _controller.delete(t.id);
                                },
                              ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _keyDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  String _prettyDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa giao dịch?'),
        content: const Text('Thao tác này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

enum _TypeFilter { all, income, expense }

// ====== Widgets con ======

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'Chưa có giao dịch',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.label, required this.children});
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.primary,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _TxDismissibleTile extends StatelessWidget {
  const _TxDismissibleTile({
    required this.tx,
    required this.categoryName,
    this.onDelete,
  });

  final TransactionModel tx;
  final String categoryName;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == 'income';
    final amountStyle = TextStyle(
      color: isIncome ? Colors.green : Colors.red,
      fontWeight: FontWeight.w700,
    );

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      confirmDismiss: (_) async {
        onDelete?.call();
        return false; // xử lý xóa trong callback để hiện dialog xác nhận ở trên
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isIncome
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: Icon(
                isIncome ? Icons.call_received : Icons.call_made,
                size: 18,
                color: isIncome ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (tx.note != null && tx.note!.trim().isNotEmpty)
                    Text(
                      tx.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(_fmtMoney(tx.amount), style: amountStyle),
                Text(
                  _fmtTime(tx.date),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtMoney(num v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
