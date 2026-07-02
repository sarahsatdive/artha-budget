import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/entities.dart';
import '../../providers/app_providers.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/wallet_card.dart';
import '../../widgets/debt_progress_card.dart';
import '../../widgets/shared_widgets.dart';
import '../wallets/wallet_detail_screen.dart';
import '../wallets/add_wallet_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onSeeAllWallets;
  final VoidCallback onSeeAllInsights;

  const DashboardScreen({
    super.key,
    required this.onSeeAllWallets,
    required this.onSeeAllInsights,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final wallets = ref.watch(walletsProvider);
    final debts = ref.watch(debtsProvider);
    final insights = ref.watch(insightsProvider);
    final transactions = ref.watch(transactionsProvider);
    final safeToAllocate = ref.watch(safeToAllocateProvider);
    final totalAllocated = ref.watch(totalAllocatedProvider);
    final unallocated = ref.watch(unallocatedProvider);
    final emergencyDays = ref.watch(emergencyDayCoverageProvider);
    final emergencyGoal = ref.watch(emergencyFundProvider);

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final recentTx = transactions.take(3).toList();
    final allocatedPct = safeToAllocate > 0 ? (totalAllocated / safeToAllocate * 100).clamp(0, 100) : 0.0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DashboardHeader(
            userName: profile.userName,
            safeToAllocate: safeToAllocate,
            salary: profile.monthlySalary,
            totalAllocated: totalAllocated,
            unallocated: unallocated,
            allocatedPct: allocatedPct,
          ),

          // This Month stats
          _SectionHeader(title: 'This Month'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  emoji: '🛡️',
                  label: 'Emergency Cushion',
                  value: ArthaFormat.rupees(emergencyGoal?.currentAmount ?? 0),
                  sub: '≈ $emergencyDays days coverage',
                  valueColor: ArthaColors.gold,
                ),
                StatCard(
                  emoji: '📉',
                  label: 'Debt Remaining',
                  value: debts.isNotEmpty
                      ? ArthaFormat.compact(debts.fold(0.0, (s, d) => s + d.principalBalance))
                      : '₹0',
                  sub: debts.isNotEmpty ? '↓ ${ArthaFormat.rupees(debts.first.monthlyEmi)} this month' : 'No active debt',
                  subColor: ArthaColors.sage,
                ),
                StatCard(
                  emoji: '💸',
                  label: 'Spent So Far',
                  value: ArthaFormat.rupees(
                      ref.watch(thisMonthTransactionsProvider).where((t) => t.type == TransactionType.expense).fold(0.0, (s, t) => s + t.amount)),
                  sub: 'of ${ArthaFormat.rupees(totalAllocated)} allocated',
                ),
                StatCard(
                  emoji: '🏁',
                  label: 'Loan-Free In',
                  value: debts.isNotEmpty ? ArthaFormat.monthsToReadable(debts.first.remainingMonths) : '—',
                  sub: debts.isNotEmpty ? 'at current pace' : 'No active debt',
                  valueColor: ArthaColors.sage,
                ),
              ],
            ),
          ),

          // Wallets
          _SectionHeader(title: 'Your Wallets', actionLabel: 'See all', onAction: onSeeAllWallets),
          SizedBox(
            height: 150,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ...wallets.map((w) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: WalletCardCompact(
                        wallet: w,
                        onTap: () => _openWalletDetail(context, w),
                      ),
                    )),
                AddWalletCardCompact(onTap: () => _openAddWallet(context, ref)),
              ],
            ),
          ),

          // Insights
          _SectionHeader(title: 'Financial Brain', actionLabel: 'All insights', onAction: onSeeAllInsights),
          ...insights.take(3).map((insight) => InsightCard(
                insight: insight,
                onTap: onSeeAllInsights,
              )),

          // Debt Progress
          if (debts.isNotEmpty) ...[
            _SectionHeader(title: 'Debt Progress'),
            ...debts.map((d) => DebtProgressCard(debt: d)),
          ],

          // Recent transactions
          _SectionHeader(title: 'Recent'),
          ...recentTx.map((tx) {
            final wallet = wallets.firstWhere(
              (w) => w.id == tx.walletId,
              orElse: () => Wallet(
                id: '',
                name: 'Income',
                emoji: '💰',
                monthlyBudget: 0,
                type: WalletType.recurring,
                status: WalletStatus.active,
                createdAt: DateTime.now(),
              ),
            );
            return TransactionListItem(transaction: tx, walletName: wallet.name);
          }),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _openWalletDetail(BuildContext context, Wallet wallet) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WalletDetailScreen(walletId: wallet.id)),
    );
  }

  void _openAddWallet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddWalletSheet(),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String userName;
  final double safeToAllocate;
  final double salary;
  final double totalAllocated;
  final double unallocated;
  final double allocatedPct;

  const _DashboardHeader({
    required this.userName,
    required this.safeToAllocate,
    required this.salary,
    required this.totalAllocated,
    required this.unallocated,
    required this.allocatedPct,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ArthaColors.darkBg, ArthaColors.darkBg2],
        ),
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
                    Text(_greeting, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5))),
                    const SizedBox(height: 2),
                    Text(
                      '$userName 👋',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: ArthaColors.sage,
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: ArthaRadius.xl,
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAFE TO ALLOCATE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1, color: Colors.white.withOpacity(0.45)),
                ),
                const SizedBox(height: 8),
                Text(
                  ArthaFormat.rupees(safeToAllocate),
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 44,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'of ${ArthaFormat.rupees(salary)} after fixed commitments',
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5)),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (allocatedPct / 100).clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation(ArthaColors.sageLight),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Allocated: ${ArthaFormat.rupees(totalAllocated)}',
                        style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
                    Text('Unallocated: ${ArthaFormat.rupees(unallocated)}',
                        style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title.toUpperCase(), style: Theme.of(context).textTheme.titleSmall),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ArthaColors.sage),
              ),
            ),
        ],
      ),
    );
  }
}
