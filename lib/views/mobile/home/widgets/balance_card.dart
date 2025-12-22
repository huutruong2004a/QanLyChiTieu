import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/user_model.dart';
import '../../../../services/auth_service.dart';
import 'income_expense_item.dart'; // nếu bạn đang dùng widget này

class BalanceCard extends StatelessWidget {
  final bool isVisible;
  final VoidCallback onToggle;

  const BalanceCard({
    super.key,
    required this.isVisible,
    required this.onToggle,
    required NumberFormat formatter,
    required double balance,
    required double income,
    required double expense,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VNĐ');

    // Nếu chưa đăng nhập → trả về card 0đ
    if (user == null) {
      return _buildCard(
        context,
        formatter: formatter,
        balance: 0,
        income: 0,
        expense: 0,
      );
    }

    // StreamBuilder để lấy initialBalance từ user profile
    return StreamBuilder<UserModel?>(
      stream: AuthService().watchCurrentUser(),
      builder: (context, userSnap) {
        final initialBalance = (userSnap.data?.initialBalance ?? 0).toDouble();

        final txStream = FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: user.uid)
            .snapshots();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: txStream,
          builder: (context, snapshot) {
            double income = 0;
            double expense = 0;

            if (snapshot.hasData) {
              for (final doc in snapshot.data!.docs) {
                final data = doc.data();
                final type = (data['type'] ?? 'expense') as String;
                final amountRaw = data['amount'];
                final amount = (amountRaw is int)
                    ? amountRaw.toDouble()
                    : (amountRaw is double)
                    ? amountRaw
                    : 0;

                if (type == 'income') {
                  income += amount;
                } else if (type == 'expense') {
                  expense += amount;
                }
              }
            }

            // Số dư = initialBalance + income - expense
            final balance = initialBalance + income - expense;

            return _buildCard(
              context,
              formatter: formatter,
              balance: balance,
              income: income,
              expense: expense,
            );
          },
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required NumberFormat formatter,
    required double balance,
    required double income,
    required double expense,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Header: "Số dư hiện tại" + icon ẩn/hiện ----
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Số dư hiện tại",
                style: TextStyle(color: Colors.grey),
              ),
              IconButton(
                icon: Icon(
                  isVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // ---- Số dư ----
          Text(
            isVisible ? formatter.format(balance) : "•••••• VNĐ",
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          // ---- Thu nhập & Chi tiêu hiện tại ----
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IncomeExpenseItem(
                icon: Icons.arrow_upward,
                label: "Thu nhập",
                amount: income,
                color: Colors.green,
              ),
              IncomeExpenseItem(
                icon: Icons.arrow_downward,
                label: "Chi tiêu",
                amount: expense,
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
