import '../../domain/entities/entities.dart';
import '../datasources/local_datasource.dart';
import '../models/hive_models.dart';

// ============================================================
// MAPPERS — HiveModel ↔ Domain Entity
// ============================================================

extension HiveWalletMapper on HiveWallet {
  Wallet toDomain() => Wallet(
        id: id,
        name: name,
        emoji: emoji,
        monthlyBudget: monthlyBudget,
        amountSpent: amountSpent,
        type: _walletType(type),
        status: _walletStatus(status),
        colorHex: colorHex,
        accumulatedBalance: accumulatedBalance,
        goalAmount: goalAmount,
        endDate: endDate,
        description: description,
        createdAt: createdAt,
        lastModified: lastModified,
      );

  WalletType _walletType(String s) => WalletType.values.firstWhere(
        (e) => e.name == s,
        orElse: () => WalletType.recurring,
      );

  WalletStatus _walletStatus(String s) => WalletStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => WalletStatus.active,
      );
}

extension HiveTransactionMapper on HiveTransaction {
  Transaction toDomain() => Transaction(
        id: id,
        walletId: walletId,
        amount: amount,
        type: TransactionType.values.firstWhere(
          (e) => e.name == type,
          orElse: () => TransactionType.expense,
        ),
        description: description,
        emoji: emoji,
        date: date,
        note: note,
        source: PaymentSource.values.firstWhere(
          (e) => e.name == source,
          orElse: () => PaymentSource.manual,
        ),
      );
}

extension HiveDebtMapper on HiveDebt {
  Debt toDomain() => Debt(
        id: id,
        name: name,
        principalBalance: principalBalance,
        originalAmount: originalAmount,
        annualInterestRate: annualInterestRate,
        monthlyEmi: monthlyEmi,
        remainingMonths: remainingMonths,
        status: DebtStatus.values.firstWhere(
          (e) => e.name == status,
          orElse: () => DebtStatus.active,
        ),
        createdAt: createdAt,
      );
}

extension HiveObligationMapper on HiveObligation {
  Obligation toDomain() => Obligation(
        id: id,
        name: name,
        monthlyAmount: monthlyAmount,
        type: ObligationType.values.firstWhere(
          (e) => e.name == type,
          orElse: () => ObligationType.other,
        ),
        debtId: debtId,
        isActive: isActive,
      );
}

extension HiveGoalMapper on HiveGoal {
  FinancialGoal toDomain() => FinancialGoal(
        id: id,
        name: name,
        emoji: emoji,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        monthlyContribution: monthlyContribution,
        type: GoalType.values.firstWhere(
          (e) => e.name == type,
          orElse: () => GoalType.other,
        ),
        targetDate: targetDate,
        isActive: isActive,
      );
}

