import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/strings.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';

/// Builds the vector PDF report and the blank chart template. Both are plain
/// Dart so they can be unit-tested without a device.
class ReportPdfBuilder {
  ReportPdfBuilder({pw.Font? regular, pw.Font? bold}) {
    _regular = regular;
    _bold = bold;
  }

  late final pw.Font? _regular;
  late final pw.Font? _bold;

  static const PdfColor ink = PdfColor.fromInt(0xFF1B2A3A);
  static const PdfColor soft = PdfColor.fromInt(0xFF5B6B7B);
  static const PdfColor rule = PdfColor.fromInt(0xFFE4E1D8);
  static const PdfColor accent = PdfColor.fromInt(0xFF2E9E6B);

  /// Bengali glyphs need an embedded font; the bundled Noto Sans Bengali file
  /// is used so the PDF never falls back to a missing-glyph box.
  static Future<ReportPdfBuilder> load() async {
    final regularData = await rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf');
    return ReportPdfBuilder(
      regular: pw.Font.ttf(regularData),
      bold: pw.Font.ttf(boldData),
    );
  }

  /// Noto Sans Bengali covers the Bengali block only, so Latin digits and
  /// punctuation fall back to the built-in Helvetica face.
  pw.ThemeData get _theme => pw.ThemeData.withFont(
    base: _regular,
    bold: _bold,
    fontFallback: <pw.Font>[pw.Font.helvetica(), pw.Font.helveticaBold()],
  );

  String fileName({required bool blank, required DateTime date}) =>
      'AmolNama_${blank ? 'BlankChart' : 'Report'}_${formatDay(date)}.pdf';

