import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Đổi import theo dự án của bạn
import '../models/category_model.dart';
import '../repositories/category_repository.dart';

class CategoryController {
  CategoryController({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    CategoryRepository? categoryRepository,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _repo =
           categoryRepository ??
           CategoryRepository(firestore ?? FirebaseFirestore.instance);

  final FirebaseAuth _auth;
  final CategoryRepository _repo;

  String? get currentUid => _auth.currentUser?.uid;

  Stream<List<CategoryModel>> watchMyCategories() {
    final uid = currentUid;
    if (uid == null) {
      return const Stream<List<CategoryModel>>.empty();
    }
    return _repo.watchByUser(uid);
  }

  Future<void> addCategory({required String name}) async {
    final uid = currentUid;
    if (uid == null) throw 'Chưa đăng nhập';
    final model = CategoryModel(id: 'tmp', userId: uid, name: name.trim());
    await _repo.add(model);
  }

  Future<void> updateCategory({required String id, String? name}) async {
    final data = <String, Object?>{};
    if (name != null) data['name'] = name.trim();
    if (data.isEmpty) return;
    await _repo.update(id, data);
  }

  Future<CategoryModel?> getCategoryById(String id) {
    return _repo.getById(id);
  }

  Future<void> deleteCategory(String id) => _repo.delete(id);

  /// Restore category bị xóa
  Future<void> restoreCategory(String id) async {
    final cat = await _repo.getById(id);
    if (cat == null) throw 'Category không tồn tại';
    await _repo.update(id, {'isDeleted': false});
  }
}
