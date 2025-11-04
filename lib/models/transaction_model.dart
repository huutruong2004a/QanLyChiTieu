import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String userId;
  /// 'expense' | 'income'
  final String type;
  final num amount;
  final String? categoryId; // bắt buộc nếu type='expense'
  final DateTime date;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.date,
    this.categoryId,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  factory TransactionModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return TransactionModel(
      id: d.id,
      userId: (m['userId'] ?? '') as String,
      type: (m['type'] ?? 'expense') as String,
      amount: (m['amount'] ?? 0) as num,
      categoryId: m['categoryId'] as String?,
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: m['note'] as String?,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'type': type,
        'amount': amount,
        'categoryId': categoryId,
        'date': Timestamp.fromDate(date),
        'note': note,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
        if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      };

  TransactionModel copyWith({
    String? type,
    num? amount,
    String? categoryId,
    DateTime? date,
    String? note,
  }) {
    return TransactionModel(
      id: id,
      userId: userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
