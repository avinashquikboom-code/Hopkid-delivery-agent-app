import '../../../core/utils/formatters.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../viewmodels/earnings_viewmodel.dart';

class PayoutDetailsScreen extends ConsumerWidget {
  final String payoutId;
  const PayoutDetailsScreen({super.key, required this.payoutId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Payout Details'),
      body: SafeArea(
        child: ref
            .watch(earningsViewModelProvider)
            .when(
              loading: () => const LoadingStateWidget(),
              error: (err, _) => HopkidErrorWidget(
                message: err.toString(),
                onRetry: () => ref.invalidate(earningsViewModelProvider),
              ),
              data: (earnings) {
                final payout = earnings.payouts
                    .where((p) => p.id == payoutId)
                    .firstOrNull;
                if (payout == null) {
                  return const EmptyStateWidget(
                    icon: AppIcons.bank,
                    title: 'Payout not found',
                    subtitle: 'This payout is no longer in your history.',
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: ResponsiveContainer(
                    child: Column(
                      children: [
                        AppCard(
                          color: AppColors.mintPastel,
                          child: Column(
                            children: [
                              Text(
                                money(payout.amount),
                                style: AppTypography.display,
                              ),
                              const SizedBox(height: 8),
                              Pill(
                                label: payout.status,
                                background: AppColors.surfacePrimary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppCard(
                          child: Column(
                            children: [
                              _row('Payout ID', payout.id),
                              const Divider(height: 24),
                              _row('Date', payout.date),
                              const Divider(height: 24),
                              _row('Method', payout.method),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.label,
          ),
        ),
      ],
    );
  }
}
