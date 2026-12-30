import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../orders/viewmodels/orders_viewmodel.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardViewModelProvider);
    final orders = ref.watch(ordersViewModelProvider).value ?? const [];
    final vm = ref.read(dashboardViewModelProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: dashAsync.when(
          loading: () => const SafeArea(child: LoadingStateWidget()),
          error: (err, _) => SafeArea(
            child: HopkidErrorWidget(
              message: err.toString(),
              onRetry: () {
                vm.refresh();
                ref.read(ordersViewModelProvider.notifier).refresh();
              },
            ),
          ),
          data: (data) {
            final partner = data.partner;
            final overview = data.overview;
            final incoming = overview.incomingOrder;
            final online = partner.isOnline;
            final firstName = partner.name.split(' ').first;

            final deliveredCount = orders.isNotEmpty
                ? orders
                      .where((o) => o.status == DeliveryOrderStatus.delivered)
                      .length
                : overview.deliveredOrdersToday;
            final cancelledCount = orders
                .where((o) => o.status == DeliveryOrderStatus.rejected)
                .length;
            final pendingCount = orders
                .where(
                  (o) =>
                      o.status == DeliveryOrderStatus.newOrder ||
                      o.status == DeliveryOrderStatus.accepted ||
                      o.status == DeliveryOrderStatus.pickedUp ||
                      o.status == DeliveryOrderStatus.outForDelivery,
                )
                .length;
            final totalAssigned = orders.isNotEmpty
                ? orders.length
                : overview.totalOrdersToday;

            final completionRatio = totalAssigned > 0
                ? (deliveredCount / totalAssigned).clamp(0.0, 1.0)
                : 0.0;
            final recentOrders = orders.take(4).toList();

            return SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: () async {
                  await Future.wait([
                    vm.refresh(),
                    ref.read(ordersViewModelProvider.notifier).refresh(),
                  ]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 12, bottom: 28),
                  child: ResponsiveContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Clean Light Header ---
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hello, $firstName',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.display.copyWith(
                                      fontSize: 22,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        AppIcons.mapPinFill,
                                        size: 13,
                                        color: AppColors.brandPrimary,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          partner.city,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _CircleIconBtn(
                              icon: AppIcons.notification,
                              tooltip: 'Notifications',
                              onTap: () => context.push('/notifications'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- Availability Toggle ---
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderColor: online
                              ? AppColors.brandPrimary.withValues(alpha: 0.4)
                              : AppColors.border,
                          child: Row(
                            children: [
                              IconBadge(
                                icon: AppIcons.truckFill,
                                color: online
                                    ? AppColors.brandPrimary
                                    : AppColors.secondaryText,
                                background: online
                                    ? AppColors.mintPastel
                                    : AppColors.surfaceSecondary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: online
                                                ? AppColors.success
                                                : AppColors.secondaryText
                                                      .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            online
                                                ? 'Online & Available'
                                                : 'Currently Offline',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.body.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      online
                                          ? 'Receiving new delivery assignments'
                                          : 'Toggle on to accept deliveries',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: online,
                                activeThumbColor: AppColors.brandPrimary,
                                activeTrackColor: AppColors.mintPastel,
                                onChanged: vm.toggleOnline,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // --- Today's Delivery Summary Grid ---
                        const SectionTitle("Today's Summary"),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 660 ? 4 : 2;
                            const spacing = 10.0;
                            final tileWidth =
                                (constraints.maxWidth - spacing * (cols - 1)) /
                                cols;

                            final stats = [
                              (
                                'Assigned',
                                '$totalAssigned',
                                AppIcons.ordersFill,
                                AppColors.brandSecondary,
                                AppColors.mintPastel,
                              ),
                              (
                                'Completed',
                                '$deliveredCount',
                                AppIcons.checkCircleFill,
                                const Color(0xFF15803D),
                                AppColors.greenPastel,
                              ),
                              (
                                'Pending',
                                '$pendingCount',
                                AppIcons.timer,
                                const Color(0xFFB45309),
                                AppColors.lemonPastel,
                              ),
                              (
                                'Cancelled',
                                '$cancelledCount',
                                AppIcons.error,
                                AppColors.error,
                                const Color(0xFFFEE2E2),
                              ),
                            ];

                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: [
                                for (final (label, val, icon, fg, bg) in stats)
                                  SizedBox(
                                    width: tileWidth,
                                    child: _SummaryStatCard(
                                      label: label,
                                      value: val,
                                      icon: icon,
                                      iconColor: fg,
                                      iconBg: bg,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        // --- Earnings & Performance Card ---
                        AppCard(
                          onTap: () => context.go('/earnings'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const IconBadge(
                                    icon: AppIcons.earningsFill,
                                    color: AppColors.brandPrimary,
                                    background: AppColors.mintPastel,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Today's Earnings",
                                          style: AppTypography.caption,
                                        ),
                                        Text(
                                          money(overview.todaysEarnings),
                                          style: AppTypography.display.copyWith(
                                            fontSize: 24,
                                            color: AppColors.primaryText,
                                          ),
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
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Delivery completion',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${(completionRatio * 100).round()}%',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: completionRatio,
                                  minHeight: 7,
                                  backgroundColor: AppColors.surfaceSecondary,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.brandPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // --- Quick Actions ---
                        const SectionTitle('Quick Actions'),
                        Row(
                          children: [
                            _QuickAction(
                              icon: AppIcons.ordersLine,
                              label: 'Orders',
                              onTap: () => context.go('/orders'),
                            ),
                            const SizedBox(width: 10),
                            _QuickAction(
                              icon: AppIcons.earningsLine,
                              label: 'Earnings',
                              onTap: () => context.go('/earnings'),
                            ),
                            const SizedBox(width: 10),
                            _QuickAction(
                              icon: AppIcons.calendar,
                              label: 'Attendance',
                              onTap: () => context.push('/profile/attendance'),
                            ),
                            const SizedBox(width: 10),
                            _QuickAction(
                              icon: AppIcons.support,
                              label: 'Support',
                              onTap: () => context.push('/profile/support'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // --- Incoming Request ---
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
                                      money(incoming.estimatedEarnings),
                                      style: AppTypography.title.copyWith(
                                        color: AppColors.brandSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${incoming.pickupName} → ${incoming.customerName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${incoming.distanceKm} km • ${incoming.items.length} items',
                                  style: AppTypography.caption,
                                ),
                                const SizedBox(height: 12),
                                PrimaryButton(
                                  label: 'Review Order',
                                  onPressed: () => context.push(
                                    '/new-order/${Uri.encodeComponent(incoming.id)}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // --- Recent Assigned Orders ---
                        Row(
                          children: [
                            const Expanded(
                              child: SectionTitle('Recent Orders'),
                            ),
                            if (orders.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  onTap: () => context.go('/orders'),
                                  child: Text(
                                    'See all',
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.brandSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (recentOrders.isEmpty)
                          const AppCard(
                            padding: EdgeInsets.symmetric(
                              vertical: 28,
                              horizontal: 16,
                            ),
                            child: EmptyStateWidget(
                              icon: AppIcons.box,
                              title: 'No orders assigned yet',
                              subtitle:
                                  'Stay online and new delivery orders will appear here.',
                            ),
                          )
                        else
                          for (final order in recentOrders) ...[
                            OrderCard(
                              order: order,
                              onTap: () => context.push(
                                '/${order.status == DeliveryOrderStatus.newOrder ? 'new-order' : 'order'}/${Uri.encodeComponent(order.id)}',
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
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

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfacePrimary,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: AppColors.primaryText),
          ),
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const _SummaryStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: AppTypography.metric),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            IconBadge(icon: icon),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryText,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
