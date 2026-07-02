import 'package:equatable/equatable.dart';

// ============================================================
// FINANCIAL PROFILE
// ============================================================
class FinancialProfile extends Equatable {
  final String id;
  final String userName;
  final double monthlySalary;
  final List<Obligation> obligations;
  final List<FinancialGoal> goals;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinancialProfile({
    required this.id,
    required this.userName,
    required this.monthlySalary,
    required this.obligations,
    required this.goals,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalObligations => obligations.fold(0, (sum, o) => sum + o.monthlyAmount);
  double get safeToAllocate => monthlySalary - totalObligations;

  FinancialProfile copyWith({
    String? userName,
    double? monthlySalary,
    List<Obligation>? obligations,
    List<FinancialGoal>? goals,
  }) {
    return FinancialProfile(
      id: id,
      userName: userName ?? this.userName,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      obligations: obligations ?? this.obligations,
      goals: goals ?? this.goals,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, userName, monthlySalary, obligations, goals];
}

// ============================================================
// OBLIGATION (Fixed monthly outgoing)
// ============================================================
enum ObligationType { rent, emi, loan, utility, subscription, other }

class Obligation extends Equatable {
  final String id;
  final String name;
  final double monthlyAmount;
  final ObligationType type;
  final String? debtId; // Links to a Debt entity if it's an EMI
  final bool isActive;

  const Obligation({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.type,
    this.debtId,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, monthlyAmount, type, debtId];
}

// ============================================================
// DEBT
// ============================================================
enum DebtStatus { active, closed, paused }

class Debt extends Equatable {
  final String id;
  final String name;
  final double principalBalance;
  final double originalAmount;
  final double annualInterestRate;
  final double monthlyEmi;
  final int remainingMonths;
  final DebtStatus status;
  final DateTime createdAt;

  const Debt({
    required this.id,
    required this.name,
    required this.principalBalance,
    required this.originalAmount,
    required this.annualInterestRate,
    required this.monthlyEmi,
    required this.remainingMonths,
    required this.status,
    required this.createdAt,
  });

  double get monthlyRate => annualInterestRate / 12;
  double get percentagePaid => ((originalAmount - principalBalance) / originalAmount) * 100;

  @override
  List<Object?> get props => [id, name, principalBalance, annualInterestRate];
}

// ============================================================
// WALLET
// ============================================================
enum WalletType {
  recurring,    // Resets every month
  oneTime,      // For a specific purpose (trip, event)
  accumulating, // Savings wallet, carries over
  temporary,    // Auto-archives after end date
}

enum WalletStatus { active, archived, completed }

class Wallet extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final double monthlyBudget;
  final double amountSpent;
  final WalletType type;
  final WalletStatus status;
  final String? colorHex;
  final double? accumulatedBalance; // For accumulating wallets
  final double? goalAmount;         // For goal wallets
  final DateTime? endDate;          // For temporary wallets
  final String? description;
  final DateTime createdAt;
  final DateTime? lastModified;

  const Wallet({
    required this.id,
    required this.name,
    required this.emoji,
    required this.monthlyBudget,
    this.amountSpent = 0,
    required this.type,
    required this.status,
    this.colorHex,
    this.accumulatedBalance,
    this.goalAmount,
    this.endDate,
    this.description,
    required this.createdAt,
    this.lastModified,
  });

  double get remaining => monthlyBudget - amountSpent;
  double get percentageUsed => monthlyBudget > 0 ? (amountSpent / monthlyBudget) * 100 : 0;
  bool get isOverBudget => amountSpent > monthlyBudget;

  Wallet copyWith({
    String? name,
    String? emoji,
    double? monthlyBudget,
    double? amountSpent,
    WalletStatus? status,
    double? accumulatedBalance,
  }) {
    return Wallet(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      amountSpent: amountSpent ?? this.amountSpent,
      type: type,
      status: status ?? this.status,
      colorHex: colorHex,
      accumulatedBalance: accumulatedBalance ?? this.accumulatedBalance,
      goalAmount: goalAmount,
      endDate: endDate,
      description: description,
      createdAt: createdAt,
      lastModified: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, name, emoji, monthlyBudget, amountSpent];
}

// ============================================================
// TRANSACTION
// ============================================================
enum TransactionType { expense, income, transfer, debtPayment, savingsContribution }

class Transaction extends Equatable {
  final String id;
  final String walletId;
  final double amount;
  final TransactionType type;
  final String description;
  final String? emoji;
  final DateTime date;
  final String? note;
  final PaymentSource source;

  const Transaction({
    required this.id,
    required this.walletId,
    required this.amount,
    required this.type,
    required this.description,
    this.emoji,
    required this.date,
    this.note,
    this.source = PaymentSource.manual,
  });

  @override
  List<Object?> get props => [id, walletId, amount, type, date];
}

// Future-ready payment source tracking
enum PaymentSource {
  manual,      // User logged manually
  upi,         // Future: UPI parsing
  sms,         // Future: SMS parsing
  bankSync,    // Future: Account aggregation
  paytm,       // Future: Paytm integration
  gpay,        // Future: GPay integration
  phonePe,     // Future: PhonePe integration
}

// ============================================================
// FINANCIAL GOAL
// ============================================================
enum GoalType { emergencyFund, debt, savings, trip, purchase, other }

class FinancialGoal extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final double targetAmount;
  final double currentAmount;
  final double monthlyContribution;
  final GoalType type;
  final DateTime? targetDate;
  final bool isActive;

  const FinancialGoal({
    required this.id,
    required this.name,
    required this.emoji,
    required this.targetAmount,
    required this.currentAmount,
    required this.monthlyContribution,
    required this.type,
    this.targetDate,
    this.isActive = true,
  });

  double get percentageComplete => targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
  double get remaining => targetAmount - currentAmount;
  int get monthsToGoal => monthlyContribution > 0 ? (remaining / monthlyContribution).ceil() : 999;

  @override
  List<Object?> get props => [id, name, targetAmount, currentAmount];
}

// ============================================================
// FINANCIAL INSIGHT (generated by the AI Brain)
// ============================================================
enum InsightCategory { debtImpact, savings, spending, cashflow, milestone, forecast }
enum InsightPriority { high, medium, low }

class FinancialInsight extends Equatable {
  final String id;
  final InsightCategory category;
  final InsightPriority priority;
  final String emoji;
  final String title;
  final String body;
  final Map<String, String>? impactMetrics; // e.g. {"Savings": "₹18,000", "Months saved": "3"}
  final bool isRead;
  final DateTime generatedAt;

  const FinancialInsight({
    required this.id,
    required this.category,
    required this.priority,
    required this.emoji,
    required this.title,
    required this.body,
    this.impactMetrics,
    this.isRead = false,
    required this.generatedAt,
  });

  @override
  List<Object?> get props => [id, category, title, generatedAt];
}
