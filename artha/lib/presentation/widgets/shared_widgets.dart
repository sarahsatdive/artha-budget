import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/entities.dart';

/// Small 2x2 grid stat used on the dashboard ("This Month" section)
class StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final String sub;
  final Color? valueColor;
  final Color? subColor;

  const StatCard({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
    required this.sub,
    this.valueColor,
    this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: ArthaRadius.md,
        boxShadow: ArthaShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 18, color: valueColor ?? ArthaColors.ink),
          ),
          const SizedBox(height: 2),
          Text(sub, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: subColor ?? ArthaColors.ink60)),
        ],
      ),
    );
  }
}

/// Single transaction row used in recent activity lists
class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  final String walletName;
  final VoidCallback? onTap;

  const TransactionListItem({
    super.key,
    required this.transaction,
    required this.walletName,
    this.onTap,
  });

  bool get _isCredit =>
      transaction.type == TransactionType.income ||
      transaction.type == TransactionType.savingsContribution;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: ArthaColors.border)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ArthaColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(transaction.emoji ?? '💳', style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.description, style: Theme.of(context).textTheme.titleMedium),
                  Text(walletName, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              '${_isCredit ? '+' : '−'}${ArthaFormat.rupees(transaction.amount)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _isCredit ? ArthaColors.sage : ArthaColors.coral,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App-wide bottom nav bar
class ArthaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const ArthaBottomNav({super.key, required this.currentIndex, required this.onTap});

  static const _items = [
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.account_balance_wallet_rounded, label: 'Wallets'),
    (icon: Icons.lightbulb_rounded, label: 'Insights'),
    (icon: Icons.travel_explore_rounded, label: 'Simulate'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Row(
        children: List.generate(_items.length, (i) {
          final active = i == currentIndex;
          final item = _items[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Icon(
                    item.icon,
                    size: 22,
                    color: active ? ArthaColors.sage : ArthaColors.ink30,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: active ? ArthaColors.sage : ArthaColors.ink30,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Calm toast notification — used for in-app smart insights
class ArthaToast {
  static void show(BuildContext context, {required String message, String emoji = '💡'}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _ToastWidget(
        message: message,
        emoji: emoji,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final String emoji;
  final VoidCallback onDismiss;

  const _ToastWidget({required this.message, required this.emoji, required this.onDismiss});

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _controller.forward();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) _dismiss();
    });
  }

  void _dismiss() async {
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut)),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ArthaColors.ink,
              borderRadius: ArthaRadius.md,
              boxShadow: ArthaShadows.lg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.message,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                  ),
                ),
                GestureDetector(
                  onTap: _dismiss,
                  child: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
