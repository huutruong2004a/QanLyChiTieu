import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'components/side_menu.dart';
import 'components/header.dart'; // <--- Import Header mới tạo

import 'pages/web_dashboard_page.dart';
import 'pages/web_transaction_page.dart';
import 'pages/web_budget_page.dart';
import 'pages/web_report_page.dart';
import 'pages/web_settings_page.dart';

class WebLayout extends StatefulWidget {
  const WebLayout({super.key});

  @override
  State<WebLayout> createState() => _WebLayoutState();
}

class _WebLayoutState extends State<WebLayout> {
  int _selectedIndex = 0;

  // Danh sách các trang
  final List<Widget> _pages = [
    const WebDashboardPage(),
    const WebTransactionPage(),
    const WebBudgetPage(),
    const WebReportPage(),
    const WebSettingsPage(),
  ];

  // Danh sách tiêu đề tương ứng với từng trang
  final List<String> _titles = [
    'Tổng quan',
    'Lịch sử Giao dịch',
    'Ngân sách',
    'Báo cáo chi tiết',
    'Cài đặt',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. SIDEBAR CỐ ĐỊNH
          SideMenu(
            selectedIndex: _selectedIndex,
            onItemSelected: (index) {
              if (index == 5) {
                FirebaseAuth.instance.signOut();
              } else {
                setState(() => _selectedIndex = index);
              }
            },
          ),

          // 2. PHẦN NỘI DUNG BÊN PHẢI
          Expanded(
            child: Column(
              children: [
                // A. Header dùng chung (Thay đổi tiêu đề theo index)
                WebHeader(title: _titles[_selectedIndex]),

                // B. Nội dung thay đổi (Dashboard, Transaction,...)
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _pages,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}