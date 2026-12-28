import 'dart:convert';
import 'dart:io';

import 'package:amolnama/domain/catalog/amol_reference.dart';
import 'package:amolnama/domain/catalog/habit_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = HabitCatalog.fromJson(
    jsonDecode(File('assets/content/habit_catalog.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final references = AmolReferenceCatalog.fromJson(
    jsonDecode(File('assets/content/amol_references.json').readAsStringSync()) as Map<String, dynamic>,
  );

  test('every catalog amol has at least one Quran or hadith reference', () {
    for (final habit in catalog.habits) {
      final refs = references.forHabit(habit.id);
      expect(refs, isNotEmpty, reason: '${habit.id} has no reference');
    }
  });

  test('references only cover amol that exist in the catalog', () {
    final catalogIds = catalog.habits.map((h) => h.id).toSet();
    for (final id in references.byHabitId.keys) {
      expect(catalogIds.contains(id), isTrue, reason: '$id is not a catalog amol');
    }
  });

  test('each reference has kind, citation and both translations', () {
    for (final entry in references.byHabitId.entries) {
      for (final reference in entry.value) {
        expect(reference.kind, anyOf('quran', 'hadith'), reason: entry.key);
        expect(reference.reference, isNotEmpty, reason: entry.key);
        expect(reference.bengali, isNotEmpty, reason: entry.key);
        expect(reference.english, isNotEmpty, reason: entry.key);
      }
    }
  });

  test('the page covers both books with a meaningful number of citations', () {
    final all = references.byHabitId.values.expand((refs) => refs).toList();
    final quran = all.where((r) => r.isQuran).length;
    final hadith = all.where((r) => !r.isQuran).length;
    expect(quran, greaterThanOrEqualTo(30));
    expect(hadith, greaterThanOrEqualTo(30));
    expect(all.length, greaterThanOrEqualTo(catalog.habits.length));
  });

  test('Bengali text carries no stray foreign script', () {
    // Guards against a corrupted translation sneaking into the generated asset.
    final stray = RegExp(r'[\u4e00-\u9fff\u0400-\u04ff\u0600-\u06ff]');
    for (final entry in references.byHabitId.entries) {
      for (final reference in entry.value) {
        expect(stray.hasMatch(reference.bengali), isFalse, reason: entry.key);
        expect(stray.hasMatch(reference.reference), isFalse, reason: entry.key);
      }
    }
  });

  test('language switch picks the matching translation', () {
    final first = references.forHabit('fajr-salah').first;
    expect(first.textFor('bn'), first.bengali);
    expect(first.textFor('en'), first.english);
    expect(first.textFor('en'), isNot(first.bengali));
  });
}
