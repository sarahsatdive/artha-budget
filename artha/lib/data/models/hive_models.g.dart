// GENERATED CODE — would normally be produced by:
//   flutter pub run build_runner build
// Hand-written here for completeness since codegen isn't run in this environment.
// To regenerate properly in a real dev setup, delete this file, add the
// `part 'hive_models.g.dart';` directive to hive_models.dart, and run build_runner.

part of '../models/hive_models.dart';

class HiveWalletAdapter extends TypeAdapter<HiveWallet> {
  @override
  final int typeId = 0;

  @override
  HiveWallet read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveWallet()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..emoji = fields[2] as String
      ..monthlyBudget = fields[3] as double
      ..amountSpent = fields[4] as double
      ..type = fields[5] as String
      ..status = fields[6] as String
      ..colorHex = fields[7] as String?
      ..accumulatedBalance = fields[8] as double?
      ..goalAmount = fields[9] as double?
      ..endDate = fields[10] as DateTime?
      ..description = fields[11] as String?
      ..createdAt = fields[12] as DateTime
      ..lastModified = fields[13] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, HiveWallet obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.emoji)
      ..writeByte(3)..write(obj.monthlyBudget)
      ..writeByte(4)..write(obj.amountSpent)
      ..writeByte(5)..write(obj.type)
      ..writeByte(6)..write(obj.status)
      ..writeByte(7)..write(obj.colorHex)
      ..writeByte(8)..write(obj.accumulatedBalance)
      ..writeByte(9)..write(obj.goalAmount)
      ..writeByte(10)..write(obj.endDate)
      ..writeByte(11)..write(obj.description)
      ..writeByte(12)..write(obj.createdAt)
      ..writeByte(13)..write(obj.lastModified);
  }
}

class HiveTransactionAdapter extends TypeAdapter<HiveTransaction> {
  @override
  final int typeId = 1;

  @override
  HiveTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveTransaction()
      ..id = fields[0] as String
      ..walletId = fields[1] as String
      ..amount = fields[2] as double
      ..type = fields[3] as String
      ..description = fields[4] as String
      ..emoji = fields[5] as String?
      ..date = fields[6] as DateTime
      ..note = fields[7] as String?
      ..source = fields[8] as String;
  }

  @override
  void write(BinaryWriter writer, HiveTransaction obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.walletId)
      ..writeByte(2)..write(obj.amount)
      ..writeByte(3)..write(obj.type)
      ..writeByte(4)..write(obj.description)
      ..writeByte(5)..write(obj.emoji)
      ..writeByte(6)..write(obj.date)
      ..writeByte(7)..write(obj.note)
      ..writeByte(8)..write(obj.source);
  }
}

class HiveDebtAdapter extends TypeAdapter<HiveDebt> {
  @override
  final int typeId = 2;

  @override
  HiveDebt read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveDebt()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..principalBalance = fields[2] as double
      ..originalAmount = fields[3] as double
      ..annualInterestRate = fields[4] as double
      ..monthlyEmi = fields[5] as double
      ..remainingMonths = fields[6] as int
      ..status = fields[7] as String
      ..createdAt = fields[8] as DateTime;
  }

  @override
  void write(BinaryWriter writer, HiveDebt obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.principalBalance)
      ..writeByte(3)..write(obj.originalAmount)
      ..writeByte(4)..write(obj.annualInterestRate)
      ..writeByte(5)..write(obj.monthlyEmi)
      ..writeByte(6)..write(obj.remainingMonths)
      ..writeByte(7)..write(obj.status)
      ..writeByte(8)..write(obj.createdAt);
  }
}

class HiveObligationAdapter extends TypeAdapter<HiveObligation> {
  @override
  final int typeId = 3;

  @override
  HiveObligation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveObligation()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..monthlyAmount = fields[2] as double
      ..type = fields[3] as String
      ..debtId = fields[4] as String?
      ..isActive = fields[5] as bool;
  }

  @override
  void write(BinaryWriter writer, HiveObligation obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.monthlyAmount)
      ..writeByte(3)..write(obj.type)
      ..writeByte(4)..write(obj.debtId)
      ..writeByte(5)..write(obj.isActive);
  }
}

class HiveGoalAdapter extends TypeAdapter<HiveGoal> {
  @override
  final int typeId = 4;

  @override
  HiveGoal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveGoal()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..emoji = fields[2] as String
      ..targetAmount = fields[3] as double
      ..currentAmount = fields[4] as double
      ..monthlyContribution = fields[5] as double
      ..type = fields[6] as String
      ..targetDate = fields[7] as DateTime?
      ..isActive = fields[8] as bool;
  }

  @override
  void write(BinaryWriter writer, HiveGoal obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.emoji)
      ..writeByte(3)..write(obj.targetAmount)
      ..writeByte(4)..write(obj.currentAmount)
      ..writeByte(5)..write(obj.monthlyContribution)
      ..writeByte(6)..write(obj.type)
      ..writeByte(7)..write(obj.targetDate)
      ..writeByte(8)..write(obj.isActive);
  }
}

class HiveProfileAdapter extends TypeAdapter<HiveProfile> {
  @override
  final int typeId = 5;

  @override
  HiveProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveProfile()
      ..id = fields[0] as String
      ..userName = fields[1] as String
      ..monthlySalary = fields[2] as double
      ..obligationIds = (fields[3] as List).cast<String>()
      ..goalIds = (fields[4] as List).cast<String>()
      ..createdAt = fields[5] as DateTime
      ..updatedAt = fields[6] as DateTime;
  }

  @override
  void write(BinaryWriter writer, HiveProfile obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.userName)
      ..writeByte(2)..write(obj.monthlySalary)
      ..writeByte(3)..write(obj.obligationIds)
      ..writeByte(4)..write(obj.goalIds)
      ..writeByte(5)..write(obj.createdAt)
      ..writeByte(6)..write(obj.updatedAt);
  }
}
