import 'package:flutter/widgets.dart';

// Every color, text style and size of the app
class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.highlight,
    required this.muted,
  });

  static const text = Color(0xFFF2F2F0);
  static const barrier = Color(0x99000000);

  // Without a cover to take the colors from
  static const neutral = AppColors(
    background: Color(0xFF17181A),
    surface: Color(0xFF232427),
    highlight: Color(0xFF34363A),
    muted: Color(0xFFB4B5B8),
  );

  final Color background, surface, highlight, muted;

  static AppColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppTheme>()!.colors;

  static AppColors lerp(AppColors a, AppColors b, double t) => AppColors(
    background: Color.lerp(a.background, b.background, t)!,
    surface: Color.lerp(a.surface, b.surface, t)!,
    highlight: Color.lerp(a.highlight, b.highlight, t)!,
    muted: Color.lerp(a.muted, b.muted, t)!,
  );
}

class AppTheme extends InheritedWidget {
  const AppTheme({super.key, required this.colors, required super.child});

  final AppColors colors;

  @override
  bool updateShouldNotify(AppTheme oldWidget) => colors != oldWidget.colors;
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

  static TextStyle small(BuildContext context) => TextStyle(
    color: AppColors.of(context).muted,
    fontSize: 13,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

abstract final class AppSizes {
  static const radius = BorderRadius.all(Radius.circular(2));
  static const icon = 20.0;
  static const bar = 72.0;
  static const barDisc = 132.0;
  // What the disc covers above the bar. Lists leave this room at their end
  static const overhang = barDisc + 8 - bar;
}
