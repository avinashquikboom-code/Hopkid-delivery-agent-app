import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/delivery_entities.dart';

class BreakdownCard extends StatelessWidget {
  final EarningsSummary earnings;
  const BreakdownCard({super.key, required this.earnings});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          KeyValueRow('Fixed Salary', money(earnings.fixedSalary)),
          const Divider(height: 24),
          KeyValueRow('Delivery Incentive', money(earnings.deliveryIncentive)),
          const Divider(height: 24),
          KeyValueRow('Other Bonuses', money(earnings.otherBonuses)),
        ],
      ),
    );
  }
}

class PayoutTile extends StatelessWidget {
  final PayoutTransaction payout;
  const PayoutTile({super.key, required this.payout});

  @override
  Widget build(BuildContext context) {
    final paid = payout.status == 'Paid';
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () =>
          context.push('/earnings/payout/${Uri.encodeComponent(payout.id)}'),
      child: Row(
        children: [
          const IconBadge(icon: AppIcons.bank),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(payout.method, style: AppTypography.label),
                Text(
                  '${payout.id} • ${payout.date}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(payout.amount),
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Pill(
                label: payout.status,
                background: paid
                    ? AppColors.greenPastel
                    : AppColors.lemonPastel,
                foreground: paid
                    ? AppColors.brandSecondary
                    : AppColors.primaryText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
