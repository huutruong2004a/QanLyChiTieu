import 'package:intl/intl.dart';

/// Cấu hình Locale cho toàn bộ ứng dụng
class LocaleConfig {
  /// Format tiền tệ Việt Nam
  static final currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
    decimalDigits: 0,
  );

  /// Format số thập phân theo Việt Nam
  static final decimalFormatter = NumberFormat.decimalPattern('vi_VN');

  /// Format ngày tháng Việt Nam
  static final dateFormatter = NumberFormat.decimalPattern('vi_VN');

  /// Định dạng tiền tệ đơn giản (không symbol)
  static String formatCurrency(num amount) {
    return currencyFormatter.format(amount);
  }

  /// Định dạng số
  static String formatDecimal(num amount) {
    return decimalFormatter.format(amount);
  }

  /// Định dạng số tiền cho display (với dấu chấm phân cách)
  static String formatMoney(num amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  }

  /// Parse tiền tệ từ string (xóa dấu phân cách)
  static num parseCurrency(String value) {
    final cleaned = value.replaceAll('.', '').replaceAll(',', '.').trim();
    return num.parse(cleaned);
  }
}
