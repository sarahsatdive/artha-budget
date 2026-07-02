import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/financial_brain.dart';
import '../../providers/app_providers.dart';

class SimulationScreen extends ConsumerWidget {
  const SimulationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final debts = ref.watch(debtsProvider);
    final emergencyGoal = ref.watch(emergencyFundProvider);
    final safeToAllocate = ref.watch(safeToAllocateProvider);
    final sim = ref.watch(simulationProvider);

    if (profile == null) return const SizedBox.shrink();

    final debt = debts.isNotEmpty ? debts.first : null;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: ArthaColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Simulate', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text('Explore how small changes compound over time', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WHAT IF YOU CHANGE...', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 14),

                if (debt != null)
                  _PrepaymentSimCard(debt: debt, value: sim.extraPrepayment, onChanged: (v) =>
                      ref.read(simulationProvider.notifier).setExtraPrepayment(v)),

                _DiscretionarySimCard(
                  safeToAllocate: safeToAllocate,
                  value: sim.discretionaryBudget,
                  onChanged: (v) => ref.read(simulationProvider.notifier).setDiscretionary(v),
                ),

                _EmergencySimCard(
                  currentBalance: emergencyGoal?.currentAmount ?? 0,
                  goalAmount: emergencyGoal?.targetAmount ?? 100000,
                  value: sim.emergencyContribution,
                  onChanged: (v) => ref.read(simulationProvider.notifier).setEmergencyContrib(v),
                ),

                _SalaryIncreaseSimCard(
                  profile: profile,
                  debts: debts,
                  emergencyBalance: emergencyGoal?.currentAmount ?? 0,
                  emergencyGoalAmount: emergencyGoal?.targetAmount ?? 100000,
                  value: sim.salaryIncrease,
                  onChanged: (v) => ref.read(simulationProvider.notifier).setSalaryIncrease(v),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimCardShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SimCardShell({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: ArthaRadius.lg,
        boxShadow: ArthaShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SimSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final String label;
  final String rangeLabel;
  final ValueChanged<double> onChanged;

  const _SimSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.rangeLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ArthaColors.sage)),
            Text(rangeLabel, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: ArthaColors.sage,
            inactiveTrackColor: ArthaColors.surface,
            thumbColor: ArthaColors.sage,
            overlayColor: ArthaColors.sage.withOpacity(0.15),
            trackHeight: 4,
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _OutcomeBox extends StatelessWidget {
  final String description;
  final List<(String, String)> metrics;

  const _OutcomeBox({required this.description, this.metrics = const []});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ArthaColors.sageDim,
        borderRadius: ArthaRadius.md,
        border: Border.all(color: ArthaColors.sage.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECTED OUTCOME',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: ArthaColors.sage),
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(fontSize: 14, height: 1.6, fontWeight: FontWeight.w500, color: ArthaColors.ink)),
          if (metrics.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: metrics.map((m) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        Text(m.$1, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text(m.$2, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ArthaColors.ink)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrepaymentSimCard extends StatelessWidget {
  final Debt debt;
  final double value;
  final ValueChanged<double> onChanged;

  const _PrepaymentSimCard({required this.debt, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final baseMonths = FinancialBrain.monthsToPayoff(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyPayment: debt.monthlyEmi,
    );
    final newMonths = FinancialBrain.monthsToPayoff(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyPayment: debt.monthlyEmi,
      extraPayment: value,
    );
    final interestSaved = FinancialBrain.interestSavedByPrepayment(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyEmi: debt.monthlyEmi,
      extraMonthly: value,
    );
    final monthsSaved = baseMonths - newMonths;

    return _SimCardShell(
      title: 'Extra Loan Prepayment',
      subtitle: 'How much extra toward your ${debt.name}?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SimSlider(
            value: value,
            min: 0,
            max: 10000,
            label: '${ArthaFormat.rupees(value)} / month',
            rangeLabel: '₹0 – ₹10,000',
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          _OutcomeBox(
            description: value == 0
                ? 'No extra prepayment. Loan closes in ${ArthaFormat.monthsToReadable(baseMonths)} at current EMI pace.'
                : 'Adding ${ArthaFormat.rupees(value)}/month extra would close your loan approximately $monthsSaved months earlier and save roughly ${ArthaFormat.rupees(interestSaved)} in future interest.',
            metrics: [
              ('Loan closes in', ArthaFormat.monthsToReadable(newMonths)),
              ('Interest saved', ArthaFormat.approx(ArthaFormat.rupees(interestSaved))),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiscretionarySimCard extends StatelessWidget {
  final double safeToAllocate;
  final double value;
  final ValueChanged<double> onChanged;

  const _DiscretionarySimCard({required this.safeToAllocate, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final freeAmount = (safeToAllocate - value).clamp(0, double.infinity);

    return _SimCardShell(
      title: 'Discretionary Spending',
      subtitle: 'How much do you want to set aside for flexible spending?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SimSlider(
            value: value,
            min: 5000,
            max: 25000,
            label: '${ArthaFormat.rupees(value)} / month',
            rangeLabel: '₹5,000 – ₹25,000',
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          _OutcomeBox(
            description:
                'At ${ArthaFormat.rupees(value)}/month for discretionary spending, you\'d have approximately ${ArthaFormat.rupees(freeAmount)} available to add toward debt or savings each month.',
          ),
        ],
      ),
    );
  }
}

class _EmergencySimCard extends StatelessWidget {
  final double currentBalance;
  final double goalAmount;
  final double value;
  final ValueChanged<double> onChanged;

  const _EmergencySimCard({
    required this.currentBalance,
    required this.goalAmount,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final months = FinancialBrain.monthsToEmergencyGoal(
      currentBalance: currentBalance,
      goalAmount: goalAmount,
      monthlyContribution: value,
    );

    return _SimCardShell(
      title: 'Monthly Emergency Fund Contribution',
      subtitle: 'How fast do you want to build your cushion?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SimSlider(
            value: value,
            min: 1000,
            max: 15000,
            label: '${ArthaFormat.rupees(value)} / month',
            rangeLabel: '₹1,000 – ₹15,000',
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          _OutcomeBox(
            description:
                'At ${ArthaFormat.rupees(value)}/month, your ${ArthaFormat.rupees(goalAmount)} emergency cushion will be fully built in approximately ${ArthaFormat.monthsToReadable(months)}.',
            metrics: [
              ('Full cushion in', ArthaFormat.monthsToReadable(months)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SalaryIncreaseSimCard extends StatelessWidget {
  final FinancialProfile profile;
  final List<Debt> debts;
  final double emergencyBalance;
  final double emergencyGoalAmount;
  final double value;
  final ValueChanged<double> onChanged;

  const _SalaryIncreaseSimCard({
    required this.profile,
    required this.debts,
    required this.emergencyBalance,
    required this.emergencyGoalAmount,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final result = value == 0
        ? null
        : FinancialBrain.simulateSalaryIncrease(
            profile: profile,
            debts: debts,
            salaryIncrease: value,
            emergencyFundBalance: emergencyBalance,
            emergencyFundGoal: emergencyGoalAmount,
          );

    return _SimCardShell(
      title: 'What if your salary increases?',
      subtitle: 'Simulate a future income change',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SimSlider(
            value: value,
            min: 0,
            max: 50000,
            label: '+${ArthaFormat.rupees(value)} / month',
            rangeLabel: '₹0 – ₹50,000',
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          _OutcomeBox(
            description: result?.description ?? 'No change from current salary. Your existing plan remains on track.',
          ),
        ],
      ),
    );
  }
}
