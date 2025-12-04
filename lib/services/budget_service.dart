import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetCheckResult {
  final num totalSpent, limitAmount, exceedAmount;
  final bool isOverLimit;
  final String categoryName;
  BudgetCheckResult({
    required this.totalSpent,
    required this.limitAmount,
    required this.exceedAmount,
    required this.isOverLimit,
    required this.categoryName,
  });
}

class BudgetService {
  BudgetService(this.db);
  final FirebaseFirestore db;

  Future<BudgetCheckResult> checkAfterExpense({
    required String userId,
    required String categoryId,
    required num newExpenseAmount,
    required DateTime date,
  }) async {
    // Lấy budget từ budgets collection
    final budgetSnap = await db
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .where('categoryId', isEqualTo: categoryId)
        .limit(1)
        .get();

    if (budgetSnap.docs.isEmpty) {
      // Nếu không có budget cho category này, return không check
      return BudgetCheckResult(
        totalSpent: 0,
        limitAmount: 0,
        exceedAmount: 0,
        isOverLimit: false,
        categoryName: '',
      );
    }

    final budgetData = budgetSnap.docs.first.data();
    final limit = (budgetData['limitAmount'] ?? 0) as num;
    final period = (budgetData['period'] ?? 'monthly') as String;

    // Lấy tên category
    final catSnap = await db.collection('categories').doc(categoryId).get();
    final categoryName = (catSnap.data()?['name'] ?? '') as String;

    // tính khoảng kỳ
    DateTime start, end;
    if (period == 'weekly') {
      final w = date.subtract(Duration(days: date.weekday - 1));
      start = DateTime(w.year, w.month, w.day);
      end = start.add(const Duration(days: 7));
    } else if (period == 'quarterly') {
      final q = ((date.month - 1) ~/ 3) * 3 + 1;
      start = DateTime(date.year, q, 1);
      end = DateTime(date.year, q + 3, 1);
    } else if (period == 'yearly') {
      start = DateTime(date.year, 1, 1);
      end = DateTime(date.year + 1, 1, 1);
    } else {
      start = DateTime(date.year, date.month, 1);
      end = DateTime(date.year, date.month + 1, 1);
    }

    // tổng chi trong kỳ của category
    final snap = await db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .where('type', isEqualTo: 'expense')
        .where('categoryId', isEqualTo: categoryId)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThan: end)
        .get();

    num sum = 0;
    for (final d in snap.docs) {
      sum += (d.data()['amount'] ?? 0) as num;
    }
    final total = sum; // đã bao gồm khoản vừa thêm nếu add xong rồi check

    final exceed = (total > limit) ? (total - limit) : 0;
    return BudgetCheckResult(
      totalSpent: total,
      limitAmount: limit,
      exceedAmount: exceed,
      isOverLimit: total > limit,
      categoryName: categoryName,
    );
  }
}
