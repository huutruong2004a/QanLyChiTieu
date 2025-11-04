import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserRepository {
  UserRepository(this.db);
  final FirebaseFirestore db;

  static const _col = 'users';

  /// Tạo mới hoặc merge thông tin user (id = uid).
  Future<void> upsert(UserModel u) async {
    await db.collection(_col).doc(u.id).set({
      ...u.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserModel?> getById(String uid) async {
    final d = await db.collection(_col).doc(uid).get();
    if (!d.exists) return null;
    return UserModel.fromDoc(d);
  }

  Stream<UserModel?> watchById(String uid) {
    return db.collection(_col).doc(uid).snapshots().map((d) {
      if (!d.exists) return null;
      return UserModel.fromDoc(d);
    });
  }

  Future<void> update(String uid, Map<String, dynamic> patch) async {
    await db.collection(_col).doc(uid).update({
      ...patch,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String uid) => db.collection(_col).doc(uid).delete();
}
