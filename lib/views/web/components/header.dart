import 'package:flutter/material.dart';
import '../../mobile/transactions/transaction_create_view.dart';
import '../../../controllers/transaction_controller.dart';

class WebHeader extends StatelessWidget {
  final String title;

  const WebHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          // Tiêu đề trang thay đổi động
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const Spacer(),

          // Nút Thêm Giao Dịch
          ElevatedButton.icon(
            onPressed: () => _showAddTransactionDialog(context),
            icon: const Icon(Icons.add, color: Colors.white, size: 20),
            label: const Text('Thêm giao dịch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26DE81),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),

          const SizedBox(width: 24),

          // Nút Thông báo
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.grey),
          ),

          const SizedBox(width: 16),

          // User Profile
          Row(
            children: [
              const CircleAvatar(
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'), // Ảnh giả
                radius: 18,
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Alex Morgan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('Gói miễn phí', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18)
            ],
          )
        ],
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SizedBox(
            width: 500,
            height: 700,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              // Tái sử dụng màn hình thêm giao dịch của Mobile
              child: TransactionCreateView(controller: TransactionController()),
            ),
          ),
        );
      },
    );
  }
}