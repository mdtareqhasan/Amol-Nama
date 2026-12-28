import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One Quran or hadith citation attached to an amol.
class AmolReference {
  const AmolReference({
    required this.kind,
    required this.reference,
    required this.arabic,
    required this.bengali,
    required this.english,
  });

  /// `quran` or `hadith`.
  final String kind;

  /// Surah/ayah or collection and number, e.g. `সূরাহ আল-বাকারাহ ২:৪৫`.
  final String reference;

  /// Arabic text when the source is short enough to quote, else empty.
  final String arabic;

  final String bengali;
  final String english;

  bool get isQuran => kind == 'quran';

  String textFor(String languageCode) => languageCode == 'en' ? english : bengali;
}

/// References for a single catalog amol, keyed by catalog habit id.
class AmolReferenceEntry {
  const AmolReferenceEntry({required this.habitId, required this.references});

  final String habitId;
  final List<AmolReference> references;
}

/// Loads `assets/content/amol_references.json`.
class AmolReferenceCatalog {
  const AmolReferenceCatalog(this.byHabitId);

  final Map<String, List<AmolReference>> byHabitId;

  static const String assetPath = 'assets/content/amol_references.json';

  static const AmolReferenceCatalog empty = AmolReferenceCatalog(
    <String, List<AmolReference>>{},
  );

  static Future<AmolReferenceCatalog> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return AmolReferenceCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory AmolReferenceCatalog.fromJson(Map<String, dynamic> json) {
    final out = <String, List<AmolReference>>{};
    final habits = (json['habits'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    for (final entry in habits.entries) {
      final list = (entry.value as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .map(
            (e) => AmolReference(
              kind: e['kind'] as String,
              reference: e['reference'] as String,
              arabic: (e['arabic'] as String?) ?? '',
              bengali: e['bengali'] as String,
              english: (e['english'] as String?) ?? e['bengali'] as String,
            ),
          )
          .toList();
      if (list.isNotEmpty) out[entry.key] = list;
    }
    return AmolReferenceCatalog(out);
  }

  List<AmolReference> forHabit(String habitId) =>
      byHabitId[habitId] ?? const <AmolReference>[];
}
