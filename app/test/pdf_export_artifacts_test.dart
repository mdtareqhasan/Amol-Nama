import 'dart:io';

import 'package:amolnama/domain/analytics/analytics_engine.dart';
import 'package:amolnama/domain/models.dart';
import 'package:amolnama/domain/suggestions/suggestion_engine.dart';
import 'package:amolnama/features/reports/report_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes the two PDF deliverables to `build/pdf-samples/` so they can be
/// inspected (page count, extracted text, rendered page) outside the test run.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export report and blank chart PDFs as inspectable artifacts', () async {
    final builder = await ReportPdfBuilder.load();
    final start = DateTime(2026, 1, 1);
    final end = DateTime(2026, 1, 14);
    final habits = <Habit>[
      Habit(
        id: 'h1',
        ownerMemberId: 'm1',
        title: 'পর্যাপ্ত পানি পান',
        category: 'শরীর ও স্বাস্থ্য',
        polarity: 'positive',
        target: '৮ গ্লাস',
        frequency: 'daily',
        active: true,
        sortOrder: 0,
        version: 1,
        createdAt: start,
      ),
      Habit(
        id: 'h2',
        ownerMemberId: 'm1',
        title: 'অতিরিক্ত ফোন ব্যবহার',
        category: 'স্ক্রিন ও ডিজিটাল ভারসাম্য',
        polarity: 'negative',
        target: 'এড়িয়ে চলা',
        frequency: 'daily',
        active: true,
        sortOrder: 1,
        version: 1,
        createdAt: start,
      ),
    ];

    final states = <String, List<HabitDayState>>{};
    for (var i = 0; i < 14; i++) {
      final day = start.add(Duration(days: i));
      if (i.isOdd) continue;
      states[formatDay(day)] = <HabitDayState>[
        HabitDayState(habit: habits[0], status: HabitStatus.done),
        HabitDayState(habit: habits[1], status: i % 4 == 0 ? HabitStatus.done : HabitStatus.missed),
      ];
    }

    final summary = const AnalyticsEngine().summarize(start: start, end: end, habits: habits, dayStates: states);
    final suggestions = const SuggestionEngine().build(summary);

    final dir = Directory('build/pdf-samples')..createSync(recursive: true);
    final report = await builder.build(summary: summary, kind: ReportKind.monthly, memberLabel: 'আ', suggestions: suggestions);
    final blank = await builder.buildBlank(kind: ReportKind.monthly, date: end);

    File('${dir.path}/${builder.fileName(blank: false, date: end)}').writeAsBytesSync(report);
    File('${dir.path}/${builder.fileName(blank: true, date: end)}').writeAsBytesSync(blank);

    expect(report.length, greaterThan(2000));
    expect(blank.length, greaterThan(2000));
  });
}
