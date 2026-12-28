import 'dart:convert';
import 'dart:io';

import 'package:amolnama/core/localization.dart';
import 'package:amolnama/data/local/app_database.dart';
import 'package:amolnama/data/local/connection.dart';
import 'package:amolnama/data/repository/amol_repository.dart';
import 'package:amolnama/domain/catalog/habit_catalog.dart';
import 'package:amolnama/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AmolRepository repo;
  late String memberId;

  setUp(() async {
    db = openMemoryDatabase();
    repo = AmolRepository(db);
    memberId = (await repo.ensureLocalMember(
      email: 'a@b.com',
      displayName: 'আ',
    )).memberId;
  });

  tearDown(() async => db.close());

  HabitCatalog realCatalog() {
    final raw = File('assets/content/habit_catalog.json').readAsStringSync();
    return HabitCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  test('shipped catalog parses with bilingual titles for every amol', () {
    final catalog = realCatalog();
    expect(catalog.categories.length, greaterThanOrEqualTo(16));
    expect(catalog.habits.length, greaterThanOrEqualTo(60));
    for (final habit in catalog.habits) {
      expect(
        habit.title,
        isNotEmpty,
        reason: '${habit.id} needs a Bengali title',
      );
      expect(
        habit.titleEn,
        isNotEmpty,
        reason: '${habit.id} needs an English title',
      );
      expect(habit.target, isNotEmpty);
      expect(habit.targetEn, isNotEmpty);
      expect(habit.polarity, anyOf('positive', 'negative'));
      expect(habit.frequency, anyOf('daily', 'weekly'));
    }
  });

  test('the amol from the supplied sheet are all present in the catalog', () {
    final catalog = realCatalog();
    final sheet = catalog.sheetHabits;
    // 7 fajr + 2 dhuhr + 2 asr + 3 maghrib + 2 isha + 3 tahajjud + 5 other + 12 dua = 36
    // (v3: per-waqt Quran tilawat repeats, duplicate tahajjud/sleep-dhikr and
    // duplicate quran-meaning were removed; each waqt starts with its salah.)
    expect(sheet.length, greaterThanOrEqualTo(36));
    final titles = sheet.map((h) => h.title).join('\n');
    for (final expected in <String>[
      'ফজরের সালাত',
      'কুরআন তিলাওয়াত',
      'ইস্তেগফার',
      'সালাতুদ দুহা',
      'হাদিস অধ্যয়ন',
      'তাহাজ্জুদ',
      'নফল রোজা',
      'প্রত্যেক ওয়াক্তের সালাত পড়েছি',
      'সকাল ও বিকেলের দুআগুলো পড়েছি',
      'দৈনন্দিন মাসনুন দুআগুলো পড়েছি',
      'তাওবা ও ইস্তেগফার',
      'সূরাহ মূলক',
      'দরুদ',
      'জান্নাত লাভ ও জাহান্নাম থেকে মুক্তির দুআ',
    ]) {
      expect(
        titles.contains(expected),
        isTrue,
        reason: 'missing sheet amol: $expected',
      );
    }
  });

  test(
    'importing the catalog seeds the sheet amol and mounts extra starters',
    () async {
      final catalog = realCatalog();
      final added = await repo.importCatalog(catalog, ownerMemberId: memberId);

      expect(added, catalog.habits.length);
      final habits = await repo.habits();
      expect(habits.length, added);
      // The sheet amol come first in sort order.
      final firstSheetIndex = habits.indexWhere(
        (h) => h.id.startsWith('cat:fajr-'),
      );
      final firstExtraIndex = habits.indexWhere(
        (h) => h.id.startsWith('cat:water'),
      );
      expect(firstSheetIndex, greaterThanOrEqualTo(0));
      expect(firstExtraIndex, greaterThan(firstSheetIndex));
    },
  );

  test('re-import is idempotent and never duplicates a seeded amol', () async {
    final catalog = realCatalog();
    final first = await repo.importCatalog(catalog, ownerMemberId: memberId);
    final second = await repo.importCatalog(catalog, ownerMemberId: memberId);
    expect(second, 0);
    expect((await repo.habits()).length, first);
  });

  test(
    'a hand-created amol with the same Bengali title is not duplicated',
    () async {
      await repo.addHabit(
        title: 'কুরআন তিলাওয়াত (ফজরের পর)',
        category: 'ফজরের আমল',
        ownerMemberId: memberId,
      );
      final added = await repo.importCatalog(
        realCatalog(),
        ownerMemberId: memberId,
      );
      final habits = await repo.habits();
      final matches = habits
          .where((h) => h.title == 'কুরআন তিলাওয়াত (ফজরের পর)')
          .length;
      expect(matches, 1);
      expect(added, realCatalog().habits.length - 1);
    },
  );

  test('turning spiritual amol off skips the salah and dua groups', () async {
    final added = await repo.importCatalog(
      realCatalog(),
      ownerMemberId: memberId,
      includeSpiritual: false,
    );
    final habits = await repo.habits();
    expect(habits.length, added);
    expect(habits.any((h) => h.category == 'ফজরের আমল'), isFalse);
    expect(habits.any((h) => h.category == 'দুআ ও যিকির'), isFalse);
    expect(habits.any((h) => h.category == 'শরীর ও স্বাস্থ্য'), isTrue);
  });

  test('turning avoid-habits off skips the negative amol', () async {
    await repo.importCatalog(
      realCatalog(),
      ownerMemberId: memberId,
      includeNegative: false,
    );
    final habits = await repo.habits();
    expect(habits.any((h) => h.isNegative), isFalse);
    expect(habits.any((h) => !h.isNegative), isTrue);
  });

  test(
    'a seeded amol carries its Bengali and English labels in storage',
    () async {
      await repo.importCatalog(realCatalog(), ownerMemberId: memberId);
      final habit = (await repo.habits()).firstWhere(
        (h) => h.id == 'cat:fajr-salah',
      );
      expect(habit.title, 'ফজরের সালাত আওয়াল ওয়াক্তে');
      expect(habit.titleEn, 'Fajr salah at its earliest time');
      expect(habit.targetFor('bn'), 'আওয়াল ওয়াক্ত');
      expect(habit.targetFor('en'), 'Earliest time');
    },
  );

  test('a custom amol keeps one title in both languages', () async {
    final habit = await repo.addHabit(
      title: 'নিজের আমল',
      category: 'ব্যক্তিগত পর্যালোচনা',
      ownerMemberId: memberId,
    );
    expect(habit.titleFor('bn'), 'নিজের আমল');
    expect(habit.titleFor('en'), 'নিজের আমল');
  });

  test(
    'task log for a seeded amol still resolves through the day view',
    () async {
      await repo.importCatalog(realCatalog(), ownerMemberId: memberId);
      final day = DateTime(2026, 3, 2);
      await repo.logHabit(
        habitId: 'cat:fajr-salah',
        memberId: memberId,
        date: day,
        status: HabitStatus.done,
      );
      final states = await repo.dayStates(start: day, end: day);
      expect(
        states['2026-03-02']!.single.habit.title,
        'ফজরের সালাত আওয়াল ওয়াক্তে',
      );
      expect(states['2026-03-02']!.single.countsAsSuccess, isTrue);
    },
  );

  test('language helpers switch digits, months and labels', () {
    expect(localizeNumber(7, bengali), '৭');
    expect(localizeNumber(7, english), '7');
    expect(localizePercent(0.5, english), '50%');
    expect(localizePercent(0.5, bengali), '৫০%');
    expect(monthsFor(english)[0], 'January');
    expect(monthsFor(bengali)[0], 'জানুয়ারি');
    expect(L10n.t('today.addAmol', english), 'Add amol');
    expect(L10n.t('today.addAmol', bengali), 'আমল যোগ করুন');
    expect(L10n.t('nav.today', english), 'Today');
    expect(L10n.t('settings.languageEn', bengali), 'English');
    // Unknown keys fall back to the key instead of throwing.
    expect(L10n.t('unknown.key', english), 'unknown.key');
  });
}
