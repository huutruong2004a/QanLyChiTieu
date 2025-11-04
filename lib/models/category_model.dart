import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final num limitAmount;
  /// 'weekly' | 'monthly' | 'quarterly' | 'yearly'
  final String period;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.limitAmount,
    this.period = 'monthly',
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return CategoryModel(
      id: d.id,
      userId: (m['userId'] ?? '') as String,
      name: (m['name'] ?? '') as String,
      limitAmount: (m['limitAmount'] ?? 0) as num,
      period: (m['period'] ?? 'monthly') as String,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'limitAmount': limitAmount,
        'period': period,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
        if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      };

  CategoryModel copyWith({
    String? name,
    num? limitAmount,
    String? period,
  }) {
    return CategoryModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      limitAmount: limitAmount ?? this.limitAmount,
      period: period ?? this.period,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
