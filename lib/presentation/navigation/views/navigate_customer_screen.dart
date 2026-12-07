import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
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

class NavigateCustomerScreen extends ConsumerStatefulWidget {
  final String orderId;
  const NavigateCustomerScreen({super.key, required this.orderId});

  @override
  ConsumerState<NavigateCustomerScreen> createState() =>
      _NavigateCustomerScreenState();
}

class _NavigateCustomerScreenState
    extends ConsumerState<NavigateCustomerScreen> {
  DeliveryOrder? _order;
  String _locationStatus = 'Checking location permissions...';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final order =
        await ref.read(deliveryRepositoryProvider).getOrderById(widget.orderId);
    if (mounted) setState(() => _order = order);

    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(
            () => _locationStatus =
                'Location permission denied. Enable GPS for live route.',
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(
          () => _locationStatus =
              'Live GPS: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _locationStatus = 'GPS ready for external navigation');
      }
    }
  }

  Future<void> _openGoogleMaps(DeliveryOrder order) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${order.customerLat},${order.customerLng}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse('https://wa.me/$digits');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    if (order == null) {
      return const Scaffold(
        appBar: HopkidAppBar(title: 'Navigate to Customer'),
        body: LoadingStateWidget(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'Navigate to Customer'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              children: [
                // Route Map Preview Card
                Container(
                  height: 240,
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.mintPastel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.brandPrimary),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfacePrimary,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${order.distanceKm} km • ${order.etaMinutes} mins',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandPrimary,
                              ),
                            ),
                          ),
                          const Icon(
                            AppIcons.route,
                            color: AppColors.brandSecondary,
                            size: 26,
                          ),
                        ],
                      ),
                      const Icon(
                        AppIcons.mapPinFill,
                        size: 54,
                        color: AppColors.brandPrimary,
                      ),
                      Text(
                        _locationStatus,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Customer Card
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
                        order.customerName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.customerAddress,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.customerPhone,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: 'Call',
                              icon: AppIcons.phone,
                              onPressed: () async {
                                final uri = Uri(
                                  scheme: 'tel',
                                  path: order.customerPhone,
                                );
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SecondaryButton(
                              label: 'WhatsApp',
                              icon: AppIcons.whatsapp,
                              onPressed: () =>
                                  _openWhatsApp(order.customerPhone),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                PrimaryButton(
                  label: 'Start Navigation',
                  icon: AppIcons.navigation,
                  onPressed: () => _openGoogleMaps(order),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Reached Customer • Deliver Order',
                  icon: AppIcons.checkCircleFill,
                  onPressed: () => context.push(
                    '/deliver/${Uri.encodeComponent(order.id)}',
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
