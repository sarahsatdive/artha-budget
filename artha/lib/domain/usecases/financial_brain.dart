import 'dart:math';
import '../entities/entities.dart';

/// The Financial Brain is the core calculation engine of Artha.
/// All insights, projections, and simulations flow through here.
/// This is a pure computation layer — no UI, no side effects.
class FinancialBrain {
  // ============================================================
  // LOAN AMORTIZATION
  // ============================================================

  /// Calculates remaining loan duration given balance, rate, and payment
  static int monthsToPayoff({
    required double balance,
    required double annualRatePercent,
    required double monthlyPayment,
    double extraPayment = 0,
  }) {
    if (balance <= 0) return 0;
    final monthlyRate = annualRatePercent / 100 / 12;
    if (monthlyRate == 0) {
      return (balance / (monthlyPayment + extraPayment)).ceil();
    }
    double remaining = balance;
    int months = 0;
    final totalPayment = monthlyPayment + extraPayment;
    while (remaining > 0 && months < 600) {
      final interest = remaining * monthlyRate;
      remaining = remaining + interest - totalPayment;
      months++;
      if (remaining < 0) remaining = 0;
    }
    return months;
  }

  /// Total interest paid over remaining loan life
  static double totalInterestRemaining({
    required double balance,
    required double annualRatePercent,
    required double monthlyPayment,
    double extraPayment = 0,
  }) {
    if (balance <= 0) return 0;
    final monthlyRate = annualRatePercent / 100 / 12;
    double remaining = balance;
    double totalInterest = 0;
    int months = 0;
    final totalPayment = monthlyPayment + extraPayment;
    while (remaining > 0 && months < 600) {
      final interest = remaining * monthlyRate;
      totalInterest += interest;
      remaining = remaining + interest - totalPayment;
      months++;
    }
    return totalInterest;
  }

  /// How much interest is saved by adding an extra amount
  static double interestSavedByPrepayment({
    required double balance,
    required double annualRatePercent,
    required double monthlyEmi,
    required double extraMonthly,
  }) {
    if (extraMonthly <= 0) return 0;
    final baseInterest = totalInterestRemaining(
      balance: balance,
      annualRatePercent: annualRatePercent,
      monthlyPayment: monthlyEmi,
    );
    final withExtraInterest = totalInterestRemaining(
      balance: balance,
      annualRatePercent: annualRatePercent,
      monthlyPayment: monthlyEmi,
      extraPayment: extraMonthly,
    );
    return (baseInterest - withExtraInterest).clamp(0, double.infinity);
  }

  /// Months closed earlier by prepayment
  static int monthsClosedEarlier({
    required double balance,
    required double annualRatePercent,
    required double monthlyEmi,
    required double extraMonthly,
  }) {
    final baseMonths = monthsToPayoff(
      balance: balance,
      annualRatePercent: annualRatePercent,
      monthlyPayment: monthlyEmi,
    );
    final fastMonths = monthsToPayoff(
      balance: balance,
      annualRatePercent: annualRatePercent,
      monthlyPayment: monthlyEmi,
      extraPayment: extraMonthly,
    );
    return (baseMonths - fastMonths).clamp(0, 999);
  }

  // ============================================================
  // EMERGENCY FUND
  // ============================================================

  /// How many days the current emergency fund covers
  static int emergencyDayCoverage({
    required double emergencyBalance,
    required double monthlyEssentials,
  }) {
    if (monthlyEssentials <= 0) return 0;
    final dailyEssentials = monthlyEssentials / 30;
    return (emergencyBalance / dailyEssentials).floor();
  }

  /// Months to reach emergency goal
  static int monthsToEmergencyGoal({
    required double currentBalance,
    required double goalAmount,
    required double monthlyContribution,
  }) {
    if (monthlyContribution <= 0) return 999;
    final remaining = goalAmount - currentBalance;
    if (remaining <= 0) return 0;
    return (remaining / monthlyContribution).ceil();
  }

  // ============================================================
  // CASH FLOW ANALYSIS
  // ============================================================

  /// Computes available money after fixed obligations
  static double safeToAllocate({
    required double monthlySalary,
    required List<Obligation> obligations,
  }) {
    final totalObligations = obligations
        .where((o) => o.isActive)
        .fold(0.0, (sum, o) => sum + o.monthlyAmount);
    return monthlySalary - totalObligations;
  }

  /// How much of the allocatable amount is still unallocated
  static double unallocatedAmount({
    required double safeToAllocate,
    required List<Wallet> wallets,
  }) {
    final totalAllocated = wallets
        .where((w) => w.status == WalletStatus.active)
        .fold(0.0, (sum, w) => sum + w.monthlyBudget);
    return safeToAllocate - totalAllocated;
  }

