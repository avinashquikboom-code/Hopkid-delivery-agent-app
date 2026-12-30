import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../viewmodels/earnings_viewmodel.dart';
import 'earnings_widgets.dart';

class MyEarningsScreen extends ConsumerWidget {
  const MyEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(earningsViewModelProvider);
    final vm = ref.read(earningsViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'My Earnings', showBack: false),
      body: earningsAsync.when(
        loading: () => const LoadingStateWidget(),
        error: (err, _) => HopkidErrorWidget(
          message: err.toString(),
          onRetry: () => vm.setRange(vm.selectedRange),
        ),
        data: (e) {
          final paidTotal = e.payouts
              .where((p) => p.status.toLowerCase() == 'paid')
              .fold<double>(0, (sum, p) => sum + p.amount);
          final pendingTotal = e.payouts
              .where((p) => p.status.toLowerCase() != 'paid')
              .fold<double>(0, (sum, p) => sum + p.amount);
          final activeRange = vm.selectedRange;

          return PageBody(
            onRefresh: () => vm.setRange(activeRange),
            children: [
              // --- Clean Total Earnings Hero Card ---
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const IconBadge(
                          icon: AppIcons.earningsFill,
                          color: AppColors.brandPrimary,
                          background: AppColors.mintPastel,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Earnings',
                                style: AppTypography.caption,
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  money(e.totalEarnings),
                                  style: AppTypography.display.copyWith(
                                    fontSize: 30,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _PaymentChip(
                            label: 'Completed Paid',
                            amount: money(paidTotal),
                            color: const Color(0xFF15803D),
                            background: AppColors.greenPastel,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PaymentChip(
                            label: 'Pending Payout',
                            amount: money(pendingTotal),
                            color: const Color(0xFFB45309),
                            background: AppColors.lemonPastel,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // --- Period Stats ---
              LayoutBuilder(
                builder: (context, constraints) {
                  final stats = [
                    ('Today', e.today, AppIcons.timer),
                    ('This Week', e.thisWeek, AppIcons.calendar),
                    ('This Month', e.thisMonth, AppIcons.rupee),
                  ];
                  if (constraints.maxWidth < 310) {
                    return Column(
                      children: [
                        for (final (i, (label, val, icon)) in stats.indexed) ...[
                          if (i > 0) const SizedBox(height: 8),
                          StatTile(
                            icon: icon,
                            label: label,
                            value: money(val),
                          ),
                        ],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (final (i, (label, val, icon)) in stats.indexed) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: StatTile(
                            icon: icon,
                            label: label,
                            value: money(val),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // --- Range Toggle + Earnings Bar Chart ---
              Row(
                children: [
                  const Expanded(child: SectionTitle('Earnings Trend')),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RangeSwitcher(
                      selected: activeRange,
                      onChanged: vm.setRange,
                    ),
                  ),
                ],
              ),
              _EarningsChartCard(earnings: e, range: activeRange),
              const SizedBox(height: 20),

              // --- Breakdown ---
              _SectionHeader(
                title: 'Commission & Breakdown',
                onViewAll: () => context.push('/earnings/details'),
              ),
              BreakdownCard(earnings: e),
              const SizedBox(height: 20),

              // --- Transactions / Payouts ---
              _SectionHeader(
                title: 'Payout History',
                onViewAll: () => context.push('/earnings/payouts'),
              ),
              if (e.payouts.isEmpty)
                const AppCard(
                  padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  child: EmptyStateWidget(
                    icon: AppIcons.bank,
                    title: 'No payouts yet',
                    subtitle: 'Settled delivery payouts will appear here.',
                  ),
                )
              else
                for (final payout in e.payouts.take(5)) ...[
                  PayoutTile(payout: payout),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _PaymentChip extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final Color background;

  const _PaymentChip({
    required this.label,
    required this.amount,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeSwitcher extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _RangeSwitcher({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in [('week', 'Week'), ('month', 'Month')])
            GestureDetector(
              onTap: () => onChanged(value),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: selected == value
                      ? AppColors.brandPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected == value
                        ? Colors.white
                        : AppColors.secondaryText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EarningsChartCard extends StatelessWidget {
  final EarningsSummary earnings;
  final String range;

  const _EarningsChartCard({required this.earnings, required this.range});

  @override
  Widget build(BuildContext context) {
    final bars = range == 'week'
        ? [
            ('Today', earnings.today),
            ('Week', earnings.thisWeek),
            ('Bonus', earnings.otherBonuses),
            ('Total', earnings.totalEarnings),
          ]
        : [
            ('Today', earnings.today),
            ('Week', earnings.thisWeek),
            ('Month', earnings.thisMonth),
            ('Total', earnings.totalEarnings),
          ];

    final maxVal = bars
        .map((b) => b.$2)
        .fold<double>(0, (m, v) => v > m ? v : m);

    return AppCard(
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (label, val) in bars)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        money(val),
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      width: 28,
                      height: maxVal > 0
                          ? ((val / maxVal) * 86).clamp(8.0, 86.0)
                          : 8.0,
                      decoration: BoxDecoration(
                        color: val > 0
                            ? AppColors.brandPrimary
                            : AppColors.border,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.title.copyWith(fontSize: 16),
            ),
          ),
          InkWell(
            onTap: onViewAll,
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                'View all',
                style: AppTypography.label.copyWith(
                  color: AppColors.brandSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
