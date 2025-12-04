import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_model.dart';
import '../repositories/budget_repository.dart';

class BudgetController {
  late final BudgetRepository _repo;

  BudgetController() {
    _repo = BudgetRepository(FirebaseFirestore.instance);
  }

  /// Lấy stream toàn bộ budget của user hiện tại
  Stream<List<BudgetModel>> watchMyBudgets() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return _repo.watchByUserId(uid);
  }

  /// Lấy budget của 1 category cụ thể
  Stream<BudgetModel?> watchBudgetByCategory(String categoryId) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _repo.watchByCategoryId(uid, categoryId);
  }

  /// Lấy budget theo period
  Stream<List<BudgetModel>> watchBudgetByPeriod(String period) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return _repo.watchByPeriod(uid, period);
  }

  /// Thêm budget mới
  Future<void> addBudget({
    required String categoryId,
    required num limitAmount,
    required String period,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw 'Chưa đăng nhập';

    final budget = BudgetModel(
      id: 'tmp',
      userId: uid,
      categoryId: categoryId,
      limitAmount: limitAmount,
      period: period,
      createdAt: DateTime.now(),
    );

    await _repo.add(budget);
  }

  /// Cập nhật budget
  Future<void> updateBudget({
    required String id,
    num? limitAmount,
    String? period,
  }) async {
    final current = await _repo.getById(id);
    if (current == null) throw 'Budget không tìm thấy';

    final updated = current.copyWith(limitAmount: limitAmount, period: period);

    await _repo.update(updated);
  }

  /// Xóa budget
  Future<void> deleteBudget(String id) async {
    await _repo.delete(id);
  }

  /// Lấy budget theo ID
  Future<BudgetModel?> getBudgetById(String id) {
    return _repo.getById(id);
  }
}
