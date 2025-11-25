import 'package:cloud_firestore/cloud_firestore.dart';

class ReportSummary {
  final num income, expense;
  num get net => income - expense;

  /// Ở đây key = tên danh mục (categoryName), value = tổng tiền chi
  final Map<String, num> byCategory;

  ReportSummary({
    required this.income,
    required this.expense,
    required this.byCategory,
  });
}

class ReportService {
  ReportService(this.db);
  final FirebaseFirestore db;

  /// Tổng hợp báo cáo trong 1 khoảng thời gian bất kỳ
  Future<ReportSummary> summaryByRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    // 1) Lấy tất cả giao dịch của user (lọc date trên client cho đỡ phải tạo index phức tạp)
    final q = await db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .get();

    num inc = 0, exp = 0;
    final idTotals = <String, num>{}; // categoryId -> sum

    for (final d in q.docs) {
      final m = d.data();

      // Lấy ngày giao dịch
      final ts = m['date'] as Timestamp?;
      if (ts == null) continue;
      final dt = ts.toDate();

      // Lọc theo khoảng thời gian
      if (dt.isBefore(start) || !dt.isBefore(end)) {
        // dt < start hoặc dt >= end => bỏ qua
        continue;
      }

      final type = m['type'] as String? ?? 'expense';
      final amt = (m['amount'] ?? 0) as num;

      if (type == 'income') {
        inc += amt;
      } else {
        exp += amt;
        final catId = (m['categoryId'] ?? '') as String;
        idTotals[catId] = (idTotals[catId] ?? 0) + amt;
      }
    }

    // 2) Lấy danh sách category của user để map id -> name
    final catSnap = await db
        .collection('categories')
        .where('userId', isEqualTo: userId)
        .get();

    final idToName = <String, String>{};
    for (final c in catSnap.docs) {
      final data = c.data();
      idToName[c.id] = (data['name'] ?? '') as String;
    }

    // 3) Chuyển từ idTotals (id -> sum) sang byName (name -> sum)
    final byName = <String, num>{};
    idTotals.forEach((id, amount) {
      final name = idToName[id];
      final label = (name == null || name.isEmpty) ? 'Khác' : name;
      byName[label] = (byName[label] ?? 0) + amount;
    });

    return ReportSummary(income: inc, expense: exp, byCategory: byName);
  }

  /// 0 = tuần này, 1 = tháng này, 2 = năm nay
  Future<ReportSummary> summaryByPeriod(
    String userId,
    int selectedIndex, {
    DateTime? now,
  }) {
    final range = _rangeForSelectedIndex(now ?? DateTime.now(), selectedIndex);
    return summaryByRange(userId, range.start, range.end);
  }

  _DateRange _rangeForSelectedIndex(DateTime now, int index) {
    final today = DateTime(now.year, now.month, now.day);

    if (index == 0) {
      // Tuần này: từ thứ 2 đến hết chủ nhật
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 7));
      return _DateRange(startOfWeek, endOfWeek);
    } else if (index == 1) {
      // Tháng này
      final startOfMonth = DateTime(today.year, today.month, 1);
      final endOfMonth = DateTime(today.year, today.month + 1, 1);
      return _DateRange(startOfMonth, endOfMonth);
    } else {
      // Năm nay
      final startOfYear = DateTime(today.year, 1, 1);
      final endOfYear = DateTime(today.year + 1, 1, 1);
      return _DateRange(startOfYear, endOfYear);
    }
  }
}

class _DateRange {
  final DateTime start;
  final DateTime end;

  _DateRange(this.start, this.end);
}
