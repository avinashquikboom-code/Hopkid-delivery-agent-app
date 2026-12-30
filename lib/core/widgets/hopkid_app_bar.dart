import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_icons.dart';
import '../theme/app_typography.dart';

/// Platform-independent reusable AppBar for Hopkid Delivery Partner App.
///
/// Renders identically on Android, iOS, iPhone SE, Dynamic Island iPhones,
/// Android tablets, and iPads:
/// - Identical Remix back icon (`AppIcons.back`) with fixed 48x48 touch target.
/// - Title horizontally centered relative to the full screen width, unaffected
///   by asymmetric leading/trailing actions.
/// - SafeArea-aware top inset and clean truncation on small screens.
class HopkidAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool? showBackButton;
  final bool showBack;
  final bool centerTitle;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final double elevation;
  final VoidCallback? onBackPressed;
  final VoidCallback? onBack;
  final bool automaticallyImplyLeading;
  final Widget? titleWidget;

  const HopkidAppBar({
    super.key,
    required this.title,
    this.showBackButton,
    this.showBack = true,
    this.centerTitle = true,
    this.actions,
    this.backgroundColor,
    this.elevation = 0,
    this.onBackPressed,
    this.onBack,
    this.automaticallyImplyLeading = true,
    this.titleWidget,
  });

  @override
  Size get preferredSize => const Size.fromHeight(57);

  bool _shouldShowBack(BuildContext context) {
    if (showBackButton != null) return showBackButton!;
    if (!showBack) return false;
    if (!automaticallyImplyLeading) return false;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      return router.canPop() || Navigator.of(context).canPop();
    }
    return Navigator.of(context).canPop();
  }

  void _handleBack(BuildContext context) {
    final customCallback = onBackPressed ?? onBack;
    if (customCallback != null) {
      customCallback();
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final hasBack = _shouldShowBack(context);
    final hasActions = actions != null && actions!.isNotEmpty;
    final actionCount = hasActions ? actions!.length : 0;

    // Symmetric horizontal reserve keeps the centered title at the exact
    // horizontal center of the screen while preventing overlap on small phones.
    final double symmetricReserve = hasActions
        ? (actionCount * 48.0 + 12.0).clamp(56.0, 120.0)
        : (hasBack ? 56.0 : 16.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Material(
        color: backgroundColor ?? AppColors.surfacePrimary,
        elevation: elevation,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SafeArea(
              bottom: false,
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (centerTitle)
                      Positioned.fill(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: symmetricReserve,
                          ),
                          child: Center(
                            child:
                                titleWidget ??
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.title.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                          ),
                        ),
                      )
                    else
                      Positioned.fill(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: hasBack ? 56 : 16,
                            right: hasActions ? (actionCount * 48.0 + 8.0) : 16,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child:
                                titleWidget ??
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.title.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    if (hasBack)
                      Positioned(
                        left: 4,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(AppIcons.back, size: 22),
                              color: AppColors.primaryText,
                              tooltip: 'Back',
                              onPressed: () => _handleBack(context),
                            ),
                          ),
                        ),
                      ),
                    if (hasActions)
                      Positioned(
                        right: 4,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: actions!,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (elevation == 0)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
          ],
        ),
      ),
    );
  }
}
