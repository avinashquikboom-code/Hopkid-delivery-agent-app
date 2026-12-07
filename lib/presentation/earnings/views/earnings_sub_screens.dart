import '../../../core/utils/formatters.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/earnings_viewmodel.dart';
import 'earnings_widgets.dart';

Widget _withEarnings(WidgetRef ref, Widget Function(EarningsSummary) builder) {
  return ref
      .watch(earningsViewModelProvider)
      .when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) => HopkidErrorWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(earningsViewModelProvider),
        ),
        data: builder,
      );
}

class EarningDetailsScreen extends ConsumerWidget {
  const EarningDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Earning Details'),
      body: _withEarnings(
        ref,
        (e) => PageBody(
          children: [
            AppCard(
              color: AppColors.mintPastel,
              child: Column(
                children: [
                  const Text('Total Earnings', style: AppTypography.caption),
                  Text(money(e.totalEarnings), style: AppTypography.display),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle('By Period'),
            AppCard(
              child: Column(
                children: [
                  KeyValueRow('Today', money(e.today)),
                  const Divider(height: 24),
                  KeyValueRow('This Week', money(e.thisWeek)),
                  const Divider(height: 24),
                  KeyValueRow('This Month', money(e.thisMonth)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle('Breakdown'),
            BreakdownCard(earnings: e),
          ],
        ),
      ),
    );
  }
}

class PayoutHistoryScreen extends ConsumerWidget {
  const PayoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Payout History'),
      body: _withEarnings(ref, (e) {
        if (e.payouts.isEmpty) {
          return const EmptyStateWidget(
            icon: AppIcons.bank,
            title: 'No payouts yet',
            subtitle: 'Your payouts will appear here.',
          );
        }
        return PageBody(
          children: [
            for (final payout in e.payouts) ...[
              PayoutTile(payout: payout),
              const SizedBox(height: 10),
            ],
          ],
        );
      }),
    );
  }
}
