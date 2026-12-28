import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../app/providers.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';
import 'report_pdf_builder.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _busy = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final kind = ref.watch(reportKindProvider);
    final memberId = ref.watch(reportMemberProvider);
    final anchor = ref.watch(selectedDateProvider);
    final range = rangeFor(kind, anchor);
    final args = (start: range.start, end: range.end, memberId: memberId);
    final summaryAsync = ref.watch(analyticsProvider(args));
    final suggestionsAsync = ref.watch(suggestionsProvider(args));
    final members = ref.watch(membersProvider).value ?? const <Member>[];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t(context, 'reports.title'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'reports.subtitle'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: <Widget>[
          Row(
            children: ReportKind.values.map((k) {
              final selected = k == kind;
              final icon = switch (k) {
                ReportKind.weekly => Icons.view_week_outlined,
                ReportKind.monthly => Icons.calendar_month_outlined,
                ReportKind.yearly => Icons.calendar_today_outlined,
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: k == ReportKind.values.first ? 0 : 10,
                  ),
                  child: Material(
                    color: selected
                        ? PaperPalette.deepForest
                        : PaperPalette.cardWhite,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => ref.read(reportKindProvider.notifier).set(k),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? PaperPalette.deepForest
                                : PaperPalette.border,
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              icon,
                              color: selected
                                  ? PaperPalette.softGold
                                  : PaperPalette.emerald,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              k.bn,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : PaperPalette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            '${bnDate(range.start)} — ${bnDate(range.end)}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (members.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: DropdownButtonFormField<String?>(
                initialValue: memberId,
                decoration: const InputDecoration(labelText: 'সদস্য'),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('সবাই'),
                  ),
                  ...members
                      .where((m) => m.isActive)
                      .map(
                        (m) => DropdownMenuItem<String?>(
                          value: m.memberId,
                          child: Text(m.displayName),
                        ),
                      ),
                ],
                onChanged: (value) =>
                    ref.read(reportMemberProvider.notifier).set(value),
              ),
            ),
          const SizedBox(height: 16),
          AsyncView<AnalyticsSummary>(
            value: summaryAsync,
            data: (summary) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PremiumCard(
                  padding: const EdgeInsets.all(20),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        right: -16,
                        top: -20,
                        child: Opacity(
                          opacity: 0.14,
                          child: Image.asset(
                            'assets/images/islamic_arch.png',
                            width: 110,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${kind.bn} প্রতিবেদন',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${bnDate(range.start)} — ${bnDate(range.end)}',
                            style: const TextStyle(
                              color: PaperPalette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(height: 1, color: PaperPalette.softGold),
                          const SizedBox(height: 12),
                          Text(
                            'সম্পন্ন ${bnPercent(summary.completionRate)} • ধারাবাহিকতা ${bnPercent(summary.consistency)} • উন্নতি ${summary.improvement >= 0 ? '+' : '-'}${bnPercent(summary.improvement.abs())}',
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${bnNumber(summary.successes)}/${bnNumber(summary.expected)} আমল-দিন • ${bnNumber(summary.activeDays)}/${bnNumber(summary.totalDays)} সক্রিয় দিন',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PaperPalette.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            icon: Icons.picture_as_pdf_outlined,
                            label: 'চার্টসহ PDF',
                            onPressed: _busy
                                ? null
                                : () => _download(
                                    summary,
                                    suggestionsAsync.value ??
                                        const <Suggestion>[],
                                    kind,
                                    range.end,
                                    false,
                                  ),
                          ),
                          const SizedBox(height: 10),
                          SecondaryButton(
                            icon: Icons.grid_on_outlined,
                            label: 'ফাঁকা চার্ট PDF',
                            onPressed: _busy
                                ? null
                                : () => _download(
                                    summary,
                                    const <Suggestion>[],
                                    kind,
                                    range.end,
                                    true,
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _message!,
                      style: const TextStyle(color: PaperPalette.inkSoft),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _download(
    AnalyticsSummary summary,
    List<Suggestion> suggestions,
    ReportKind kind,
    DateTime date,
    bool blank,
  ) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final builder = await ReportPdfBuilder.load();
      final bytes = blank
          ? await builder.buildBlank(kind: kind, date: date)
          : await builder.build(
              summary: summary,
              kind: kind,
              memberLabel: _memberLabel(),
              suggestions: suggestions,
            );
      final name = builder.fileName(blank: blank, date: date);
      await Printing.layoutPdf(onLayout: (_) async => bytes, name: name);
      await Printing.sharePdf(bytes: bytes, filename: name);
      setState(() => _message = '$name প্রস্তুত হয়েছে।');
    } catch (e) {
      setState(() => _message = 'PDF তৈরি করা যায়নি: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _memberLabel() {
    final id = ref.read(reportMemberProvider);
    if (id == null) return 'সবাই';
    final members = ref.read(membersProvider).value ?? const <Member>[];
    for (final member in members) {
      if (member.memberId == id) return member.displayName;
    }
    return 'সদস্য';
  }
}
