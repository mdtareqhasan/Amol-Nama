import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/catalog/amol_reference.dart';
import '../../domain/catalog/habit_catalog.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';

/// One page listing every catalog amol with its Quran and hadith citations.
/// Search + category/kind filters only narrow the existing verified dataset.
class ReferencesScreen extends ConsumerStatefulWidget {
  const ReferencesScreen({super.key});

  @override
  ConsumerState<ReferencesScreen> createState() => _ReferencesScreenState();
}

/// Catalog category ids that belong to the five prayers.
const Set<String> _salahCategories = <String>{
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha',
};

class _ReferencesScreenState extends ConsumerState<ReferencesScreen> {
  String _query = '';
  String _category = 'all'; // all | salah | dua | other
  String _kind = 'all'; // all | quran | hadith

  bool _categoryMatches(String categoryId) => switch (_category) {
    'salah' => _salahCategories.contains(categoryId),
    'dua' => categoryId == 'dua',
    'other' => !_salahCategories.contains(categoryId) && categoryId != 'dua',
    _ => true,
  };

  String _filterLabel(String key) {
    final en = AppLanguage.of(context) == english;
    return switch (key) {
      'all' => en ? 'All' : 'সব',
      'salah' => en ? 'Salah' : 'সালাত',
      'dua' => en ? 'Dua & Dhikr' : 'দুআ ও যিকির',
      'other' => en ? 'Other' : 'অন্যান্য',
      'quran' => en ? 'Quran' : 'কুরআন',
      'hadith' => en ? 'Hadith' : 'হাদিস',
      _ => key,
    };
  }

  Widget _chip(String value, String current, ValueChanged<String> onPick) {
    final selected = value == current;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          _filterLabel(value),
          style: TextStyle(
            color: selected ? Colors.white : PaperPalette.textPrimary,
          ),
        ),
        selected: selected,
        onSelected: (_) => onPick(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = AppLanguage.of(context);
    final catalogAsync = ref.watch(habitCatalogProvider);
    final referencesAsync = ref.watch(amolReferenceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'references.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'references.subtitle'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: AsyncView<HabitCatalog>(
        value: catalogAsync,
        data: (catalog) => AsyncView<AmolReferenceCatalog>(
          value: referencesAsync,
          data: (references) =>
              _body(context, catalog, references, languageCode),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    HabitCatalog catalog,
    AmolReferenceCatalog references,
    String languageCode,
  ) {
    final needle = _query.trim().toLowerCase();
    final groups = <String, List<(CatalogHabit, List<AmolReference>)>>{};
    for (final habit in catalog.habits) {
      if (!_categoryMatches(habit.categoryId)) continue;
      final title = habit.titleFor(languageCode);
      if (needle.isNotEmpty &&
          !title.toLowerCase().contains(needle) &&
          !habit.title.contains(_query.trim())) {
        continue;
      }
      var refs = references.forHabit(habit.id);
      if (_kind != 'all') {
        refs = refs.where((r) => r.kind == _kind).toList();
        if (refs.isEmpty) continue;
      }
      groups
          .putIfAbsent(
            habit.categoryId,
            () => <(CatalogHabit, List<AmolReference>)>[],
          )
          .add((habit, refs));
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: PaperPalette.emerald),
              labelText: t(context, 'references.search'),
              filled: true,
              fillColor: PaperPalette.cardWhite,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: PaperPalette.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: PaperPalette.border),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
          child: Row(
            children: <Widget>[
              _chip('all', _category, (v) => setState(() => _category = v)),
              _chip('salah', _category, (v) => setState(() => _category = v)),
              _chip('dua', _category, (v) => setState(() => _category = v)),
              _chip('other', _category, (v) => setState(() => _category = v)),
              const SizedBox(width: 6),
              Container(width: 1, height: 22, color: PaperPalette.border),
              const SizedBox(width: 10),
              _chip('all', _kind, (v) => setState(() => _kind = v)),
              _chip('quran', _kind, (v) => setState(() => _kind = v)),
              _chip('hadith', _kind, (v) => setState(() => _kind = v)),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? EmptyState(
                  title: t(context, 'references.noResults'),
                  message: t(context, 'references.noResultsHint'),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  children: <Widget>[
                    ...groups.entries.map(
                      (entry) => PaperSection(
                        title: catalog.categoryTitleFor(
                          entry.key,
                          languageCode,
                        ),
                        child: Column(
                          children: entry.value
                              .map(
                                (pair) => _ReferencedAmol(
                                  habit: pair.$1,
                                  references: pair.$2,
                                  languageCode: languageCode,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ReferencedAmol extends StatelessWidget {
  const _ReferencedAmol({
    required this.habit,
    required this.references,
    required this.languageCode,
  });

  final CatalogHabit habit;
  final List<AmolReference> references;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            habit.titleFor(languageCode),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (references.isEmpty)
            Text(
              t(context, 'references.none'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            )
          else
            ...references.map(
              (reference) => _ReferenceCard(
                reference: reference,
                languageCode: languageCode,
              ),
            ),
        ],
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({required this.reference, required this.languageCode});

  final AmolReference reference;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final isQuran = reference.isQuran;
    final label = isQuran
        ? t(context, 'references.quran')
        : t(context, 'references.hadith');
    final accent = isQuran ? PaperPalette.emerald : PaperPalette.antiqueGold;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isQuran ? PaperPalette.lightSage : PaperPalette.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isQuran ? PaperPalette.border : PaperPalette.softGold,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                isQuran
                    ? Icons.menu_book_outlined
                    : Icons.auto_stories_outlined,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reference.reference,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: PaperPalette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (reference.arabic.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                reference.arabic,
                textDirection: TextDirection.rtl,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(height: 1.9),
              ),
            ),
            const SizedBox(height: 8),
            Container(height: 1, color: PaperPalette.softGold),
            const SizedBox(height: 8),
          ],
          // Both translations are always shown, exactly as stored in the
          // verified dataset — nothing invented or modified.
          Text(
            reference.bengali,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (reference.english.isNotEmpty &&
              reference.english != reference.bengali) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              reference.english,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
