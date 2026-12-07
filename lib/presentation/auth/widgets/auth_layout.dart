import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/ui_kit.dart';

/// Shared frame for the login and OTP screens: brand row at the top,
/// content below, help link pinned to the bottom on tall screens.
class AuthLayout extends StatelessWidget {
  final List<Widget> children;
  final bool showBack;

  const AuthLayout({super.key, required this.children, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfacePrimary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  minHeight: constraints.maxHeight - 16,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BrandRow(showBack: showBack),
                      const SizedBox(height: 16),
                      ...children,
                      const Spacer(),
                      const SizedBox(height: 20),
                      const Divider(),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Trouble logging in?',
                            style: AppTypography.caption,
                          ),
                          TextButton(
                            onPressed: () => context.push('/profile/support'),
                            child: const Text('Get help'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  final bool showBack;
  const _BrandRow({required this.showBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          if (showBack) ...[
            IconButton.outlined(
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(AppIcons.back, size: 22),
              color: AppColors.primaryText,
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            const SizedBox(width: 8),
          ] else ...[
            const IconBadge(icon: AppIcons.crownFill),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              AppConstants.appName,
              style: AppTypography.headline.copyWith(
                color: AppColors.brandPrimary,
              ),
            ),
          ),
          const Pill(label: AppConstants.partnerTitle),
        ],
      ),
    );
  }
}

/// Mint-to-peach card, the same style as the customer app's banners.
class AuthBanner extends StatelessWidget {
  final Widget child;
  final double? height;
  const AuthBanner({super.key, required this.child, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.mintPastel, AppColors.peachPastel],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
