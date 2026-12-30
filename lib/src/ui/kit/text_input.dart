// Only the text field: selection, clipboard and IME are not worth rewriting
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/widgets.dart';

import 'theme.dart';

class TextInput extends StatelessWidget {
  const TextInput({
    super.key,
    required this.placeholder,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String placeholder;
  final FocusNode? focusNode;
  final bool autofocus;
  final void Function(String value)? onChanged, onSubmitted;

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      placeholder: placeholder,
      placeholderStyle: TextStyle(color: AppColors.of(context).muted),
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppText.body,
      cursorColor: AppColors.text,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.of(context).highlight,
        borderRadius: AppSizes.radius,
      ),
    );
  }
}
