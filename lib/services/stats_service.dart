// ====== ĐỔI IMPORT CHO ĐÚNG DỰ ÁN ======
import '../models/transaction_model.dart';
import '../models/category_model.dart';

enum Period { week, month, quarter, year }

class PeriodRange {
  final DateTime start;
  final DateTime end; // end-exclusive
  const PeriodRange(this.start, this.end);
}

class TxPoint {
  final DateTime x; // mốc hiển thị (ngày hoặc tháng)
  final num income;
  final num expense;
  const TxPoint({required this.x, required this.income, required this.expense});
}

class TxStats {
  final num totalIncome;
  final num totalExpense;
  final num net;
  final Map<String, num> expenseByCategoryName; // "Ăn uống" -> 1.500.000
  final List<TxPoint> series; // dữ liệu cho bar chart
  const TxStats({
    required this.totalIncome,
    required this.totalExpense,
    required this.net,
    required this.expenseByCategoryName,
    required this.series,
  });
}

class StatsService {
  const StatsService();

  PeriodRange rangeOf(Period p, {DateTime? pivot}) {
    final now = pivot ?? DateTime.now();
    switch (p) {
      case Period.week:
        final d = DateTime(now.year, now.month, now.day);
        final start = d.subtract(Duration(days: d.weekday - 1)); // Thứ 2
        final end = start.add(const Duration(days: 7));
        return PeriodRange(start, end);
      case Period.month:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        return PeriodRange(start, end);
      case Period.quarter:
        final qStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        final start = DateTime(now.year, qStartMonth, 1);
        final end = DateTime(now.year, qStartMonth + 3, 1);
        return PeriodRange(start, end);
      case Period.year:
        final start = DateTime(now.year, 1, 1);
        final end = DateTime(now.year + 1, 1, 1);
        return PeriodRange(start, end);
    }
  }

  TxStats buildStats({
    required List<TransactionModel> txs,
    required List<CategoryModel> cats,
    required Period period,
  }) {
    final nameById = {for (final c in cats) c.id: c.name};
    final pr = rangeOf(period);

    num inc = 0, exp = 0;
    final byCatName = <String, num>{};

    // buckets theo period
    DateTime step(DateTime d) {
      if (period == Period.week || period == Period.month) {
        return DateTime(d.year, d.month, d.day);
      } else {
        return DateTime(d.year, d.month, 1);
      }
    }

    final buckets = <DateTime, Map<String, num>>{};
    DateTime cursor = pr.start;
    while (cursor.isBefore(pr.end)) {
      buckets[step(cursor)] = {'income': 0, 'expense': 0};
      cursor = (period == Period.week || period == Period.month)
          ? cursor.add(const Duration(days: 1))
          : DateTime(cursor.year, cursor.month + 1, 1);
    }

    bool inRange(DateTime d) => !d.isBefore(pr.start) && d.isBefore(pr.end);

    for (final t in txs) {
      if (!inRange(t.date)) continue;
      final amt = t.amount;
      if (t.type == 'income') {
        inc += amt;
      } else {
        exp += amt;
        final cname = nameById[t.categoryId] ?? 'Khác';
        byCatName[cname] = (byCatName[cname] ?? 0) + amt;
      }
      final k = step(t.date);
      final b = buckets[k];
      if (b != null) {
        b[t.type] = (b[t.type] ?? 0) + amt;
      }
    }

    final series = buckets.entries.map((e) {
      return TxPoint(
        x: e.key,
        income: e.value['income'] ?? 0,
        expense: e.value['expense'] ?? 0,
      );
    }).toList()..sort((a, b) => a.x.compareTo(b.x));

    return TxStats(
      totalIncome: inc,
      totalExpense: exp,
      net: inc - exp,
      expenseByCategoryName: byCatName,
      series: series,
    );
  }
}
