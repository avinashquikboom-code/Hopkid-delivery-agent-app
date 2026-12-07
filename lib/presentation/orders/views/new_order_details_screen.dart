import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/theme/app_typography.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/providers.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/orders_viewmodel.dart';

class NewOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;
  const NewOrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<NewOrderDetailsScreen> createState() =>
      _NewOrderDetailsScreenState();
}

class _NewOrderDetailsScreenState extends ConsumerState<NewOrderDetailsScreen> {
  DeliveryOrder? _order;
  int _secondsLeft = 45;
  Timer? _timer;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final order = await ref
        .read(deliveryRepositoryProvider)
        .getOrderById(widget.orderId);
    if (!mounted) return;
    setState(() {
      _order = order;
      _secondsLeft = order.acceptCountdownSeconds > 0
          ? order.acceptCountdownSeconds
          : 45;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) setState(() => _secondsLeft = 0);
      } else if (mounted) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _reject(String orderId) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Reject this order?',
      message: 'Order $orderId will move to your Rejected list.',
      confirmLabel: 'Reject Order',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _submitting = true);
    try {
      await ref.read(ordersViewModelProvider.notifier).rejectOrder(orderId);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _accept(String orderId) async {
    setState(() => _submitting = true);
    try {
      await ref.read(ordersViewModelProvider.notifier).acceptOrder(orderId);
      if (mounted) {
        context.pushReplacement('/order/${Uri.encodeComponent(orderId)}');
      }
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    if (order == null) {
      return const Scaffold(
        appBar: HopkidAppBar(title: 'New Order'),
        body: LoadingStateWidget(),
      );
    }

    final expired = _secondsLeft == 0;
    final pending = order.status == DeliveryOrderStatus.newOrder;
    final total = order.acceptCountdownSeconds > 0
        ? order.acceptCountdownSeconds
        : 45;
    final accent = expired ? AppColors.error : AppColors.brandPrimary;

    return Scaffold(
      appBar: const HopkidAppBar(title: 'New Order'),
      bottomNavigationBar: BottomActionBar(
        child: pending
            ? Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Reject',
                      borderColor: AppColors.error,
                      textColor: AppColors.error,
                      onPressed: _submitting ? null : () => _reject(order.id),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: 'Accept Order',
                      isLoading: _submitting,
                      onPressed: expired ? null : () => _accept(order.id),
                    ),
                  ),
                ],
              )
            : PrimaryButton(
                label: 'View Order',
                onPressed: () => context.pushReplacement(
                  '/order/${Uri.encodeComponent(order.id)}',
                ),
              ),
      ),
      body: PageBody(
        children: [
          if (pending) ...[
            AppCard(
              color: expired
                  ? AppColors.error.withValues(alpha: 0.1)
                  : AppColors.mintPastel,
              borderColor: accent,
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 56,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.square(
                          dimension: 56,
                          child: CircularProgressIndicator(
                            value: (_secondsLeft / total).clamp(0.0, 1.0),
                            strokeWidth: 5,
                            color: accent,
                            backgroundColor: AppColors.surfacePrimary,
                          ),
                        ),
                        Text('$_secondsLeft', style: AppTypography.title),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      expired
                          ? 'Order offer expired'
                          : 'Accept within $_secondsLeft sec',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    money(order.estimatedEarnings),
                    style: AppTypography.headline,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          RouteCard(
            order: order,
            header: Row(
              children: [
                Expanded(
                  child: Text(
                    order.id,
                    style: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ),
                if (pending)
                  Pill(label: '${order.distanceKm} km away')
                else
                  OrderStatusPill(status: order.status),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OrderItemsCard(items: order.items),
        ],
      ),
    );
  }
}
