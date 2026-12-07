import '../../presentation/earnings/views/earnings_sub_screens.dart';
import '../../presentation/profile/views/settings_screen.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/auth/views/login_mobile_screen.dart';
import '../../presentation/auth/views/otp_verification_screen.dart';
import '../../presentation/auth/views/splash_screen.dart';
import '../../presentation/dashboard/views/dashboard_screen.dart';
import '../../presentation/delivery/views/deliver_order_screen.dart';
import '../../presentation/earnings/views/my_earnings_screen.dart';
import '../../presentation/navigation/views/navigate_customer_screen.dart';
import '../../presentation/orders/views/new_order_details_screen.dart';
import '../../presentation/orders/views/order_details_screen.dart';
import '../../presentation/orders/views/orders_list_screen.dart';
import '../../presentation/profile/views/my_profile_screen.dart';
import '../../presentation/profile/views/supporting_profile_screens.dart';
import '../../presentation/earnings/views/payout_details_screen.dart';
import '../constants/app_icons.dart';
import '../widgets/bottom_navigation_widget.dart';
import '../widgets/state_widgets.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter partnerRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  errorBuilder: (context, state) => Scaffold(
    body: SafeArea(
      child: EmptyStateWidget(
        icon: AppIcons.error,
        title: 'Page not found',
        subtitle: 'This screen does not exist.',
        actionLabel: 'Go Home',
        onAction: () => context.go('/dashboard'),
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginMobileScreen()),
    GoRoute(path: '/otp', builder: (_, _) => const OtpVerificationScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) =>
          BottomNavigationWidget(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (_, _) => const OrdersListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/earnings',
              builder: (_, _) => const MyEarningsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => const MyProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/new-order/:orderId',
      builder: (context, state) => NewOrderDetailsScreen(
        orderId: Uri.decodeComponent(state.pathParameters['orderId'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/order/:orderId',
      builder: (context, state) => OrderDetailsScreen(
        orderId: Uri.decodeComponent(state.pathParameters['orderId'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/navigate/:orderId',
      builder: (context, state) => NavigateCustomerScreen(
        orderId: Uri.decodeComponent(state.pathParameters['orderId'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/deliver/:orderId',
      builder: (context, state) => DeliverOrderScreen(
        orderId: Uri.decodeComponent(state.pathParameters['orderId'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/earnings/payout/:payoutId',
      builder: (context, state) =>
          PayoutDetailsScreen(payoutId: state.pathParameters['payoutId'] ?? ''),
    ),
    GoRoute(
      path: '/earnings/details',
      builder: (_, _) => const EarningDetailsScreen(),
    ),
    GoRoute(
      path: '/earnings/payouts',
      builder: (_, _) => const PayoutHistoryScreen(),
    ),
    GoRoute(
      path: '/profile/settings',
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (_, _) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (_, _) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/profile/documents',
      builder: (_, _) => const DocumentsScreen(),
    ),
    GoRoute(
      path: '/profile/bank',
      builder: (_, _) => const BankAccountScreen(),
    ),
    GoRoute(
      path: '/profile/attendance',
      builder: (_, _) => const AttendanceScreen(),
    ),
    GoRoute(
      path: '/profile/support',
      builder: (_, _) => const HelpSupportScreen(),
    ),
  ],
);
