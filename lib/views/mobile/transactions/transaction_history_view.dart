import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ==== KIỂM TRA VÀ SỬA LẠI ĐƯỜNG DẪN IMPORT CHO ĐÚNG ====
import '../../../controllers/transaction_controller.dart';
import '../../../models/transaction_model.dart';
import '../../../models/category_model.dart';
import '../../../core/utils/category_icon_helper.dart';
import '../../../services/stats_service.dart'; // Để dùng enum Period
import './transaction_detail_view.dart';

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key});

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  late final TransactionController _controller;

  // States để quản lý bộ lọc
  final Period _period = Period.month;
  String? _typeFilter; // 'income' hoặc 'expense'
  String? _categoryFilterId; // ID của danh mục được chọn

  @override
  void initState() {
    super.initState();
    _controller = TransactionController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterBar(),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: _controller.watchByPeriod(_period),
              builder: (context, txSnap) {
                if (txSnap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var txs = txSnap.data ?? [];

                // Áp dụng bộ lọc
                if (_typeFilter != null) {
                  txs = txs.where((t) => t.type == _typeFilter).toList();
                }
                if (_categoryFilterId != null) {
                  txs = txs
                      .where((t) => t.categoryId == _categoryFilterId)
                      .toList();
                }

                if (txs.isEmpty) {
                  return const _Empty();
                }

                return StreamBuilder<List<CategoryModel>>(
                  stream: _controller.watchMyCategories(),
                  builder: (context, catSnap) {
                    final cats = catSnap.data ?? [];
                    final nameById = {for (final c in cats) c.id: c.name};

                    // Nhóm giao dịch theo ngày
                    final groups = _groupTransactionsByDate(txs);
                    final sortedDates = groups.keys.toList()
                      ..sort((a, b) => b.compareTo(a));

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: sortedDates.length,
                      itemBuilder: (context, index) {
                        final date = sortedDates[index];
                        final transactions = groups[date]!
                          ..sort((a, b) => b.date.compareTo(a.date));
                        return _buildDaySection(date, transactions, nameById);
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

  // ===== CÁC WIDGET XÂY DỰNG GIAO DIỆN =====

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Lịch sử giao dịch',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.search, color: Colors.black54),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildPeriodFilterChip(),
          const SizedBox(width: 8),
          _buildTypeFilterChip(),
          const SizedBox(width: 8),
          _buildCategoryFilterChip(),
        ],
      ),
    );
  }

  Widget _buildPeriodFilterChip() {
    // Tương tự cho các bộ lọc khác, bạn có thể tạo popup menu tùy chỉnh
    return ActionChip(
      avatar: const Icon(Icons.calendar_today_outlined, size: 16),
      label: Text(_period.name.capitalize()), // VD: 'Month'
      onPressed: () async {
        // TODO: Mở một date picker hoặc popup menu để chọn thời gian
      },
      backgroundColor: const Color(0xFFE8F5E9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildTypeFilterChip() {
    return PopupMenuButton<String?>(
      onSelected: (value) => setState(() => _typeFilter = value),
      itemBuilder: (context) => [
        const PopupMenuItem(value: null, child: Text('Tất cả loại')),
        const PopupMenuItem(value: 'income', child: Text('Thu')),
        const PopupMenuItem(value: 'expense', child: Text('Chi')),
      ],
      child: Chip(
        label: Text(_typeFilter?.capitalize() ?? 'Loại'),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildCategoryFilterChip() {
    return StreamBuilder<List<CategoryModel>>(
      stream: _controller.watchMyCategories(),
      builder: (context, catSnap) {
        final cats = catSnap.data ?? [];
        return PopupMenuButton<String?>(
          onSelected: (value) => setState(() => _categoryFilterId = value),
          itemBuilder: (context) => [
            const PopupMenuItem(value: null, child: Text('Tất cả danh mục')),
            ...cats.map((c) => PopupMenuItem(value: c.id, child: Text(c.name))),
          ],
          child: Chip(
            // DÒNG BỊ LỖI NẰM Ở ĐÂY
            label: Text(
              cats
                  .firstWhere(
                    (c) => c.id == _categoryFilterId,
                    // SỬA LẠI DÒNG orElse NÀY
                    orElse: () => CategoryModel(
                      id: '',
                      name: 'Danh mục',
                      userId: '', // <--- Thêm giá trị giả
                    ),
                  )
                  .name,
            ),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDaySection(
    DateTime date,
    List<TransactionModel> transactions,
    Map<String, String> nameById,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Text(
            _formatSectionDate(date),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
        ...transactions.map((tx) => _buildTransactionTile(tx, nameById)),
      ],
    );
  }

  Widget _buildTransactionTile(
    TransactionModel tx,
    Map<String, String> nameById,
  ) {
    final isIncome = tx.type == 'income';
    final categoryName = isIncome
        ? 'Thu nhập'
        : (nameById[tx.categoryId] ?? '(Danh mục đã xóa)');

    // Lấy icon và màu dựa trên danh mục
    final icon = isIncome
        ? Icons.account_balance_wallet_outlined
        : CategoryIconHelper.getIconByName(categoryName);
    final color = isIncome
        ? Colors.green
        : CategoryIconHelper.getColorByName(categoryName);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TransactionDetailView(transactionId: tx.id),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(51),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          tx.note ?? categoryName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(categoryName),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isIncome ? '+' : '-'}${_fmtMoney(tx.amount)}đ',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(tx.date),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ===== CÁC HÀM LOGIC VÀ HELPER =====

  Map<DateTime, List<TransactionModel>> _groupTransactionsByDate(
    List<TransactionModel> transactions,
  ) {
    final groups = <DateTime, List<TransactionModel>>{};
    for (final tx in transactions) {
      final dateKey = DateTime(tx.date.year, tx.date.month, tx.date.day);
      (groups[dateKey] ??= []).add(tx);
    }
    return groups;
  }

  String _formatSectionDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return 'Hôm nay, ${DateFormat('dd/MM').format(date)}';
    } else if (date == yesterday) {
      return 'Hôm qua, ${DateFormat('dd/MM').format(date)}';
    } else {
      // 'Thứ Sáu, 12/07'
      return DateFormat('EEEE, dd/MM', 'vi_VN').format(date);
    }
  }

  String _fmtMoney(num v) => NumberFormat.decimalPattern('vi_VN').format(v);

  // ... (Bạn có thể giữ lại hàm _confirmDelete và _TxDismissibleTile nếu muốn có chức năng trượt để xóa)
}

// ===== WIDGET PHỤ TRỢ =====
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
            'Không có giao dịch nào',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

// Helper để viết hoa chữ cái đầu
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
