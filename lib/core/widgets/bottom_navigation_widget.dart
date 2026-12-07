import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/delivery_entities.dart';
import '../../presentation/orders/viewmodels/orders_viewmodel.dart';
import '../constants/app_colors.dart';
import '../constants/app_icons.dart';

class BottomNavigationWidget extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavigationWidget({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newOrders = (ref.watch(ordersViewModelProvider).value ?? [])
        .where((o) => o.status == DeliveryOrderStatus.newOrder)
        .length;

    NavigationDestination item(
      IconData icon,
      IconData activeIcon,
      String label, {
      int badge = 0,
    }) {
      Widget build(IconData data, Color color) => Badge(
        isLabelVisible: badge > 0,
        label: Text('$badge'),
        backgroundColor: AppColors.brandPrimary,
        child: Icon(data, color: color),
      );
      return NavigationDestination(
        icon: build(icon, AppColors.secondaryText),
        selectedIcon: build(activeIcon, AppColors.brandPrimary),
        label: label,
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surfacePrimary,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 66,
            backgroundColor: AppColors.surfacePrimary,
            indicatorColor: AppColors.mintPastel,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              item(AppIcons.homeLine, AppIcons.homeFill, 'Home'),
              item(
                AppIcons.ordersLine,
                AppIcons.ordersFill,
                'Orders',
                badge: newOrders,
              ),
              item(AppIcons.earningsLine, AppIcons.earningsFill, 'Earnings'),
              item(AppIcons.profileLine, AppIcons.profileFill, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}
