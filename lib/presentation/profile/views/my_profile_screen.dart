import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../auth/viewmodels/partner_auth_viewmodel.dart';
import '../../orders/viewmodels/orders_viewmodel.dart';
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

  void _showInfoSheet(BuildContext context, String title, String content) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfacePrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.title),
              const SizedBox(height: 10),
              Text(content, style: AppTypography.body),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(partnerProfileViewModelProvider);
    final orders = ref.watch(ordersViewModelProvider).value ?? const [];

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
            final deliveredCount = orders
                .where((o) => o.status == DeliveryOrderStatus.delivered)
                .length;
            final verifiedDocs = bundle.documents
                .where((d) => d.status.toLowerCase() == 'verified')
                .length;

            return RefreshIndicator(
              color: AppColors.brandPrimary,
              onRefresh: () async {
                ref.invalidate(partnerProfileViewModelProvider);
                await ref.read(partnerProfileViewModelProvider.future);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Clean Identity Card ---
                      AppCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                InitialsAvatar(name: p.name, radius: 28),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              p.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.title
                                                  .copyWith(fontSize: 18),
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
                                      const SizedBox(height: 2),
                                      Text(
                                        'Agent ID: ${p.id}',
                                        style: AppTypography.caption.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brandSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Pill(
                                        label: p.isVerified
                                            ? 'Active & Verified'
                                            : 'Verification Pending',
                                        background: p.isVerified
                                            ? AppColors.greenPastel
                                            : AppColors.lemonPastel,
                                        foreground: p.isVerified
                                            ? const Color(0xFF15803D)
                                            : const Color(0xFFB45309),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            _InfoRow(AppIcons.phone, 'Mobile', p.mobile),
                            const SizedBox(height: 8),
                            _InfoRow(AppIcons.info, 'Email', p.email),
                            const SizedBox(height: 8),
                            _InfoRow(AppIcons.mapPin, 'Branch / Hub', p.city),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // --- Delivery Statistics ---
                      Row(
                        children: [
                          Expanded(
                            child: StatTile(
                              icon: AppIcons.box,
                              label: 'Assigned',
                              value: '${orders.length}',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatTile(
                              icon: AppIcons.checkCircleFill,
                              label: 'Delivered',
                              value: '$deliveredCount',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatTile(
                              icon: AppIcons.document,
                              label: 'Docs Verified',
                              value: '$verifiedDocs/${bundle.documents.length}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const SectionTitle('Account'),
                      MenuGroup(
                        children: [
                          MenuTile(
                            icon: AppIcons.profileLine,
                            title: 'Personal Details',
                            subtitle: p.vehicleNumber.isNotEmpty
                                ? 'Vehicle: ${p.vehicleNumber}'
                                : 'Name, email, city & vehicle info',
                            onTap: () => context.push('/profile/edit'),
                          ),
                          MenuTile(
                            icon: AppIcons.document,
                            title: 'Documents & Verification',
                            subtitle:
                                '$verifiedDocs of ${bundle.documents.length} verified',
                            onTap: () => context.push('/profile/documents'),
                          ),
                          MenuTile(
                            icon: AppIcons.bank,
                            title: 'Bank Account',
                            subtitle: bundle.bankAccount.bankName.isNotEmpty
                                ? bundle.bankAccount.bankName
                                : 'Add payout bank account',
                            onTap: () => context.push('/profile/bank'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const SectionTitle('Work & Preferences'),
                      MenuGroup(
                        children: [
                          MenuTile(
                            icon: AppIcons.calendar,
                            title: 'Attendance',
                            subtitle: 'Daily check-in & check-out log',
                            onTap: () => context.push('/profile/attendance'),
                          ),
                          MenuTile(
                            icon: AppIcons.notification,
                            title: 'Notifications',
                            subtitle: 'Order alerts & delivery updates',
                            onTap: () => context.push('/notifications'),
                          ),
                          MenuTile(
                            icon: AppIcons.settings,
                            title: 'Settings',
                            subtitle: 'Preferences & password options',
                            onTap: () => context.push('/profile/settings'),
                          ),
                          MenuTile(
                            icon: AppIcons.support,
                            title: 'Help & Support',
                            subtitle: 'Contact Hopkid dispatch team',
                            onTap: () => context.push('/profile/support'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const SectionTitle('Legal'),
                      MenuGroup(
                        children: [
                          MenuTile(
                            icon: AppIcons.document,
                            title: 'Privacy Policy',
                            onTap: () => _showInfoSheet(
                              context,
                              'Privacy Policy',
                              'Hopkid collects location, contact, and delivery proof details solely to assign orders, enable tracking, and process partner payouts securely.',
                            ),
                          ),
                          MenuTile(
                            icon: AppIcons.info,
                            title: 'Terms & Conditions',
                            onTap: () => _showInfoSheet(
                              context,
                              'Terms & Conditions',
                              'Delivery partners must verify customer OTP before marking orders delivered and maintain accurate vehicle and KYC records.',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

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
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.secondaryText),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
