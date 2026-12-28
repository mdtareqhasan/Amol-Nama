import 'package:amolnama/app/providers.dart';
import 'package:amolnama/data/local/connection.dart';
import 'package:amolnama/data/repository/amol_repository.dart';
import 'package:amolnama/domain/catalog/habit_catalog.dart';
import 'package:amolnama/features/today/today_screen.dart';
import 'package:amolnama/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding explains storage and starts offline', (tester) async {
    final db = openMemoryDatabase();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const AmolNamaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('আমলনামা'), findsWidgets);
    expect(find.textContaining('Google Sheet'), findsOneWidget);
    expect(find.text('ভাষা নির্বাচন করুন'), findsOneWidget);

    // The start button sits below the fold on a phone-sized test viewport.
    await tester.scrollUntilVisible(
      find.text('এখনই শুরু করুন (অফলাইন)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('এখনই শুরু করুন (অফলাইন)'), findsOneWidget);

    await tester.tap(find.text('এখনই শুরু করুন (অফলাইন)'));
    await tester.pumpAndSettle();

    final repo = AmolRepository(db);
    expect(await repo.getSetting('onboarding.done'), 'true');
    final habits = await repo.habits();
    // The supplied sheet amol are seeded by default, plus the extra starters.
    expect(habits.length, greaterThan(10));
    expect(habits.any((h) => h.title.contains('ফজরের সালাত')), isTrue);
    expect(habits.any((h) => (h.titleEn ?? '').contains('Fajr')), isTrue);
  });

  testWidgets('today screen shows the starter habits and logs a completion', (tester) async {
    final db = openMemoryDatabase();
    addTearDown(db.close);
    final repo = AmolRepository(db);
    final member = await repo.ensureLocalMember(email: 'a@b.com', displayName: 'আ');
    final catalog = HabitCatalog.fromJson(<String, dynamic>{
      'categories': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'body', 'title': 'শরীর ও স্বাস্থ্য', 'order': 1},
      ],
      'habits': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'water', 'category': 'body', 'title': 'পর্যাপ্ত পানি পান', 'polarity': 'positive', 'target': '৮ গ্লাস', 'frequency': 'daily'},
      ],
    });
    await repo.importCatalog(catalog, ownerMemberId: member.memberId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('পর্যাপ্ত পানি পান'), findsOneWidget);
    expect(find.textContaining('আজকের অগ্রগতি'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect((await repo.logEvents()).length, 1);
    expect(find.text('আজকের সব আমল সম্পন্ন'), findsOneWidget);
  });


  testWidgets('the five prayers and tahajjud get their own salah section', (tester) async {
    final db = openMemoryDatabase();
    addTearDown(db.close);
    final repo = AmolRepository(db);
    final member = await repo.ensureLocalMember(email: 'a@b.com', displayName: 'আ');
    final catalog = HabitCatalog.fromJson(<String, dynamic>{
      'categories': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'fajr', 'title': 'ফজরের আমল', 'order': 1},
        <String, dynamic>{'id': 'isha', 'title': 'ইশা বাদের আমল', 'order': 2},
        <String, dynamic>{'id': 'tahajjud', 'title': 'তাহাজ্জুদের আমল', 'order': 3},
        <String, dynamic>{'id': 'body', 'title': 'শরীর ও স্বাস্থ্য', 'order': 4},
      ],
      'habits': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'fajr-salah', 'category': 'fajr', 'title': 'ফজরের সালাত', 'polarity': 'positive', 'target': 'আওয়াল ওয়াক্ত', 'frequency': 'daily'},
        <String, dynamic>{'id': 'fajr-quran', 'category': 'fajr', 'title': 'কুরআন তিলাওয়াত', 'polarity': 'positive', 'target': '৫ পৃষ্ঠা', 'frequency': 'daily'},
        <String, dynamic>{'id': 'isha-salah', 'category': 'isha', 'title': 'ইশার সালাত', 'polarity': 'positive', 'target': 'আওয়াল ওয়াক্ত', 'frequency': 'daily'},
        <String, dynamic>{'id': 'tahajjud-salah', 'category': 'tahajjud', 'title': 'তাহাজ্জুদ সালাত', 'polarity': 'positive', 'target': 'রাতের শেষ অংশ', 'frequency': 'daily'},
        <String, dynamic>{'id': 'water', 'category': 'body', 'title': 'পর্যাপ্ত পানি পান', 'polarity': 'positive', 'target': '৮ গ্লাস', 'frequency': 'daily'},
      ],
    });
    await repo.importCatalog(catalog, ownerMemberId: member.memberId);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // The dedicated section exists with its subtitle and a 0/3 counter.
    expect(find.text('সালাত'), findsOneWidget);
    expect(find.text('পাঁচ ওয়াক্ত নামাজ ও তাহাজ্জুদ'), findsOneWidget);
    expect(find.text('০ / ৩'), findsOneWidget);

    // All three prayers are listed in the salah section, in prayer order.
    for (final title in <String>[
      'ফজরের সালাত',
      'ইশার সালাত',
      'তাহাজ্জুদ সালাত',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }

    // Marking a prayer done raises only the salah counter.
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'ফজরের সালাত'),
        matching: find.byType(Checkbox),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('১ / ৩'), findsOneWidget);

    // Non-prayer amol keep their own groups further down the list.
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('কুরআন তিলাওয়াত'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('ফজরের আমল'), findsOneWidget);
    expect(find.text('কুরআন তিলাওয়াত'), findsOneWidget);
    // A group that held only prayers is gone entirely.
    expect(find.text('তাহাজ্জুদের আমল'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('পর্যাপ্ত পানি পান'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('শরীর ও স্বাস্থ্য'), findsOneWidget);
    expect(find.text('পর্যাপ্ত পানি পান'), findsOneWidget);
  });
  testWidgets('empty state offers to add a habit', (tester) async {
    final db = openMemoryDatabase();
    addTearDown(db.close);
    await AmolRepository(db).ensureLocalMember(email: 'a@b.com', displayName: 'আ');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('এখনো কোনো আমল নেই'), findsOneWidget);
    expect(find.text('আমল যোগ করুন'), findsWidgets);
  });
}
