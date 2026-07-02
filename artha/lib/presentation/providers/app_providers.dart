import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_datasource.dart';
import '../../data/repositories/repositories.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/financial_brain.dart';

// ============================================================
// INFRASTRUCTURE PROVIDERS
// ============================================================

final localDatasourceProvider = Provider<LocalDatasource>((ref) {
  return LocalDatasource();
});

final walletRepoProvider = Provider<WalletRepository>((ref) {
  return WalletRepository(ref.read(localDatasourceProvider));
});

final transactionRepoProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.read(localDatasourceProvider));
});

final debtRepoProvider = Provider<DebtRepository>((ref) {
  return DebtRepository(ref.read(localDatasourceProvider));
});

final obligationRepoProvider = Provider<ObligationRepository>((ref) {
  return ObligationRepository(ref.read(localDatasourceProvider));
});

final goalRepoProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(ref.read(localDatasourceProvider));
});

final profileRepoProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(
    ref.read(localDatasourceProvider),
    ref.read(obligationRepoProvider),
    ref.read(goalRepoProvider),
  );
});

// ============================================================
// DOMAIN STATE PROVIDERS
// ============================================================

// Profile
final profileProvider = StateNotifierProvider<ProfileNotifier, FinancialProfile?>(
  (ref) => ProfileNotifier(ref.read(profileRepoProvider)),
);

class ProfileNotifier extends StateNotifier<FinancialProfile?> {
  final ProfileRepository _repo;
  ProfileNotifier(this._repo) : super(_repo.getProfile());

  Future<void> saveProfile({required String name, required double salary}) async {
    await _repo.saveProfile(userName: name, monthlySalary: salary);
    state = _repo.getProfile();
  }

  void refresh() => state = _repo.getProfile();
}

// Wallets
final walletsProvider = StateNotifierProvider<WalletsNotifier, List<Wallet>>(
  (ref) => WalletsNotifier(ref.read(walletRepoProvider)),
);

class WalletsNotifier extends StateNotifier<List<Wallet>> {
  final WalletRepository _repo;
  WalletsNotifier(this._repo) : super(_repo.getActiveWallets());

  Future<void> create({
    required String name,
    required String emoji,
    required double monthlyBudget,
    WalletType type = WalletType.recurring,
    double? goalAmount,
    String? colorHex,
    String? description,
  }) async {
    await _repo.createWallet(
      name: name,
      emoji: emoji,
      monthlyBudget: monthlyBudget,
      type: type,
      goalAmount: goalAmount,
      colorHex: colorHex,
      description: description,
    );
    _refresh();
  }

  Future<void> update(Wallet wallet) async {
    await _repo.updateWallet(wallet);
    _refresh();
  }

  Future<void> delete(String id) async {
    await _repo.deleteWallet(id);
    _refresh();
  }

  Future<void> archive(String id) async {
    await _repo.archiveWallet(id);
    _refresh();
  }

  Future<void> resetMonthly() async {
    await _repo.resetMonthly();
    _refresh();
  }

  void _refresh() => state = _repo.getActiveWallets();
}

// Transactions
final transactionsProvider =
    StateNotifierProvider<TransactionNotifier, List<Transaction>>(
  (ref) => TransactionNotifier(ref.read(transactionRepoProvider)),
);

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  final TransactionRepository _repo;
  TransactionNotifier(this._repo) : super(_repo.getAll());

  Future<void> log({
    required String walletId,
    required double amount,
    required TransactionType type,
    required String description,
    String? emoji,
    String? note,
    DateTime? date,
  }) async {
    await _repo.log(
      walletId: walletId,
      amount: amount,
      type: type,
      description: description,
      emoji: emoji,
      note: note,
      date: date,
    );
    state = _repo.getAll();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = _repo.getAll();
  }

  List<Transaction> forWallet(String walletId) =>
      state.where((t) => t.walletId == walletId).toList();

  List<Transaction> thisMonth() {
    final now = DateTime.now();
    return state
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .toList();
  }
}

// Debts
final debtsProvider = StateNotifierProvider<DebtsNotifier, List<Debt>>(
  (ref) => DebtsNotifier(ref.read(debtRepoProvider)),
);

class DebtsNotifier extends StateNotifier<List<Debt>> {
  final DebtRepository _repo;
  DebtsNotifier(this._repo) : super(_repo.getActive());

  Future<void> create({
    required String name,
    required double balance,
    required double originalAmount,
    required double rate,
    required double emi,
    required int months,
  }) async {
    await _repo.create(
      name: name,
      principalBalance: balance,
      originalAmount: originalAmount,
      annualInterestRate: rate,
      monthlyEmi: emi,
      remainingMonths: months,
    );
    state = _repo.getActive();
  }

  Future<void> applyPayment(String debtId, double amount) async {
    await _repo.applyPayment(debtId, amount);
    state = _repo.getActive();
  }
}

// Goals
final goalsProvider = StateNotifierProvider<GoalsNotifier, List<FinancialGoal>>(
  (ref) => GoalsNotifier(ref.read(goalRepoProvider)),
);

