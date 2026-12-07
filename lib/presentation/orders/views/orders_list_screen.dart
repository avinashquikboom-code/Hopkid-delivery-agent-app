import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/orders_viewmodel.dart';

class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen> {
  String _tab = 'All';

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersViewModelProvider);
    final vm = ref.read(ordersViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'My Orders', showBack: false),
      body: SafeArea(
        child: ordersAsync.when(
          loading: () => const LoadingStateWidget(),
          error: (err, _) =>
              HopkidErrorWidget(message: err.toString(), onRetry: vm.refresh),
          data: (orders) {
            final filtered = orders.where((o) {
              switch (_tab) {
                case 'New':
                  return o.status == DeliveryOrderStatus.newOrder;
                case 'Active':
                  return o.status == DeliveryOrderStatus.accepted ||
                      o.status == DeliveryOrderStatus.pickedUp ||
                      o.status == DeliveryOrderStatus.outForDelivery;
                case 'Completed':
                  return o.status == DeliveryOrderStatus.delivered;
                case 'Rejected':
                  return o.status == DeliveryOrderStatus.rejected;
                default:
                  return true;
              }
            }).toList();

            return RefreshIndicator(
              color: AppColors.brandPrimary,
              onRefresh: vm.refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: ResponsiveContainer(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: ['All', 'New', 'Active', 'Completed', 'Rejected']
                              .map(
                                (label) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(label),
                                    selected: _tab == label,
                                    onSelected: (_) =>
                                        setState(() => _tab = label),
                                    selectedColor: AppColors.brandPrimary,
                                    backgroundColor: AppColors.surfacePrimary,
                                    labelStyle: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: _tab == label
                                          ? Colors.white
                                          : AppColors.primaryText,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        const EmptyStateWidget(
                          icon: AppIcons.box,
                          title: 'No orders in this tab',
                          subtitle: 'New and active deliveries will appear here.',
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, idx) {
                            final order = filtered[idx];
                            final isNew =
                                order.status == DeliveryOrderStatus.newOrder;
                            return InkWell(
                              onTap: () => context.push(
                                isNew
                                    ? '/new-order/${Uri.encodeComponent(order.id)}'
                                    : '/order/${Uri.encodeComponent(order.id)}',
                              ),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surfacePrimary,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        order.items.first.imageAsset,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                order.id,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.brandPrimary,
                                                ),
                                              ),
                                              _OrderStatusPill(
                                                status: order.status,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${order.pickupName} → ${order.customerName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${order.distanceKm} km • Earn ${AppConstants.currencySymbol}${order.estimatedEarnings.toInt()}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.secondaryText,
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
                              ),
                            );
                          },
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

class _OrderStatusPill extends StatelessWidget {
  final DeliveryOrderStatus status;
  const _OrderStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      DeliveryOrderStatus.newOrder => (
          'New',
          AppColors.mintPastel,
          AppColors.brandSecondary
        ),
      DeliveryOrderStatus.accepted => (
          'Accepted',
          AppColors.lemonPastel,
          AppColors.primaryText
        ),
      DeliveryOrderStatus.pickedUp => (
          'Picked Up',
          AppColors.mintPastel,
          AppColors.brandPrimary
        ),
      DeliveryOrderStatus.outForDelivery => (
          'Out for Delivery',
          AppColors.peachPastel,
          AppColors.brandBerry
        ),
      DeliveryOrderStatus.delivered => (
          'Delivered',
          AppColors.greenPastel,
          const Color(0xFF15803D)
        ),
      DeliveryOrderStatus.rejected => (
          'Rejected',
          const Color(0xFFFEE2E2),
          AppColors.error
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
