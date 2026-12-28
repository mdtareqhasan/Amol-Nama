import 'dart:math' as math;

import '../models.dart';

class DailyPoint {
  const DailyPoint({required this.date, required this.rate, required this.logged, required this.expected});

  final DateTime date;
  final double rate; // 0..1 success ratio for that day
  final int logged;
  final int expected;
}

class HabitStat {
  const HabitStat({
    required this.habit,
    required this.expected,
    required this.successes,
    required this.partials,
    required this.currentStreak,
    required this.bestStreak,
  });

  final Habit habit;
  final int expected;
  final int successes;
  final int partials;
  final int currentStreak;
  final int bestStreak;

  double get rate => expected == 0 ? 0 : successes / expected;
}

class CategoryStat {
  const CategoryStat({required this.category, required this.expected, required this.successes});

  final String category;
  final int expected;
  final int successes;

  double get rate => expected == 0 ? 0 : successes / expected;
}

class MemberStat {
  const MemberStat({required this.member, required this.expected, required this.successes, required this.rate});

  final Member member;
  final int expected;
  final int successes;
  final double rate;
}

/// Metrics for one member over a closed date range, computed from the same
/// event stream the UI renders, so reports and charts can never disagree.
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.start,
    required this.end,
    required this.daily,
    required this.habitStats,
    required this.categoryStats,
    required this.memberStats,
    required this.expected,
    required this.successes,
    required this.partials,
    required this.activeDays,
    required this.totalDays,
  });

  final DateTime start;
  final DateTime end;
  final List<DailyPoint> daily;
  final List<HabitStat> habitStats;
  final List<CategoryStat> categoryStats;
  final List<MemberStat> memberStats;
  final int expected;
  final int successes;
  final int partials;
  final int activeDays;
  final int totalDays;

  double get completionRate => expected == 0 ? 0 : successes / expected;

  double get consistency => totalDays == 0 ? 0 : activeDays / totalDays;

  double get rolling7 {
    final window = daily.length <= 7 ? daily : daily.sublist(daily.length - 7);
    return _average(window);
  }

  double get rolling30 {
    final window = daily.length <= 30 ? daily : daily.sublist(daily.length - 30);
    return _average(window);
  }

  /// Baseline is the first third of the range; current is the last third.
  double get baselineRate {
    final n = math.max(1, daily.length ~/ 3);
    return _average(daily.sublist(0, n));
  }

  double get currentRate {
    final n = math.max(1, daily.length ~/ 3);
    return _average(daily.sublist(daily.length - n));
  }

  double get improvement => currentRate - baselineRate;

  double get positiveRate {
    final positive = habitStats.where((s) => !s.habit.isNegative);
    final exp = positive.fold<int>(0, (a, s) => a + s.expected);
    final ok = positive.fold<int>(0, (a, s) => a + s.successes);
    return exp == 0 ? 0 : ok / exp;
  }

  double get avoidedNegativeRate {
    final negative = habitStats.where((s) => s.habit.isNegative);
    final exp = negative.fold<int>(0, (a, s) => a + s.expected);
    final ok = negative.fold<int>(0, (a, s) => a + s.successes);
    return exp == 0 ? 0 : ok / exp;
  }

  static double _average(List<DailyPoint> points) {
    if (points.isEmpty) return 0;
    final logged = points.fold<int>(0, (a, p) => a + p.logged);
    if (logged == 0) return 0;
    final weighted = points.fold<double>(0, (a, p) => a + p.rate * p.logged);
    return weighted / logged;
  }
}

class AnalyticsEngine {
  const AnalyticsEngine();

