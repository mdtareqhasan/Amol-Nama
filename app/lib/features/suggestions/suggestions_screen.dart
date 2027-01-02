import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';

class SuggestionsScreen extends ConsumerWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(reportKindProvider);
    final memberId = ref.watch(reportMemberProvider);
    final range = rangeFor(kind, ref.watch(selectedDateProvider));
    final args = (start: range.start, end: range.end, memberId: memberId);
    final suggestionsAsync = ref.watch(suggestionsProvider(args));
    final dismissed = ref.watch(dismissedSuggestionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'suggestions.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'suggestions.subtitle'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: AsyncView<List<Suggestion>>(
        value: suggestionsAsync,
        data: (suggestions) {
          final visible = suggestions
              .where((s) => !dismissed.contains(s.id))
              .toList();
          if (visible.isEmpty) {
            return EmptyState(
              title: t(context, 'suggestions.emptyTitle'),
              message: t(context, 'suggestions.emptyMessage'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: visible.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _SuggestionCard(suggestion: visible[index]),
          );
        },
      ),
    );
  }
}

final dismissedSuggestionsProvider =
    NotifierProvider<DismissedSuggestionsNotifier, Set<String>>(
      DismissedSuggestionsNotifier.new,
    );

class DismissedSuggestionsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void dismiss(String id) => state = <String>{...state, id};

  void restoreAll() => state = <String>{};
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({required this.suggestion});

  final Suggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (bg, icon, iconColor) = switch (suggestion.id.split('-').first) {
      'reinforce' => (
        PaperPalette.lightSage,
        Icons.trending_up,
        PaperPalette.emerald,
      ),
      'shrink' => (
        PaperPalette.cream,
        Icons.straighten_outlined,
        PaperPalette.antiqueGold,
      ),
      'experiment' => (
        PaperPalette.warmBeige,
        Icons.swap_horiz_outlined,
        PaperPalette.emerald,
      ),
      'reduce' => (
        PaperPalette.softSage,
        Icons.list_outlined,
        PaperPalette.emerald,
      ),
      'replace' => (
        PaperPalette.cream,
        Icons.autorenew_outlined,
        PaperPalette.antiqueGold,
      ),
      'trend' => (
        PaperPalette.lightSage,
        Icons.show_chart_outlined,
        PaperPalette.emerald,
      ),
      'group' => (
        PaperPalette.softSage,
        Icons.groups_outlined,
        PaperPalette.emerald,
      ),
      _ => (
        PaperPalette.cardWhite,
        Icons.lightbulb_outline,
        PaperPalette.emerald,
      ),
    };
    return PremiumCard(
      color: bg,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: PaperPalette.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Chip(
                label: Text(suggestion.confidence),
                backgroundColor: PaperPalette.cardWhite,
                side: const BorderSide(color: PaperPalette.border),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(suggestion.message),
          const SizedBox(height: 10),
          _Fact(label: t(context, 'suggestions.why'), value: suggestion.reason),
          _Fact(
            label: t(context, 'suggestions.dataWindow'),
            value: suggestion.dataWindow,
          ),
          _Fact(
            label: t(context, 'suggestions.limitations'),
            value: suggestion.limitations,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton(
                onPressed: () => ref
                    .read(dismissedSuggestionsProvider.notifier)
                    .dismiss(suggestion.id),
                child: Text(t(context, 'suggestions.dismissLater')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: PaperPalette.inkSoft),
          children: <InlineSpan>[
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: PaperPalette.ink,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

String suggestionWindowLabel(AnalyticsSummary summary) =>
    '${bnDate(summary.start)} — ${bnDate(summary.end)}';
