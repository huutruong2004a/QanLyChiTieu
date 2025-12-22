import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../controllers/category_controller.dart';
import '../../../../controllers/transaction_controller.dart';
import '../../../../models/category_model.dart';
import '../../mobile/categories/category_create_view.dart';

class WebBudgetPage extends StatefulWidget {
  const WebBudgetPage({super.key});

  @override
  State<WebBudgetPage> createState() => _WebBudgetPageState();
}

class _WebBudgetPageState extends State<WebBudgetPage> {
  final CategoryController _catController = CategoryController();
  final TransactionController _txController = TransactionController();
  final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ngân sách tháng này', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _showAddBudgetDialog(context),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text('Thêm ngân sách', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF26DE81),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Expanded(
              child: StreamBuilder<List<CategoryModel>>(
                stream: _catController.watchMyCategories(),
                builder: (context, catSnap) {
                  if (!catSnap.hasData) return const Center(child: CircularProgressIndicator());
                  final categories = catSnap.data!;

                  return StreamBuilder<Map<String, num>>(
                    stream: _txController.watchTotalSpentPerCategory(),
                    builder: (context, spentSnap) {
                      final spentMap = spentSnap.data ?? {};
                      if (categories.isEmpty) return const Center(child: Text("Chưa có ngân sách nào"));

                      return GridView.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          childAspectRatio: 1.8,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final spent = spentMap[cat.id] ?? 0;
                          return _buildBudgetCard(cat, spent);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard(CategoryModel cat, num spent) {
    // SỬA Ở ĐÂY: Vì Model không có limitAmount, ta gán mặc định = 0 để không lỗi
    // (Lưu ý: Tính năng thanh tiến trình sẽ không chạy đúng vì không có giới hạn)
    const num limit = 0;

    final percent = limit > 0 ? (spent / limit) : 0.0;
    final isOver = percent > 1;
    final color = isOver ? Colors.red : (percent > 0.8 ? Colors.orange : Colors.blue);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.category, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cat.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    // SỬA: Bỏ hiển thị kỳ hạn
                    const Text('Hàng tháng', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          // SỬA: Hiển thị 0đ hoặc ẩn đi
          Text(limit > 0 ? currencyFormatter.format(limit) : 'Chưa đặt hạn mức', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Đã dùng: ${currencyFormatter.format(spent)}', style: TextStyle(color: Colors.grey[600])),
              Text('${(percent * 100).toStringAsFixed(0)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              minHeight: 10,
              color: color,
              backgroundColor: Colors.grey[100],
            ),
          )
        ],
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: SizedBox(width: 400, height: 600, child: CategoryCreateView(controller: _catController)),
      ),
    );
  }
}