import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/entities.dart';

/// A single calculated financial insight, shown on the dashboard
/// in compact form or on the Insights screen in full form.
class InsightCard extends StatelessWidget {
  final FinancialInsight insight;
  final bool expanded;
  final VoidCallback? onTap;

  const InsightCard({
    super.key,
    required this.insight,
    this.expanded = false,
    this.onTap,
  });

  Color get _accentColor {
    switch (insight.category) {
      case InsightCategory.debtImpact:
        return ArthaColors.sage;
      case InsightCategory.savings:
        return ArthaColors.gold;
      case InsightCategory.milestone:
        return ArthaColors.gold;
      case InsightCategory.spending:
        return ArthaColors.sage;
      case InsightCategory.cashflow:
        return ArthaColors.coral;
      case InsightCategory.forecast:
        return ArthaColors.sage;
    }
  }

  Color get _bgColor {
    switch (insight.category) {
      case InsightCategory.debtImpact:
      case InsightCategory.spending:
      case InsightCategory.forecast:
        return ArthaColors.sageDim;
      case InsightCategory.savings:
      case InsightCategory.milestone:
        return ArthaColors.goldLight;
      case InsightCategory.cashflow:
        return ArthaColors.coralLight;
    }
  }

  String get _categoryLabel {
    switch (insight.category) {
      case InsightCategory.debtImpact:
        return 'Debt Impact';
      case InsightCategory.savings:
        return 'Savings';
      case InsightCategory.milestone:
        return 'Milestone';
      case InsightCategory.spending:
        return 'Spending Health';
      case InsightCategory.cashflow:
        return 'Cash Flow';
      case InsightCategory.forecast:
        return 'Forecast';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!expanded) return _buildCompact(context);
    return _buildExpanded(context);
  }

  Widget _buildCompact(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: ArthaRadius.lg,
          boxShadow: ArthaShadows.sm,
          border: Border(left: BorderSide(color: _accentColor, width: 3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(insight.emoji, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _categoryLabel.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    insight.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: ArthaColors.ink,
                        ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpanded(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(insight.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_categoryLabel.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Text(insight.title, style: Theme.of(context).textTheme.headlineSmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            insight.body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ArthaColors.ink60),
          ),
          if (insight.impactMetrics != null && insight.impactMetrics!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: ArthaColors.surface,
                borderRadius: ArthaRadius.sm,
              ),
              child: Row(
                children: insight.impactMetrics!.entries.map((entry) {
                  return Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.key, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 2),
                        Text(
                          entry.value,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: _accentColor),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
