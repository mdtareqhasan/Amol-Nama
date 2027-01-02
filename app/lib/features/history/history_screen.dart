import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/islamic_art.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';

/// Read-only history: monthly calendar with daily completion indicators,
/// status filters, the selected day's records and a chronological timeline.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HabitStatus? _filter; // null = all

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(selectedDateProvider);
    final monthStart = DateTime(date.year, date.month, 1);
    final monthEnd = DateTime(date.year, date.month + 1, 0);
    final eventsAsync = ref.watch(historyEventsProvider(date));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'history.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'history.subtitle'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: IslamicBackground(
        patternOpacity: 0.03,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: <Widget>[
            PaperSection(
              title:
                  '${monthIn(context, date.month - 1)} ${numberIn(context, date.year)}',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    onPressed: () => ref
                        .read(selectedDateProvider.notifier)
                        .set(DateTime(date.year, date.month - 1, 1)),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    onPressed: () => ref
                        .read(selectedDateProvider.notifier)
                        .set(DateTime(date.year, date.month + 1, 1)),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              child: PremiumCard(
                padding: const EdgeInsets.all(14),
                child: _Heatmap(
                  start: monthStart,
                  end: monthEnd,
                  selected: date,
                ),
              ),
            ),
            _filters(context),
            AsyncView<List<HistoryEntry>>(
              value: eventsAsync,
              data: (entries) {
                final selected = entries
                    .where((e) => e.date == formatDay(date))
                    .toList();
                final filtered = _filter == null
                    ? entries
                    : entries.where((e) => e.status == _filter).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _SelectedDayCard(date: date, entries: selected),
                    PaperSection(
                      title: t(context, 'history.recent'),
                      child: filtered.isEmpty
                          ? Text(
                              t(context, 'history.empty'),
                              style: const TextStyle(
                                color: PaperPalette.textSecondary,
                              ),
                            )
                          : Column(
                              children: filtered
                                  .map((entry) => _EntryTile(entry: entry))
                                  .toList(),
                            ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) {
    final options = <(HabitStatus?, String)>[
      (null, context.localeAll),
      (HabitStatus.done, 'done'),
      (HabitStatus.partial, 'partial'),
      (HabitStatus.missed, 'missed'),
      (HabitStatus.skipped, 'skipped'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: options.map((option) {
          final selected = _filter == option.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                option.$1 == null
                    ? (isEnglish(AppLanguage.of(context)) ? 'All' : 'সব')
                    : statusLabelIn(context, option.$2),
                style: TextStyle(
                  color: selected ? Colors.white : PaperPalette.textPrimary,
                ),
              ),
              selected: selected,
              onSelected: (_) => setState(() => _filter = option.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Small helper so the filter's "All" label stays localized without a key.
extension on BuildContext {
  String get localeAll => isEnglish(AppLanguage.of(this)) ? 'All' : 'সব';
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard({required this.date, required this.entries});

  final DateTime date;
  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      color: PaperPalette.lightSage,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: PaperPalette.emerald,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dateIn(context, date),
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                numberIn(context, entries.length),
                style: const TextStyle(
                  color: PaperPalette.emerald,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            Text(
              t(context, 'history.empty'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            )
          else
            ...entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: <Widget>[
                    Icon(
                      e.status == HabitStatus.done
                          ? Icons.check_circle_outline
                          : Icons.circle_outlined,
                      size: 16,
                      color: e.status == HabitStatus.done
                          ? PaperPalette.emerald
                          : PaperPalette.antiqueGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.titleFor(AppLanguage.of(context)))),
                    Text(
                      statusLabelIn(context, e.status.name),
                      style: const TextStyle(
                        color: PaperPalette.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.date,
    required this.title,
    required this.status,
    this.note,
    required this.clientTime,
    this.titleEn,
  });

  final String date;
  final String title;
  final String? titleEn;
  final HabitStatus status;
  final String? note;
  final DateTime clientTime;

  /// Bengali title unless the UI is in English and a translation exists.
  String titleFor(String languageCode) =>
      languageCode == 'en' && (titleEn ?? '').isNotEmpty ? titleEn! : title;
}

final historyEventsProvider = FutureProvider.family<List<HistoryEntry>, DateTime>((
  ref,
  month,
) async {
  final repo = ref.watch(repositoryProvider);
  final languageCode = ref.watch(languageProvider);
  final habits = {for (final h in await repo.habits()) h.id: h};
  final events = await repo.logEvents(limit: 300);
  return events
      .where(
        (e) => e.date.startsWith(
          '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}',
        ),
      )
      .map(
        (e) => HistoryEntry(
          date: e.date,
          title:
              habits[e.habitId]?.title ??
              L10n.t('history.deletedAmol', languageCode),
          titleEn: habits[e.habitId]?.titleEn,
          status: parseStatus(e.status),
          note: e.note,
          clientTime: e.clientTime,
        ),
      )
      .toList();
});

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final HistoryEntry entry;

  Color _color(HabitStatus status) => switch (status) {
    HabitStatus.done => PaperPalette.emerald,
    HabitStatus.partial => PaperPalette.antiqueGold,
    HabitStatus.skipped => PaperPalette.mutedOlive,
    _ => PaperPalette.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    final undone = entry.status == HabitStatus.undone;
    final color = _color(entry.status);
    final code = AppLanguage.of(context);
    String two(int v) {
      final western = v.toString().padLeft(2, '0');
      return isEnglish(code) ? western : bnDigits(western);
    }

    final time =
        '${two(entry.clientTime.hour)}:${two(entry.clientTime.minute)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                undone
                    ? Icons.undo
                    : (entry.status == HabitStatus.done
                          ? Icons.check
                          : Icons.circle_outlined),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.titleFor(code),
                    style: TextStyle(
                      decoration: undone ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      entry.date,
                      statusLabelIn(context, entry.status.name),
                      time,
                    ].join(' • '),
                    style: const TextStyle(
                      color: PaperPalette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (entry.note != null && entry.note!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      entry.note!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PaperPalette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heatmap extends ConsumerWidget {
  const _Heatmap({
    required this.start,
    required this.end,
    required this.selected,
  });

  final DateTime start;
  final DateTime end;
  final DateTime selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      analyticsProvider((start: start, end: end, memberId: null)),
    );
    final weekdays = weekdaysIn(context);
    return AsyncView<AnalyticsSummary>(
      value: async,
      data: (summary) {
        final leading = start.weekday % 7;
        final cells = <Widget>[
          for (var i = 0; i < leading; i++)
            const SizedBox(width: 38, height: 38),
          for (final point in summary.daily)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () =>
                    ref.read(selectedDateProvider.notifier).set(point.date),
                child: Tooltip(
                  message:
                      '${dateIn(context, point.date)} — ${percentIn(context, point.rate)}',
                  child: Container(
                    width: 38,
                    height: 38,
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _heatColor(point.rate, point.logged > 0),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: formatDay(point.date) == formatDay(selected)
                            ? PaperPalette.antiqueGold
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      numberIn(context, point.date.day),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: formatDay(point.date) == formatDay(selected)
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: point.logged > 0 && point.rate > 0.6
                            ? Colors.white
                            : PaperPalette.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weekdays
                  .map(
                    (w) => Expanded(
                      child: Text(
                        w,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: PaperPalette.textSecondary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            Wrap(children: cells),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Text(
                  t(context, 'history.less'),
                  style: TextStyle(
                    fontSize: 11,
                    color: PaperPalette.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                for (final ratio in <double>[0, 0.25, 0.5, 0.75, 1])
                  Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: _heatColor(ratio, true),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  t(context, 'history.more'),
                  style: TextStyle(
                    fontSize: 11,
                    color: PaperPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Color _heatColor(double ratio, bool logged) {
    if (!logged) return PaperPalette.borderSoft;
    return Color.lerp(
      PaperPalette.softSage,
      PaperPalette.emerald,
      ratio.clamp(0, 1),
    )!;
  }
}
