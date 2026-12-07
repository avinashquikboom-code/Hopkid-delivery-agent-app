import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_icons.dart';
import '../theme/app_typography.dart';
import 'buttons.dart';

void showMessage(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.brandSecondary,
        content: Row(
          children: [
            Icon(
              isError ? AppIcons.error : AppIcons.checkCircleFill,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Bottom sheet confirmation. Resolves to true only when confirmed.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surfacePrimary,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppTypography.title),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppTypography.caption.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: confirmLabel,
              backgroundColor: destructive ? AppColors.error : null,
              onPressed: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Cancel',
              onPressed: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
