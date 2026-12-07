import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_icons.dart';
import '../theme/app_typography.dart';

/// Centred crown logo used on the sign-in screens, as in the customer app.
class BrandHeader extends StatelessWidget {
  final String subtitle;
  const BrandHeader({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.mintPastel,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            AppIcons.crownFill,
            size: 32,
            color: AppColors.brandPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          AppConstants.appName,
          style: AppTypography.display.copyWith(color: AppColors.brandPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(fontSize: 13.5),
        ),
      ],
    );
  }
}
