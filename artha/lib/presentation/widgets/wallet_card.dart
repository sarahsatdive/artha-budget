import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/entities.dart';

Color _progressColor(Wallet wallet) {
  final pct = wallet.percentageUsed;
  if (wallet.isOverBudget) return ArthaColors.coral;
  if (pct >= 75) return ArthaColors.gold;
  return ArthaColors.sage;
}

/// Horizontal-scroll dashboard wallet card
class WalletCardCompact extends StatelessWidget {
  final Wallet wallet;
  final VoidCallback onTap;

  const WalletCardCompact({super.key, required this.wallet, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _progressColor(wallet);
    final isSavingsType = wallet.type == WalletType.accumulating;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: ArthaRadius.lg,
          boxShadow: ArthaShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wallet.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 10),
            Text(
              wallet.name,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Text(
              ArthaFormat.rupees(isSavingsType ? wallet.monthlyBudget : wallet.remaining),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 20),
            ),
            Text(
              isSavingsType ? 'adding this month' : 'remaining',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: isSavingsType ? 1.0 : (wallet.percentageUsed / 100).clamp(0, 1),
                minHeight: 3,
                backgroundColor: ArthaColors.surface,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Add new wallet" trailing card for horizontal scroller
class AddWalletCardCompact extends StatelessWidget {
  final VoidCallback onTap;
  const AddWalletCardCompact({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        height: 150,
        decoration: BoxDecoration(
          borderRadius: ArthaRadius.lg,
          border: Border.all(color: ArthaColors.ink30, width: 1.5, style: BorderStyle.solid),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: ArthaColors.ink30, size: 28),
            const SizedBox(height: 8),
            Text('New Wallet', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

/// Grid-layout wallet card for the Wallets screen
class WalletGridCard extends StatelessWidget {
  final Wallet wallet;
  final VoidCallback onTap;

  const WalletGridCard({super.key, required this.wallet, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _progressColor(wallet);
    final isSavingsType = wallet.type == WalletType.accumulating;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: ArthaRadius.lg,
          boxShadow: ArthaShadows.sm,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -18,
              left: -18,
              right: -18,
              child: Container(height: 3, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(wallet.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 8),
                Text(
                  wallet.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Text(
                  ArthaFormat.rupees(isSavingsType ? wallet.monthlyBudget : wallet.remaining),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                Text(
                  isSavingsType ? 'adding this month' : 'remaining',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: isSavingsType ? 1.0 : (wallet.percentageUsed / 100).clamp(0, 1),
                    minHeight: 3,
                    backgroundColor: ArthaColors.surface,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isSavingsType
                      ? 'Saved: ${ArthaFormat.rupees(wallet.amountSpent)} total'
                      : '${ArthaFormat.rupees(wallet.amountSpent)} spent of ${ArthaFormat.rupees(wallet.monthlyBudget)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddWalletGridCard extends StatelessWidget {
  final VoidCallback onTap;
  const AddWalletGridCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          borderRadius: ArthaRadius.lg,
          border: Border.all(color: ArthaColors.ink30, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: ArthaColors.ink30, size: 32),
            const SizedBox(height: 6),
            Text('New Wallet', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
