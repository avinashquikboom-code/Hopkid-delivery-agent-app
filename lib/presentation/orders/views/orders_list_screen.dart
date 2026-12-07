import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/orders_viewmodel.dart';

class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen> {
  static const _tabs = ['All', 'New', 'Active', 'Completed', 'Rejected'];
  String _tab = 'All';

  bool _matches(String tab, DeliveryOrderStatus status) => switch (tab) {
    'New' => status == DeliveryOrderStatus.newOrder,
    'Active' =>
      status == DeliveryOrderStatus.accepted ||
          status == DeliveryOrderStatus.pickedUp ||
          status == DeliveryOrderStatus.outForDelivery,
    'Completed' => status == DeliveryOrderStatus.delivered,
    'Rejected' => status == DeliveryOrderStatus.rejected,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersViewModelProvider);
    final vm = ref.read(ordersViewModelProvider.notifier);

    return Scaffold(
      appBar: const HopkidAppBar(title: 'My Orders', showBack: false),
      body: ordersAsync.when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) =>
            HopkidErrorWidget(message: err.toString(), onRetry: vm.refresh),
        data: (orders) {
          final filtered = orders
              .where((o) => _matches(_tab, o.status))
              .toList();
          return PageBody(
            onRefresh: vm.refresh,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final tab in _tabs)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            '$tab (${orders.where((o) => _matches(tab, o.status)).length})',
                          ),
                          selected: _tab == tab,
                          onSelected: (_) => setState(() => _tab = tab),
                          showCheckmark: false,
                          selectedColor: AppColors.brandPrimary,
                          backgroundColor: AppColors.surfacePrimary,
                          shape: const StadiumBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _tab == tab
                                ? Colors.white
                                : AppColors.primaryText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const EmptyStateWidget(
                  icon: AppIcons.box,
                  title: 'No orders in this tab',
                  subtitle: 'New and active deliveries will appear here.',
                )
              else
                for (final order in filtered) ...[
                  OrderCard(
                    order: order,
                    onTap: () => context.push(
                      '/${order.status == DeliveryOrderStatus.newOrder ? 'new-order' : 'order'}/${Uri.encodeComponent(order.id)}',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}
