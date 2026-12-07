import '../../../core/widgets/ui_kit.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/theme/app_typography.dart';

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
    final order = await ref
        .read(deliveryRepositoryProvider)
        .getOrderById(widget.orderId);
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

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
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
      appBar: const HopkidAppBar(title: 'Navigate to Customer'),
      bottomNavigationBar: BottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: 'Start Navigation',
              icon: AppIcons.navigation,
              onPressed: () => _openGoogleMaps(order),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Reached Customer • Deliver',
              icon: AppIcons.checkCircleFill,
              onPressed: () =>
                  context.push('/deliver/${Uri.encodeComponent(order.id)}'),
            ),
          ],
        ),
      ),
      body: PageBody(
        children: [
          AppCard(
            color: AppColors.mintPastel,
            borderColor: AppColors.brandPrimary,
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Icon(
                  AppIcons.mapPinFill,
                  size: 56,
                  color: AppColors.brandPrimary,
                ),
                const SizedBox(height: 12),
                Text(
                  _locationStatus,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        icon: AppIcons.route,
                        label: 'Distance',
                        value: '${order.distanceKm} km',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        icon: AppIcons.timer,
                        label: 'ETA',
                        value: '${order.etaMinutes} mins',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.customerName, style: AppTypography.title),
                const SizedBox(height: 4),
                Text(order.customerAddress, style: AppTypography.caption),
                Text(
                  order.customerPhone,
                  style: AppTypography.label.copyWith(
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
                        onPressed: () => _call(order.customerPhone),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SecondaryButton(
                        label: 'WhatsApp',
                        icon: AppIcons.whatsapp,
                        onPressed: () => _openWhatsApp(order.customerPhone),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
