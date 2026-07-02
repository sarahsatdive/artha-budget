import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import '../../providers/app_providers.dart';

class OnboardingFlow extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  const OnboardingFlow({super.key, required this.onComplete});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final _nameController = TextEditingController(text: '');
  final _salaryController = TextEditingController(text: '');
  final List<_DraftObligation> _obligations = [];

  void _next() {
    if (_currentPage < 3) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }

  void _finish() async {
    final name = _nameController.text.isEmpty ? 'Friend' : _nameController.text;
    final salary = double.tryParse(_salaryController.text) ?? 50000;

    await ref.read(profileProvider.notifier).saveProfile(name: name, salary: salary);

    final oblRepo = ref.read(obligationRepoProvider);
    for (final obl in _obligations) {
      await oblRepo.create(name: obl.name, monthlyAmount: obl.amount);
    }

    widget.onComplete();
  }

  void _addObligation() {
    showDialog(
      context: context,
      builder: (ctx) => _AddObligationDialog(
        onAdd: (name, amount) {
          setState(() => _obligations.add(_DraftObligation(name, amount)));
        },
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ArthaColors.darkBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ArthaColors.darkBg, ArthaColors.darkBg2, Color(0xFF1E2D3A)],
          ),
        ),
        child: SafeArea(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [
              _WelcomePage(onContinue: _next),
              _IncomePage(
                nameController: _nameController,
                salaryController: _salaryController,
                onContinue: _next,
              ),
              _ObligationsPage(
                obligations: _obligations,
                onAdd: _addObligation,
                onRemove: (i) => setState(() => _obligations.removeAt(i)),
                onContinue: _next,
              ),
              _WalletSuggestionPage(onFinish: _finish),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraftObligation {
  final String name;
  final double amount;
  _DraftObligation(this.name, this.amount);
}

// ============================================================
// PAGE 1: WELCOME
// ============================================================
class _WelcomePage extends StatelessWidget {
  final VoidCallback onContinue;
  const _WelcomePage({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🪷', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Artha',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Your Financial Companion',
            style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5), letterSpacing: 0.5),
          ),
          const SizedBox(height: 48),
          Text(
            "Not a budgeting app.\nNot a spreadsheet.\nA calm, intelligent way to\nunderstand your money.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7), height: 1.7),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onContinue,
              child: const Text("Let's begin →"),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No bank linking required to start',
            style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.3)),
          ),
          const SizedBox(height: 32),
          const _ProgressDots(current: 0, total: 4),
        ],
      ),
    );
  }
}

// ============================================================
// PAGE 2: INCOME
// ============================================================
class _IncomePage extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController salaryController;
  final VoidCallback onContinue;

  const _IncomePage({
    required this.nameController,
    required this.salaryController,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Artha', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: 32),
          _StepLabel('Step 1 of 3 — Income'),
          const SizedBox(height: 16),
          Text(
            "What's your monthly take-home?",
            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 28, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            "We use this to calculate what's safe to spend, save, and allocate — honestly, not optimistically.",
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.55), height: 1.6),
          ),
          const SizedBox(height: 36),
          _DarkFieldLabel('Monthly take-home salary'),
          const SizedBox(height: 8),
          _DarkTextField(
            controller: salaryController,
            hint: '85,000',
            prefix: '₹',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          _DarkFieldLabel('Your name (optional)'),
          const SizedBox(height: 8),
          _DarkTextField(controller: nameController, hint: 'Priya'),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: onContinue, child: const Text('Continue →')),
          ),
          const SizedBox(height: 24),
          const _ProgressDots(current: 1, total: 4),
        ],
      ),
    );
  }
}

// ============================================================
// PAGE 3: OBLIGATIONS
// ============================================================
class _ObligationsPage extends StatelessWidget {
  final List<_DraftObligation> obligations;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onContinue;

  const _ObligationsPage({
    required this.obligations,
    required this.onAdd,
    required this.onRemove,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Artha', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: 32),
          _StepLabel('Step 2 of 3 — Obligations'),
          const SizedBox(height: 16),
          Text(
            'What goes out every month?',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 28, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            "EMIs, rent, loans, or any fixed monthly commitment. We'll account for these before calculating your free allocation.",
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.55), height: 1.6),
          ),
          const SizedBox(height: 28),
          ...obligations.asMap().entries.map((entry) {
            final i = entry.key;
            final obl = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(obl.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                  ),
                  Text(
                    '₹${obl.amount.toStringAsFixed(0)}',
                    style: const TextStyle(color: ArthaColors.sageLight, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => onRemove(i),
                    child: Icon(Icons.close_rounded, size: 18, color: Colors.white.withOpacity(0.4)),
                  ),
                ],
              ),
            );
          }),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                '+ Add another obligation',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: onContinue, child: const Text('Continue →')),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onContinue,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white.withOpacity(0.7),
                side: BorderSide(color: Colors.white.withOpacity(0.2)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Skip for now'),
            ),
          ),
          const SizedBox(height: 24),
          const _ProgressDots(current: 2, total: 4),
        ],
      ),
    );
  }
}

