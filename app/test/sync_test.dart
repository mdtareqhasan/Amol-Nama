import 'package:amolnama/data/local/app_database.dart';
import 'package:amolnama/data/local/connection.dart';
import 'package:amolnama/data/remote/sheet_schema.dart';
import 'package:amolnama/data/remote/sync_service.dart';
import 'package:amolnama/data/remote/workbook_api.dart';
import 'package:amolnama/data/repository/amol_repository.dart';
import 'package:amolnama/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AmolRepository repo;
  late FakeWorkbookApi api;
  late SyncService sync;

  setUp(() async {
    db = openMemoryDatabase();
    repo = AmolRepository(db);
    api = FakeWorkbookApi();
    sync = SyncService(repository: repo, api: api);
  });

  tearDown(() async => db.close());

  test('provision creates a workbook with every tab and a Meta row', () async {
    final ref = await sync.provision(
      title: 'আমলনামা',
      mode: 'personal',
      ownerEmail: 'a@b.com',
    );

    expect(
      await repo.getSetting(AmolRepository.spreadsheetIdKey),
      ref.spreadsheetId,
    );
    for (final tab in SheetTabs.tabNames) {
      final rows = await api.readTab(ref.spreadsheetId, tab);
      expect(rows.first, SheetTabs.headers[tab]);
    }
    final meta = await api.readTab(ref.spreadsheetId, SheetTabs.meta);
    expect(meta[1][3], 'a@b.com');
    expect(meta[1][4], 'personal');
  });

  test('offline writes queue, then push exactly once per event id', () async {
    final member = await repo.ensureLocalMember(
      email: 'a@b.com',
      displayName: 'আ',
    );
    final habit = await repo.addHabit(
      title: 'পানি',
      category: 'শরীর ও স্বাস্থ্য',
      ownerMemberId: member.memberId,
    );
    final ref = await sync.provision(
      title: 'আমলনামা',
      mode: 'personal',
      ownerEmail: 'a@b.com',
    );

    await repo.logHabit(
      habitId: habit.id,
      memberId: member.memberId,
      date: DateTime(2026, 1, 5),
      status: HabitStatus.done,
    );
    await repo.logHabit(
      habitId: habit.id,
      memberId: member.memberId,
      date: DateTime(2026, 1, 6),
      status: HabitStatus.partial,
      note: 'অর্ধেক',
    );

    // Queue: habit + member + a full-snapshot re-queue from provisioning
    // (duplicate habit op, deduped at push) + 2 log events = 5 rows, of
    // which 4 distinct entities are pushed.
    expect(await repo.pendingCount(), 5);
    final first = await sync.sync(spreadsheetId: ref.spreadsheetId);
    expect(first.ok, isTrue);
    expect(first.pushed, 4);
    expect(await repo.pendingCount(), 0);

    final logs = await api.readTab(ref.spreadsheetId, SheetTabs.habitLogs);
    expect(logs.length, 3); // header + 2 events

    // A second sync with an empty queue must not duplicate rows.
    final second = await sync.sync(spreadsheetId: ref.spreadsheetId);
    expect(second.pushed, 0);
    expect(
      (await api.readTab(ref.spreadsheetId, SheetTabs.habitLogs)).length,
      3,
    );
  });

  test(
    'a rate-limited push keeps the queue and retries without duplicating',
    () async {
      final member = await repo.ensureLocalMember(
        email: 'a@b.com',
        displayName: 'আ',
      );
      final habit = await repo.addHabit(
        title: 'হাঁটা',
        category: 'শরীর ও স্বাস্থ্য',
        ownerMemberId: member.memberId,
      );
      final ref = await sync.provision(
        title: 'আমলনামা',
        mode: 'personal',
        ownerEmail: 'a@b.com',
      );
      await repo.logHabit(
        habitId: habit.id,
        memberId: member.memberId,
        date: DateTime(2026, 2, 1),
        status: HabitStatus.done,
      );

      api.failNextAppends = 1;
      final failed = await sync.sync(spreadsheetId: ref.spreadsheetId);
      expect(failed.ok, isFalse);
      expect(sync.state, SyncState.error);
      expect(await repo.pendingCount(), greaterThan(0));

      final retried = await sync.sync(spreadsheetId: ref.spreadsheetId);
      expect(retried.ok, isTrue);
      expect(
        (await api.readTab(ref.spreadsheetId, SheetTabs.habitLogs)).length,
        2,
      );
    },
  );

  test('remote rows pull into the local cache and undo events win', () async {
    final member = await repo.ensureLocalMember(
      email: 'a@b.com',
      displayName: 'আ',
    );
    final habit = await repo.addHabit(
      title: 'বই',
      category: 'শেখা ও বই',
      ownerMemberId: member.memberId,
    );
    final ref = await sync.provision(
      title: 'আমলনামা',
      mode: 'personal',
      ownerEmail: 'a@b.com',
    );
    await repo.logHabit(
      habitId: habit.id,
      memberId: member.memberId,
      date: DateTime(2026, 3, 1),
      status: HabitStatus.done,
    );
    await sync.sync(spreadsheetId: ref.spreadsheetId);

    // Another device appended a compensating undo event directly to the sheet.
    await api.appendRows(
      ref.spreadsheetId,
      SheetTabs.habitLogs,
      <List<Object?>>[
        <Object?>[
          'remote-undo',
          habit.id,
          member.memberId,
          '2026-03-01',
          'undone',
          '',
          'ভুল',
          DateTime.now().toUtc().toIso8601String(),
          DateTime.now().toUtc().toIso8601String(),
        ],
      ],
    );
    await sync.sync(spreadsheetId: ref.spreadsheetId);

    final states = await repo.dayStates(
      start: DateTime(2026, 3, 1),
      end: DateTime(2026, 3, 1),
    );
    expect(states['2026-03-01'], isNull);
  });

  test('newer remote version wins over a stale local habit edit', () async {
    final member = await repo.ensureLocalMember(
      email: 'a@b.com',
      displayName: 'আ',
    );
    final habit = await repo.addHabit(
      title: 'পুরনো',
      category: 'কাজ ও উৎপাদনশীলতা',
      ownerMemberId: member.memberId,
    );
    final ref = await sync.provision(
      title: 'আমলনামা',
      mode: 'personal',
      ownerEmail: 'a@b.com',
    );
    await sync.sync(spreadsheetId: ref.spreadsheetId);

    // Local stale edit (version 2) while the sheet already has version 5.
    await repo.updateHabit(habit.copyWith(title: 'স্থানীয় নাম'));
    await api.updateRows(
      ref.spreadsheetId,
      SheetTabs.habits,
      2,
      <List<Object?>>[
        <Object?>[
          habit.id,
          member.memberId,
          'দূরের নাম',
          'কাজ ও উৎপাদনশীলতা',
          'positive',
          'প্রতিদিন',
          'daily',
          'TRUE',
          '0',
          '5',
          habit.createdAt.toIso8601String(),
        ],
      ],
    );

    final outcome = await sync.sync(spreadsheetId: ref.spreadsheetId);
    expect(outcome.conflicts, 1);

    final stored = (await repo.habits()).single;
    expect(stored.title, 'দূরের নাম');
    expect(stored.version, 5);
  });
}
