import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id; // uid từ FirebaseAuth
  final String email;
  final String displayName;
  final String? photoUrl;
  final num? initialBalance; // Số dư ban đầu
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.initialBalance,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return UserModel(
      id: d.id,
      email: (m['email'] ?? '') as String,
      displayName: (m['displayName'] ?? '') as String,
      photoUrl: m['photoUrl'] as String?,
      initialBalance: m['initialBalance'] as num?,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    if (initialBalance != null) 'initialBalance': initialBalance,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  UserModel copyWith({
    String? email,
    String? displayName,
    String? photoUrl,
    num? initialBalance,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      initialBalance: initialBalance ?? this.initialBalance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
