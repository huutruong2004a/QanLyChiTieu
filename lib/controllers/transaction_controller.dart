import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ====== ĐỔI IMPORT CHO ĐÚNG DỰ ÁN ======
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/category_repository.dart';
import '../models/category_model.dart';
import '../services/budget_service.dart';
import '../services/stats_service.dart'; // Period, StatsService
import '../services/notification_service.dart';
import '../main.dart'; // Import để sử dụng appNotificationService global

class TransactionController {
  TransactionController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    TransactionRepository? txRepo,
    CategoryRepository? catRepo,
    BudgetService? budgetService,
    StatsService? statsService,
    NotificationService? notificationService,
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
       stats = statsService ?? const StatsService(),
       _notification = notificationService ?? NotificationService();

  final FirebaseAuth _auth;
  final TransactionRepository _txRepo;
  final CategoryRepository _catRepo;
  final BudgetService _budget;
  final NotificationService _notification;

  final StatsService stats;

  String? get uid => _auth.currentUser?.uid;

  /// Lấy initialBalance từ user profile
  Future<num> _getInitialBalance(String userId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userDoc.exists) {
        final initialBalance = userDoc.data()?['initialBalance'];
        return initialBalance is num ? initialBalance : 0;
      }
      return 0;
    } catch (e) {
      print('Error getting initialBalance: $e');
      return 0;
    }
  }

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

    // Lấy số dư hiện tại (initialBalance + income - expense)
    final summary = await _txRepo.watchSummary(u).first;
    final initialBalance = await _getInitialBalance(u);
    final currentBalance =
        initialBalance +
        ((summary['income'] ?? 0) - (summary['expense'] ?? 0)).toDouble();

    // Thêm notification cho thu nhập
    appNotificationService.addTransactionNotification(
      type: 'thu',
      categoryName: note ?? 'Thu nhập',
      amount: amount,
      currentBalance: currentBalance,
    );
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

    final result = await _budget.checkAfterExpense(
      userId: u,
      categoryId: categoryId,
      newExpenseAmount: amount,
      date: date,
    );

    // Lấy số dư hiện tại (initialBalance + income - expense)
    final summary = await _txRepo.watchSummary(u).first;
    final initialBalance = await _getInitialBalance(u);
    final currentBalance =
        initialBalance +
        ((summary['income'] ?? 0) - (summary['expense'] ?? 0)).toDouble();

    // Thêm notification cho chi tiêu
    print(
      'DEBUG: Adding transaction notification: ${result.categoryName}, $amount',
    );
    appNotificationService.addTransactionNotification(
      type: 'chi',
      categoryName: result.categoryName,
      amount: amount,
      currentBalance: currentBalance,
    );
    print(
      'DEBUG: Total notifications for user: ${appNotificationService.notificationsForCurrentUser().length}',
    );

    // Gửi notification push
    if (result.isOverLimit) {
      // Chi tiêu vượt mức - cảnh báo nguy hiểm
      await _notification.showBudgetOverLimitWarning(
        categoryName: result.categoryName,
        totalSpent: result.totalSpent,
        limitAmount: result.limitAmount,
        exceedAmount: result.exceedAmount,
      );
      // Thêm vào notification center
      appNotificationService.addBudgetOverLimitNotification(
        categoryName: result.categoryName,
        totalSpent: result.totalSpent,
        limitAmount: result.limitAmount,
        exceedAmount: result.exceedAmount,
      );
    } else {
      // Tính phần trăm sử dụng
      final percentageUsed = (result.totalSpent / result.limitAmount) * 100;

      // Nếu đã dùng trên 80% thì cảnh báo
      if (percentageUsed >= 80) {
        await _notification.showBudgetWarning(
          categoryName: result.categoryName,
          totalSpent: result.totalSpent,
          limitAmount: result.limitAmount,
          percentageUsed: percentageUsed,
        );
        // Thêm vào notification center
        appNotificationService.addBudgetWarningNotification(
          categoryName: result.categoryName,
          totalSpent: result.totalSpent,
          limitAmount: result.limitAmount,
          percentageUsed: percentageUsed,
        );
      }
    }

    return result;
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

  Stream<Map<String, num>> watchTotalSpentPerCategory({
    Period period = Period.month,
  }) {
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
