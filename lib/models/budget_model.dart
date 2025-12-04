import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  final String id;
  final String userId;
  final String categoryId; // Reference đến Category
  final num limitAmount;

  /// 'weekly' | 'monthly' | 'quarterly' | 'yearly'
  final String period;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.limitAmount,
    this.period = 'monthly',
    this.createdAt,
    this.updatedAt,
  });

  factory BudgetModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return BudgetModel(
      id: d.id,
      userId: (m['userId'] ?? '') as String,
      categoryId: (m['categoryId'] ?? '') as String,
      limitAmount: (m['limitAmount'] ?? 0) as num,
      period: (m['period'] ?? 'monthly') as String,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'categoryId': categoryId,
    'limitAmount': limitAmount,
    'period': period,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  BudgetModel copyWith({num? limitAmount, String? period}) {
    return BudgetModel(
      id: id,
      userId: userId,
      categoryId: categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      period: period ?? this.period,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
