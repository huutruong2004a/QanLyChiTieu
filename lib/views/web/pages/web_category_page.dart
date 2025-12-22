import 'package:flutter/material.dart';
import '../../../../controllers/category_controller.dart';
import '../../../../models/category_model.dart';
import '../../mobile/categories/category_create_view.dart';

class WebCategoryPage extends StatelessWidget {
  const WebCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoryController();
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quản lý Danh mục', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => Dialog(child: SizedBox(width: 400, height: 600, child: CategoryCreateView(controller: controller))),
                ),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Tạo mới', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF26DE81), padding: const EdgeInsets.all(20)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: StreamBuilder<List<CategoryModel>>(
                stream: controller.watchMyCategories(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final cats = snapshot.data!;

                  return ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: cats.length,
                    separatorBuilder: (_,__) => const Divider(),
                    itemBuilder: (context, index) {
                      final c = cats[index];
                      // SỬA Ở ĐÂY: Không gọi c.limitAmount và c.period nữa
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE8F5E9),
                          child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        // Thay vì hiện số tiền, chỉ hiện text tĩnh hoặc bỏ đi
                        subtitle: const Text('Danh mục chi tiêu'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: (){}),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => controller.deleteCategory(c.id)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}