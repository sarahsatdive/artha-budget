import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import '../../providers/app_providers.dart';

const _quickEmojis = ['🛒', '☕', '🍕', '🚌', '💊', '🎬', '👕', '💳'];

class LogExpenseSheet extends ConsumerStatefulWidget {
  final String walletId;
  final String walletName;

  const LogExpenseSheet({super.key, required this.walletId, required this.walletName});

  @override
  ConsumerState<LogExpenseSheet> createState() => _LogExpenseSheetState();
}

class _LogExpenseSheetState extends ConsumerState<LogExpenseSheet> {
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _emoji = _quickEmojis[0];

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final desc = _descCtrl.text.trim();
    if (amount <= 0 || desc.isEmpty) return;

    await ref.read(transactionsProvider.notifier).log(
          walletId: widget.walletId,
          amount: amount,
          type: TransactionType.expense,
          description: desc,
          emoji: _emoji,
        );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: ArthaColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text('Log Expense', style: Theme.of(context).textTheme.headlineLarge),
            Text('from ${widget.walletName}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),

            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                prefixText: '₹  ',
                hintText: '0',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(hintText: 'What was this for?'),
            ),
            const SizedBox(height: 16),

            Wrap(
              spacing: 8,
              children: _quickEmojis.map((e) {
                final selected = e == _emoji;
                return GestureDetector(
                  onTap: () => setState(() => _emoji = e),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected ? ArthaColors.sageDim : ArthaColors.cream,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selected ? ArthaColors.sage : ArthaColors.border, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(e, style: const TextStyle(fontSize: 18)),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(backgroundColor: ArthaColors.coral),
                child: const Text('Log Expense'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
