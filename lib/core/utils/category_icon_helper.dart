import 'package:flutter/material.dart';

/// Helper class để quản lý icon cho các danh mục
class CategoryIconHelper {
  // Map các keyword -> icon data
  static const Map<String, IconData> _iconMap = {
    // Ăn uống
    'ăn': Icons.restaurant_menu,
    'uống': Icons.local_drink,
    'cơm': Icons.restaurant,
    'cà phê': Icons.local_cafe,
    'trà': Icons.local_cafe,
    'bánh': Icons.bakery_dining,
    'thức ăn': Icons.restaurant,
    'quán': Icons.restaurant,
    'ăn uống': Icons.restaurant_menu,

    // Di chuyển
    'xe': Icons.directions_car,
    'bus': Icons.directions_bus,
    'xế': Icons.directions_car,
    'taxi': Icons.local_taxi,
    'máy bay': Icons.flight,
    'đi lại': Icons.directions_walk,
    'giao thông': Icons.directions_car,
    'di chuyển': Icons.directions_car,
    'xăng': Icons.local_gas_station,
    'bơm': Icons.local_gas_station,

    // Mua sắm
    'mua': Icons.shopping_bag,
    'shopping': Icons.shopping_bag,
    'quần áo': Icons.shopping_bag,
    'giày': Icons.shopping_bag,
    'sắm': Icons.shopping_bag,
    'mua sắm': Icons.shopping_cart,
    'cửa hàng': Icons.store,
    'đồ': Icons.shopping_bag,

    // Sức khỏe
    'bệnh': Icons.health_and_safety,
    'viện': Icons.local_hospital,
    'thuốc': Icons.medical_services,
    'sức khỏe': Icons.favorite,
    'y tế': Icons.local_hospital,
    'khám': Icons.medical_services,

    // Học tập
    'học': Icons.school,
    'sách': Icons.library_books,
    'trường': Icons.school,
    'lớp': Icons.school,
    'khoá học': Icons.school,
    'giáo dục': Icons.school,
    'đại học': Icons.school,

    // Giải trí
    'chơi': Icons.sports_esports,
    'game': Icons.sports_esports,
    'phim': Icons.movie,
    'xem phim': Icons.movie,
    'nhạc': Icons.music_note,
    'concert': Icons.music_note,
    'du lịch': Icons.flight_takeoff,
    'giải trí': Icons.sports_esports,

    // Nhà ở
    'nhà': Icons.home,
    'tiền thuê': Icons.home,
    'điện': Icons.light,
    'nước': Icons.water,
    'gas': Icons.local_fire_department,
    'internet': Icons.wifi,
    'nhà cửa': Icons.home,

    // Công việc
    'công': Icons.work,
    'việc': Icons.work,
    'lương': Icons.attach_money,
    'tiền': Icons.attach_money,

    // Thể thao
    'gym': Icons.fitness_center,
    'tập': Icons.fitness_center,
    'thể dục': Icons.sports_gymnastics,
    'bóng': Icons.sports_soccer,
    'thể thao': Icons.sports_soccer,

    // Gia đình
    'gia đình': Icons.family_restroom,
    'con': Icons.child_care,
    'em': Icons.child_care,
    'bố': Icons.family_restroom,
    'mẹ': Icons.family_restroom,

    // Công cộng
    'công cộng': Icons.public,
    'đóng góp': Icons.volunteer_activism,
    'từ thiện': Icons.volunteer_activism,

    // Pet
    'pet': Icons.pets,
    'chó': Icons.pets,
    'mèo': Icons.pets,

    // Khác
    'khác': Icons.category,
    'other': Icons.category,
  };

  /// Lấy icon dựa trên tên danh mục
  static IconData getIconByName(String categoryName) {
    final name = categoryName.toLowerCase().trim();

    // Tìm match chính xác trước
    if (_iconMap.containsKey(name)) {
      return _iconMap[name]!;
    }

    // Tìm match một phần
    for (final entry in _iconMap.entries) {
      if (name.contains(entry.key) || entry.key.contains(name)) {
        return entry.value;
      }
    }

    // Mặc định trả về icon generic
    return Icons.category;
  }

  /// Lấy màu dựa trên tên danh mục
  static Color getColorByName(String categoryName) {
    final name = categoryName.toLowerCase().trim();

    final colorMap = {
      'ăn': Colors.orange,
      'uống': Colors.blue,
      'xe': Colors.red,
      'bus': Colors.purple,
      'taxi': Colors.yellow,
      'mua': Colors.pink,
      'shopping': Colors.pink,
      'bệnh': Colors.red,
      'viện': Colors.red,
      'học': Colors.indigo,
      'sách': Colors.indigo,
      'phim': Colors.purple,
      'nhạc': Colors.deepPurple,
      'nhà': Colors.brown,
      'công': Colors.teal,
      'việc': Colors.teal,
      'lương': Colors.green,
      'tiền': Colors.green,
      'gym': Colors.amber,
      'gia đình': Colors.pink,
      'pet': Colors.orange,
    };

    // Tìm match
    for (final entry in colorMap.entries) {
      if (name.contains(entry.key) || entry.key.contains(name)) {
        return entry.value;
      }
    }

    // Mặc định
    return Colors.teal;
  }

  /// Danh sách gợi ý icon phổ biến
  static const List<(String, IconData, Color)> suggestedCategories = [
    ('Ăn uống', Icons.restaurant_menu, Colors.orange),
    ('Di chuyển', Icons.directions_car, Colors.red),
    ('Mua sắm', Icons.shopping_bag, Colors.pink),
    ('Sức khỏe', Icons.health_and_safety, Colors.red),
    ('Học tập', Icons.school, Colors.indigo),
    ('Giải trí', Icons.sports_esports, Colors.purple),
    ('Nhà ở', Icons.home, Colors.brown),
    ('Công việc', Icons.work, Colors.teal),
    ('Thể thao', Icons.fitness_center, Colors.amber),
  ];
}
