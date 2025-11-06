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

  /// Stream danh mục của user đang đăng nhập
  Stream<List<CategoryModel>> watchMyCategories() {
    final uid = currentUid;
    if (uid == null) {
      // Trả stream rỗng nếu chưa đăng nhập
      return const Stream<List<CategoryModel>>.empty();
    }
    return _repo.watchByUser(uid);
  }

  /// Thêm danh mục mới
  Future<void> addCategory({
    required String name,
    required num limitAmount,
    required String period, // weekly|monthly|quarterly|yearly
  }) async {
    final uid = currentUid;
    if (uid == null) throw 'Chưa đăng nhập';
    final model = CategoryModel(
      id: 'tmp',
      userId: uid,
      name: name.trim(),
      limitAmount: limitAmount,
      period: period,
    );
    await _repo.add(model);
  }

  /// Cập nhật danh mục
  Future<void> updateCategory({
    required String id,
    String? name,
    num? limitAmount,
    String? period,
  }) async {
    final data = <String, Object?>{};
    if (name != null) data['name'] = name.trim();
    if (limitAmount != null) data['limitAmount'] = limitAmount;
    if (period != null) data['period'] = period;
    if (data.isEmpty) return;
    await _repo.update(id, data);
  }

  /// Xoá danh mục
  Future<void> deleteCategory(String id) => _repo.delete(id);
}
