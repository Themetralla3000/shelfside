import 'package:flutter/widgets.dart';

import 'theme.dart';

// Anything clickable: hover and focus highlight, and Enter to activate
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    this.label,
    this.padding = EdgeInsets.zero,
    this.radius = AppSizes.radius,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String? label; // For screen readers, when the child has no text
  final EdgeInsets padding;
  final BorderRadius radius;
  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false, _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onPressed?.call(),
          ),
        },
        child: GestureDetector(
          behavior: .opaque,
          onTap: widget.onPressed,
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              color: enabled && _hovered
                  ? AppColors.of(context).highlight
                  : null,
              borderRadius: widget.radius,
            ),
            foregroundDecoration: _focused
                ? BoxDecoration(
                    border: Border.all(color: AppColors.text),
                    borderRadius: widget.radius,
                  )
                : null,
            child: Opacity(opacity: enabled ? 1 : 0.4, child: widget.child),
          ),
        ),
      ),
    );
  }
}
