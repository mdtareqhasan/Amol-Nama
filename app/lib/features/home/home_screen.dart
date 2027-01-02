import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/islamic_art.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';
import '../history/history_screen.dart';

/// Home dashboard: greeting, hero, today's progress, quick actions, weekly
/// consistency, a verified daily reminder and recent activity. Everything is
/// derived from the existing providers / reference dataset — no new storage.
/// Top-right বাংলা/English switch on Home (replaces the old bell button):
/// shows the language you can switch TO, and persists via [languageProvider].
class _LanguageToggle extends ConsumerWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(languageProvider);
    final isEn = code == english;
    return Tooltip(
      message: isEn ? 'বাংলা' : 'English',
      child: Container(
        decoration: BoxDecoration(
          color: PaperPalette.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PaperPalette.border),
        ),
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: PaperPalette.emerald,
            minimumSize: const Size(52, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          onPressed: () =>
              ref.read(languageProvider.notifier).set(isEn ? bengali : english),
          child: Text(
            isEn ? 'বাংলা' : 'EN',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final today = startOfDay(now);
    final member = ref.watch(currentMemberProvider).value;
    final dayAsync = ref.watch(dayViewProvider(today));
    final weekRange = rangeFor(ReportKind.weekly, today);
    final weekAsync = ref.watch(
      analyticsProvider((
        start: weekRange.start,
        end: weekRange.end,
        memberId: null,
      )),
    );
    final recentAsync = ref.watch(homeRecentProvider);
    final languageCode = AppLanguage.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: <Widget>[
            AppHeader(
              greeting: t(context, 'home.greeting'),
              name: member?.displayName ?? t(context, 'app.title'),
              avatarLabel: member?.displayName,
              trailingAction: const _LanguageToggle(),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 60),
              child: Text(
                dateIn(context, today),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PaperPalette.textMuted),
              ),
            ),
            const SizedBox(height: 16),
            const _Hero(),
            const SizedBox(height: 16),
            AsyncView<DayView>(
              value: dayAsync,
              data: (day) => _TodayOverview(day: day),
            ),
            const SizedBox(height: 20),
            SectionHeader(title: t(context, 'home.quickActions')),
            const SizedBox(height: 10),
            const _QuickActions(),
            const SizedBox(height: 20),
            SectionHeader(
              title: t(context, 'home.weekly'),
              trailing: TextButton(
                onPressed: () => context.go('/analytics'),
                child: Text(t(context, 'home.viewAll')),
              ),
            ),
            const SizedBox(height: 10),
            AsyncView<AnalyticsSummary>(
              value: weekAsync,
              data: (summary) => _WeeklyStrip(summary: summary, today: today),
            ),
            const SizedBox(height: 20),
            SectionHeader(title: t(context, 'home.motivation')),
            const SizedBox(height: 10),
            const _MotivationCard(),
            const SizedBox(height: 20),
            SectionHeader(
              title: t(context, 'home.recent'),
              trailing: TextButton(
                onPressed: () => context.go('/history'),
                child: Text(t(context, 'home.viewAll')),
              ),
            ),
            const SizedBox(height: 10),
            AsyncView<List<HistoryEntry>>(
              value: recentAsync,
              data: (entries) {
                if (entries.isEmpty) {
                  return Text(
                    t(context, 'home.noActivity'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PaperPalette.textSecondary,
                    ),
                  );
                }
                return PremiumCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Column(
                    children: entries
                        .take(3)
                        .map(
                          (e) =>
                              _RecentTile(entry: e, languageCode: languageCode),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: PaperPalette.lightSage,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PaperPalette.border),
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Image.asset(
                'assets/images/mosque_landscape.png',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                errorBuilder: (_, _, _) => const IslamicPattern(opacity: 0.05),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 92),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    t(context, 'home.heroTitle'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: PaperPalette.deepForest,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t(context, 'home.heroSub'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PaperPalette.emerald,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayOverview extends StatelessWidget {
  const _TodayOverview({required this.day});

  final DayView day;

  @override
  Widget build(BuildContext context) {
    final percent = percentIn(context, day.rate);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PaperPalette.deepForest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.card,
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -14,
            top: -18,
            child: Opacity(
              opacity: 0.16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/islamic_arch.png',
                  width: 130,
                  height: 170,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              ProgressRing(
                ratio: day.rate,
                size: 92,
                color: PaperPalette.softGold,
                trackColor: Colors.white24,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      t(context, 'home.todayProgress'),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: PaperPalette.softSage,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${numberIn(context, day.done)} / ${numberIn(context, day.expected)} ${t(context, 'home.completedOf')}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: day.rate.clamp(0, 1),
                        ),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: Colors.white24,
                          color: PaperPalette.softGold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      percent,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: PaperPalette.softGold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String labelKey, Color bg, String route})>[
      (
        icon: Icons.checklist_outlined,
        labelKey: 'qa.today',
        bg: PaperPalette.softSage,
        route: '/',
      ),
      (
        icon: Icons.menu_book_outlined,
        labelKey: 'qa.quran',
        bg: PaperPalette.cream,
        route: '/references',
      ),
      (
        icon: Icons.history_outlined,
        labelKey: 'qa.history',
        bg: PaperPalette.warmBeige,
        route: '/history',
      ),
      (
        icon: Icons.insights_outlined,
        labelKey: 'qa.stats',
        bg: PaperPalette.lightSage,
        route: '/analytics',
      ),
    ];
    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: item == items.first ? 0 : 10),
                child: Material(
                  color: item.bg,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => context.go(item.route),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: PaperPalette.border),
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            item.icon,
                            color: PaperPalette.emerald,
                            size: 26,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t(context, item.labelKey),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _WeeklyStrip extends StatelessWidget {
  const _WeeklyStrip({required this.summary, required this.today});

  final AnalyticsSummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final weekdays = weekdaysIn(context);
    final points = summary.daily.where((p) => !p.date.isAfter(today)).toList();
    if (points.isEmpty) return const SizedBox.shrink();
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: points.map((point) {
          final isToday = formatDay(point.date) == formatDay(today);
          final full = point.rate >= 0.99 && point.logged > 0;
          final partial = !full && point.logged > 0 && point.rate > 0;
          final Color bg = full
              ? PaperPalette.emerald
              : partial
              ? PaperPalette.softGold
              : PaperPalette.warmBeige;
          final Color fg = full ? Colors.white : PaperPalette.textPrimary;
          return Column(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isToday
                        ? PaperPalette.antiqueGold
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: point.logged > 0
                    ? Icon(
                        full ? Icons.check : Icons.remove,
                        size: 16,
                        color: fg,
                      )
                    : Text(
                        dayIn(context, point.date),
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                weekdays[point.date.weekday % 7],
                style: TextStyle(
                  fontSize: 11,
                  color: isToday
                      ? PaperPalette.emerald
                      : PaperPalette.textSecondary,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/// Daily reminder picked deterministically (by day of year) from the verified
/// reference dataset — never invented text.
class _MotivationCard extends ConsumerWidget {
  const _MotivationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(amolReferenceProvider);
    return async.when(
      // No spinner here: the card simply appears once the bundled dataset is
      // ready (avoids a perpetual loading animation in the dashboard).
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (catalog) {
        final all = catalog.byHabitId.values
            .expand((e) => e)
            .where((r) => r.arabic.isNotEmpty)
            .toList();
        if (all.isEmpty) return const SizedBox.shrink();
        final now = DateTime.now();
        final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
        final refItem = all[dayOfYear % all.length];
        final languageCode = AppLanguage.of(context);
        return Container(
          decoration: BoxDecoration(
            color: PaperPalette.cream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: PaperPalette.softGold),
            boxShadow: AppShadows.card,
          ),
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: <Widget>[
              Positioned(
                right: 0,
                top: 0,
                child: Opacity(
                  opacity: 0.5,
                  child: Image.asset(
                    'assets/images/crescent_lantern.png',
                    width: 46,
                    errorBuilder: (_, _, _) => const CustomPaint(
                      size: Size(60, 80),
                      painter: CrescentLanternPainter(),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Text(
                    refItem.arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(height: 1.9),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    refItem.textFor(languageCode),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PaperPalette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    refItem.reference,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: PaperPalette.antiqueGold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.entry, required this.languageCode});

  final HistoryEntry entry;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final done = entry.status == HabitStatus.done;
    final partial = entry.status == HabitStatus.partial;
    final color = done
        ? PaperPalette.emerald
        : partial
        ? PaperPalette.antiqueGold
        : PaperPalette.textMuted;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          done ? Icons.check : Icons.circle_outlined,
          color: color,
          size: 20,
        ),
      ),
      title: Text(entry.titleFor(languageCode)),
      subtitle: Text(
        '${entry.date} • ${statusLabelIn(context, entry.status.name)}',
        style: const TextStyle(color: PaperPalette.textSecondary, fontSize: 12),
      ),
    );
  }
}

/// Latest raw log events with habit titles, for the home recent-activity card.
final homeRecentProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final languageCode = ref.watch(languageProvider);
  final habits = {for (final h in await repo.habits()) h.id: h};
  final events = await repo.logEvents(limit: 3);
  return events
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
