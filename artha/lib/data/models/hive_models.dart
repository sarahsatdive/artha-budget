import 'package:hive/hive.dart';

part 'hive_models.g.dart';

// ============================================================
// HIVE TYPE IDs (never change these once set)
// ============================================================
// 0 = HiveWallet
// 1 = HiveTransaction
// 2 = HiveDebt
// 3 = HiveObligation
// 4 = HiveGoal
// 5 = HiveProfile

@HiveType(typeId: 0)
class HiveWallet extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String name;
  @HiveField(2) late String emoji;
  @HiveField(3) late double monthlyBudget;
  @HiveField(4) late double amountSpent;
  @HiveField(5) late String type;          // WalletType name
  @HiveField(6) late String status;        // WalletStatus name
  @HiveField(7) String? colorHex;
  @HiveField(8) double? accumulatedBalance;
  @HiveField(9) double? goalAmount;
  @HiveField(10) DateTime? endDate;
  @HiveField(11) String? description;
  @HiveField(12) late DateTime createdAt;
  @HiveField(13) DateTime? lastModified;
}

@HiveType(typeId: 1)
class HiveTransaction extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String walletId;
  @HiveField(2) late double amount;
  @HiveField(3) late String type;         // TransactionType name
  @HiveField(4) late String description;
  @HiveField(5) String? emoji;
  @HiveField(6) late DateTime date;
  @HiveField(7) String? note;
  @HiveField(8) late String source;       // PaymentSource name
}

@HiveType(typeId: 2)
class HiveDebt extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String name;
  @HiveField(2) late double principalBalance;
  @HiveField(3) late double originalAmount;
  @HiveField(4) late double annualInterestRate;
  @HiveField(5) late double monthlyEmi;
  @HiveField(6) late int remainingMonths;
  @HiveField(7) late String status;       // DebtStatus name
  @HiveField(8) late DateTime createdAt;
}

@HiveType(typeId: 3)
class HiveObligation extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String name;
  @HiveField(2) late double monthlyAmount;
  @HiveField(3) late String type;
  @HiveField(4) String? debtId;
  @HiveField(5) late bool isActive;
}

@HiveType(typeId: 4)
class HiveGoal extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String name;
  @HiveField(2) late String emoji;
  @HiveField(3) late double targetAmount;
  @HiveField(4) late double currentAmount;
  @HiveField(5) late double monthlyContribution;
  @HiveField(6) late String type;
  @HiveField(7) DateTime? targetDate;
  @HiveField(8) late bool isActive;
}

@HiveType(typeId: 5)
class HiveProfile extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String userName;
  @HiveField(2) late double monthlySalary;
  @HiveField(3) late List<String> obligationIds;
  @HiveField(4) late List<String> goalIds;
  @HiveField(5) late DateTime createdAt;
  @HiveField(6) late DateTime updatedAt;
}
