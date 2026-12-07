import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/services/providers.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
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
    final order =
        await ref.read(deliveryRepositoryProvider).getOrderById(widget.orderId);
    if (!mounted) return;
    setState(() {
      _order = order;
      _secondsLeft =
          order.acceptCountdownSeconds > 0 ? order.acceptCountdownSeconds : 45;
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

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'New Order'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Countdown Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: expired
                        ? AppColors.error.withValues(alpha: 0.1)
                        : AppColors.mintPastel,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: expired ? AppColors.error : AppColors.brandPrimary,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            AppIcons.timer,
                            color: expired
                                ? AppColors.error
                                : AppColors.brandPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            expired
                                ? 'Order offer expired'
                                : 'Accept within $_secondsLeft sec',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: expired
                                  ? AppColors.error
                                  : AppColors.brandSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Est. ${AppConstants.currencySymbol}${order.estimatedEarnings.toInt()}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Locations Card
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
                          Text(
                            order.id,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                          Text(
                            '${order.distanceKm} km away',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      const Text(
                        'PICKUP LOCATION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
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
                      const SizedBox(height: 14),
                      const Text(
                        'DELIVERY LOCATION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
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

                // Product Items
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
                      Text(
                        'Items (${order.items.length})',
                        style: const TextStyle(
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
                                  '${item.name} (${item.size})',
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
                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Reject',
                        borderColor: AppColors.error,
                        textColor: AppColors.error,
                        onPressed: _submitting
                            ? null
                            : () async {
                                setState(() => _submitting = true);
                                await ref
                                    .read(ordersViewModelProvider.notifier)
                                    .rejectOrder(order.id);
                                if (context.mounted) context.pop();
                              },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Accept Order',
                        isLoading: _submitting,
                        onPressed: expired || _submitting
                            ? null
                            : () async {
                                setState(() => _submitting = true);
                                try {
                                  await ref
                                      .read(ordersViewModelProvider.notifier)
                                      .acceptOrder(order.id);
                                  if (context.mounted) {
                                    context.pushReplacement(
                                      '/order/${Uri.encodeComponent(order.id)}',
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _submitting = false);
                                  }
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
