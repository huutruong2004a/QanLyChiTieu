import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../transactions/transaction_history_view.dart';
import '../../transactions/transaction_detail_view.dart';
import 'transaction_tile.dart';
import '../../../../repositories/transaction_repository.dart';
import '../../../../models/transaction_model.dart';
//import '../../../../core/utils/category_icon_helper.dart';

import '../../../../repositories/category_repository.dart';
import '../../../../models/category_model.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Nếu chưa đăng nhập thì thôi, không hiển thị danh sách, chỉ header
    if (user == null) {
      return _buildHeaderOnly(context);
    }

    final txRepo = TransactionRepository(FirebaseFirestore.instance);
    final catRepo = CategoryRepository(FirebaseFirestore.instance);

    return StreamBuilder<List<TransactionModel>>(
      stream: txRepo.watchLatest(user.uid, limit: 3),
      builder: (context, snapshot) {
        final txs = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + nút "Xem tất cả giao dịch"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Giao dịch gần đây",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TransactionHistoryView(),
                      ),
                    );
                  },
                  child: const Text("Xem tất cả giao dịch"),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Đang load lần đầu
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),

            // Nếu có dữ liệu: hiển thị tối đa 3 giao dịch
            ...txs.take(3).map((tx) {
              // Income thì không cần truy vấn danh mục
              if (tx.type == 'income' || tx.categoryId == null) {
                return TransactionTile(
                  icon: _iconFor(tx),
                  title: (tx.note ?? '').isNotEmpty ? tx.note! : "Giao dịch",
                  category: tx.type == 'income'
                      ? 'Thu nhập'
                      : 'Không có danh mục',
                  amount: tx.amount.toDouble(),
                  date: _formatDate(tx.date),
                  isIncome: tx.type == 'income',
                  transactionId: tx.id,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TransactionDetailView(transactionId: tx.id),
                      ),
                    );
                  },
                );
              }

              // Expense: lấy tên danh mục từ CategoryRepository
              return FutureBuilder<CategoryModel?>(
                future: catRepo.getById(tx.categoryId!),
                builder: (context, catSnap) {
                  final catName = catSnap.data?.name ?? 'Không có danh mục';

                  return TransactionTile(
                    icon: _iconFor(tx),
                    title: (tx.note ?? '').isNotEmpty ? tx.note! : "Giao dịch",
                    category: catName, // ⭐ HIỂN THỊ TÊN DANH MỤC
                    amount: tx.amount.toDouble(),
                    date: _formatDate(tx.date),
                    isIncome: tx.type == 'income',
                    transactionId: tx.id,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TransactionDetailView(transactionId: tx.id),
                        ),
                      );
                    },
                  );
                },
              );
            }),
            // Nếu không có giao dịch -> đơn giản là không hiện gì nữa (đúng yêu cầu)
          ],
        );
      },
    );
  }

  /// Trường hợp chưa đăng nhập: vẫn giữ nguyên header, không có danh sách
  Widget _buildHeaderOnly(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Giao dịch gần đây",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TransactionHistoryView(),
                  ),
                );
              },
              child: const Text("Xem tất cả giao dịch"),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // --------- Helpers ---------

  static IconData _iconFor(TransactionModel tx) {
    if (tx.type == 'income') {
      return Icons.account_balance_wallet_outlined;
    }
    // Cần lấy tên danh mục để tìm icon, nhưng hàm này không có context
    // Nên trả về mặc định - sẽ được override ở nơi gọi
    return Icons.shopping_bag_outlined;
  }

  static String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return "Hôm nay";
    if (d == today.subtract(const Duration(days: 1))) return "Hôm qua";

    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/"
        "${d.year}";
  }
}
