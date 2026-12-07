import '../../core/utils/formatters.dart';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/delivery_entities.dart';
import '../constants/app_colors.dart';
import '../constants/app_icons.dart';
import '../theme/app_typography.dart';

/// White rounded surface used by every screen.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.surfacePrimary,
    this.borderColor = AppColors.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: AppTypography.title.copyWith(fontSize: 16)),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;

  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.brandPrimary,
    this.background = AppColors.mintPastel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class Pill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const Pill({
    super.key,
    required this.label,
    this.background = AppColors.mintPastel,
    this.foreground = AppColors.brandSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: foreground,
        ),
      ),
    );
  }
}

class OrderStatusPill extends StatelessWidget {
  final DeliveryOrderStatus status;
  const OrderStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      DeliveryOrderStatus.newOrder => (
        'New',
        AppColors.mintPastel,
        AppColors.brandSecondary,
      ),
      DeliveryOrderStatus.accepted => (
        'Accepted',
        AppColors.lemonPastel,
        AppColors.primaryText,
      ),
      DeliveryOrderStatus.pickedUp => (
        'Picked Up',
        AppColors.mintPastel,
        AppColors.brandPrimary,
      ),
      DeliveryOrderStatus.outForDelivery => (
        'Out for Delivery',
        AppColors.peachPastel,
        AppColors.brandBerry,
      ),
      DeliveryOrderStatus.delivered => (
        'Delivered',
        AppColors.greenPastel,
        const Color(0xFF15803D),
      ),
      DeliveryOrderStatus.rejected => (
        'Rejected',
        const Color(0xFFFEE2E2),
        AppColors.error,
      ),
    };
    return Pill(label: label, background: bg, foreground: fg);
  }
}

class InitialsAvatar extends StatelessWidget {
  final String name;
  final double radius;
  const InitialsAvatar({super.key, required this.name, this.radius = 23});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.brandPrimary,
      child: Text(
        name
            .split(' ')
            .where((e) => e.isNotEmpty)
            .map((e) => e[0])
            .take(2)
            .join(),
        style: AppTypography.title.copyWith(
          color: Colors.white,
          fontSize: radius * 0.65,
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.error, size: 18, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTypography.label.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pickup → drop timeline, with optional call buttons.
class RouteCard extends StatelessWidget {
  final DeliveryOrder order;
  final VoidCallback? onCallPickup;
  final VoidCallback? onCallCustomer;
  final Widget? header;

  const RouteCard({
    super.key,
    required this.order,
    this.onCallPickup,
    this.onCallCustomer,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          if (header != null) ...[header!, const Divider(height: 24)],
          _stop(
            AppIcons.box,
            'PICKUP',
            order.pickupName,
            order.pickupAddress,
            onCallPickup,
            'Call pickup',
          ),
          const SizedBox(height: 16),
          _stop(
            AppIcons.mapPinFill,
            'DELIVERY',
            order.customerName,
            order.customerAddress,
            onCallCustomer,
            'Call customer',
          ),
        ],
      ),
    );
  }

  Widget _stop(
    IconData icon,
    String tag,
    String name,
    String address,
    VoidCallback? onCall,
    String tooltip,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tag,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                name,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(address, style: AppTypography.caption),
            ],
          ),
        ),
        if (onCall != null)
          IconButton(
            tooltip: tooltip,
            onPressed: onCall,
            icon: const Icon(
              AppIcons.phone,
              size: 20,
              color: AppColors.brandPrimary,
            ),
          ),
      ],
    );
  }
}

class OrderItemsCard extends StatelessWidget {
  final List<OrderProductItem> items;
  const OrderItemsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Items (${items.length})'),
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    item.imageAsset,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('Size ${item.size}', style: AppTypography.caption),
                    ],
                  ),
                ),
                Pill(label: 'x${item.quantity}'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.brandPrimary;
    return ListTile(
      onTap: onTap,
      minTileHeight: 60,
      leading: IconBadge(
        icon: icon,
        color: color,
        background: isDestructive
            ? AppColors.error.withValues(alpha: 0.1)
            : AppColors.mintPastel,
      ),
      title: Text(
        title,
        style: AppTypography.body.copyWith(
          fontWeight: FontWeight.w700,
          color: isDestructive ? AppColors.error : AppColors.primaryText,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: AppTypography.caption),
      trailing: const Icon(
        AppIcons.chevronRight,
        color: AppColors.secondaryText,
      ),
    );
  }
}

/// A stack of [MenuTile]s, each in its own card.
class MenuGroup extends StatelessWidget {
  final List<Widget> children;
  const MenuGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (final child in children)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: child,
          ),
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color background;

  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.background = AppColors.surfacePrimary,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: background,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.brandSecondary),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppTypography.metric),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  const KeyValueRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption.copyWith(fontSize: 13.5)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class OrderCard extends StatelessWidget {
  final DeliveryOrder order;
  final VoidCallback onTap;
  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
              OrderStatusPill(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  order.items.first.imageAsset,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'From ${order.pickupName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                    Text(
                      '${order.distanceKm} km • Earn ${money(order.estimatedEarnings)}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const Icon(AppIcons.chevronRight, color: AppColors.secondaryText),
            ],
          ),
        ],
      ),
    );
  }
}
