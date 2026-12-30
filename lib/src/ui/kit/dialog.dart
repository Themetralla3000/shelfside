import 'package:flutter/widgets.dart';

import 'theme.dart';

Future<T?> showAppDialog<T>(
  BuildContext context, {
  required String title,
  required List<Widget> Function(BuildContext context) children,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Close',
  barrierColor: AppColors.barrier,
  pageBuilder: (context, _, _) => Center(
    child: Container(
      width: 360,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: AppSizes.radius,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Text(title, style: AppText.heading),
            const SizedBox(height: 16),
            ...children(context),
          ],
        ),
      ),
    ),
  ),
);