extension HiveProfileMapper on HiveProfile {
  FinancialProfile toDomain({
    required List<Obligation> obligations,
    required List<FinancialGoal> goals,
  }) =>
      FinancialProfile(
        id: id,
        userName: userName,
        monthlySalary: monthlySalary,
        obligations: obligations,
        goals: goals,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

// ============================================================
// REPOSITORIES
// ============================================================

class WalletRepository {
  final LocalDatasource _ds;
  WalletRepository(this._ds);

  List<Wallet> getActiveWallets() => _ds
      .getWallets()
      .where((w) => w.status == 'active')
      .map((w) => w.toDomain())
      .toList();

  List<Wallet> getAllWallets() =>
      _ds.getWallets().map((w) => w.toDomain()).toList();

  Future<Wallet> createWallet({
    required String name,
    required String emoji,
    required double monthlyBudget,
    WalletType type = WalletType.recurring,
    String? colorHex,
    double? goalAmount,
    DateTime? endDate,
    String? description,
  }) async {
    final hw = await _ds.createWallet(
      name: name,
      emoji: emoji,
      monthlyBudget: monthlyBudget,
      type: type.name,
      colorHex: colorHex,
      goalAmount: goalAmount,
      endDate: endDate,
      description: description,
    );
    return hw.toDomain();
  }

  Future<void> updateWallet(Wallet wallet) async {
    final hw = _ds.getWallets().firstWhere((w) => w.id == wallet.id);
    hw.name = wallet.name;
    hw.emoji = wallet.emoji;
    hw.monthlyBudget = wallet.monthlyBudget;
    hw.amountSpent = wallet.amountSpent;
    hw.status = wallet.status.name;
    await _ds.updateWallet(hw);
  }

  Future<void> deleteWallet(String id) => _ds.deleteWallet(id);
  Future<void> archiveWallet(String id) => _ds.archiveWallet(id);
  Future<void> resetMonthly() => _ds.resetMonthlyWallets();
}

class TransactionRepository {
  final LocalDatasource _ds;
  TransactionRepository(this._ds);

  List<Transaction> getAll() =>
      _ds.getAllTransactions().map((t) => t.toDomain()).toList();

  List<Transaction> getForWallet(String walletId) =>
      _ds.getTransactionsForWallet(walletId).map((t) => t.toDomain()).toList();

  List<Transaction> getForMonth(int year, int month) =>
      _ds.getTransactionsForMonth(year, month).map((t) => t.toDomain()).toList();

  Future<Transaction> log({
    required String walletId,
    required double amount,
    required TransactionType type,
    required String description,
    String? emoji,
    String? note,
    DateTime? date,
  }) async {
    final ht = await _ds.logTransaction(
      walletId: walletId,
      amount: amount,
      type: type.name,
      description: description,
      emoji: emoji,
      note: note,
      date: date,
    );
    return ht.toDomain();
  }

  Future<void> delete(String id) => _ds.deleteTransaction(id);
}

class DebtRepository {
  final LocalDatasource _ds;
  DebtRepository(this._ds);

  List<Debt> getAll() => _ds.getDebts().map((d) => d.toDomain()).toList();
  List<Debt> getActive() => _ds
      .getDebts()
      .where((d) => d.status == 'active')
      .map((d) => d.toDomain())
      .toList();

  Future<Debt> create({
    required String name,
    required double principalBalance,
    required double originalAmount,
    required double annualInterestRate,
    required double monthlyEmi,
    required int remainingMonths,
  }) async {
    final hd = await _ds.createDebt(
      name: name,
      principalBalance: principalBalance,
      originalAmount: originalAmount,
      annualInterestRate: annualInterestRate,
      monthlyEmi: monthlyEmi,
      remainingMonths: remainingMonths,
    );
    return hd.toDomain();
  }

  Future<void> applyPayment(String debtId, double amount) =>
      _ds.applyEmiPayment(debtId, amount);
}

class ObligationRepository {
  final LocalDatasource _ds;
  ObligationRepository(this._ds);

  List<Obligation> getAll() =>
      _ds.getObligations().map((o) => o.toDomain()).toList();

  Future<Obligation> create({
    required String name,
    required double monthlyAmount,
    ObligationType type = ObligationType.other,
    String? debtId,
  }) async {
    final ho = await _ds.createObligation(
      name: name,
      monthlyAmount: monthlyAmount,
      type: type.name,
      debtId: debtId,
    );
    return ho.toDomain();
  }

  Future<void> delete(String id) => _ds.deleteObligation(id);
}

class GoalRepository {
  final LocalDatasource _ds;
  GoalRepository(this._ds);

  List<FinancialGoal> getAll() =>
      _ds.getGoals().map((g) => g.toDomain()).toList();

  List<FinancialGoal> getActive() => _ds
      .getGoals()
      .where((g) => g.isActive)
      .map((g) => g.toDomain())
      .toList();

  Future<FinancialGoal> create({
    required String name,
    required String emoji,
    required double targetAmount,
    required double monthlyContribution,
    GoalType type = GoalType.other,
    DateTime? targetDate,
  }) async {
    final hg = await _ds.createGoal(
      name: name,
      emoji: emoji,
      targetAmount: targetAmount,
      monthlyContribution: monthlyContribution,
      type: type.name,
      targetDate: targetDate,
    );
    return hg.toDomain();
  }

  Future<void> addProgress(String goalId, double amount) =>
      _ds.updateGoalProgress(goalId, amount);
}

class ProfileRepository {
  final LocalDatasource _ds;
  final ObligationRepository _oblRepo;
  final GoalRepository _goalRepo;

  ProfileRepository(this._ds, this._oblRepo, this._goalRepo);

  FinancialProfile? getProfile() {
    final hp = _ds.getProfile();
    if (hp == null) return null;
    return hp.toDomain(
      obligations: _oblRepo.getAll(),
      goals: _goalRepo.getAll(),
    );
  }

  Future<void> saveProfile({
    required String userName,
    required double monthlySalary,
  }) async {
    final existing = _ds.getProfile();
    final hp = HiveProfile()
      ..id = existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString()
      ..userName = userName
      ..monthlySalary = monthlySalary
      ..obligationIds = []
      ..goalIds = []
      ..createdAt = existing?.createdAt ?? DateTime.now()
      ..updatedAt = DateTime.now();
    await _ds.saveProfile(hp);
  }

  bool get hasProfile => _ds.getProfile() != null;
}
