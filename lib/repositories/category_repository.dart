import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this.db);
  final FirebaseFirestore db;

  static const _col = 'categories';

  Future<String> add(CategoryModel c) async {
    final ref = await db.collection(_col).add({
      ...c.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> update(String id, Map<String, dynamic> patch) async {
    await db.collection(_col).doc(id).update({
      ...patch,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) => db.collection(_col).doc(id).update({
    'isDeleted': true,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<CategoryModel?> getById(String id) async {
    final d = await db.collection(_col).doc(id).get();
    if (!d.exists) return null;
    return CategoryModel.fromDoc(d);
  }

  /// Danh sách category của 1 user (realtime)
  Stream<List<CategoryModel>> watchByUser(String userId) {
    return db
        .collection(_col)
        .where('userId', isEqualTo: userId)
        .orderBy('name')
        .snapshots()
        .map(
          (s) => s.docs
              .map(CategoryModel.fromDoc)
              .where((cat) => !cat.isDeleted) // Filter in code instead of query
              .toList(),
        );
  }
}
