import 'package:amolnama/data/local/app_database.dart';
import 'package:amolnama/data/local/connection.dart';
import 'package:amolnama/data/repository/amol_repository.dart';
import 'package:amolnama/domain/analytics/analytics_engine.dart';
import 'package:amolnama/domain/catalog/habit_catalog.dart';
import 'package:amolnama/domain/models.dart';
import 'package:amolnama/domain/suggestions/suggestion_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AmolRepository repo;
  late String memberId;
  late String waterId;
  late String phoneId;

  setUp(() async {
    db = openMemoryDatabase();
    repo = AmolRepository(db);
    final member = await repo.ensureLocalMember(email: 'a@b.com', displayName: 'আ');
    memberId = member.memberId;
    waterId = (await repo.addHabit(title: 'পানি', category: 'শরীর ও স্বাস্থ্য', ownerMemberId: memberId)).id;
    phoneId = (await repo.addHabit(
      title: 'অতিরিক্ত ফোন',
      category: 'স্ক্রিন ও ডিজিটাল ভারসাম্য',
      ownerMemberId: memberId,
      polarity: 'negative',
    )).id;
  });

  tearDown(() async => db.close());

  test('day state resolves the newest event and undo removes it', () async {
    final day = DateTime(2026, 4, 1);
    await repo.logHabit(habitId: waterId, memberId: memberId, date: day, status: HabitStatus.done);
    await repo.logHabit(habitId: waterId, memberId: memberId, date: day, status: HabitStatus.partial, note: 'অর্ধেক');

    var states = await repo.dayStates(start: day, end: day);
    expect(states['2026-04-01']!.single.status, HabitStatus.partial);

    await repo.undoHabitLog(habitId: waterId, memberId: memberId, date: day);
    states = await repo.dayStates(start: day, end: day);
    expect(states['2026-04-01'], isNull);

    // The raw events survive for history and audit.
    expect((await repo.logEvents()).length, 3);
  });

  test('negative polarity counts as avoided when done', () async {
    final day = DateTime(2026, 4, 2);
    await repo.logHabit(habitId: phoneId, memberId: memberId, date: day, status: HabitStatus.done);
    final states = await repo.dayStates(start: day, end: day);
    expect(states['2026-04-02']!.single.countsAsSuccess, isTrue);
    expect(states['2026-04-02']!.single.habit.isNegative, isTrue);
  });

  test('analytics rates, streaks and improvement use one event stream', () async {
    final start = DateTime(2026, 5, 1);
    for (var i = 0; i < 10; i++) {
      final day = start.add(Duration(days: i));
      if (i < 3) {
        // Early third: nothing logged.
        continue;
      }
      await repo.logHabit(habitId: waterId, memberId: memberId, date: day, status: HabitStatus.done);
    }
    final habits = await repo.habits();
    final states = await repo.dayStates(start: start, end: start.add(const Duration(days: 9)));
    final summary = const AnalyticsEngine().summarize(start: start, end: start.add(const Duration(days: 9)), habits: habits, dayStates: states);

    expect(summary.totalDays, 10);
    expect(summary.expected, 20); // 2 habits x 10 days
    expect(summary.successes, 7);
    expect(summary.completionRate, closeTo(7 / 20, 1e-9));
    expect(summary.activeDays, 7);
    expect(summary.consistency, closeTo(0.7, 1e-9));
    expect(summary.baselineRate, 0);
    expect(summary.currentRate, greaterThan(0));
    expect(summary.improvement, greaterThan(0));

    final water = summary.habitStats.firstWhere((s) => s.habit.id == waterId);
    expect(water.currentStreak, 7);
    expect(water.bestStreak, 7);
  });

  test('weekly habits are only expected on the weekly anchor day', () async {
    final weekly = await repo.addHabit(
      title: 'সাপ্তাহিক পর্যালোচনা',
      category: 'ব্যক্তিগত পর্যালোচনা',
      ownerMemberId: memberId,
      frequency: 'weekly',
    );
    final start = DateTime(2026, 6, 1); // Monday
    final end = DateTime(2026, 6, 7); // Sunday
    final summary = const AnalyticsEngine().summarize(
      start: start,
      end: end,
      habits: [weekly],
      dayStates: const <String, List<HabitDayState>>{},
    );
    expect(summary.expected, 1);
  });

  test('empty data yields an explicit no-data suggestion', () async {
    final summary = const AnalyticsEngine().summarize(
      start: DateTime(2026, 7, 1),
      end: DateTime(2026, 7, 7),
      habits: const <Habit>[],
      dayStates: const <String, List<HabitDayState>>{},
    );
    final suggestions = const SuggestionEngine().build(summary);
    expect(suggestions.single.id, 'no-data');
    expect(suggestions.single.confidence, 'প্রাথমিক');
  });

  test('weak habit with low consistency produces an explained suggestion', () async {
    final habits = await repo.habits();
    final start = DateTime(2026, 8, 1);
    final states = <String, List<HabitDayState>>{};
    await repo.logHabit(habitId: waterId, memberId: memberId, date: start, status: HabitStatus.done);
    states['2026-08-01'] = (await repo.dayStates(start: start, end: start))['2026-08-01']!;

    final summary = const AnalyticsEngine().summarize(start: start, end: start.add(const Duration(days: 13)), habits: habits, dayStates: states);
    final suggestions = const SuggestionEngine().build(summary, activeHabitCount: habits.length);

    final shrink = suggestions.where((s) => s.id.startsWith('shrink-')).toList();
    expect(shrink, isNotEmpty);
    expect(shrink.first.reason, isNotEmpty);
    expect(shrink.first.dataWindow, contains('2026-08-01'));
    expect(shrink.first.limitations, isNotEmpty);
  });

  test('catalog import is idempotent and respects the spiritual opt-out', () async {
    final catalog = HabitCatalog.fromJson(<String, dynamic>{
      'categories': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'spiritual', 'title': 'আধ্যাত্মিক অনুশীলন', 'order': 1, 'optional': true},
        <String, dynamic>{'id': 'body', 'title': 'শরীর ও স্বাস্থ্য', 'order': 2},
      ],
      'habits': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'prayer', 'category': 'spiritual', 'title': 'নামাজ', 'polarity': 'positive', 'target': '৫ ওয়াক্ত', 'frequency': 'daily'},
        <String, dynamic>{'id': 'walk', 'category': 'body', 'title': 'হাঁটা', 'polarity': 'positive', 'target': '১৫ মিনিট', 'frequency': 'daily'},
        <String, dynamic>{'id': 'phone', 'category': 'body', 'title': 'অতিরিক্ত ফোন', 'polarity': 'negative', 'target': 'এড়িয়ে চলা', 'frequency': 'daily'},
      ],
    });

    final added = await repo.importCatalog(catalog, ownerMemberId: memberId, includeSpiritual: false);
    expect(added, 1); // prayer excluded as spiritual; phone already exists by title
    expect((await repo.habits()).any((h) => h.title == 'নামাজ'), isFalse);

    final again = await repo.importCatalog(catalog, ownerMemberId: memberId, includeSpiritual: true);
    expect(again, 1); // only prayer is new now
    final third = await repo.importCatalog(catalog, ownerMemberId: memberId);
    expect(third, 0);
  });

  test('invite tokens are stored hashed and approve/revoke drive access', () async {
    final issued = await repo.issueInvite(createdBy: memberId);
    expect(issued.token, isNot(contains(issued.invite.tokenHash)));
    expect(issued.invite.tokenHash, hashInviteToken(issued.token));

    final pending = await repo.requestJoin(token: issued.token, email: 'new@member.com', displayName: 'নতুন');
    expect(pending.status, 'pending');

    final approved = await repo.approveMember(pending);
    expect(approved.isActive, isTrue);

    await repo.revokeInvite(issued.invite.inviteId);
    await expectLater(
      repo.requestJoin(token: issued.token, email: 'other@member.com', displayName: 'অন্য'),
      throwsStateError,
    );
  });

  test('removing a member drops their queued operations', () async {
    final issued = await repo.issueInvite(createdBy: memberId);
    final pending = await repo.requestJoin(token: issued.token, email: 'x@y.com', displayName: 'এক্স');
    final approved = await repo.approveMember(pending);
    await repo.logHabit(habitId: waterId, memberId: approved.memberId, date: DateTime(2026, 9, 1), status: HabitStatus.done);

    final before = await repo.pendingCount();
    await repo.removeMember(approved);
    expect(await repo.pendingCount(), lessThan(before));
  });
}
