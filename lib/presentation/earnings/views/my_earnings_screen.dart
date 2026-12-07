import '../../../core/utils/formatters.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../viewmodels/earnings_viewmodel.dart';
import 'earnings_widgets.dart';

class MyEarningsScreen extends ConsumerWidget {
  const MyEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(earningsViewModelProvider);
    final vm = ref.read(earningsViewModelProvider.notifier);

    return Scaffold(
      appBar: const HopkidAppBar(title: 'My Earnings', showBack: false),
      body: earningsAsync.when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) => HopkidErrorWidget(
          message: err.toString(),
          onRetry: () => vm.setRange(vm.selectedRange),
        ),
        data: (e) => PageBody(
          onRefresh: () => vm.setRange(vm.selectedRange),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Earnings',
                    style: AppTypography.label.copyWith(color: Colors.white70),
                  ),
                  Text(
                    money(e.totalEarnings),
                    style: AppTypography.display.copyWith(
                      fontSize: 34,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final (i, (label, value)) in [
                  ('Today', e.today),
                  ('This Week', e.thisWeek),
                  ('This Month', e.thisMonth),
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: AppIcons.rupee,
                      label: label,
                      value: money(value),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            _header('Earning Details', () => context.push('/earnings/details')),
            BreakdownCard(earnings: e),
            const SizedBox(height: 20),
            _header('Payout History', () => context.push('/earnings/payouts')),
            if (e.payouts.isEmpty)
              const AppCard(
                child: Text('No payouts yet.', style: AppTypography.caption),
              )
            else
              for (final payout in e.payouts.take(3)) ...[
                PayoutTile(payout: payout),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  Widget _header(String title, VoidCallback onViewAll) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.title.copyWith(fontSize: 16),
            ),
          ),
          TextButton(onPressed: onViewAll, child: const Text('View all')),
        ],
      ),
    );
  }
}
