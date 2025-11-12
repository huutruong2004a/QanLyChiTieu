import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ====== ĐỔI IMPORT CHO ĐÚNG DỰ ÁN ======
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/category_repository.dart';
import '../models/category_model.dart';
import '../services/budget_service.dart';

import '../services/stats_service.dart'; // Period, StatsService

class TransactionController {
  TransactionController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    TransactionRepository? txRepo,
    CategoryRepository? catRepo,
    BudgetService? budgetService,
    StatsService? statsService,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _txRepo =
           txRepo ??
           TransactionRepository(firestore ?? FirebaseFirestore.instance),
       _catRepo =
           catRepo ??
           CategoryRepository(firestore ?? FirebaseFirestore.instance),
       _budget =
           budgetService ??
           BudgetService(firestore ?? FirebaseFirestore.instance),
       stats = statsService ?? const StatsService();

  final FirebaseAuth _auth;
  final TransactionRepository _txRepo;
  final CategoryRepository _catRepo;
  final BudgetService _budget;

  final StatsService stats;

  String? get uid => _auth.currentUser?.uid;

  // ===== CRUD =====
  Future<void> addIncome({
    required num amount,
    required DateTime date,
    String? note,
  }) async {
    final u = uid;
    if (u == null) throw 'Chưa đăng nhập';
    final t = TransactionModel(
      id: 'tmp',
      userId: u,
      type: 'income',
      amount: amount,
      date: date,
      note: note,
    );
    await _txRepo.add(t);
  }

  Future<BudgetCheckResult> addExpenseAndCheck({
    required num amount,
    required DateTime date,
    required String categoryId,
    String? note,
  }) async {
    final u = uid;
    if (u == null) throw 'Chưa đăng nhập';
    if (categoryId.isEmpty) throw 'Vui lòng chọn danh mục';

    final t = TransactionModel(
      id: 'tmp',
      userId: u,
      type: 'expense',
      amount: amount,
      date: date,
      categoryId: categoryId,
      note: note,
    );
    await _txRepo.add(t);

    return _budget.checkAfterExpense(
      userId: u,
      categoryId: categoryId,
      newExpenseAmount: amount,
      date: date,
    );
  }

  Future<void> update(String id, Map<String, dynamic> patch) =>
      _txRepo.update(id, patch);
  Future<void> delete(String id) => _txRepo.delete(id);

  // ===== Streams =====
  Stream<List<CategoryModel>> watchMyCategories() {
    final u = uid;
    if (u == null) return const Stream.empty();
    return _catRepo.watchByUser(u);
  }

  Stream<List<TransactionModel>> watchByPeriod(Period p) {
    final u = uid;
    if (u == null) return const Stream.empty();
    final pr = stats.rangeOf(p);
    return _txRepo.watchByDateRange(u, pr.start, pr.end);
  }
  Stream<Map<String, num>> watchTotalSpentPerCategory({Period period = Period.month}) {
    return watchByPeriod(period).map((transactions) {

      final Map<String, num> spentPerCategory = {};

      for (final tx in transactions) {
        // Chỉ tính toán cho các giao dịch "chi tiêu" (expense)
        if (tx.type == 'expense' && tx.categoryId != null) {

          spentPerCategory.update(
            tx.categoryId!,
                (value) => value + tx.amount,
            ifAbsent: () => tx.amount,
          );
        }
      }

      // Trả về map kết quả
      return spentPerCategory;
    });
  }
}
