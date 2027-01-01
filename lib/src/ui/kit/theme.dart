import 'package:flutter/widgets.dart';

// Every color, text style and size of the app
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
    fontFamily: 'Archivo',
    fontSize: 15,
    height: 1.35,
    decoration: TextDecoration.none,
  );
  static const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
  static const title = TextStyle(
    fontSize: 44,
    height: 1.05,
    fontWeight: FontWeight.w700,
  );

  static TextStyle titleIn(BuildContext context) =>
      AppSizes.isNarrow(context) ? title.copyWith(fontSize: 30) : title;

  static const small = TextStyle(
    color: AppColors.muted,
    fontSize: 13,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

abstract final class AppSizes {
  static const radius = BorderRadius.all(Radius.circular(2));
  static const icon = 20.0;
  static const cover = 240.0; // On the page of an album or playlist
  static const bar = 72.0;
  static const barDisc = 132.0;
  // What the disc covers above the bar. Lists leave this room at their end
  static const overhang = barDisc + 8 - bar;

  // A phone, or a window as narrow as one
  static const narrow = 700.0;
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < narrow;
}