  Future<Uint8List> build({
    required AnalyticsSummary summary,
    required ReportKind kind,
    required String memberLabel,
    List<Suggestion> suggestions = const <Suggestion>[],
  }) async {
    final doc = pw.Document(theme: _theme, title: 'আমলনামা ${kind.bn} প্রতিবেদন');
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => <pw.Widget>[
          _header(kind, memberLabel, summary),
          pw.SizedBox(height: 12),
          _summaryCards(summary),
          pw.SizedBox(height: 14),
          _trendChart(summary),
          pw.SizedBox(height: 14),
          _categoryBars(summary),
          pw.SizedBox(height: 14),
          _habitTable(summary),
          if (suggestions.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 14),
            _suggestions(suggestions),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// Same frame as the report chart, with axes, grid, legend and write-in
  /// fields, but no data — for printing and filling by hand.
  Future<Uint8List> buildBlank({required ReportKind kind, required DateTime date}) async {
    final doc = pw.Document(theme: _theme, title: 'আমলনামা ফাঁকা চার্ট');
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Text('আমলনামা - ফাঁকা ${kind.bn} চার্ট', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            pw.Text('তারিখ: ${bnDate(date)}', style: const pw.TextStyle(fontSize: 11, color: soft)),
            pw.SizedBox(height: 10),
            _writeInFields(),
            pw.SizedBox(height: 14),
            pw.SizedBox(height: 220, child: _blankFrame()),
            pw.SizedBox(height: 8),
            pw.Text('নিজে হাতে পূরণ করুন: প্রতিটি ঘরে একদিনের সম্পন্নের হার (০-১০০%)।',
                style: const pw.TextStyle(fontSize: 10, color: soft)),
            pw.SizedBox(height: 14),
            _blankHabitTable(),
          ],
        ),
      ),
    );
    return doc.save();
  }

  pw.Widget _header(ReportKind kind, String memberLabel, AnalyticsSummary summary) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('আমলনামা', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: ink)),
        pw.SizedBox(height: 2),
        pw.Text('${kind.bn} প্রতিবেদন : $memberLabel', style: pw.TextStyle(fontSize: 13, color: soft)),
        pw.SizedBox(height: 2),
        pw.Text('${bnDate(summary.start)} থেকে ${bnDate(summary.end)}', style: const pw.TextStyle(fontSize: 11, color: soft)),
        pw.Divider(color: rule),
      ],
    );
  }

  pw.Widget _summaryCards(AnalyticsSummary summary) {
    final cards = <(String, String)>[
      ('সম্পন্নের হার', bnPercent(summary.completionRate)),
      ('ধারাবাহিকতা', bnPercent(summary.consistency)),
      ('৭ দিনের গড়', bnPercent(summary.rolling7)),
      ('উন্নতি', '${summary.improvement >= 0 ? '+' : '-'}${bnPercent(summary.improvement.abs())}'),
    ];
    return pw.Row(
      children: cards
          .map(
            (c) => pw.Expanded(
              child: pw.Container(
                margin: const pw.EdgeInsets.only(right: 8),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: rule), borderRadius: pw.BorderRadius.circular(8)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Text(c.$1, style: const pw.TextStyle(fontSize: 9, color: soft)),
                    pw.SizedBox(height: 4),
                    pw.Text(c.$2, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: ink)),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  pw.Widget _trendChart(AnalyticsSummary summary) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('দৈনিক সম্পন্নের ধারা', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.SizedBox(height: 150, child: _lineChart(summary.daily)),
        pw.Text('উল্লম্ব রেখা: ০% (নিচে) থেকে ১০০% (উপরে), অনুভূমিক রেখা: দিন',
            style: const pw.TextStyle(fontSize: 9, color: soft)),
      ],
    );
  }

  pw.Widget _lineChart(List<DailyPoint> points) {
    return pw.CustomPaint(
      size: const PdfPoint(520, 150),
      painter: (canvas, size) {
        const left = 28.0;
        const bottom = 18.0;
        final width = size.x - left - 6;
        final height = size.y - bottom - 6;

        for (var i = 0; i <= 4; i++) {
          final y = 6 + height - (height * i / 4);
          canvas
            ..setColor(rule)
            ..setLineWidth(0.5)
            ..drawLine(left, y, left + width, y)
            ..strokePath();
        }

        if (points.isEmpty) return;
        final step = points.length == 1 ? width : width / (points.length - 1);
        canvas.setColor(accent);
        canvas.setLineWidth(1.4);
        for (var i = 0; i < points.length; i++) {
          final x = left + step * i;
          final y = 6 + height - height * points[i].rate.clamp(0, 1);
          if (i == 0) {
            canvas.moveTo(x, y);
          } else {
            canvas.lineTo(x, y);
          }
        }
        canvas.strokePath();
      },
    );
  }

  pw.Widget _categoryBars(AnalyticsSummary summary) {
    if (summary.categoryStats.isEmpty) {
      return pw.Text('কোনো বিভাগীয় তথ্য নেই।', style: const pw.TextStyle(fontSize: 10, color: soft));
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('বিভাগভিত্তিক হার', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        ...summary.categoryStats.map(
          (stat) => pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: pw.Row(
              children: <pw.Widget>[
                pw.SizedBox(width: 150, child: pw.Text(stat.category, style: const pw.TextStyle(fontSize: 10))),
                pw.Expanded(
                  child: pw.LayoutBuilder(
                    builder: (context, constraints) => pw.Stack(
                      children: <pw.Widget>[
                        pw.Container(height: 8, decoration: pw.BoxDecoration(color: rule, borderRadius: pw.BorderRadius.circular(4))),
                        pw.Container(
                          width: constraints?.maxWidth == null ? 0 : (constraints!.maxWidth * stat.rate.clamp(0, 1)),
                          height: 8,
                          decoration: pw.BoxDecoration(color: accent, borderRadius: pw.BorderRadius.circular(4)),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Text(bnPercent(stat.rate), style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _habitTable(AnalyticsSummary summary) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF3F1EA)),
        children: <pw.Widget>[
          _cell('আমল', bold: true),
          _cell('ধরন', bold: true),
          _cell('সম্পন্ন', bold: true),
          _cell('প্রত্যাশিত', bold: true),
          _cell('হার', bold: true),
          _cell('ধারা', bold: true),
        ],
      ),
      ...summary.habitStats.map(
        (stat) => pw.TableRow(
          children: <pw.Widget>[
            _cell(stat.habit.title),
            _cell(stat.habit.isNegative ? 'এড়িয়ে চলা' : 'করা'),
            _cell(bnNumber(stat.successes)),
            _cell(bnNumber(stat.expected)),
            _cell(bnPercent(stat.rate)),
            _cell(bnNumber(stat.bestStreak)),
          ],
        ),
      ),
    ];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('আমলভিত্তিক বিবরণ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: rule, width: 0.5),
          columnWidths: const <int, pw.TableColumnWidth>{
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(1.4),
            2: pw.FlexColumnWidth(1),
            3: pw.FlexColumnWidth(1),
            4: pw.FlexColumnWidth(1),
            5: pw.FlexColumnWidth(1),
          },
          children: rows,
        ),
      ],
    );
  }

  pw.Widget _suggestions(List<Suggestion> suggestions) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Text('উন্নতির পরামর্শ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        ...suggestions.map(
          (s) => pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: rule), borderRadius: pw.BorderRadius.circular(6)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Text(s.title, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                pw.Text(s.message, style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 2),
                pw.Text('কারণ: ${s.reason}', style: const pw.TextStyle(fontSize: 9, color: soft)),
                pw.Text('তথ্য: ${s.dataWindow}, নিশ্চয়তা: ${s.confidence}', style: const pw.TextStyle(fontSize: 9, color: soft)),
                pw.Text('সীমা: ${s.limitations}', style: const pw.TextStyle(fontSize: 9, color: soft)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _writeInFields() {
    final fields = <String>['সদস্য / দল', 'সপ্তাহ / মাস / বছর', 'শুরুর তারিখ', 'শেষের তারিখ'];
    return pw.Row(
      children: fields
          .map(
            (label) => pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.only(right: 8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: soft)),
                    pw.SizedBox(height: 12),
                    pw.Container(height: 0.7, color: rule),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  pw.Widget _blankFrame() {
    return pw.CustomPaint(
      size: const PdfPoint(520, 220),
      painter: (canvas, size) {
        const left = 28.0;
        const bottom = 18.0;
        final width = size.x - left - 6;
        final height = size.y - bottom - 6;
        for (var i = 0; i <= 10; i++) {
          final y = 6 + height - (height * i / 10);
          canvas
            ..setColor(i % 5 == 0 ? soft : rule)
            ..setLineWidth(i % 5 == 0 ? 0.7 : 0.4)
            ..drawLine(left, y, left + width, y)
            ..strokePath();
        }
        for (var i = 0; i <= 30; i++) {
          final x = left + (width * i / 30);
          canvas
            ..setColor(rule)
            ..setLineWidth(0.3)
            ..drawLine(x, 6, x, 6 + height)
            ..strokePath();
        }
        canvas
          ..setColor(ink)
          ..setLineWidth(1)
          ..drawLine(left, 6 + height, left + width, 6 + height)
          ..strokePath();
        canvas
          ..setColor(ink)
          ..setLineWidth(1)
          ..drawLine(left, 6, left, 6 + height)
          ..strokePath();
      },
    );
  }

  pw.Widget _blankHabitTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: rule, width: 0.5),
      children: <pw.TableRow>[
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF3F1EA)),
          children: <pw.Widget>[
            _cell('আমল', bold: true),
            _cell('১', bold: true),
            _cell('২', bold: true),
            _cell('৩', bold: true),
            _cell('৪', bold: true),
            _cell('৫', bold: true),
            _cell('৬', bold: true),
            _cell('৭', bold: true),
            _cell('মন্তব্য', bold: true),
          ],
        ),
        for (var i = 0; i < 12; i++)
          pw.TableRow(
            children: <pw.Widget>[
              for (var c = 0; c < 9; c++) pw.SizedBox(height: 20, child: pw.SizedBox()),
            ],
          ),
      ],
    );
  }

  pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: pw.Text(text, style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
  );
}
