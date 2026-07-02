import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/hive_models.dart';

const _uuid = Uuid();

// Box names
const String kWalletsBox      = 'wallets';
const String kTransactionsBox = 'transactions';
const String kDebtsBox        = 'debts';
const String kObligationsBox  = 'obligations';
const String kGoalsBox        = 'goals';
const String kProfileBox      = 'profile';

/// Low-level Hive access. Repositories talk to this — not screens.
class LocalDatasource {

  // ──────────────── INIT ────────────────
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HiveWalletAdapter());
    Hive.registerAdapter(HiveTransactionAdapter());
    Hive.registerAdapter(HiveDebtAdapter());
    Hive.registerAdapter(HiveObligationAdapter());
    Hive.registerAdapter(HiveGoalAdapter());
    Hive.registerAdapter(HiveProfileAdapter());

    await Future.wait([
      Hive.openBox<HiveWallet>(kWalletsBox),
      Hive.openBox<HiveTransaction>(kTransactionsBox),
      Hive.openBox<HiveDebt>(kDebtsBox),
      Hive.openBox<HiveObligation>(kObligationsBox),
      Hive.openBox<HiveGoal>(kGoalsBox),
      Hive.openBox<HiveProfile>(kProfileBox),
    ]);
  }

  // ──────────────── PROFILE ────────────────
  Box<HiveProfile> get _profileBox => Hive.box<HiveProfile>(kProfileBox);

  HiveProfile? getProfile() => _profileBox.values.isNotEmpty
      ? _profileBox.values.first
      : null;

  Future<void> saveProfile(HiveProfile profile) async {
    await _profileBox.clear();
    await _profileBox.put(profile.id, profile);
  }

  // ──────────────── WALLETS ────────────────
  Box<HiveWallet> get _walletsBox => Hive.box<HiveWallet>(kWalletsBox);

  List<HiveWallet> getWallets() => _walletsBox.values.toList();

  HiveWallet? getWallet(String id) => _walletsBox.get(id);

  Future<HiveWallet> createWallet({
    required String name,
    required String emoji,
    required double monthlyBudget,
    required String type,
    String? colorHex,
    double? goalAmount,
    DateTime? endDate,
    String? description,
  }) async {
    final wallet = HiveWallet()
      ..id = _uuid.v4()
      ..name = name
      ..emoji = emoji
      ..monthlyBudget = monthlyBudget
      ..amountSpent = 0
      ..type = type
      ..status = 'active'
      ..colorHex = colorHex
      ..goalAmount = goalAmount
      ..endDate = endDate
      ..description = description
      ..createdAt = DateTime.now()
      ..lastModified = DateTime.now();
    await _walletsBox.put(wallet.id, wallet);
    return wallet;
  }

  Future<void> updateWallet(HiveWallet wallet) async {
    wallet.lastModified = DateTime.now();
    await wallet.save();
  }

  Future<void> deleteWallet(String id) async {
    await _walletsBox.delete(id);
  }

  Future<void> archiveWallet(String id) async {
    final wallet = _walletsBox.get(id);
    if (wallet != null) {
      wallet.status = 'archived';
      wallet.lastModified = DateTime.now();
      await wallet.save();
    }
  }

  Future<void> addSpendingToWallet(String walletId, double amount) async {
    final wallet = _walletsBox.get(walletId);
    if (wallet != null) {
      wallet.amountSpent += amount;
      wallet.lastModified = DateTime.now();
      await wallet.save();
    }
  }

  Future<void> resetMonthlyWallets() async {
    for (final wallet in _walletsBox.values) {
      if (wallet.type == 'recurring') {
        wallet.amountSpent = 0;
        wallet.lastModified = DateTime.now();
        await wallet.save();
      }
    }
  }

  // ──────────────── TRANSACTIONS ────────────────
  Box<HiveTransaction> get _txBox => Hive.box<HiveTransaction>(kTransactionsBox);

  List<HiveTransaction> getAllTransactions() => _txBox.values.toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<HiveTransaction> getTransactionsForWallet(String walletId) =>
      _txBox.values.where((t) => t.walletId == walletId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<HiveTransaction> getTransactionsForMonth(int year, int month) =>
      _txBox.values
          .where((t) => t.date.year == year && t.date.month == month)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  Future<HiveTransaction> logTransaction({
    required String walletId,
    required double amount,
    required String type,
    required String description,
    String? emoji,
    String? note,
    String source = 'manual',
    DateTime? date,
  }) async {
    final tx = HiveTransaction()
      ..id = _uuid.v4()
      ..walletId = walletId
      ..amount = amount
      ..type = type
      ..description = description
      ..emoji = emoji
      ..date = date ?? DateTime.now()
      ..note = note
      ..source = source;
    await _txBox.put(tx.id, tx);

    // Update wallet spent amount if expense
    if (type == 'expense') {
      await addSpendingToWallet(walletId, amount);
    }
    return tx;
  }

  Future<void> deleteTransaction(String id) async {
    final tx = _txBox.get(id);
    if (tx != null) {
      // Reverse wallet effect
      if (tx.type == 'expense') {
        final wallet = _walletsBox.get(tx.walletId);
        if (wallet != null) {
          wallet.amountSpent = (wallet.amountSpent - tx.amount).clamp(0, double.infinity);
          await wallet.save();
        }
      }
      await _txBox.delete(id);
    }
  }

  // ──────────────── DEBTS ────────────────
  Box<HiveDebt> get _debtsBox => Hive.box<HiveDebt>(kDebtsBox);

  List<HiveDebt> getDebts() => _debtsBox.values.toList();

  Future<HiveDebt> createDebt({
    required String name,
    required double principalBalance,
    required double originalAmount,
    required double annualInterestRate,
    required double monthlyEmi,
    required int remainingMonths,
  }) async {
    final debt = HiveDebt()
      ..id = _uuid.v4()
      ..name = name
      ..principalBalance = principalBalance
      ..originalAmount = originalAmount
      ..annualInterestRate = annualInterestRate
      ..monthlyEmi = monthlyEmi
      ..remainingMonths = remainingMonths
      ..status = 'active'
      ..createdAt = DateTime.now();
    await _debtsBox.put(debt.id, debt);
    return debt;
  }

  Future<void> applyEmiPayment(String debtId, double payment) async {
    final debt = _debtsBox.get(debtId);
    if (debt != null) {
      final monthlyRate = debt.annualInterestRate / 100 / 12;
      final interestPortion = debt.principalBalance * monthlyRate;
      final principalPortion = payment - interestPortion;
      debt.principalBalance = (debt.principalBalance - principalPortion).clamp(0, double.infinity);
      debt.remainingMonths = (debt.remainingMonths - 1).clamp(0, 999);
      if (debt.principalBalance <= 0) debt.status = 'closed';
      await debt.save();
    }
  }

  // ──────────────── OBLIGATIONS ────────────────
  Box<HiveObligation> get _oblBox => Hive.box<HiveObligation>(kObligationsBox);

  List<HiveObligation> getObligations() => _oblBox.values.toList();

  Future<HiveObligation> createObligation({
    required String name,
    required double monthlyAmount,
    required String type,
    String? debtId,
  }) async {
    final obl = HiveObligation()
      ..id = _uuid.v4()
      ..name = name
      ..monthlyAmount = monthlyAmount
      ..type = type
      ..debtId = debtId
      ..isActive = true;
    await _oblBox.put(obl.id, obl);
    return obl;
  }

  Future<void> deleteObligation(String id) async => await _oblBox.delete(id);

  // ──────────────── GOALS ────────────────
  Box<HiveGoal> get _goalsBox => Hive.box<HiveGoal>(kGoalsBox);

  List<HiveGoal> getGoals() => _goalsBox.values.toList();

  Future<HiveGoal> createGoal({
    required String name,
    required String emoji,
    required double targetAmount,
    required double monthlyContribution,
    required String type,
    DateTime? targetDate,
  }) async {
    final goal = HiveGoal()
      ..id = _uuid.v4()
      ..name = name
      ..emoji = emoji
      ..targetAmount = targetAmount
      ..currentAmount = 0
      ..monthlyContribution = monthlyContribution
      ..type = type
      ..targetDate = targetDate
      ..isActive = true;
    await _goalsBox.put(goal.id, goal);
    return goal;
  }

  Future<void> updateGoalProgress(String goalId, double addedAmount) async {
    final goal = _goalsBox.get(goalId);
    if (goal != null) {
      goal.currentAmount += addedAmount;
      if (goal.currentAmount >= goal.targetAmount) goal.isActive = false;
      await goal.save();
    }
  }

  // ──────────────── SEED DATA ────────────────
  Future<void> seedDemoData() async {
    if (_profileBox.isNotEmpty) return; // Already seeded

    // Profile
    final profile = HiveProfile()
      ..id = _uuid.v4()
      ..userName = 'Priya'
      ..monthlySalary = 85000
      ..obligationIds = []
      ..goalIds = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
    await _profileBox.put(profile.id, profile);

    // Obligations
    await createObligation(name: 'Rent', monthlyAmount: 14000, type: 'rent');
    await createObligation(name: 'Education Loan EMI', monthlyAmount: 8500, type: 'emi');

    // Debts
    await createDebt(
      name: 'Education Loan',
      principalBalance: 380000,
      originalAmount: 600000,
      annualInterestRate: 9.5,
      monthlyEmi: 8500,
      remainingMonths: 46,
    );

    // Wallets
    await createWallet(name: 'Weekends', emoji: '🍕', monthlyBudget: 7000, type: 'recurring', colorHex: '#7C9E8C');
    await createWallet(name: 'Random Kharcha', emoji: '🌀', monthlyBudget: 5800, type: 'recurring', colorHex: '#C9A84C');
    await createWallet(name: 'Emergency Fund', emoji: '🏥', monthlyBudget: 5000, type: 'accumulating', goalAmount: 100000);
    await createWallet(name: 'Student Loan Kill', emoji: '🎯', monthlyBudget: 5000, type: 'recurring', colorHex: '#E8836A');
    await createWallet(name: 'Family', emoji: '👨‍👩‍👧', monthlyBudget: 7300, type: 'recurring');
    await createWallet(name: 'Trip Fund', emoji: '🌴', monthlyBudget: 4000, type: 'accumulating', goalAmount: 20000);

    // Seed some spending
    final wallets = _walletsBox.values.toList();
    if (wallets.isNotEmpty) {
      final weekendsId = wallets.firstWhere((w) => w.name == 'Weekends').id;
      final randomId   = wallets.firstWhere((w) => w.name == 'Random Kharcha').id;
      final familyId   = wallets.firstWhere((w) => w.name == 'Family').id;

      await logTransaction(walletId: weekendsId, amount: 1240, type: 'expense', description: 'Dinner with friends', emoji: '🍕', date: DateTime.now().subtract(const Duration(days: 1)));
      await logTransaction(walletId: weekendsId, amount: 560, type: 'expense', description: 'Movie night', emoji: '🎬', date: DateTime.now().subtract(const Duration(days: 4)));
      await logTransaction(walletId: randomId, amount: 890, type: 'expense', description: 'BigBasket groceries', emoji: '🛒', date: DateTime.now().subtract(const Duration(days: 2)));
      await logTransaction(walletId: randomId, amount: 380, type: 'expense', description: 'Blue Tokai Coffee', emoji: '☕', date: DateTime.now().subtract(const Duration(days: 5)));
      await logTransaction(walletId: randomId, amount: 250, type: 'expense', description: 'Rapido ride', emoji: '🚌', date: DateTime.now().subtract(const Duration(days: 6)));
      await logTransaction(walletId: randomId, amount: 620, type: 'expense', description: 'Pharmacy', emoji: '💊', date: DateTime.now().subtract(const Duration(days: 9)));
      await logTransaction(walletId: familyId, amount: 1300, type: 'expense', description: 'Sent home', emoji: '💸', date: DateTime.now().subtract(const Duration(days: 3)));
    }

    // Emergency fund goal
    await createGoal(
      name: 'Emergency Cushion',
      emoji: '🛡️',
      targetAmount: 100000,
      monthlyContribution: 5000,
      type: 'emergencyFund',
    );
    await updateGoalProgress(_goalsBox.values.first.id, 22400);
  }
}
