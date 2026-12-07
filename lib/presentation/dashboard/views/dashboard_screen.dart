import '../../../core/utils/formatters.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../orders/viewmodels/orders_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _activeStatuses = {
    DeliveryOrderStatus.accepted,
    DeliveryOrderStatus.pickedUp,
    DeliveryOrderStatus.outForDelivery,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardViewModelProvider);
    final vm = ref.read(dashboardViewModelProvider.notifier);
    final active = (ref.watch(ordersViewModelProvider).value ?? [])
        .where((o) => _activeStatuses.contains(o.status))
        .toList();

    return Scaffold(
      body: dashAsync.when(
        loading: () => const SafeArea(child: LoadingStateWidget()),
        error: (err, _) =>
            HopkidErrorWidget(message: err.toString(), onRetry: vm.refresh),
        data: (data) {
          final partner = data.partner;
          final overview = data.overview;
          final incoming = overview.incomingOrder;
          final online = partner.isOnline;

          return PageBody(
            onRefresh: vm.refresh,
            children: [
              Row(
                children: [
                  const IconBadge(icon: AppIcons.crownFill),
                  const SizedBox(width: 10),
                  Text(
                    AppConstants.appName,
                    style: AppTypography.headline.copyWith(
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => context.push('/notifications'),
                    icon: const Icon(AppIcons.notification),
                    color: AppColors.primaryText,
                  ),
                  IconButton(
                    tooltip: 'Profile',
                    onPressed: () => context.go('/profile'),
                    icon: InitialsAvatar(name: partner.name, radius: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Hello, ${partner.name.split(' ').first}!',
                style: AppTypography.title,
              ),
              Text(partner.city, style: AppTypography.caption),
              const SizedBox(height: 16),
              AppCard(
                color: online ? AppColors.mintPastel : AppColors.surfacePrimary,
                borderColor: online ? AppColors.brandPrimary : AppColors.border,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconBadge(
                      icon: AppIcons.truckFill,
                      color: online
                          ? AppColors.brandPrimary
                          : AppColors.secondaryText,
                      background: AppColors.surfaceSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            online ? 'You are Online' : 'You are Offline',
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            online
                                ? 'Ready for deliveries'
                                : 'Go online to receive orders',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: online,
                      activeThumbColor: AppColors.brandPrimary,
                      onChanged: vm.toggleOnline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (incoming != null) ...[
                const SectionTitle('New Order Request'),
                AppCard(
                  borderColor: AppColors.brandPrimary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Pill(label: incoming.id),
                            ),
                          ),
                          Text(
                            'Est. ${money(incoming.estimatedEarnings)}',
                            style: AppTypography.title.copyWith(
                              color: AppColors.brandSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${incoming.pickupName} → ${incoming.customerName}',
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${incoming.distanceKm} km • ${incoming.items.length} items',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: 'View Order',
                        onPressed: () => context.push(
                          '/new-order/${Uri.encodeComponent(incoming.id)}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (active.isNotEmpty) ...[
                const SectionTitle('Active Delivery'),
                for (final order in active) ...[
                  OrderCard(
                    order: order,
                    onTap: () =>
                        context.push('/order/${Uri.encodeComponent(order.id)}'),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
              ],

              const SectionTitle("Today's Overview"),
              AppCard(
                onTap: () => context.go('/earnings'),
                color: AppColors.lemonPastel,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Today's Earnings",
                            style: AppTypography.caption,
                          ),
                          Text(
                            money(overview.todaysEarnings),
                            style: AppTypography.display,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronRight,
                      color: AppColors.secondaryText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: AppIcons.box,
                      label: 'Total Orders',
                      value: '${overview.totalOrdersToday}',
                      background: AppColors.mintPastel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: AppIcons.checkCircleFill,
                      label: 'Delivered',
                      value: '${overview.deliveredOrdersToday}',
                      background: AppColors.peachPastel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const SectionTitle('Quick Actions'),
              Row(
                children: [
                  _quick(
                    AppIcons.ordersLine,
                    'Orders',
                    () => context.go('/orders'),
                  ),
                  _quick(
                    AppIcons.calendar,
                    'Attendance',
                    () => context.push('/profile/attendance'),
                  ),
                  _quick(
                    AppIcons.support,
                    'Support',
                    () => context.push('/profile/support'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const _BonusBanner(),
            ],
          );
        },
      ),
    );
  }

  Widget _quick(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              IconBadge(icon: icon),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BonusBanner extends StatelessWidget {
  const _BonusBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.mintPastel, AppColors.peachPastel],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Pill(
                  label: 'FESTIVE BONUS',
                  background: AppColors.surfacePrimary,
                  foreground: AppColors.brandPrimary,
                ),
                const SizedBox(height: 8),
                Text(
                  'Complete 10 Deliveries Today & Earn ₹250 Extra!',
                  style: AppTypography.button.copyWith(
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/delivery_hero.jpg',
              width: 76,
              height: 76,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
