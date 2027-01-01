import 'package:flutter/widgets.dart';

import 'pressable.dart';
import 'theme.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.filled = false,
    this.onPressed,
  });

  final String label;
  final IconData? icon;
  final bool filled; // For the main action of a page
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.symmetric(horizontal: 14, vertical: 10);
    final color = filled ? AppColors.background : null;
    final content = Row(
      mainAxisSize: .min,
      spacing: 8,
      children: [
        if (icon != null) Icon(icon, color: color),
        Text(
          label,
          style: filled
              ? TextStyle(color: color, fontWeight: FontWeight.w600)
              : null,
        ),
      ],
    );
    if (!filled) {
      return Pressable(onPressed: onPressed, padding: padding, child: content);
    }
    return Pressable.builder(
      onPressed: onPressed,
      builder: (active) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: active ? AppColors.muted : AppColors.text,
          borderRadius: AppSizes.radius,
        ),
        child: content,
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.color,
    this.circle,
    this.onPressed,
  });

  final IconData icon;
  final String label; // Shown as a tooltip
  final Color? color;
  final double? circle; // Diameter of the filled circle behind it
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return RawTooltip(
      semanticsTooltip: null, // Pressable already has the label
      hoverDelay: const Duration(milliseconds: 500),
      // Above the button, as the player bar has no room below
      positionDelegate: (c) => positionDependentBox(
        size: c.overlaySize,
        childSize: c.tooltipSize,
        target: c.target,
        verticalOffset: 24,
        preferBelow: false,
      ),
      tooltipBuilder: (context, animation) => FadeTransition(
        opacity: animation,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: const BoxDecoration(
            color: AppColors.highlight,
            borderRadius: AppSizes.radius,
          ),
          child: Text(label, style: AppText.small),
        ),
      ),
      child: Pressable(
        onPressed: onPressed,
        label: label,
        padding: EdgeInsets.all(circle == null ? 10 : 3),
        radius: circle == null
            ? AppSizes.radius
            : const BorderRadius.all(Radius.circular(100)),
        child: circle == null
            ? Icon(icon, color: color)
            : Container(
                width: circle,
                height: circle,
                decoration: const BoxDecoration(
                  color: AppColors.text,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.surface),
              ),
      ),
    );
  }
}
