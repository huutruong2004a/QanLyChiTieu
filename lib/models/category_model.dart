import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final bool isDeleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    this.isDeleted = false,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return CategoryModel(
      id: d.id,
      userId: (m['userId'] ?? '') as String,
      name: (m['name'] ?? '') as String,
      isDeleted: (m['isDeleted'] ?? false) as bool,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'name': name,
    'isDeleted': isDeleted,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  CategoryModel copyWith({String? name, bool? isDeleted}) {
    return CategoryModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
