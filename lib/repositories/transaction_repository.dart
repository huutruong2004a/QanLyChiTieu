import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository(this.db);
  final FirebaseFirestore db;

  static const _col = 'transactions';

  Future<String> add(TransactionModel t) async {
    final ref = await db.collection(_col).add({
      ...t.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> update(String id, Map<String, dynamic> patch) async {
    await db.collection(_col).doc(id).update({
      ...patch,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) => db.collection(_col).doc(id).delete();

  Future<TransactionModel?> getById(String id) async {
    final d = await db.collection(_col).doc(id).get();
    if (!d.exists) return null;
    return TransactionModel.fromDoc(d);
  }

  /// Lấy giao dịch theo khoảng thời gian (realtime).
  /// Có thể lọc thêm type ('expense'|'income') và categoryId.
  Stream<List<TransactionModel>> watchByDateRange(
    String userId,
    DateTime start,
    DateTime end, {
    String? type,
    String? categoryId,
  }) {
    Query<Map<String, dynamic>> q = db
        .collection(_col)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true);

    if (type != null) q = q.where('type', isEqualTo: type);
    if (categoryId != null) q = q.where('categoryId', isEqualTo: categoryId);

    return q.snapshots().map(
      (s) => s.docs.map(TransactionModel.fromDoc).toList(),
    );
    // 🔔 Nhớ tạo composite index nếu Firestore yêu cầu khi combine nhiều where/orderBy.
  }

  /// Lấy N giao dịch mới nhất của 1 user (realtime).
  Stream<List<TransactionModel>> watchLatest(String userId, {int limit = 20}) {
    return db
        .collection(_col)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map(TransactionModel.fromDoc).toList());
  }
}
