// Home button widget
import 'package:flutter/material.dart';

/// Nút tái sử dụng: khi bấm -> quay về Trang chủ (route gốc)
class HomeButton extends StatelessWidget {
  final Color? color;
  final bool isFloating;
  final double size;

  const HomeButton({
    super.key,
    this.color,
    this.isFloating = false,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final button = IconButton(
      icon: Icon(
        Icons.home_outlined,
        color: color ?? Theme.of(context).colorScheme.primary,
        size: size,
      ),
      tooltip: 'Về trang chủ',
      onPressed: () {
        // Quay về route đầu tiên (Home)
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );

    // Nếu đặt floating = true thì bo tròn, đổ bóng
    if (isFloating) {
      return FloatingActionButton(
        heroTag: 'home_btn',
        backgroundColor: color ?? Theme.of(context).colorScheme.primary,
        tooltip: 'Về trang chủ',
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        child: const Icon(Icons.home_outlined, color: Colors.white),
      );
    }
    return button;
  }
}
