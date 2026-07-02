import '../entities/entities.dart';

/// Smart Notification Engine — stubs safely for first APK build.
/// Full implementation activates once flutter_local_notifications
/// Android channel setup is complete.
class SmartNotificationEngine {
  static Future<void> initialize() async {
    // No-op for initial build. Wire up flutter_local_notifications here
    // once google-services / notification channels are configured.
  }

  static Future<void> evaluateAndNotify({
    required FinancialProfile profile,
    required List<Wallet> wallets,
    required List<Debt> debts,
    required List<Transaction> recentTransactions,
    required double emergencyFundBalance,
    required double emergencyFundGoal,
  }) async {
    // No-op stub — insights surface inside the app via insightsProvider.
  }
}