// ============================================================
// PAGE 4: WALLET SUGGESTIONS
// ============================================================
class _WalletSuggestionPage extends ConsumerStatefulWidget {
  final VoidCallback onFinish;
  const _WalletSuggestionPage({required this.onFinish});

  @override
  ConsumerState<_WalletSuggestionPage> createState() => _WalletSuggestionPageState();
}

class _WalletSuggestionPageState extends ConsumerState<_WalletSuggestionPage> {
  final Set<String> _selected = {'Student Loan Kill'};

  static const _suggestions = [
    ('🏥', 'Emergency Cushion'),
    ('🎯', 'Student Loan Kill'),
    ('👨‍👩‍👧', 'Family'),
    ('🌴', 'Trip Fund'),
    ('🍕', 'Weekends'),
    ('🌀', 'Random Kharcha'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Artha', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 24)),
          const SizedBox(height: 32),
          _StepLabel('Step 3 of 3 — Your Money Wallets'),
          const SizedBox(height: 16),
          Text(
            'What matters to you right now?',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontSize: 28, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            'These are your money buckets — not categories. Name them however feels right to you.',
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.55), height: 1.6),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions.map((s) {
              final selected = _selected.contains(s.$2);
              return GestureDetector(
                onTap: () => setState(() {
                  if (selected) {
                    _selected.remove(s.$2);
                  } else {
                    _selected.add(s.$2);
                  }
                }),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 56 - 8) / 2,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? ArthaColors.sageLight : Colors.white.withOpacity(0.1),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    '${selected ? '✓ ' : ''}${s.$1} ${s.$2}',
                    style: TextStyle(
                      color: selected ? ArthaColors.sageLight : Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _finishSetup(context),
              child: const Text('Set up my wallets →'),
            ),
          ),
          const SizedBox(height: 24),
          const _ProgressDots(current: 3, total: 4),
        ],
      ),
    );
  }

  void _finishSetup(BuildContext context) async {
    final emojiMap = Map.fromEntries(_suggestions.map((s) => MapEntry(s.$2, s.$1)));
    final walletsNotifier = ref.read(walletsProvider.notifier);

    for (final name in _selected) {
      final isAccumulating = name.contains('Emergency') || name.contains('Trip');
      await walletsNotifier.create(
        name: name,
        emoji: emojiMap[name] ?? '✨',
        monthlyBudget: isAccumulating ? 5000 : 4000,
        type: isAccumulating ? WalletType.accumulating : WalletType.recurring,
        goalAmount: isAccumulating ? (name.contains('Emergency') ? 100000 : 20000) : null,
      );
    }
    widget.onFinish();
  }
}

// ============================================================
// SHARED PIECES
// ============================================================
class _StepLabel extends StatelessWidget {
  final String text;
  const _StepLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: ArthaColors.sageLight,
      ),
    );
  }
}

class _DarkFieldLabel extends StatelessWidget {
  final String text;
  const _DarkFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.6)),
    );
  }
}

class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? prefix;
  final TextInputType? keyboardType;

  const _DarkTextField({
    required this.controller,
    required this.hint,
    this.prefix,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        prefixText: prefix,
        prefixStyle: const TextStyle(color: ArthaColors.sageLight, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthaColors.sageLight),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? ArthaColors.sageLight : Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

class _AddObligationDialog extends StatefulWidget {
  final void Function(String name, double amount) onAdd;
  const _AddObligationDialog({required this.onAdd});

  @override
  State<_AddObligationDialog> createState() => _AddObligationDialogState();
}

class _AddObligationDialogState extends State<_AddObligationDialog> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ArthaColors.darkBg2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Obligation', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _DarkTextField(controller: _nameCtrl, hint: 'e.g. Car EMI, Rent'),
            const SizedBox(height: 12),
            _DarkTextField(controller: _amountCtrl, hint: '5,000', prefix: '₹', keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final name = _nameCtrl.text.trim();
                  final amount = double.tryParse(_amountCtrl.text) ?? 0;
                  if (name.isNotEmpty && amount > 0) {
                    widget.onAdd(name, amount);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
