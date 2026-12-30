import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/services/providers.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/ui_kit.dart';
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
  String? _error;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final order = await ref
          .read(deliveryRepositoryProvider)
          .getOrderById(widget.orderId);
      if (mounted) setState(() => _order = order);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _pickUp(String orderId) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Confirm pickup',
      message: 'Have you collected all items for order $orderId?',
      confirmLabel: 'Yes, Picked Up',
    );
    if (!confirmed || !mounted) return;
    setState(() => _updating = true);
    try {
      final updated = await ref
          .read(ordersViewModelProvider.notifier)
          .markPickedUp(orderId);
      if (!mounted) return;
      setState(() => _order = updated);
      showMessage(context, 'Order marked as picked up');
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    if (_error != null) {
      return Scaffold(
        appBar: const HopkidAppBar(title: 'Order Details'),
        body: HopkidErrorWidget(message: _error!, onRetry: _load),
      );
    }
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

    final Widget? action = switch (order.status) {
      DeliveryOrderStatus.accepted => PrimaryButton(
        label: 'Mark as Picked Up',
        isLoading: _updating,
        onPressed: () => _pickUp(order.id),
      ),
      DeliveryOrderStatus.pickedUp ||
      DeliveryOrderStatus.outForDelivery => PrimaryButton(
        label: 'Navigate to Customer',
        icon: AppIcons.navigation,
        onPressed: () =>
            context.push('/navigate/${Uri.encodeComponent(order.id)}'),
      ),
      _ => null,
    };

    return Scaffold(
      appBar: HopkidAppBar(title: 'Order ${order.id}'),
      bottomNavigationBar: action == null
          ? null
          : BottomActionBar(child: action),
      body: PageBody(
        children: [
          // Rejected orders have no progress to show
          if (order.status == DeliveryOrderStatus.rejected)
            const ErrorBanner('This order was rejected.')
          else ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(child: SectionTitle('Order Progress')),
                      OrderStatusPill(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _ProgressSteps(steps: steps, current: stepIdx),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          RouteCard(
            order: order,
            onCallPickup: () => _call(order.pickupPhone),
            onCallCustomer: () => _call(order.customerPhone),
          ),
          const SizedBox(height: 14),
          OrderItemsCard(items: order.items),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                KeyValueRow('Distance', '${order.distanceKm} km'),
                const SizedBox(height: 8),
                KeyValueRow(
                  'Estimated earning',
                  money(order.estimatedEarnings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSteps extends StatelessWidget {
  final List<String> steps;
  final int current;
  const _ProgressSteps({required this.steps, required this.current});

  @override
  Widget build(BuildContext context) {
    final allDone = current == steps.length - 1;
    Widget line(bool on) => Expanded(
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          color: on ? AppColors.brandPrimary : AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (i == 0) const Spacer() else line(i <= current),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: i <= current
                          ? AppColors.brandPrimary
                          : AppColors.border,
                      child: i < current || allDone
                          ? const Icon(
                              AppIcons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '${i + 1}',
                              style: AppTypography.label.copyWith(
                                fontWeight: FontWeight.w800,
                                color: i == current
                                    ? Colors.white
                                    : AppColors.secondaryText,
                              ),
                            ),
                    ),
                    if (i == steps.length - 1)
                      const Spacer()
                    else
                      line(i < current),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    steps[i],
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      fontWeight: i == current
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: i <= current
                          ? AppColors.brandSecondary
                          : AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
