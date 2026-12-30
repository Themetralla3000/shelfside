import 'package:flutter/widgets.dart';

// Every color, text style and size of the app. Placeholder values until the
// visual identity is ready
abstract final class AppColors {
  static const background = Color(0xFF17181A);
  static const surface = Color(0xFF232427);
  static const highlight = Color(0xFF34363A);
  static const text = Color(0xFFF2F2F0);
  static const muted = Color(0xFFB4B5B8);
  static const barrier = Color(0x99000000);
}

abstract final class AppText {
  static const body = TextStyle(
    color: AppColors.text,
    fontSize: 15,
    height: 1.35,
    decoration: TextDecoration.none,
  );
  static const small = TextStyle(color: AppColors.muted, fontSize: 13);
  static const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
  static const title = TextStyle(fontSize: 28, fontWeight: FontWeight.w600);
}

abstract final class AppSizes {
  static const radius = BorderRadius.all(Radius.circular(6));
  static const icon = 20.0;
}
