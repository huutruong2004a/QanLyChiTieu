import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../controllers/transaction_controller.dart';
import '../../../../models/transaction_model.dart';
import '../../../../services/stats_service.dart';

class WebTransactionPage extends StatefulWidget {
  const WebTransactionPage({super.key});

  @override
  State<WebTransactionPage> createState() => _WebTransactionPageState();
}

class _WebTransactionPageState extends State<WebTransactionPage> {
  final TransactionController _controller = TransactionController();
  final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  // Bộ lọc
  String _filterType = 'all'; // all, income, expense

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toolbar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Lịch sử Giao dịch', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),

                // Dropdown Lọc Loại
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
                  child: DropdownButton<String>(
                    value: _filterType,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('Tất cả')),
                      DropdownMenuItem(value: 'income', child: Text('Thu nhập')),
                      DropdownMenuItem(value: 'expense', child: Text('Chi tiêu')),
                    ],
                    onChanged: (v) => setState(() => _filterType = v!),
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),

            // Bảng dữ liệu
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]),
                child: StreamBuilder<List<TransactionModel>>(
                  stream: _controller.watchByPeriod(Period.month), // Mặc định tháng này
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                    var txs = snapshot.data ?? [];

                    // Áp dụng bộ lọc local
                    if (_filterType != 'all') {
                      txs = txs.where((t) => t.type == _filterType).toList();
                    }

                    if (txs.isEmpty) return const Center(child: Text("Không có dữ liệu"));

                    return SingleChildScrollView(
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(Colors.grey[50]),
                        columnSpacing: 20,
                        columns: const [
                          DataColumn(label: Text('NGÀY', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('LOẠI', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('GHI CHÚ', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('SỐ TIỀN', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('HÀNH ĐỘNG', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: txs.map((t) {
                          final isIncome = t.type == 'income';
                          return DataRow(cells: [
                            DataCell(Text(DateFormat('dd/MM/yyyy HH:mm').format(t.date))),
                            DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: (isIncome ? Colors.green : Colors.red).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4)
                                  ),
                                  child: Text(
                                    isIncome ? 'Thu nhập' : 'Chi tiêu',
                                    style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                                  ),
                                )
                            ),
                            DataCell(Text(t.note ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis)),
                            DataCell(Text(
                              '${isIncome ? '+' : '-'}${currencyFormatter.format(t.amount)}',
                              style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                            )),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: 'Xóa giao dịch',
                                onPressed: () => _confirmDelete(context, t.id),
                              ),
                            ),
                          ]);
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa giao dịch này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Xóa')
          ),
        ],
      ),
    );

    if (ok == true) {
      await _controller.delete(id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã xóa")));
    }
  }
}