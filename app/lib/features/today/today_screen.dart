import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/repository/amol_repository.dart';
import '../../domain/catalog/habit_catalog.dart';
import '../../domain/models.dart';
import '../common/islamic_art.dart';
import '../common/paper_widgets.dart';
import '../common/localized_text.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';

/// After a habit log mutation, refresh every derived view — the today
/// checklist, history timeline/heatmap, analytics and home recent activity.
/// Without this the family providers keep serving their pre-tick (often
/// empty) cached results for the rest of the process lifetime.
void _invalidateAfterLog(WidgetRef ref, DateTime date) {
  ref.invalidate(dayViewProvider(date));
  ref.invalidate(historyEventsProvider);
  ref.invalidate(analyticsProvider);
  ref.invalidate(homeRecentProvider);
}

/// Debounced background sync after logging (see [autoSyncSchedulerProvider]
/// in providers.dart). No-op in personal (local-only) mode.
void _scheduleAutoSync(WidgetRef ref) {
  ref.read(autoSyncSchedulerProvider.notifier).schedule();
}

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final dayAsync = ref.watch(dayViewProvider(date));
    final catalog = switch (ref.watch(habitCatalogProvider)) {
      AsyncData(value: final loaded) => loaded,
      _ => HabitCatalog(categories: const [], habits: const []),
    };

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'app.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              dateIn(context, date),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: PaperPalette.inkSoft),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: t(context, 'today.prevDay'),
            onPressed: () => ref.read(selectedDateProvider.notifier).shift(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          TextButton(
            onPressed: () => ref.read(selectedDateProvider.notifier).today(),
            child: Text(t(context, 'today.jumpToday')),
          ),
          IconButton(
            tooltip: t(context, 'today.nextDay'),
            onPressed: () => ref.read(selectedDateProvider.notifier).shift(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddHabit(context, ref),
        backgroundColor: PaperPalette.accent,
        foregroundColor: Colors.white,
        tooltip: t(context, 'today.addNewAmol'),
        child: const Icon(Icons.add),
      ),
      body: IslamicBackground(
        patternOpacity: 0.035,
        child: AsyncView<DayView>(
          value: dayAsync,
          data: (day) {
            if (day.habits.isEmpty) {
              return EmptyState(
                title: t(context, 'today.emptyTitle'),
                message: t(context, 'today.emptyMessage'),
                action: FilledButton.icon(
                  onPressed: () => _openAddHabit(context, ref),
                  icon: const Icon(Icons.add),
                  label: Text(t(context, 'today.addAmol')),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: <Widget>[
                _DateStrip(selected: date),
                const SizedBox(height: 12),
                _ProgressCard(day: day),
                const SizedBox(height: 12),
                if (_salah(day, catalog).isNotEmpty)
                  PaperSection(
                    title: t(context, 'today.salah'),
                    subtitle: t(context, 'today.salahSubtitle'),
                    trailing: _SalahCount(
                      day: day,
                      habits: _salah(day, catalog),
                    ),
                    child: Column(
                      children: _salah(day, catalog)
                          .map((habit) => _HabitRow(habit: habit, day: day))
                          .toList(),
                    ),
                  ),
                ..._grouped(day, catalog, AppLanguage.of(context)).entries.map(
                  (entry) => PaperSection(
                    title: entry.key,
                    child: Column(
                      children: entry.value
                          .map((habit) => _HabitRow(habit: habit, day: day))
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _NoteCard(day: day),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Groups by localized category so the English UI never shows Bengali group
  /// headings. Habit rows keep their own display title.
  Map<String, List<Habit>> _grouped(
    DayView day,
    HabitCatalog catalog,
    String languageCode,
  ) {
    final out = <String, List<Habit>>{};
    for (final habit in day.habits) {
      // The five daily prayers and tahajjud live in their own section above.
      if (_isSalah(habit, catalog)) continue;
      out
          .putIfAbsent(
            _groupTitle(habit, catalog, languageCode),
            () => <Habit>[],
          )
          .add(habit);
    }
    return out;
  }

  /// Catalog ids of the five obligatory prayers plus tahajjud, in prayer order.
  static const List<String> _salahIds = <String>[
    'fajr-salah',
    'dhuhr-salah',
    'asr-salah',
    'maghrib-salah',
    'isha-salah',
    'tahajjud-salah',
  ];

  static const Set<String> _salahCategories = <String>{
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
    'tahajjud',
  };

  /// A row belongs to the salah section when it is one of the six catalog
  /// prayers, or when a hand-made amol in a prayer group is plainly a prayer.
  bool _isSalah(Habit habit, HabitCatalog catalog) {
    if (habit.id.startsWith('cat:')) {
      return _salahIds.contains(habit.id.substring(4));
    }
    final title = habit.title.toLowerCase();
    final looksLikePrayer =
        title.contains('সালাত') ||
        title.contains('নামাজ') ||
        title.contains('salah');
    if (!looksLikePrayer) return false;
    return catalog.categories
        .where((c) => _salahCategories.contains(c.id))
        .any((c) => c.title == habit.category);
  }

  /// Prayer rows in prayer order; hand-made prayer amol keep their day order
  /// after the six known ones.
  List<Habit> _salah(DayView day, HabitCatalog catalog) {
    final rows = day.habits.where((h) => _isSalah(h, catalog)).toList();
    int rank(Habit habit) {
      if (!habit.id.startsWith('cat:')) return _salahIds.length;
      final index = _salahIds.indexOf(habit.id.substring(4));
      return index < 0 ? _salahIds.length : index;
    }

    rows.sort((a, b) => rank(a).compareTo(rank(b)));
    return rows;
  }

  /// Catalog amol store the Bengali category title on the row, so map the row
  /// back to its catalog id before picking the heading for the active language.
  String _groupTitle(Habit habit, HabitCatalog catalog, String languageCode) {
    if (!habit.id.startsWith('cat:')) {
      // Hand-made amol store the (Bengali) category name chosen in the sheet;
      // show its catalog translation when it matches a known category.
      for (final c in catalog.categories) {
        if (c.title == habit.category) return c.titleFor(languageCode);
      }
      return habit.category;
    }
    for (final item in catalog.habits) {
      if ('cat:${item.id}' == habit.id) {
        return catalog.categoryTitleFor(item.categoryId, languageCode);
      }
    }
    return habit.category;
  }

  Future<void> _openAddHabit(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
  }
}

class _DateStrip extends ConsumerWidget {
  const _DateStrip({required this.selected});

  final DateTime selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = selected.subtract(Duration(days: selected.weekday % 7));
    final weekdays = weekdaysIn(context);
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = start.add(Duration(days: index));
          final isSelected = formatDay(day) == formatDay(selected);
          return _DateCard(
            day: day,
            isSelected: isSelected,
            weekday: weekdays[day.weekday % 7],
          );
        },
      ),
    );
  }
}

/// One day in the horizontal strip: weekday, date number and a small
/// completion dot driven by that day's [dayViewProvider] rate.
class _DateCard extends ConsumerWidget {
  const _DateCard({
    required this.day,
    required this.isSelected,
    required this.weekday,
  });

  final DateTime day;
  final bool isSelected;
  final String weekday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(dayViewProvider(day)).value;
    final rate = view?.rate ?? 0;
    final dotColor = isSelected
        ? PaperPalette.softGold
        : rate >= 0.99
        ? PaperPalette.emerald
        : rate > 0
        ? PaperPalette.antiqueGold
        : PaperPalette.border;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => ref.read(selectedDateProvider.notifier).set(day),
      child: Container(
        width: 60,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? PaperPalette.deepForest : PaperPalette.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? PaperPalette.deepForest : PaperPalette.border,
          ),
          boxShadow: isSelected ? AppShadows.card : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              weekday,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white70 : PaperPalette.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dayIn(context, day),
              maxLines: 1,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : PaperPalette.textPrimary,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.day});

  final DayView day;

  @override
  Widget build(BuildContext context) {
    final remaining = day.expected - day.done - day.partial;
    final headline = day.done == 0 && day.partial == 0
        ? t(context, 'today.startPrompt')
        : remaining <= 0
        ? t(context, 'today.allDone')
        : '${t(context, 'today.remaining')} ${numberIn(context, remaining)}';
    return PremiumCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          ProgressRing(ratio: day.rate, size: 84),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  t(context, 'today.progress'),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: PaperPalette.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  headline,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${t(context, 'today.donePartialTotal')} '
                  '${numberIn(context, day.done)} • ${numberIn(context, day.partial)} • ${numberIn(context, day.expected)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PaperPalette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: day.rate.clamp(0, 1)),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: PaperPalette.softSage,
                      color: PaperPalette.emerald,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How many of the prayers in the salah section are marked done today.
class _SalahCount extends StatelessWidget {
  const _SalahCount({required this.day, required this.habits});

  final DayView day;
  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final done = habits
        .where((h) => day.statusFor(h) == HabitStatus.done)
        .length;
    final complete = done == habits.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: complete ? PaperPalette.emerald : PaperPalette.softSage,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${numberIn(context, done)} / ${numberIn(context, habits.length)}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: complete ? Colors.white : PaperPalette.textPrimary,
        ),
      ),
    );
  }
}

class _HabitRow extends ConsumerWidget {
  const _HabitRow({required this.habit, required this.day});

  final Habit habit;
  final DayView day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = day.statusFor(habit);
    final done = status == HabitStatus.done;
    final languageCode = AppLanguage.of(context);
    final frequency = habit.isWeekly
        ? t(context, 'today.weeklyLabel')
        : t(context, 'today.dailyLabel');
    final partial = status == HabitStatus.partial;
    final skipped = status == HabitStatus.skipped;
    final cardColor = done
        ? PaperPalette.softSage
        : partial
        ? const Color(0xFFF8EDD2)
        : skipped
        ? PaperPalette.warmBeige
        : PaperPalette.cream;
    final statusColor = done
        ? PaperPalette.emerald
        : partial
        ? PaperPalette.antiqueGold
        : skipped
        ? PaperPalette.mutedOlive
        : PaperPalette.danger;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PaperPalette.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 2,
            ),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: PaperPalette.cardWhite,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: statusColor.withValues(alpha: 0.35)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Icon(
                    iconForCategory(habit.category),
                    color: statusColor,
                    size: 21,
                  ),
                  if (done)
                    const Positioned(
                      right: 5,
                      bottom: 5,
                      child: Icon(
                        Icons.check,
                        size: 11,
                        color: PaperPalette.emerald,
                      ),
                    ),
                ],
              ),
            ),
            title: Text(
              habit.titleFor(languageCode),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: done
                    ? PaperPalette.textSecondary
                    : PaperPalette.textPrimary,
                decoration: done ? TextDecoration.lineThrough : null,
                decorationColor: PaperPalette.emerald,
              ),
            ),
            subtitle: Text(
              '${habit.isNegative ? t(context, 'today.avoidLabel') : habit.targetFor(languageCode)} • $frequency',
              style: const TextStyle(
                color: PaperPalette.textSecondary,
                fontSize: 12,
              ),
            ),
            trailing: Checkbox(
              activeColor: PaperPalette.emerald,
              checkColor: Colors.white,
              side: const BorderSide(
                color: PaperPalette.mutedOlive,
                width: 1.4,
              ),
              value: done,
              onChanged: (value) async {
                final repo = ref.read(repositoryProvider);
                final member = await repo.currentMember();
                if (member == null) return;
                if (value ?? false) {
                  await repo.logHabit(
                    habitId: habit.id,
                    memberId: member.memberId,
                    date: day.date,
                    status: HabitStatus.done,
                  );
                } else {
                  await repo.undoHabitLog(
                    habitId: habit.id,
                    memberId: member.memberId,
                    date: day.date,
                  );
                }
                _invalidateAfterLog(ref, day.date);
                _scheduleAutoSync(ref);
              },
            ),
            onLongPress: () => _openDetail(context, ref, status),
          ),
        ),
      ),
    );
  }

  Future<void> _openDetail(
    BuildContext context,
    WidgetRef ref,
    HabitStatus status,
  ) async {
    final noteController = TextEditingController(
      text: day.states[habit.id]?.note ?? '',
    );
    final languageCode = AppLanguage.of(context);
    final selected = await showDialog<HabitStatus>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(habit.titleFor(languageCode)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                labelText: t(context, 'today.noteLabel'),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitStatus.values
                  .where((s) => s != HabitStatus.undone)
                  .map(
                    (s) => ChoiceChip(
                      label: Text(
                        statusLabelIn(
                          context,
                          s.name,
                          negative: habit.isNegative,
                        ),
                      ),
                      selected: s == status,
                      onSelected: (_) => Navigator.of(context).pop(s),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t(context, 'today.cancel')),
          ),
        ],
      ),
    );
    if (selected == null) return;
    final repo = ref.read(repositoryProvider);
    final member = await repo.currentMember();
    if (member == null) return;
    await repo.logHabit(
      habitId: habit.id,
      memberId: member.memberId,
      date: day.date,
      status: selected,
      note: noteController.text.trim().isEmpty
          ? null
          : noteController.text.trim(),
    );
    _invalidateAfterLog(ref, day.date);
    _scheduleAutoSync(ref);
  }
}

