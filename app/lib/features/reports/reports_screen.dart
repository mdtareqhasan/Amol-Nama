import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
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
                              reportKindLabel(k, AppLanguage.of(context)),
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
            '${dateIn(context, range.start)} — ${dateIn(context, range.end)}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (members.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: DropdownButtonFormField<String?>(
                initialValue: memberId,
                decoration: InputDecoration(
                  labelText: t(context, 'analytics.member'),
                ),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(t(context, 'common.everyone')),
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
                            '${reportKindLabel(kind, AppLanguage.of(context))} ${t(context, 'reports.title')}',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dateIn(context, range.start)} — ${dateIn(context, range.end)}',
                            style: const TextStyle(
                              color: PaperPalette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(height: 1, color: PaperPalette.softGold),
                          const SizedBox(height: 12),
                          Text(
                            '${t(context, 'reports.completion')} ${percentIn(context, summary.completionRate)} • ${t(context, 'analytics.consistency')} ${percentIn(context, summary.consistency)} • ${t(context, 'reports.improvement')} ${summary.improvement >= 0 ? '+' : '-'}${percentIn(context, summary.improvement.abs())}',
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${numberIn(context, summary.successes)}/${numberIn(context, summary.expected)} ${t(context, 'analytics.amolDays')} • ${numberIn(context, summary.activeDays)}/${numberIn(context, summary.totalDays)} ${t(context, 'reports.activeDays')}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PaperPalette.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            icon: Icons.picture_as_pdf_outlined,
                            label: t(context, 'reports.withChart'),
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
                            label: t(context, 'reports.blankChart'),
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
      setState(
        () => _message = '$name ${t(context, 'reports.pdfReadySuffix')}',
      );
    } catch (e) {
      setState(() => _message = '${t(context, 'reports.pdfError')}: $e');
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
