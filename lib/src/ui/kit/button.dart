import 'package:flutter/widgets.dart';

import 'pressable.dart';
import 'theme.dart';

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, this.icon, this.onPressed});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: .min,
        spacing: 8,
        children: [if (icon != null) Icon(icon), Text(label)],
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
    this.filled = false,
    this.onPressed,
  });

  final IconData icon;
  final String label; // Shown as a tooltip
  final Color? color;
  final bool filled; // Inside a circle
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
          decoration: BoxDecoration(
            color: AppColors.of(context).highlight,
            borderRadius: AppSizes.radius,
          ),
          child: Text(label, style: AppText.small(context)),
        ),
      ),
      child: Pressable(
        onPressed: onPressed,
        label: label,
        padding: EdgeInsets.all(filled ? 3 : 10),
        radius: filled
            ? const BorderRadius.all(Radius.circular(25))
            : AppSizes.radius,
        child: filled
            ? Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.text,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.of(context).surface),
              )
            : Icon(icon, color: color),
      ),
    );
  }
}