class _NoteCard extends ConsumerStatefulWidget {
  const _NoteCard({required this.day});

  final DayView day;

  @override
  ConsumerState<_NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends ConsumerState<_NoteCard> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.day.note?.note ?? '',
  );
  bool _saving = false;

  @override
  void didUpdateWidget(covariant _NoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Picking another day must show that day's note, not the previous draft.
    if (formatDay(oldWidget.day.date) != formatDay(widget.day.date)) {
      _controller.text = widget.day.note?.note ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaperSection(
      title: t(context, 'today.mood'),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: t(context, 'today.moodHint'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? t(context, 'today.saving')
                    : t(context, 'today.saveNote'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final repo = ref.read(repositoryProvider);
    final member = await repo.currentMember();
    if (member == null) return;
    setState(() => _saving = true);
    final private =
        (await repo.getSetting(AmolRepository.privateNotesKey)) == 'true';
    await repo.saveNote(
      memberId: member.memberId,
      date: widget.day.date,
      note: _controller.text.trim(),
      private: private,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ref.invalidate(dayViewProvider(widget.day.date));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t(context, 'today.noteSaved'))));
  }
}

class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key});

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _titleEn = TextEditingController();
  final TextEditingController _target = TextEditingController();
  final TextEditingController _targetEn = TextEditingController();
  String _category = 'শরীর ও স্বাস্থ্য';
  String _polarity = 'positive';
  String _frequency = 'daily';
  bool _busy = false;

  static const List<String> _categories = <String>[
    'ঘুম ও সকাল',
    'আধ্যাত্মিক অনুশীলন',
    'শরীর ও স্বাস্থ্য',
    'পরিবার ও সম্পর্ক',
    'কাজ ও উৎপাদনশীলতা',
    'শেখা ও বই',
    'মানসিক প্রশান্তি',
    'দান, সেবা ও কৃতজ্ঞতা',
    'স্ক্রিন ও ডিজিটাল ভারসাম্য',
    'ব্যক্তিগত পর্যালোচনা',
  ];

  @override
  void dispose() {
    _title.dispose();
    _titleEn.dispose();
    _target.dispose();
    _targetEn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'today.addNewAmol'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: t(context, 'today.habitName'),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleEn,
              decoration: InputDecoration(
                labelText: t(context, 'today.habitNameEn'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _target,
              decoration: InputDecoration(
                labelText: t(context, 'today.target'),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _targetEn,
              decoration: InputDecoration(
                labelText: t(context, 'today.targetEn'),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: t(context, 'today.category'),
              ),
              items: _categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(_categoryLabel(c)),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: SegmentedButton<String>(
                    segments: <ButtonSegment<String>>[
                      ButtonSegment(
                        value: 'positive',
                        label: Text(t(context, 'today.polarityDo')),
                      ),
                      ButtonSegment(
                        value: 'negative',
                        label: Text(t(context, 'today.polarityAvoid')),
                      ),
                    ],
                    selected: <String>{_polarity},
                    onSelectionChanged: (s) =>
                        setState(() => _polarity = s.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: <ButtonSegment<String>>[
                ButtonSegment(
                  value: 'daily',
                  label: Text(t(context, 'today.frequencyDaily')),
                ),
                ButtonSegment(
                  value: 'weekly',
                  label: Text(t(context, 'today.frequencyWeekly')),
                ),
              ],
              selected: <String>{_frequency},
              onSelectionChanged: (s) => setState(() => _frequency = s.first),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy || _title.text.trim().isEmpty ? null : _submit,
                child: Text(
                  _busy
                      ? t(context, 'today.adding')
                      : t(context, 'today.addButton'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Stored category values are Bengali names; display the catalog's
  /// translation for the active language when one matches.
  String _categoryLabel(String stored) {
    final languageCode = AppLanguage.of(context);
    final catalog = ref.read(habitCatalogProvider).value;
    if (catalog != null) {
      for (final c in catalog.categories) {
        if (c.title == stored) return c.titleFor(languageCode);
      }
    }
    return stored;
  }

  Future<void> _submit() async {
    final repo = ref.read(repositoryProvider);
    final member = await repo.currentMember();
    if (member == null) return;
    setState(() => _busy = true);
    await repo.addHabit(
      title: _title.text,
      titleEn: _titleEn.text.trim().isEmpty ? null : _titleEn.text.trim(),
      category: _category,
      ownerMemberId: member.memberId,
      polarity: _polarity,
      target: _target.text.trim().isEmpty ? 'প্রতিদিন' : _target.text.trim(),
      targetEn: _targetEn.text.trim().isEmpty
          ? (_target.text.trim().isEmpty ? 'Daily' : null)
          : _targetEn.text.trim(),
      frequency: _frequency,
    );
    final date = ref.read(selectedDateProvider);
    ref.invalidate(dayViewProvider(date));
    if (mounted) Navigator.of(context).pop();
  }
}
