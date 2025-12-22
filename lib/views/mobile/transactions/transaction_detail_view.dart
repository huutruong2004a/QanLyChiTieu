import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/transaction_model.dart';
import '../../../models/category_model.dart';
import '../../../controllers/transaction_detail_controller.dart';
import '../../../core/utils/category_icon_helper.dart';

class TransactionDetailView extends StatefulWidget {
  final String transactionId;

  const TransactionDetailView({super.key, required this.transactionId});

  @override
  State<TransactionDetailView> createState() => _TransactionDetailViewState();
}

class _TransactionDetailViewState extends State<TransactionDetailView> {
  late final TransactionDetailController _controller;
  late Future<TransactionModel?> _txFuture;

  @override
  void initState() {
    super.initState();
    _controller = TransactionDetailController();
    _txFuture = _controller.getTransactionById(widget.transactionId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TransactionModel?>(
      future: _txFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Chi tiết giao dịch'),
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: const Center(child: Text('Không tìm thấy giao dịch')),
          );
        }

        final tx = snapshot.data!;
        return _buildDetailView(tx);
      },
    );
  }

  Widget _buildDetailView(TransactionModel tx) {
    final isIncome = tx.type == 'income';
    final amount = tx.amount.toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text(
          'Chi tiết giao dịch',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'duplicate') {
                _duplicateTransaction(tx);
              } else if (value == 'delete') {
                _deleteTransaction(tx);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    Icon(Icons.content_copy, size: 20),
                    SizedBox(width: 12),
                    Text('Sao chép'),
                  ],
                ),
              ),
              if (_controller.canDelete(tx))
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Xóa', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header card với số tiền
            _buildAmountCard(tx, isIncome, amount),
            const SizedBox(height: 24),

            // Thông tin chi tiết
            _buildDetailCard(tx, isIncome),
            const SizedBox(height: 24),

            // Thông tin danh mục (nếu là chi tiêu)
            if (tx.categoryId != null) ...[
              _buildCategoryCard(tx),
              const SizedBox(height: 24),
            ],

            // Ghi chú (nếu có)
            if (tx.note != null && tx.note!.isNotEmpty) ...[
              _buildNoteCard(tx),
              const SizedBox(height: 24),
            ],

            // Thông tin timestamp
            _buildTimestampCard(tx),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard(TransactionModel tx, bool isIncome, double amount) {
    final color = isIncome ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withAlpha(51),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(128), width: 2),
      ),
      child: Column(
        children: [
          Text(
            _controller.getTransactionTypeLabel(tx.type),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${isIncome ? '+' : '-'}${_controller.formatCurrency(tx.amount)} VNĐ',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(TransactionModel tx, bool isIncome) {
    final dateFormat = DateFormat('EEEE, dd/MM/yyyy, HH:mm', 'vi_VN');
    final timeFormat = DateFormat('HH:mm', 'vi_VN');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildDetailTile(
            icon: Icons.calendar_today_outlined,
            label: 'Ngày giao dịch',
            value: dateFormat.format(tx.date),
          ),
          _buildDivider(),
          _buildDetailTile(
            icon: Icons.access_time_outlined,
            label: 'Giờ',
            value: timeFormat.format(tx.date),
          ),
          _buildDivider(),
          _buildDetailTile(
            icon: Icons.attach_money,
            label: 'Số tiền',
            value: '${_controller.formatCurrency(tx.amount)} VNĐ',
          ),
          if (!isIncome) ...[
            _buildDivider(),
            _buildDetailTile(
              icon: Icons.category_outlined,
              label: 'Loại giao dịch',
              value: tx.type == 'expense' ? 'Chi tiêu' : 'Thu nhập',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryCard(TransactionModel tx) {
    return FutureBuilder<CategoryModel?>(
      future: _controller.getCategoryForTransaction(tx),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final category = snapshot.data;
        if (category == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withAlpha(26),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildDetailTile(
              icon: Icons.category_outlined,
              label: 'Danh mục',
              value: '(Danh mục đã xóa)',
            ),
          );
        }

        final icon = CategoryIconHelper.getIconByName(category.name);
        final color = CategoryIconHelper.getColorByName(category.name);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha(26),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withAlpha(51),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Danh mục',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoteCard(TransactionModel tx) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note_outlined, color: Colors.grey[600], size: 20),
              const SizedBox(width: 12),
              Text(
                'Ghi chú',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tx.note ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimestampCard(TransactionModel tx) {
    final createdFormat = DateFormat('dd/MM/yyyy HH:mm', 'vi_VN');
    final updatedFormat = DateFormat('dd/MM/yyyy HH:mm', 'vi_VN');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thông tin hệ thống',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          if (tx.createdAt != null)
            Text(
              'Tạo lúc: ${createdFormat.format(tx.createdAt!)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          if (tx.updatedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Cập nhật lúc: ${updatedFormat.format(tx.updatedAt!)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: Colors.grey.withAlpha(51),
      indent: 56,
      endIndent: 16,
    );
  }

  void _duplicateTransaction(TransactionModel tx) async {
    try {
      await _controller.duplicateTransaction(tx);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã sao chép giao dịch')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  void _deleteTransaction(TransactionModel tx) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: const Text('Bạn có chắc chắn muốn xóa giao dịch này?'),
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

    if (confirm == true) {
      try {
        await _controller.deleteTransaction(tx.id);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Đã xóa giao dịch')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
        }
      }
    }
  }
}