  /// Monthly discretionary spending (non-essential wallets)
  static double discretionarySpending(List<Transaction> transactions) {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // ============================================================
  // GOAL FORECASTING
  // ============================================================

  /// Estimated months to achieve a savings goal
  static int monthsToGoal({
    required double currentAmount,
    required double targetAmount,
    required double monthlyContribution,
  }) {
    if (monthlyContribution <= 0) return 999;
    final remaining = targetAmount - currentAmount;
    if (remaining <= 0) return 0;
    return (remaining / monthlyContribution).ceil();
  }

  /// What you'll accumulate in N months at a given monthly contribution
  static double projectedAccumulation({
    required double startingAmount,
    required double monthlyContribution,
    required int months,
    double annualReturnPercent = 0, // 0 for pure savings, >0 for investment
  }) {
    if (annualReturnPercent == 0) {
      return startingAmount + (monthlyContribution * months);
    }
    final monthlyRate = annualReturnPercent / 100 / 12;
    // Future value of annuity
    final fvSavings = monthlyContribution *
        ((pow(1 + monthlyRate, months) - 1) / monthlyRate);
    final fvPrincipal = startingAmount * pow(1 + monthlyRate, months);
    return fvSavings + fvPrincipal;
  }

  // ============================================================
  // SPENDING HEALTH
  // ============================================================

  /// Discretionary spending as percentage of take-home
  static double discretionaryPercentage({
    required double discretionarySpending,
    required double monthlySalary,
  }) {
    if (monthlySalary == 0) return 0;
    return (discretionarySpending / monthlySalary) * 100;
  }

  /// Financial health assessment (0-100 score)
  static int financialHealthScore({
    required double salary,
    required double totalDebt,
    required double emergencyFund,
    required double monthlyEssentials,
    required double discretionarySpend,
    required double totalSavings,
  }) {
    int score = 60; // Baseline

    // Emergency fund coverage (0-25 pts)
    final emergencyDays = emergencyDayCoverage(
      emergencyBalance: emergencyFund,
      monthlyEssentials: monthlyEssentials,
    );
    if (emergencyDays >= 90) score += 25;
    else if (emergencyDays >= 60) score += 18;
    else if (emergencyDays >= 30) score += 10;
    else if (emergencyDays >= 7) score += 4;

    // Debt-to-income ratio (0-15 pts)
    final dtiRatio = totalDebt / (salary * 12);
    if (dtiRatio < 0.5) score += 15;
    else if (dtiRatio < 1) score += 8;
    else if (dtiRatio > 2) score -= 10;

    // Discretionary control (0-10 pts)
    final discPct = discretionaryPercentage(
      discretionarySpending: discretionarySpend,
      monthlySalary: salary,
    );
    if (discPct < 15) score += 10;
    else if (discPct < 25) score += 5;
    else if (discPct > 40) score -= 5;

    return score.clamp(0, 100);
  }

  // ============================================================
  // INSIGHT GENERATION
  // ============================================================

  /// Generates a list of contextual, calculated financial insights
  static List<FinancialInsight> generateInsights({
    required FinancialProfile profile,
    required List<Wallet> wallets,
    required List<Debt> debts,
    required List<Transaction> recentTransactions,
    required double emergencyFundBalance,
    required double emergencyFundGoal,
  }) {
    final insights = <FinancialInsight>[];
    final salary = profile.monthlySalary;
    final monthlyEssentials = profile.totalObligations;

    // 1. Debt prepayment opportunity
    for (final debt in debts.where((d) => d.status == DebtStatus.active)) {
      final freeAmount = _estimateFreeCash(profile, wallets);
      if (freeAmount >= 2000) {
        final prepayAmount = (freeAmount * 0.4).roundToDouble();
        final interestSaved = interestSavedByPrepayment(
          balance: debt.principalBalance,
          annualRatePercent: debt.annualInterestRate,
          monthlyEmi: debt.monthlyEmi,
          extraMonthly: prepayAmount,
        );
        final monthsEarlier = monthsClosedEarlier(
          balance: debt.principalBalance,
          annualRatePercent: debt.annualInterestRate,
          monthlyEmi: debt.monthlyEmi,
          extraMonthly: prepayAmount,
        );

        if (interestSaved > 5000) {
          insights.add(FinancialInsight(
            id: 'debt_prepay_${debt.id}',
            category: InsightCategory.debtImpact,
            priority: InsightPriority.high,
            emoji: '💡',
            title: 'Extra prepayment opportunity',
            body: 'Adding approximately ₹${_fmt(prepayAmount)} toward your ${debt.name} this month '
                'could reduce your future repayment by approximately ₹${_fmt(interestSaved)} '
                'over time, and close the loan around $monthsEarlier months earlier.',
            impactMetrics: {
              'Potential saving': '~₹${_fmt(interestSaved)}',
              'Months earlier': '~$monthsEarlier months',
            },
            generatedAt: DateTime.now(),
          ));
        }
      }
    }

    // 2. Emergency fund status
    final emergencyDays = emergencyDayCoverage(
      emergencyBalance: emergencyFundBalance,
      monthlyEssentials: monthlyEssentials,
    );
    final emergencyMonthlyContrib = wallets
        .where((w) => w.name.toLowerCase().contains('emergency'))
        .fold(0.0, (sum, w) => sum + w.monthlyBudget);

    if (emergencyFundBalance < emergencyFundGoal) {
      final monthsToFull = monthsToEmergencyGoal(
        currentBalance: emergencyFundBalance,
        goalAmount: emergencyFundGoal,
        monthlyContribution: emergencyMonthlyContrib > 0 ? emergencyMonthlyContrib : 3000,
      );
      insights.add(FinancialInsight(
        id: 'emergency_fund_progress',
        category: InsightCategory.savings,
        priority: InsightPriority.medium,
        emoji: '🛡️',
        title: 'Your cushion is growing steadily',
        body: 'At your current pace, your ₹${_fmt(emergencyFundGoal)} emergency cushion could be '
            'fully built in around $monthsToFull months. Your existing savings already cover '
            'approximately $emergencyDays days of essential expenses.',
        impactMetrics: {
          'Current coverage': '$emergencyDays days',
          'Full cushion in': '~$monthsToFull months',
        },
        generatedAt: DateTime.now(),
      ));
    } else {
      insights.add(FinancialInsight(
        id: 'emergency_complete',
        category: InsightCategory.milestone,
        priority: InsightPriority.high,
        emoji: '🎉',
        title: 'Emergency fund fully built',
        body: 'Your emergency cushion is fully established and covers approximately $emergencyDays '
            'days of essential expenses. This is a meaningful milestone.',
        generatedAt: DateTime.now(),
      ));
    }

    // 3. Spending health
    final currentMonth = DateTime.now().month;
    final monthlySpend = recentTransactions
        .where((t) => t.date.month == currentMonth && t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final discPct = discretionaryPercentage(
      discretionarySpending: monthlySpend,
      monthlySalary: salary,
    );

    if (discPct < 15) {
      insights.add(FinancialInsight(
        id: 'spending_healthy',
        category: InsightCategory.spending,
        priority: InsightPriority.low,
        emoji: '✅',
        title: 'Your spending remains sustainable',
        body: 'This month\'s spending pattern is financially sustainable. Your discretionary spending '
            'at ₹${_fmt(monthlySpend)} represents about ${discPct.round()}% of your take-home — '
            'a comfortable range that keeps all essential commitments covered.',
        impactMetrics: {
          'Discretionary %': '~${discPct.round()}%',
          'Status': 'Healthy ✓',
        },
        generatedAt: DateTime.now(),
      ));
    } else if (discPct > 30) {
      final potentialSaving = monthlySpend * 0.15;
      insights.add(FinancialInsight(
        id: 'spending_redirect',
        category: InsightCategory.spending,
        priority: InsightPriority.medium,
        emoji: '🔄',
        title: 'Small redirects, meaningful outcomes',
        body: 'Redirecting approximately ₹${_fmt(potentialSaving)} monthly from discretionary '
            'spending could meaningfully accelerate either your debt reduction or emergency fund. '
            'This month\'s spending is still within a manageable range.',
        impactMetrics: {
          'Potential monthly redirect': '~₹${_fmt(potentialSaving)}',
        },
        generatedAt: DateTime.now(),
      ));
    }

    // 4. Wallet surplus / allocation patterns
    final totalAllocated = wallets
        .where((w) => w.status == WalletStatus.active)
        .fold(0.0, (sum, w) => sum + w.monthlyBudget);
    final safeAmount = safeToAllocate(
      monthlySalary: salary,
      obligations: profile.obligations,
    );
    final unallocated = safeAmount - totalAllocated;

    if (unallocated > 3000) {
      insights.add(FinancialInsight(
        id: 'unallocated_opportunity',
        category: InsightCategory.cashflow,
        priority: InsightPriority.medium,
        emoji: '💰',
        title: 'You have unallocated money',
        body: 'Approximately ₹${_fmt(unallocated)} of your income this month isn\'t assigned to '
            'any wallet. Intentionally directing it — even into a "Misc" wallet — keeps you '
            'in control of where it goes.',
        impactMetrics: {
          'Unallocated': '₹${_fmt(unallocated)}',
        },
        generatedAt: DateTime.now(),
      ));
    }

    return insights;
  }

  // ============================================================
  // SIMULATION ENGINE
  // ============================================================

  static SimulationResult simulatePrepayment({
    required Debt debt,
    required double extraMonthly,
  }) {
    final baseMonths = monthsToPayoff(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyPayment: debt.monthlyEmi,
    );
    final newMonths = monthsToPayoff(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyPayment: debt.monthlyEmi,
      extraPayment: extraMonthly,
    );
    final interestSaved = interestSavedByPrepayment(
      balance: debt.principalBalance,
      annualRatePercent: debt.annualInterestRate,
      monthlyEmi: debt.monthlyEmi,
      extraMonthly: extraMonthly,
    );

    return SimulationResult(
      baseMonths: baseMonths,
      newMonths: newMonths,
      monthsSaved: baseMonths - newMonths,
      moneySaved: interestSaved,
      description: _buildPrepaymentDescription(
        debtName: debt.name,
        extraAmount: extraMonthly,
        monthsSaved: baseMonths - newMonths,
        interestSaved: interestSaved,
        newMonths: newMonths,
      ),
    );
  }

  static SimulationResult simulateSalaryIncrease({
    required FinancialProfile profile,
    required List<Debt> debts,
    required double salaryIncrease,
    required double emergencyFundBalance,
    required double emergencyFundGoal,
  }) {
    if (debts.isEmpty) {
      final monthsToEmerg = monthsToEmergencyGoal(
        currentBalance: emergencyFundBalance,
        goalAmount: emergencyFundGoal,
        monthlyContribution: salaryIncrease * 0.6,
      );
      return SimulationResult(
        baseMonths: 999,
        newMonths: monthsToEmerg,
        monthsSaved: 0,
        moneySaved: salaryIncrease * 12,
        description: 'A ₹${_fmt(salaryIncrease)} increase redirected intentionally could build your '
            'emergency fund approximately $monthsToEmerg months sooner.',
      );
    }

    final primaryDebt = debts.first;
    final extraForDebt = salaryIncrease * 0.5;
    final monthsSaved = monthsClosedEarlier(
      balance: primaryDebt.principalBalance,
      annualRatePercent: primaryDebt.annualInterestRate,
      monthlyEmi: primaryDebt.monthlyEmi,
      extraMonthly: extraForDebt,
    );
    final emergFaster = ((emergencyFundGoal - emergencyFundBalance) /
        (salaryIncrease * 0.3 + 1)).ceil();

    return SimulationResult(
      baseMonths: primaryDebt.remainingMonths,
      newMonths: primaryDebt.remainingMonths - monthsSaved,
      monthsSaved: monthsSaved,
      moneySaved: salaryIncrease * 12,
      description: 'A ₹${_fmt(salaryIncrease)} raise could let you close your ${primaryDebt.name} '
          'approximately $monthsSaved months earlier while also building your emergency fund '
          'around $emergFaster months faster — if you redirect the increase intentionally.',
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  static double _estimateFreeCash(FinancialProfile profile, List<Wallet> wallets) {
    final totalAllocated = wallets.fold(0.0, (sum, w) => sum + w.monthlyBudget);
    final safeAmount = profile.safeToAllocate;
    return (safeAmount - totalAllocated).clamp(0, double.infinity);
  }

  static String _fmt(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K';
    return amount.toStringAsFixed(0);
  }

  static String _buildPrepaymentDescription({
    required String debtName,
    required double extraAmount,
    required int monthsSaved,
    required double interestSaved,
    required int newMonths,
  }) {
    if (extraAmount == 0) {
      return 'No extra prepayment applied.';
    }
    final parts = <String>[];
    if (monthsSaved > 0) {
      parts.add('close your loan approximately $monthsSaved months earlier');
    }
    if (interestSaved > 1000) {
      parts.add('save roughly ₹${_fmt(interestSaved)} in future interest');
    }
    if (parts.isEmpty) return 'Small prepayment keeps your loan on track.';
    return 'Adding ₹${_fmt(extraAmount)}/month extra would ${parts.join(' and ')}.';
  }
}

class SimulationResult {
  final int baseMonths;
  final int newMonths;
  final int monthsSaved;
  final double moneySaved;
  final String description;

  const SimulationResult({
    required this.baseMonths,
    required this.newMonths,
    required this.monthsSaved,
    required this.moneySaved,
    required this.description,
  });
}
