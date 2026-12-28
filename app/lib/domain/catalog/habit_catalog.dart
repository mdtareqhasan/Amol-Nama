import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.order,
    this.optional = false,
  });

  final String id;
  final String title;
  final String titleEn;
  final int order;
  final bool optional;

  String titleFor(String languageCode) =>
      languageCode == 'en' ? titleEn : title;
}

class CatalogHabit {
  const CatalogHabit({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.titleEn,
    required this.polarity,
    required this.target,
    required this.targetEn,
    required this.frequency,
  });

  final String id;
  final String categoryId;
  final String title;
  final String titleEn;
  final String polarity; // positive | negative
  final String target;
  final String targetEn;
  final String frequency; // daily | weekly

  bool get isNegative => polarity == 'negative';

  /// Bengali is the default; `en` falls back to Bengali when a translation is
  /// missing, so an older catalog file still renders.
  String titleFor(String languageCode) =>
      languageCode == 'en' && titleEn.isNotEmpty ? titleEn : title;

  String targetFor(String languageCode) =>
      languageCode == 'en' && targetEn.isNotEmpty ? targetEn : target;
}

/// Default amol catalog loaded from `assets/content/habit_catalog.json`.
/// The first groups mirror the supplied Bengali amol sheet; the rest are extra
/// starter amol the user can opt into from settings.
class HabitCatalog {
  HabitCatalog({required this.categories, required this.habits});

  final List<CatalogCategory> categories;
  final List<CatalogHabit> habits;

  static const String assetPath = 'assets/content/habit_catalog.json';

  /// Groups transcribed from the supplied amol sheet.
  static const Set<String> sheetCategories = <String>{
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
    'tahajjud',
    'other',
    'dua',
  };

  /// Groups that count as spiritual practice, so the user can opt out of salah
  /// and dhikr entirely without touching the daily-life amol.
  static const Set<String> spiritualCategories = <String>{
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
    'tahajjud',
    'other',
    'dua',
  };

  static Future<HabitCatalog> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return HabitCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory HabitCatalog.fromJson(Map<String, dynamic> json) {
    final categories =
        (json['categories'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .map(
              (e) => CatalogCategory(
                id: e['id'] as String,
                title: e['title'] as String,
                titleEn: (e['titleEn'] as String?) ?? e['title'] as String,
                order: e['order'] as int,
                optional: (e['optional'] as bool?) ?? false,
              ),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    final habits = (json['habits'] as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .map(
          (e) => CatalogHabit(
            id: e['id'] as String,
            categoryId: e['category'] as String,
            title: e['title'] as String,
            titleEn: (e['titleEn'] as String?) ?? e['title'] as String,
            polarity: e['polarity'] as String,
            target: e['target'] as String,
            targetEn: (e['targetEn'] as String?) ?? e['target'] as String,
            frequency: e['frequency'] as String,
          ),
        )
        .toList();

    return HabitCatalog(categories: categories, habits: habits);
  }

  CatalogCategory _category(String id) => categories.firstWhere(
    (c) => c.id == id,
    orElse: () => const CatalogCategory(
      id: '',
      title: 'অন্যান্য',
      titleEn: 'Other',
      order: 99,
    ),
  );

  String categoryTitle(String id) => _category(id).title;

  String categoryTitleFor(String id, String languageCode) =>
      _category(id).titleFor(languageCode);

  List<CatalogHabit> habitsIn(String categoryId) =>
      habits.where((h) => h.categoryId == categoryId).toList();

  /// The amol from the supplied sheet, in sheet order.
  List<CatalogHabit> get sheetHabits =>
      habits.where((h) => sheetCategories.contains(h.categoryId)).toList();

  /// Extra starter amol that were not on the sheet.
  List<CatalogHabit> get extraHabits =>
      habits.where((h) => !sheetCategories.contains(h.categoryId)).toList();
}
