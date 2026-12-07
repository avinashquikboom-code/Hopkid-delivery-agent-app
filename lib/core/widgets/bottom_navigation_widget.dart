import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../constants/app_icons.dart';

class BottomNavigationWidget extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavigationWidget({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfacePrimary,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 66,
            backgroundColor: AppColors.surfacePrimary,
            indicatorColor: AppColors.mintPastel,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(AppIcons.homeLine, color: AppColors.secondaryText),
                selectedIcon:
                    Icon(AppIcons.homeFill, color: AppColors.brandPrimary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(AppIcons.ordersLine, color: AppColors.secondaryText),
                selectedIcon:
                    Icon(AppIcons.ordersFill, color: AppColors.brandPrimary),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(AppIcons.earningsLine, color: AppColors.secondaryText),
                selectedIcon:
                    Icon(AppIcons.earningsFill, color: AppColors.brandPrimary),
                label: 'Earnings',
              ),
              NavigationDestination(
                icon: Icon(AppIcons.profileLine, color: AppColors.secondaryText),
                selectedIcon:
                    Icon(AppIcons.profileFill, color: AppColors.brandPrimary),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
