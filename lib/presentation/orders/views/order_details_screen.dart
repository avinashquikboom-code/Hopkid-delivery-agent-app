import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/services/providers.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/orders_viewmodel.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  DeliveryOrder? _order;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final order =
        await ref.read(deliveryRepositoryProvider).getOrderById(widget.orderId);
    if (mounted) setState(() => _order = order);
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    if (order == null) {
      return const Scaffold(
        appBar: HopkidAppBar(title: 'Order Details'),
        body: LoadingStateWidget(),
      );
    }

    final stepIdx = switch (order.status) {
      DeliveryOrderStatus.accepted => 0,
      DeliveryOrderStatus.pickedUp => 1,
      DeliveryOrderStatus.outForDelivery => 2,
      DeliveryOrderStatus.delivered => 3,
      _ => 0,
    };

    const steps = ['Assigned', 'Pickup', 'Delivery', 'Completed'];

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: HopkidAppBar(title: 'Order ${order.id}'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 4-step Progress Tracker
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Progress',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: List.generate(steps.length, (i) {
                          final done = i <= stepIdx;
                          return Expanded(
                            child: Column(
                              children: [
                                Container(
                                  height: 28,
                                  width: 28,
                                  decoration: BoxDecoration(
                                    color: done
                                        ? AppColors.brandPrimary
                                        : AppColors.border,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    done ? AppIcons.check : AppIcons.circleLine,
                                    size: 16,
                                    color: done
                                        ? Colors.white
                                        : AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  steps[i],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: done
                                        ? AppColors.brandPrimary
                                        : AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Pickup & Customer Address Cards
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pickup Address',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandSecondary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _call(order.pickupPhone),
                            icon: const Icon(
                              AppIcons.phone,
                              color: AppColors.brandPrimary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        order.pickupName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        order.pickupAddress,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Customer Address',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandSecondary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _call(order.customerPhone),
                            icon: const Icon(
                              AppIcons.phone,
                              color: AppColors.brandPrimary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        order.customerName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        order.customerAddress,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Product List
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Items to Deliver',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...order.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  item.imageAsset,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${item.name} • Size ${item.size}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'x${item.quantity}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (order.status == DeliveryOrderStatus.accepted)
                  PrimaryButton(
                    label: 'Mark as Picked Up',
                    isLoading: _updating,
                    onPressed: () async {
                      setState(() => _updating = true);
                      final updated = await ref
                          .read(ordersViewModelProvider.notifier)
                          .markPickedUp(order.id);
                      if (mounted) {
                        setState(() {
                          _order = updated;
                          _updating = false;
                        });
                      }
                    },
                  )
                else if (order.status == DeliveryOrderStatus.pickedUp ||
                    order.status == DeliveryOrderStatus.outForDelivery)
                  PrimaryButton(
                    label: 'Navigate to Customer',
                    icon: AppIcons.navigation,
                    onPressed: () => context.push(
                      '/navigate/${Uri.encodeComponent(order.id)}',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
