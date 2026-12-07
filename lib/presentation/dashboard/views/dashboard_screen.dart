import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardViewModelProvider);
    final vm = ref.read(dashboardViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const LoadingStateWidget(),
          error: (err, _) => HopkidErrorWidget(
            message: err.toString(),
            onRetry: vm.refresh,
          ),
          data: (data) {
            final partner = data.partner;
            final overview = data.overview;
            final incoming = overview.incomingOrder;

            return RefreshIndicator(
              color: AppColors.brandPrimary,
              onRefresh: vm.refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Profile + Greeting + Notification + Online Toggle
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 23,
                            backgroundColor: AppColors.brandPrimary,
                            child: Text(
                              partner.name
                                  .split(' ')
                                  .map((e) => e.isNotEmpty ? e[0] : '')
                                  .take(2)
                                  .join(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${partner.name.split(' ').first}!',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Text(
                                  partner.isOnline
                                      ? 'Online • Ready for deliveries'
                                      : 'Offline • Go online to receive orders',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: partner.isOnline
                                        ? AppColors.brandPrimary
                                        : AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.push('/notifications'),
                            icon: const Icon(AppIcons.notification),
                            color: AppColors.primaryText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Online / Offline Switch Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: partner.isOnline
                              ? AppColors.mintPastel
                              : AppColors.surfacePrimary,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: partner.isOnline
                                ? AppColors.brandPrimary
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  AppIcons.truckFill,
                                  color: partner.isOnline
                                      ? AppColors.brandPrimary
                                      : AppColors.secondaryText,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  partner.isOnline
                                      ? 'You are Online'
                                      : 'You are Offline',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            Switch(
                              value: partner.isOnline,
                              activeThumbColor: AppColors.brandPrimary,
                              onChanged: vm.toggleOnline,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      const Text(
                        "Today's Overview",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          _OverviewCard(
                            label: 'Total Orders',
                            value: '${overview.totalOrdersToday}',
                            bg: AppColors.mintPastel,
                            icon: AppIcons.box,
                          ),
                          const SizedBox(width: 10),
                          _OverviewCard(
                            label: "Today's Earnings",
                            value:
                                '${AppConstants.currencySymbol}${overview.todaysEarnings.toInt()}',
                            bg: AppColors.lemonPastel,
                            icon: AppIcons.rupee,
                          ),
                          const SizedBox(width: 10),
                          _OverviewCard(
                            label: 'Delivered',
                            value: '${overview.deliveredOrdersToday}',
                            bg: AppColors.peachPastel,
                            icon: AppIcons.checkCircleFill,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Promotional Bonus Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandAccent,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: const Text(
                                      'FESTIVE BONUS',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Complete 10 Deliveries Today & Earn ₹250 Extra!',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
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
                      ),
                      const SizedBox(height: 18),

                      // Incoming New Order Alert Card
                      if (incoming != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfacePrimary,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.brandPrimary,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.mintPastel,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'New Order ${incoming.id}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.brandPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Est. ${AppConstants.currencySymbol}${incoming.estimatedEarnings.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${incoming.pickupName} → ${incoming.customerName}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${incoming.distanceKm} km • ${incoming.items.length} items',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.secondaryText,
                                ),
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

class _OverviewCard extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final IconData icon;

  const _OverviewCard({
    required this.label,
    required this.value,
    required this.bg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.brandSecondary),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
