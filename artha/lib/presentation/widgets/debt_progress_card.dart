import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/financial_brain.dart';

/// Displays a single debt's payoff progress plus a calculated,
/// quantified prepayment insight — never just a bar and a number.
class DebtProgressCard extends StatelessWidget {
  final Debt debt;
  final double? suggestedExtraPayment;

  const DebtProgressCard({
    super.key,
    required this.debt,
    this.suggestedExtraPayment,
  });

  @override
  Widget build(BuildContext context) {
    final pctPaid = debt.percentagePaid.clamp(0, 100);
    final extra = suggestedExtraPayment ?? 2000;
    final monthsEarlier = FinancialBrain.monthsClosedEarlier(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyEmi: debt.monthlyEmi,
      extraMonthly: extra,
    );
    final interestSaved = FinancialBrain.interestSavedByPrepayment(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyEmi: debt.monthlyEmi,
      extraMonthly: extra,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: ArthaRadius.lg,
        boxShadow: ArthaShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(debt.name, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${debt.annualInterestRate.toStringAsFixed(1)}% interest rate',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ArthaColors.sageDim,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'On Track',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ArthaColors.sage,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _AmountColumn(
                label: 'Remaining',
                value: ArthaFormat.rupees(debt.principalBalance),
                align: CrossAxisAlignment.start,
              ),
              _AmountColumn(
                label: 'Monthly EMI',
                value: ArthaFormat.rupees(debt.monthlyEmi),
                align: CrossAxisAlignment.center,
              ),
              _AmountColumn(
                label: 'Time Left',
                value: ArthaFormat.monthsToReadable(debt.remainingMonths),
                align: CrossAxisAlignment.end,
                color: ArthaColors.sage,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pctPaid / 100,
              minHeight: 8,
              backgroundColor: ArthaColors.surface,
              valueColor: const AlwaysStoppedAnimation(ArthaColors.sage),
            ),
          ),
          const SizedBox(height: 10),
          if (interestSaved > 1000)
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
                children: [
                  const TextSpan(text: 'Adding a '),
                  TextSpan(
                    text: '${ArthaFormat.rupees(extra)} extra prepayment',
                    style: const TextStyle(color: ArthaColors.sage, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' monthly could close this loan approximately '),
                  TextSpan(
                    text: '$monthsEarlier months earlier',
                    style: const TextStyle(color: ArthaColors.sage, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ', saving roughly '),
                  TextSpan(
                    text: ArthaFormat.rupees(interestSaved),
                    style: const TextStyle(color: ArthaColors.sage, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' in future interest.'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  final String label;
  final String value;
  final CrossAxisAlignment align;
  final Color? color;

  const _AmountColumn({
    required this.label,
    required this.value,
    required this.align,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
