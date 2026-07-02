import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/entities.dart';
import '../../providers/app_providers.dart';
import '../../widgets/shared_widgets.dart';
import 'log_expense_sheet.dart';

class WalletDetailScreen extends ConsumerWidget {
  final String walletId;
  const WalletDetailScreen({super.key, required this.walletId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(walletsProvider);
    final wallet = wallets.firstWhere(
      (w) => w.id == walletId,
      orElse: () => wallets.first,
    );
    final transactions = ref.watch(transactionsProvider.notifier).forWallet(walletId);
    final pct = wallet.percentageUsed.clamp(0, 100);
    final isSavings = wallet.type == WalletType.accumulating;

    return Scaffold(
      backgroundColor: ArthaColors.surface,
      body: Column(
        children: [
          Container(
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
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white.withOpacity(0.6)),
                      const SizedBox(width: 6),
                      Text('Back', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(wallet.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(height: 10),
                Text(
                  wallet.name,
                  style: GoogleFonts.dmSerifDisplay(fontSize: 28, color: Colors.white),
                ),
                Text(
                  ArthaFormat.rupees(isSavings ? wallet.monthlyBudget : wallet.remaining),
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                Text(
                  isSavings
                      ? 'adding this month'
                      : 'remaining of ${ArthaFormat.rupees(wallet.monthlyBudget)} allocated',
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5)),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        _ActionButton(
                          icon: Icons.remove_circle_outline_rounded,
                          label: 'Log Expense',
                          onTap: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => LogExpenseSheet(walletId: wallet.id, walletName: wallet.name),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _ActionButton(
                          icon: Icons.add_circle_outline_rounded,
                          label: 'Add Funds',
                          onTap: () => _showAddFunds(context, ref, wallet),
                        ),
                        const SizedBox(width: 10),
                        _ActionButton(
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                          onTap: () => _showEdit(context, ref, wallet),
                        ),
                        const SizedBox(width: 10),
                        _ActionButton(
                          icon: Icons.archive_outlined,
                          label: 'Archive',
                          onTap: () async {
                            await ref.read(walletsProvider.notifier).archive(wallet.id);
                            if (context.mounted) Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: ArthaRadius.lg,
                        boxShadow: ArthaShadows.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Allocated', style: Theme.of(context).textTheme.bodySmall),
                                    Text(ArthaFormat.rupees(wallet.monthlyBudget), style: Theme.of(context).textTheme.headlineSmall),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text('Spent', style: Theme.of(context).textTheme.bodySmall),
                                    Text(ArthaFormat.rupees(wallet.amountSpent), style: Theme.of(context).textTheme.headlineSmall),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('Remaining', style: Theme.of(context).textTheme.bodySmall),
                                    Text(
                                      ArthaFormat.rupees(wallet.remaining),
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: ArthaColors.sage),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (pct / 100).clamp(0, 1).toDouble(),
                              minHeight: 8,
                              backgroundColor: ArthaColors.surface,
                              valueColor: AlwaysStoppedAnimation(
                                wallet.isOverBudget ? ArthaColors.coral : ArthaColors.sage,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _buildInsightText(wallet, pct.toDouble()),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Text('THIS MONTH\'S ACTIVITY', style: Theme.of(context).textTheme.titleSmall),
                  ),

                  if (transactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Center(
                        child: Text('No transactions logged yet.', style: Theme.of(context).textTheme.bodySmall),
                      ),
                    )
                  else
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: ArthaRadius.lg,
                        boxShadow: ArthaShadows.sm,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: transactions
                            .map((tx) => TransactionListItem(transaction: tx, walletName: wallet.name))
                            .toList(),
                      ),
                    ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildInsightText(Wallet wallet, double pct) {
    final pctLeft = 100 - pct;
    if (wallet.type == WalletType.accumulating) {
      return 'This is a savings wallet — funds here accumulate over time rather than reset.';
    }
    if (pctLeft > 60) {
      return "You've used ${pct.round()}% of this wallet. You're in a comfortable position this month.";
    } else if (pctLeft > 30) {
      return "You've used ${pct.round()}% of this wallet. At this pace, you'll have a small surplus by month end.";
    } else if (pctLeft > 0) {
      return "You've used ${pct.round()}% of this wallet. Spending is manageable, though keeping an eye on remaining balance is worthwhile.";
    } else {
      return 'This wallet is fully used for the month. Any additional spending here will come from your unallocated funds.';
    }
  }

  void _showAddFunds(BuildContext context, WidgetRef ref, Wallet wallet) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Funds to ${wallet.name}', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: '₹  ', hintText: '1,000'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final amount = double.tryParse(controller.text) ?? 0;
                    if (amount > 0) {
                      await ref.read(transactionsProvider.notifier).log(
                            walletId: wallet.id,
                            amount: amount,
                            type: TransactionType.savingsContribution,
                            description: 'Added to ${wallet.name}',
                            emoji: wallet.emoji,
                          );
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEdit(BuildContext context, WidgetRef ref, Wallet wallet) {
    final nameCtrl = TextEditingController(text: wallet.name);
    final budgetCtrl = TextEditingController(text: wallet.monthlyBudget.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Wallet', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(
                controller: budgetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: '₹  ', labelText: 'Monthly Budget'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final updated = wallet.copyWith(
                      name: nameCtrl.text.trim().isEmpty ? wallet.name : nameCtrl.text.trim(),
                      monthlyBudget: double.tryParse(budgetCtrl.text) ?? wallet.monthlyBudget,
                    );
                    await ref.read(walletsProvider.notifier).update(updated);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: ArthaRadius.md,
            border: Border.all(color: ArthaColors.border, width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: ArthaColors.ink60),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ArthaColors.ink60)),
            ],
          ),
        ),
      ),
    );
  }
}
