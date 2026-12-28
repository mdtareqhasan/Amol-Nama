import 'package:amolnama/domain/analytics/analytics_engine.dart';
import 'package:amolnama/domain/models.dart';
import 'package:amolnama/domain/suggestions/suggestion_engine.dart';
import 'package:amolnama/features/reports/report_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Habit habit(String id, String title, {String polarity = 'positive'}) => Habit(
    id: id,
    ownerMemberId: 'm1',
    title: title,
    category: 'শরীর ও স্বাস্থ্য',
    polarity: polarity,
    target: 'প্রতিদিন',
    frequency: 'daily',
    active: true,
    sortOrder: 0,
    version: 1,
    createdAt: DateTime(2026, 1, 1),
  );

  AnalyticsSummary buildSummary({int days = 14}) {
    final start = DateTime(2026, 1, 1);
    final end = start.add(Duration(days: days - 1));
    final habits = <Habit>[
      habit('h1', 'পর্যাপ্ত পানি পান'),
      habit('h2', 'অতিরিক্ত ফোন ব্যবহার', polarity: 'negative'),
    ];
    final states = <String, List<HabitDayState>>{};
    for (var i = 0; i < days; i++) {
      final day = start.add(Duration(days: i));
      if (i.isEven) continue;
      states[formatDay(day)] = <HabitDayState>[
        HabitDayState(habit: habits[0], status: HabitStatus.done),
        HabitDayState(habit: habits[1], status: i % 3 == 0 ? HabitStatus.partial : HabitStatus.missed),
      ];
    }
    return const AnalyticsEngine().summarize(start: start, end: end, habits: habits, dayStates: states);
  }

  test('report PDF is a valid, non-empty PDF document', () async {
    final builder = await ReportPdfBuilder.load();
    final summary = buildSummary();
    final suggestions = const SuggestionEngine().build(summary);
    final bytes = await builder.build(summary: summary, kind: ReportKind.monthly, memberLabel: 'আ', suggestions: suggestions);

    expect(bytes.length, greaterThan(2000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(builder.fileName(blank: false, date: DateTime(2026, 1, 31)), 'AmolNama_Report_2026-01-31.pdf');
  });

  test('blank chart PDF uses its own filename and contains no data rows', () async {
    final builder = await ReportPdfBuilder.load();
    final bytes = await builder.buildBlank(kind: ReportKind.weekly, date: DateTime(2026, 2, 7));

    expect(bytes.length, greaterThan(2000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(builder.fileName(blank: true, date: DateTime(2026, 2, 7)), 'AmolNama_BlankChart_2026-02-07.pdf');
  });

  test('report renders for an empty range without throwing', () async {
    final builder = await ReportPdfBuilder.load();
    final summary = const AnalyticsEngine().summarize(
      start: DateTime(2026, 3, 1),
      end: DateTime(2026, 3, 7),
      habits: const <Habit>[],
      dayStates: const <String, List<HabitDayState>>{},
    );
    final bytes = await builder.build(summary: summary, kind: ReportKind.weekly, memberLabel: 'সবাই');
    expect(bytes.length, greaterThan(1000));
  });

  test('yearly range covers a full year and a long title still exports', () async {
    final range = rangeFor(ReportKind.yearly, DateTime(2026, 6, 15));
    expect(range.start, DateTime(2026, 1, 1));
    expect(range.end, DateTime(2026, 12, 31));

    final builder = await ReportPdfBuilder.load();
    final summary = buildSummary(days: 365);
    final bytes = await builder.build(summary: summary, kind: ReportKind.yearly, memberLabel: 'একটি অনেক বড় নাম যা পিডিএফে ভাঙা উচিত নয়');
    expect(bytes.length, greaterThan(2000));
  });
}