class GoalsNotifier extends StateNotifier<List<FinancialGoal>> {
  final GoalRepository _repo;
  GoalsNotifier(this._repo) : super(_repo.getActive());

  Future<void> addProgress(String goalId, double amount) async {
    await _repo.addProgress(goalId, amount);
    state = _repo.getActive();
  }
}

// ============================================================
// DERIVED / COMPUTED PROVIDERS
// ============================================================

// Safe to allocate after obligations
final safeToAllocateProvider = Provider<double>((ref) {
  final profile = ref.watch(profileProvider);
  if (profile == null) return 0;
  return profile.safeToAllocate;
});

// Total allocated to wallets
final totalAllocatedProvider = Provider<double>((ref) {
  final wallets = ref.watch(walletsProvider);
  return wallets.fold(0.0, (sum, w) => sum + w.monthlyBudget);
});

// Unallocated buffer
final unallocatedProvider = Provider<double>((ref) {
  final safe = ref.watch(safeToAllocateProvider);
  final allocated = ref.watch(totalAllocatedProvider);
  return (safe - allocated).clamp(0.0, double.infinity);
});

// Emergency fund balance from accumulating goal
final emergencyFundProvider = Provider<FinancialGoal?>((ref) {
  final goals = ref.watch(goalsProvider);
  try {
    return goals.firstWhere((g) => g.type == GoalType.emergencyFund);
  } catch (_) {
    return null;
  }
});

// This month's transactions
final thisMonthTransactionsProvider = Provider<List<Transaction>>((ref) {
  final txNotifier = ref.watch(transactionsProvider.notifier);
  return txNotifier.thisMonth();
});

// Financial insights generated by the brain
final insightsProvider = Provider<List<FinancialInsight>>((ref) {
  final profile = ref.watch(profileProvider);
  final wallets = ref.watch(walletsProvider);
  final debts = ref.watch(debtsProvider);
  final transactions = ref.watch(thisMonthTransactionsProvider);
  final emergencyGoal = ref.watch(emergencyFundProvider);

  if (profile == null) return [];

  return FinancialBrain.generateInsights(
    profile: profile,
    wallets: wallets,
    debts: debts,
    recentTransactions: transactions,
    emergencyFundBalance: emergencyGoal?.currentAmount ?? 0,
    emergencyFundGoal: emergencyGoal?.targetAmount ?? 100000,
  );
});

// Emergency fund day coverage
final emergencyDayCoverageProvider = Provider<int>((ref) {
  final profile = ref.watch(profileProvider);
  final emergGoal = ref.watch(emergencyFundProvider);
  if (profile == null || emergGoal == null) return 0;

  return FinancialBrain.emergencyDayCoverage(
    emergencyBalance: emergGoal.currentAmount,
    monthlyEssentials: profile.totalObligations,
  );
});

// Financial health score
final healthScoreProvider = Provider<int>((ref) {
  final profile = ref.watch(profileProvider);
  final debts = ref.watch(debtsProvider);
  final emergGoal = ref.watch(emergencyFundProvider);
  final transactions = ref.watch(thisMonthTransactionsProvider);
  if (profile == null) return 60;

  final totalDebt = debts.fold(0.0, (s, d) => s + d.principalBalance);
  final discretionary = transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (s, t) => s + t.amount);

  return FinancialBrain.financialHealthScore(
    salary: profile.monthlySalary,
    totalDebt: totalDebt,
    emergencyFund: emergGoal?.currentAmount ?? 0,
    monthlyEssentials: profile.totalObligations,
    discretionarySpend: discretionary,
    totalSavings: emergGoal?.currentAmount ?? 0,
  );
});

// ============================================================
// SIMULATION STATE
// ============================================================

class SimulationState {
  final double extraPrepayment;
  final double discretionaryBudget;
  final double emergencyContribution;
  final double salaryIncrease;

  const SimulationState({
    this.extraPrepayment = 3000,
    this.discretionaryBudget = 12800,
    this.emergencyContribution = 5000,
    this.salaryIncrease = 10000,
  });

  SimulationState copyWith({
    double? extraPrepayment,
    double? discretionaryBudget,
    double? emergencyContribution,
    double? salaryIncrease,
  }) =>
      SimulationState(
        extraPrepayment: extraPrepayment ?? this.extraPrepayment,
        discretionaryBudget: discretionaryBudget ?? this.discretionaryBudget,
        emergencyContribution: emergencyContribution ?? this.emergencyContribution,
        salaryIncrease: salaryIncrease ?? this.salaryIncrease,
      );
}

final simulationProvider =
    StateNotifierProvider<SimulationNotifier, SimulationState>(
  (ref) => SimulationNotifier(),
);

class SimulationNotifier extends StateNotifier<SimulationState> {
  SimulationNotifier() : super(const SimulationState());

  void setExtraPrepayment(double v) =>
      state = state.copyWith(extraPrepayment: v);
  void setDiscretionary(double v) =>
      state = state.copyWith(discretionaryBudget: v);
  void setEmergencyContrib(double v) =>
      state = state.copyWith(emergencyContribution: v);
  void setSalaryIncrease(double v) =>
      state = state.copyWith(salaryIncrease: v);
}
