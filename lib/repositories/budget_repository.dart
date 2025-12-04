import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  BudgetRepository(this._db);

  final FirebaseFirestore _db;

  /// Thêm budget mới
  Future<void> add(BudgetModel budget) async {
    final docRef = _db.collection('budgets').doc();
    final newBudget = BudgetModel(
      id: docRef.id,
      userId: budget.userId,
      categoryId: budget.categoryId,
      limitAmount: budget.limitAmount,
      period: budget.period,
      createdAt: budget.createdAt,
      updatedAt: budget.updatedAt,
    );
    await docRef.set(newBudget.toMap());
  }

  /// Cập nhật budget
  Future<void> update(BudgetModel budget) async {
    await _db.collection('budgets').doc(budget.id).update(budget.toMap());
  }

  /// Xóa budget
  Future<void> delete(String budgetId) async {
    await _db.collection('budgets').doc(budgetId).delete();
  }

  /// Lấy budget theo ID
  Future<BudgetModel?> getById(String budgetId) async {
    final doc = await _db.collection('budgets').doc(budgetId).get();
    if (!doc.exists) return null;
    return BudgetModel.fromDoc(doc);
  }

  /// Lấy tất cả budget của user
  Stream<List<BudgetModel>> watchByUserId(String userId) {
    return _db
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => BudgetModel.fromDoc(doc)).toList(),
        );
  }

  /// Lấy budget của một category
  Stream<BudgetModel?> watchByCategoryId(String userId, String categoryId) {
    return _db
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return BudgetModel.fromDoc(snap.docs.first);
        });
  }

  /// Lấy tất cả budget theo period
  Stream<List<BudgetModel>> watchByPeriod(String userId, String period) {
    return _db
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .where('period', isEqualTo: period)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => BudgetModel.fromDoc(doc)).toList(),
        );
  }
}
