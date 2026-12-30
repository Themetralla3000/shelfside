import 'package:flutter/widgets.dart';

import 'theme.dart';

class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String label;
  final double value, max;
  final void Function(double value) onChanged;
  final VoidCallback? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final fraction = max == 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        void update(Offset position) => onChanged(
          (position.dx / constraints.maxWidth).clamp(0.0, 1.0) * max,
        );
        return Semantics(
          slider: true,
          label: label,
          value: '${(fraction * 100).round()}%',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: .opaque,
              // Down instead of start, so a click without dragging also counts
              onHorizontalDragDown: max == 0
                  ? null
                  : (d) => update(d.localPosition),
              onHorizontalDragUpdate: (d) => update(d.localPosition),
              onHorizontalDragEnd: (_) => onChangeEnd?.call(),
              onHorizontalDragCancel: onChangeEnd,
              child: SizedBox(
                height: 32,
                child: Center(
                  child: Container(
                    height: 4,
                    color: AppColors.of(context).highlight,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: fraction,
                      child: const ColoredBox(
                        color: AppColors.text,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
