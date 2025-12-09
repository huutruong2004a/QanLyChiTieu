import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/category_repository.dart';

/// Controller để xử lý logic xem chi tiết giao dịch
class TransactionDetailController {
  final FirebaseFirestore _db;
  late final TransactionRepository _txRepo;
  late final CategoryRepository _catRepo;

  TransactionDetailController({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance {
    _txRepo = TransactionRepository(_db);
    _catRepo = CategoryRepository(_db);
  }

  /// Lấy chi tiết giao dịch theo ID
  Future<TransactionModel?> getTransactionById(String txId) async {
    try {
      return await _txRepo.getById(txId);
    } catch (e) {
      print('Error getting transaction: $e');
      return null;
    }
  }

  /// Lấy thông tin danh mục của giao dịch
  Future<CategoryModel?> getCategoryForTransaction(TransactionModel tx) async {
    if (tx.categoryId == null) return null;
    try {
      return await _catRepo.getById(tx.categoryId!);
    } catch (e) {
      print('Error getting category: $e');
      return null;
    }
  }

  /// Xóa giao dịch
  Future<void> deleteTransaction(String txId) async {
    try {
      await _txRepo.delete(txId);
    } catch (e) {
      print('Error deleting transaction: $e');
      rethrow;
    }
  }

  /// Sao chép giao dịch (tạo giao dịch mới với dữ liệu tương tự)
  Future<String> duplicateTransaction(TransactionModel tx) async {
    try {
      final newTx = TransactionModel(
        id: 'tmp',
        userId: tx.userId,
        type: tx.type,
        amount: tx.amount,
        categoryId: tx.categoryId,
        date: DateTime.now(),
        note: tx.note != null ? '${tx.note} (Sao chép)' : 'Sao chép',
      );
      return await _txRepo.add(newTx);
    } catch (e) {
      print('Error duplicating transaction: $e');
      rethrow;
    }
  }

  /// Format tiền tệ
  String formatCurrency(num amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');
  }

  /// Lấy tên loại giao dịch
  String getTransactionTypeLabel(String type) {
    return type == 'income' ? 'Thu nhập' : 'Chi tiêu';
  }

  /// Kiểm tra xem giao dịch có thể chỉnh sửa không
  bool canEdit(TransactionModel tx) {
    // Chỉ cho phép chỉnh sửa giao dịch trong 7 ngày
    final daysDiff = DateTime.now().difference(tx.date).inDays;
    return daysDiff <= 7;
  }

  /// Kiểm tra xem giao dịch có thể xóa không
  bool canDelete(TransactionModel tx) {
    // Cho phép xóa giao dịch trong 30 ngày
    final daysDiff = DateTime.now().difference(tx.date).inDays;
    return daysDiff <= 30;
  }
}
