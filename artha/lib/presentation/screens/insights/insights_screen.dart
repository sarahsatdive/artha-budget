import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import '../../providers/app_providers.dart';
import '../../widgets/insight_card.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  InsightCategory? _filter;

  static const _categories = [
    (null, 'All'),
    (InsightCategory.debtImpact, 'Debt'),
    (InsightCategory.savings, 'Savings'),
    (InsightCategory.spending, 'Spending'),
    (InsightCategory.forecast, 'Future'),
  ];

  @override
  Widget build(BuildContext context) {
    final allInsights = ref.watch(insightsProvider);
    final filtered = _filter == null
        ? allInsights
        : allInsights.where((i) => i.category == _filter).toList();

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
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
              Text(
                'Financial Brain',
                style: GoogleFonts.dmSerifDisplay(fontSize: 28, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'All insights calculated from your real numbers',
                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _categories.map((c) {
                    final selected = _filter == c.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = c.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: selected ? ArthaColors.sage : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            c.$2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : Colors.white.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      'No insights in this category yet. As you log spending and progress, the Financial Brain will surface more here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ArthaColors.ink60),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 16, bottom: 20),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => InsightCard(insight: filtered[i], expanded: true),
                ),
        ),
      ],
    );
  }
}
