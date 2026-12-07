import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/feedback.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../auth/viewmodels/partner_auth_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';

class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Logout',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Logout',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(partnerAuthViewModelProvider.notifier).logout();
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(partnerProfileViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'My Profile', showBack: false),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const LoadingStateWidget(),
          error: (err, _) => HopkidErrorWidget(
            message: err.toString(),
            onRetry: () => ref.invalidate(partnerProfileViewModelProvider),
          ),
          data: (bundle) {
            final p = bundle.partner;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.mintPastel, AppColors.peachPastel],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          InitialsAvatar(name: p.name, radius: 30),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (p.isVerified) ...[
                                      const SizedBox(width: 6),
                                      const Icon(
                                        AppIcons.verified,
                                        size: 18,
                                        color: AppColors.brandPrimary,
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  p.mobile,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                Text(p.email, style: AppTypography.caption),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfacePrimary,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    p.isVerified
                                        ? 'Verified Partner'
                                        : 'Verification Pending',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    const SectionTitle('Account'),
                    MenuGroup(
                      children: [
                        MenuTile(
                          icon: AppIcons.profileLine,
                          title: 'Personal Details',
                          onTap: () => context.push('/profile/edit'),
                        ),
                        MenuTile(
                          icon: AppIcons.document,
                          title: 'Documents & Verification',
                          onTap: () => context.push('/profile/documents'),
                        ),
                        MenuTile(
                          icon: AppIcons.bank,
                          title: 'Bank Account',
                          onTap: () => context.push('/profile/bank'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const SectionTitle('Work & Support'),
                    MenuGroup(
                      children: [
                        MenuTile(
                          icon: AppIcons.calendar,
                          title: 'Attendance',
                          onTap: () => context.push('/profile/attendance'),
                        ),
                        MenuTile(
                          icon: AppIcons.notification,
                          title: 'Notifications',
                          onTap: () => context.push('/notifications'),
                        ),
                        MenuTile(
                          icon: AppIcons.support,
                          title: 'Help & Support',
                          onTap: () => context.push('/profile/support'),
                        ),
                        MenuTile(
                          icon: AppIcons.settings,
                          title: 'Settings',
                          onTap: () => context.push('/profile/settings'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    MenuGroup(
                      children: [
                        MenuTile(
                          icon: AppIcons.logout,
                          title: 'Logout',
                          isDestructive: true,
                          onTap: () => _confirmLogout(context, ref),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
