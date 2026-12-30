import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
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
  static const _tabs = [
    'All',
    'Assigned',
    'Accepted',
    'Picked Up',
    'In Transit',
    'Delivered',
    'Cancelled',
  ];

  String _tab = 'All';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesTab(String tab, DeliveryOrderStatus status) => switch (tab) {
    'Assigned' => status == DeliveryOrderStatus.newOrder,
    'Accepted' => status == DeliveryOrderStatus.accepted,
    'Picked Up' => status == DeliveryOrderStatus.pickedUp,
    'In Transit' => status == DeliveryOrderStatus.outForDelivery,
    'Delivered' => status == DeliveryOrderStatus.delivered,
    'Cancelled' => status == DeliveryOrderStatus.rejected,
    _ => true,
  };

  bool _matchesSearch(DeliveryOrder o) {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return true;
    return o.id.toLowerCase().contains(q) ||
        o.customerName.toLowerCase().contains(q) ||
        o.customerPhone.toLowerCase().contains(q) ||
        o.customerAddress.toLowerCase().contains(q) ||
        o.pickupName.toLowerCase().contains(q);
  }

  Future<void> _callCustomer(String phone) async {
    if (phone.trim().isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersViewModelProvider);
    final vm = ref.read(ordersViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'My Orders', showBack: false),
      body: ordersAsync.when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) =>
            HopkidErrorWidget(message: err.toString(), onRetry: vm.refresh),
        data: (orders) {
          final filtered = orders
              .where((o) => _matchesTab(_tab, o.status) && _matchesSearch(o))
              .toList();

          return PageBody(
            onRefresh: vm.refresh,
            children: [
              // --- Search Bar ---
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfacePrimary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search order ID, customer, address...',
                    hintStyle: AppTypography.caption.copyWith(fontSize: 13.5),
                    prefixIcon: const Icon(
                      AppIcons.ordersLine,
                      size: 18,
                      color: AppColors.secondaryText,
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(AppIcons.close, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // --- Status Filter Tabs ---
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final tab in _tabs) ...[
                      _StatusTab(
                        label: tab,
                        count: orders
                            .where((o) => _matchesTab(tab, o.status))
                            .length,
                        selected: _tab == tab,
                        onTap: () => setState(() => _tab = tab),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // --- Orders List / Responsive Grid ---
              if (filtered.isEmpty)
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 32,
                    horizontal: 16,
                  ),
                  child: EmptyStateWidget(
                    icon: AppIcons.box,
                    title: _search.isNotEmpty
                        ? 'No matching orders'
                        : 'No orders in "$_tab"',
                    subtitle: _search.isNotEmpty
                        ? 'Try a different order ID, customer name, or clear filters.'
                        : 'Orders in this category will appear here automatically.',
                    actionLabel: (_search.isNotEmpty || _tab != 'All')
                        ? 'Show All Orders'
                        : null,
                    onAction: (_search.isNotEmpty || _tab != 'All')
                        ? () {
                            _searchCtrl.clear();
                            setState(() {
                              _search = '';
                              _tab = 'All';
                            });
                          }
                        : null,
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 700) {
                      final w = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final order in filtered)
                            SizedBox(
                              width: w,
                              child: _RichOrderCard(
                                order: order,
                                onCall: () => _callCustomer(order.customerPhone),
                                onTap: () => _openOrder(context, order),
                              ),
                            ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (final order in filtered) ...[
                          _RichOrderCard(
                            order: order,
                            onCall: () => _callCustomer(order.customerPhone),
                            onTap: () => _openOrder(context, order),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  void _openOrder(BuildContext context, DeliveryOrder order) {
    final route = order.status == DeliveryOrderStatus.newOrder
        ? '/new-order/${Uri.encodeComponent(order.id)}'
        : '/order/${Uri.encodeComponent(order.id)}';
    context.push(route);
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _StatusTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandPrimary : AppColors.surfacePrimary,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.brandPrimary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.primaryText,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : AppColors.mintPastel,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.brandSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RichOrderCard extends StatelessWidget {
  final DeliveryOrder order;
  final VoidCallback onTap;
  final VoidCallback onCall;

  const _RichOrderCard({
    required this.order,
    required this.onTap,
    required this.onCall,
  });

  String _shortDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final d = dt.toLocal();
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final date = _shortDate(order.createdAt);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: AppColors.brandSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              OrderStatusPill(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (order.customerPhone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(order.customerPhone, style: AppTypography.caption),
                    ],
                  ],
                ),
              ),
              if (order.customerPhone.isNotEmpty)
                IconButton(
                  tooltip: 'Call customer',
                  onPressed: onCall,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.mintPastel,
                  ),
                  icon: const Icon(
                    AppIcons.phone,
                    size: 16,
                    color: AppColors.brandSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  AppIcons.mapPin,
                  size: 14,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  order.customerAddress,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Icon(AppIcons.box, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: 4),
              Text(
                '${order.items.length} item${order.items.length == 1 ? '' : 's'}',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (date.isNotEmpty) ...[
                const SizedBox(width: 10),
                const Icon(
                  AppIcons.calendar,
                  size: 13,
                  color: AppColors.secondaryText,
                ),
                const SizedBox(width: 4),
                Text(date, style: AppTypography.caption),
              ],
              const Spacer(),
              Text(
                money(order.estimatedEarnings),
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandSecondary,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                AppIcons.chevronRight,
                size: 18,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
