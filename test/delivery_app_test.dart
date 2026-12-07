import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hopkid_delivery_app/core/constants/app_icons.dart';
import 'package:hopkid_delivery_app/core/errors/failures.dart';
import 'package:hopkid_delivery_app/core/theme/app_theme.dart';
import 'package:hopkid_delivery_app/core/widgets/hopkid_app_bar.dart';
import 'package:hopkid_delivery_app/domain/entities/delivery_entities.dart';
import 'package:hopkid_delivery_app/presentation/auth/viewmodels/partner_auth_viewmodel.dart';
import 'package:hopkid_delivery_app/presentation/auth/views/login_mobile_screen.dart';
import 'package:hopkid_delivery_app/presentation/dashboard/views/dashboard_screen.dart';
import 'package:hopkid_delivery_app/presentation/earnings/views/my_earnings_screen.dart';
import 'package:hopkid_delivery_app/presentation/orders/viewmodels/orders_viewmodel.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Auth & OTP Workflow', () {
    test('rejects invalid mobile number and invalid OTP 0000', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(partnerAuthViewModelProvider.notifier);
      final badMobile = await vm.sendOtp('123');
      expect(badMobile, isFalse);
      expect(
        container.read(partnerAuthViewModelProvider).errorMessage,
        isNotNull,
      );

      final okMobile = await vm.sendOtp('9876511223');
      expect(okMobile, isTrue);

      final badOtp = await vm.verifyOtp('0000');
      expect(badOtp, isFalse);
    });
  });

  group('Order Lifecycle ViewModel', () {
    test('acceptOrder transitions newOrder to accepted and blocks duplicates', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final orders = await container.read(ordersViewModelProvider.future);
      expect(orders.first.status, DeliveryOrderStatus.newOrder);

      final vm = container.read(ordersViewModelProvider.notifier);
      final accepted = await vm.acceptOrder('#HPK2489');
      expect(accepted.status, DeliveryOrderStatus.accepted);

      await expectLater(
        vm.acceptOrder('#HPK2489'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('Responsive UI Tests', () {
    testWidgets('LoginMobileScreen renders official Hopkid branding', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LoginMobileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Login with Mobile'), findsOneWidget);
      expect(find.text('Send OTP'), findsOneWidget);
    });

    testWidgets('DashboardScreen renders Today Overview and New Order card', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Today's Overview"), findsOneWidget);
      expect(find.text('View Order'), findsOneWidget);
    });

    testWidgets('MyEarningsScreen renders breakdown and payout history', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MyEarningsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total Earnings'), findsOneWidget);
      expect(find.text('Payout History'), findsOneWidget);
    });
  });

  group('Platform-Independent HopkidAppBar', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets(
        'renders identical Remix back icon and true screen-centered title on $platform',
        (tester) async {
          tester.view.physicalSize = const Size(400, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme.copyWith(platform: platform),
              home: Scaffold(
                appBar: HopkidAppBar(
                  title: 'Order Details',
                  showBackButton: true,
                  actions: [
                    IconButton(
                      icon: const Icon(AppIcons.notification),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(AppIcons.support),
                      onPressed: () {},
                    ),
                  ],
                ),
                body: const SizedBox.shrink(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final backFinder = find.byIcon(AppIcons.back);
          expect(backFinder, findsOneWidget);
          expect(tester.getTopLeft(backFinder).dx, lessThan(40));

          final titleCenterX = tester.getCenter(find.text('Order Details')).dx;
          expect(titleCenterX, closeTo(200.0, 0.5));
        },
      );
    }

    testWidgets('truncates long title without overflow on 320px width', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: HopkidAppBar(
              title: 'Navigate to Customer Delivery Location',
              showBackButton: true,
              actions: [
                IconButton(
                  icon: const Icon(AppIcons.phone),
                  onPressed: () {},
                ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(AppIcons.back), findsOneWidget);
    });

    testWidgets('back button pops route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(
                      appBar: HopkidAppBar(title: 'Deliver Order'),
                    ),
                  ),
                ),
                child: const Text('Push'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Deliver Order'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.back));
      await tester.pumpAndSettle();
      expect(find.text('Push'), findsOneWidget);
    });
  });
}