  /// `dayStates` maps `yyyy-MM-dd` -> effective state per habit for the member
  /// whose data is being measured. `habits` are the habits expected in range.
  AnalyticsSummary summarize({
    required DateTime start,
    required DateTime end,
    required List<Habit> habits,
    required Map<String, List<HabitDayState>> dayStates,
    Map<String, List<HabitDayState>> byMember = const <String, List<HabitDayState>>{},
    List<Member> members = const <Member>[],
  }) {
    final days = <DateTime>[];
    for (var d = startOfDay(start); !d.isAfter(endOfDay(end)); d = d.add(const Duration(days: 1))) {
      days.add(d);
    }

    final daily = <DailyPoint>[];
    var totalExpected = 0;
    var totalSuccess = 0;
    var totalPartial = 0;
    var activeDays = 0;

    for (final day in days) {
      final key = formatDay(day);
      final states = dayStates[key] ?? const <HabitDayState>[];
      final expected = _expectedFor(habits, day, states);
      final successes = states.where((s) => s.countsAsSuccess).length;
      final partials = states.where((s) => s.countsAsPartial).length;
      final logged = states.where((s) => s.isLogged).length;
      if (logged > 0) activeDays++;
      totalExpected += expected;
      totalSuccess += successes;
      totalPartial += partials;
      daily.add(
        DailyPoint(
          date: day,
          rate: expected == 0 ? 0 : (successes + partials * 0.5) / expected,
          logged: logged,
          expected: expected,
        ),
      );
    }

    final habitStats = habits.map((habit) {
      var expected = 0;
      var successes = 0;
      var partials = 0;
      var best = 0;
      var running = 0;
      for (final day in days) {
        if (habit.isWeekly && day.weekday != DateTime.sunday) continue;
        expected++;
        final state = (dayStates[formatDay(day)] ?? const <HabitDayState>[])
            .where((s) => s.habit.id == habit.id)
            .firstOrNull;
        if (state != null && state.countsAsSuccess) {
          successes++;
          running++;
          best = math.max(best, running);
        } else if (state != null && state.countsAsPartial) {
          partials++;
          running = 0;
        } else {
          running = 0;
        }
      }
      return HabitStat(
        habit: habit,
        expected: expected,
        successes: successes,
        partials: partials,
        currentStreak: _currentStreak(habit, days, dayStates),
        bestStreak: best,
      );
    }).toList();

    final byCategory = <String, List<HabitStat>>{};
    for (final stat in habitStats) {
      byCategory.putIfAbsent(stat.habit.category, () => <HabitStat>[]).add(stat);
    }
    final categoryStats = byCategory.entries
        .map(
          (e) => CategoryStat(
            category: e.key,
            expected: e.value.fold<int>(0, (a, s) => a + s.expected),
            successes: e.value.fold<int>(0, (a, s) => a + s.successes),
          ),
        )
        .toList()
      ..sort((a, b) => a.category.compareTo(b.category));

    final memberStats = <MemberStat>[];
    for (final member in members.where((m) => m.isActive)) {
      final states = byMember[member.memberId] ?? const <HabitDayState>[];
      final exp = states.length;
      final ok = states.where((s) => s.countsAsSuccess).length;
      memberStats.add(
        MemberStat(
          member: member,
          expected: exp,
          successes: ok,
          rate: exp == 0 ? 0 : ok / exp,
        ),
      );
    }

    return AnalyticsSummary(
      start: startOfDay(start),
      end: startOfDay(end),
      daily: daily,
      habitStats: habitStats,
      categoryStats: categoryStats,
      memberStats: memberStats,
      expected: totalExpected,
      successes: totalSuccess,
      partials: totalPartial,
      activeDays: activeDays,
      totalDays: days.length,
    );
  }

  int _expectedFor(List<Habit> habits, DateTime day, List<HabitDayState> states) {
    var expected = 0;
    for (final habit in habits) {
      if (!habit.active) continue;
      if (habit.isWeekly && day.weekday != DateTime.sunday) continue;
      expected++;
    }
    // A day with logs for habits that were later archived still counts.
    expected = math.max(expected, states.length);
    return expected;
  }

  int _currentStreak(Habit habit, List<DateTime> days, Map<String, List<HabitDayState>> dayStates) {
    var streak = 0;
    for (var i = days.length - 1; i >= 0; i--) {
      final day = days[i];
      if (habit.isWeekly && day.weekday != DateTime.sunday) continue;
      final state = (dayStates[formatDay(day)] ?? const <HabitDayState>[])
          .where((s) => s.habit.id == habit.id)
          .firstOrNull;
      if (state != null && state.countsAsSuccess) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}

DateTime endOfDay(DateTime date) => DateTime(date.year, date.month, date.day, 23, 59, 59);

/// Inclusive date range for a report kind, anchored on [anchor].
({DateTime start, DateTime end}) rangeFor(ReportKind kind, DateTime anchor) {
  final day = startOfDay(anchor);
  switch (kind) {
    case ReportKind.weekly:
      final start = day.subtract(Duration(days: day.weekday % 7));
      return (start: start, end: start.add(const Duration(days: 6)));
    case ReportKind.monthly:
      return (start: DateTime(day.year, day.month, 1), end: DateTime(day.year, day.month + 1, 0));
    case ReportKind.yearly:
      return (start: DateTime(day.year, 1, 1), end: DateTime(day.year, 12, 31));
  }
}
