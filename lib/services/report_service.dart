import 'package:cloud_firestore/cloud_firestore.dart';

class ReportSummary {
  final num income, expense;
  num get net => income - expense;
  final Map<String, num> byCategory; // categoryId -> sum
  ReportSummary({
    required this.income,
    required this.expense,
    required this.byCategory,
  });
}

class ReportService {
  ReportService(this.db);
  final FirebaseFirestore db;

  Future<ReportSummary> summaryByRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final q = await db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThan: end)
        .get();

    num inc = 0, exp = 0;
    final map = <String, num>{};
    for (final d in q.docs) {
      final m = d.data();
      final type = m['type'] as String? ?? 'expense';
      final amt = (m['amount'] ?? 0) as num;
      if (type == 'income') {
        inc += amt;
      } else {
        exp += amt;
        final cat = (m['categoryId'] ?? '') as String;
        map[cat] = (map[cat] ?? 0) + amt;
      }
    }
    return ReportSummary(income: inc, expense: exp, byCategory: map);
  }
}
