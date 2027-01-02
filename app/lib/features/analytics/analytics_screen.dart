import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(reportKindProvider);
    final memberId = ref.watch(reportMemberProvider);
    final anchor = ref.watch(selectedDateProvider);
    final range = rangeFor(kind, anchor);
    final args = (start: range.start, end: range.end, memberId: memberId);
    final summaryAsync = ref.watch(analyticsProvider(args));
    final members = ref.watch(membersProvider).value ?? const <Member>[];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'analytics.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'analytics.subtitle'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          _RangeBar(kind: kind, anchor: anchor),
          if (members.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: DropdownButtonFormField<String?>(
                initialValue: memberId,
                decoration: InputDecoration(
                  labelText: t(context, 'analytics.member'),
                ),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(t(context, 'analytics.everyoneGroup')),
                  ),
                  ...members
                      .where((m) => m.isActive)
                      .map(
                        (m) => DropdownMenuItem<String?>(
                          value: m.memberId,
                          child: Text(m.displayName),
                        ),
                      ),
                ],
                onChanged: (value) =>
                    ref.read(reportMemberProvider.notifier).set(value),
              ),
            ),
          AsyncView<AnalyticsSummary>(
            value: summaryAsync,
            data: (summary) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _SummaryGrid(summary: summary),
                const SizedBox(height: 12),
                PaperSection(
                  title: t(context, 'analytics.trend'),
                  child: PremiumCard(
                    child: SizedBox(
                      height: 200,
                      child: _TrendChart(summary: summary),
                    ),
                  ),
                ),
                PaperSection(
                  title: t(context, 'analytics.improvement'),
                  child: PremiumCard(
                    child: SizedBox(
                      height: 180,
                      child: _ImprovementChart(summary: summary),
                    ),
                  ),
                ),
                PaperSection(
                  title: t(context, 'analytics.byCategory'),
                  child: PremiumCard(child: _CategoryBars(summary: summary)),
                ),
                PaperSection(
                  title: t(context, 'analytics.performance'),
                  child: _Performance(summary: summary),
                ),
                if (summary.memberStats.length > 1)
                  PaperSection(
                    title: t(context, 'analytics.byMember'),
                    child: _MemberBars(summary: summary),
                  ),
                PaperSection(
                  title: t(context, 'analytics.amolDetails'),
                  child: _HabitList(summary: summary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeBar extends ConsumerWidget {
  const _RangeBar({required this.kind, required this.anchor});

  final ReportKind kind;
  final DateTime anchor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = rangeFor(kind, anchor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SegmentedButton<ReportKind>(
          segments: ReportKind.values
              .map(
                (k) => ButtonSegment(
                  value: k,
                  label: Text(reportKindLabel(k, AppLanguage.of(context))),
                ),
              )
              .toList(),
          selected: <ReportKind>{kind},
          onSelectionChanged: (s) =>
              ref.read(reportKindProvider.notifier).set(s.first),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            IconButton(
              onPressed: () => ref
                  .read(selectedDateProvider.notifier)
                  .set(_shift(kind, anchor, -1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${dateIn(context, range.start)} — ${dateIn(context, range.end)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            IconButton(
              onPressed: () => ref
                  .read(selectedDateProvider.notifier)
                  .set(_shift(kind, anchor, 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  DateTime _shift(ReportKind kind, DateTime anchor, int direction) {
    switch (kind) {
      case ReportKind.weekly:
        return anchor.add(Duration(days: 7 * direction));
      case ReportKind.monthly:
        return DateTime(anchor.year, anchor.month + direction, 1);
      case ReportKind.yearly:
        return DateTime(anchor.year + direction, anchor.month, 1);
    }
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      StatTile(
        label: t(context, 'analytics.completionRate'),
        value: percentIn(context, summary.completionRate),
        detail:
            '${t(context, 'analytics.totalWord')} ${numberIn(context, summary.expected)} ${t(context, 'analytics.amolDays')}',
        accent: true,
      ),
      StatTile(
        label: t(context, 'analytics.consistency'),
        value: percentIn(context, summary.consistency),
        detail:
            '${numberIn(context, summary.activeDays)}/${numberIn(context, summary.totalDays)} ${t(context, 'analytics.daysSuffix')}',
      ),
      StatTile(
        label: t(context, 'analytics.rolling7'),
        value: percentIn(context, summary.rolling7),
      ),
      StatTile(
        label: t(context, 'analytics.rolling30'),
        value: percentIn(context, summary.rolling30),
      ),
      StatTile(
        label: t(context, 'analytics.positiveAmol'),
        value: percentIn(context, summary.positiveRate),
      ),
      StatTile(
        label: t(context, 'analytics.avoidAmol'),
        value: percentIn(context, summary.avoidedNegativeRate),
      ),
      StatTile(
        label: t(context, 'analytics.currentStreak'),
        value: numberIn(
          context,
          summary.habitStats.fold<int>(
            0,
            (m, s) => s.currentStreak > m ? s.currentStreak : m,
          ),
        ),
        icon: Icons.local_fire_department_outlined,
      ),
      StatTile(
        label: t(context, 'analytics.bestStreak'),
        value: numberIn(
          context,
          summary.habitStats.fold<int>(
            0,
            (m, s) => s.bestStreak > m ? s.bestStreak : m,
          ),
        ),
        icon: Icons.star_outline,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 3 : 2;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.62,
          children: tiles,
        );
      },
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.daily.isEmpty) {
      return Center(
        child: Text(
          t(context, 'common.noData'),
          style: TextStyle(color: PaperPalette.inkSoft),
        ),
      );
    }
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 1,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: PaperPalette.rule, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 0.25,
              getTitlesWidget: (value, _) => Text(
                percentIn(context, value),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (summary.daily.length / 6).ceilToDouble().clamp(1, 40),
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                if (index < 0 || index >= summary.daily.length) {
                  return const SizedBox.shrink();
                }
                return Text(
                  numberIn(context, summary.daily[index].date.day),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: <FlSpot>[
              for (var i = 0; i < summary.daily.length; i++)
                FlSpot(i.toDouble(), summary.daily[i].rate),
            ],
            isCurved: true,
            color: PaperPalette.accent,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: PaperPalette.accent.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImprovementChart extends StatelessWidget {
  const _ImprovementChart({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        maxY: 1,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: PaperPalette.rule, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 0.25,
              getTitlesWidget: (value, _) => Text(
                percentIn(context, value),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  <String>[
                    t(context, 'analytics.start'),
                    t(context, 'analytics.current'),
                  ][value.toInt()],
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: <BarChartGroupData>[
          BarChartGroupData(
            x: 0,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: summary.baselineRate,
                color: PaperPalette.inkSoft,
                width: 36,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: summary.currentRate,
                color: PaperPalette.accent,
                width: 36,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.categoryStats.isEmpty) {
      return Text(
        t(context, 'common.noData'),
        style: TextStyle(color: PaperPalette.inkSoft),
      );
    }
    return Column(
      children: summary.categoryStats
          .map(
            (stat) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          stat.category,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        percentIn(context, stat.rate),
                        style: const TextStyle(color: PaperPalette.inkSoft),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: stat.rate.clamp(0, 1),
                      minHeight: 8,
                      backgroundColor: PaperPalette.rule,
                      color: PaperPalette.accent,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

/// Most / least consistent amol in the selected range — derived from the
/// same summary the charts use, with streaks shown for context.
class _Performance extends StatelessWidget {
  const _Performance({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final rated = summary.habitStats.where((s) => s.expected > 0).toList()
      ..sort((a, b) => b.rate.compareTo(a.rate));
    if (rated.isEmpty) {
      return Text(
        t(context, 'common.noData'),
        style: TextStyle(color: PaperPalette.textSecondary),
      );
    }
    final best = rated.first;
    final worst = rated.last;
    Widget card(HabitStat stat, String label, IconData icon, Color bg) {
      return Expanded(
        child: PremiumCard(
          color: bg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, size: 18, color: PaperPalette.emerald),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: PaperPalette.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stat.habit.titleFor(AppLanguage.of(context)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                '${percentIn(context, stat.rate)} • ${t(context, 'analytics.streak')} ${numberIn(context, stat.currentStreak)} • ${t(context, 'analytics.best')} ${numberIn(context, stat.bestStreak)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PaperPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        card(
          best,
          t(context, 'analytics.mostConsistent'),
          Icons.trending_up,
          PaperPalette.lightSage,
        ),
        const SizedBox(width: 10),
        card(
          worst,
          t(context, 'analytics.leastConsistent'),
          Icons.trending_down,
          PaperPalette.warmBeige,
        ),
      ],
    );
  }
}

class _MemberBars extends StatelessWidget {
  const _MemberBars({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: summary.memberStats
          .map(
            (stat) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(stat.member.displayName.characters.first),
              ),
              title: Text(stat.member.displayName),
              subtitle: Text(
                '${numberIn(context, stat.successes)}/${numberIn(context, stat.expected)} ${t(context, 'home.completedOf')}',
              ),
              trailing: Text(
                percentIn(context, stat.rate),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final sorted = [...summary.habitStats]
      ..sort((a, b) => b.rate.compareTo(a.rate));
    return Column(
      children: sorted
          .map(
            (stat) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(iconForCategory(stat.habit.category)),
              title: Text(stat.habit.titleFor(AppLanguage.of(context))),
              subtitle: Text(
                '${stat.habit.isNegative ? t(context, 'analytics.avoidAmol') : t(context, 'analytics.doAmol')} • ${t(context, 'analytics.streak')} ${numberIn(context, stat.currentStreak)} • ${t(context, 'analytics.best')} ${numberIn(context, stat.bestStreak)}',
                style: const TextStyle(
                  color: PaperPalette.inkSoft,
                  fontSize: 12,
                ),
              ),
              trailing: Text(
                percentIn(context, stat.rate),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          )
          .toList(),
    );
  }
}
