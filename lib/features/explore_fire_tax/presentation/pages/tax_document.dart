import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../cubit/tax_report_cubit.dart';

/// Render only the visible report fields. The reconciliation file never enters the PDF.
Future<Uint8List> taxPdf(TaxData report) async {
  final doc = pw.Document(
    title: 'Conferência ${report["year"]}',
    author: 'Comprei no Topo',
  );
  final theme = pw.ThemeData.withFont(
    base: pw.Font.ttf(
      await rootBundle.load('assets/fonts/IBMPlexSans-Regular.ttf'),
    ),
    bold: pw.Font.ttf(
      await rootBundle.load('assets/fonts/IBMPlexSans-SemiBold.ttf'),
    ),
  );
  final accent = PdfColor.fromHex('#5B2BB8');
  final ink = PdfColor.fromHex('#191821');
  final muted = PdfColor.fromHex('#52525D');
  pw.TextStyle style(double size, PdfColor color, {bool bold = false}) =>
      pw.TextStyle(
        fontSize: size,
        color: color,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      );
  final sections = (report['sections'] as List).cast<TaxData>();
  final count = sections.fold<int>(0, (n, s) => n + (s['rows'] as List).length);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      theme: theme,
      maxPages: count + 30,
      margin: const pw.EdgeInsets.all(38),
      header: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 16),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Comprei no Topo', style: style(12, accent, bold: true)),
            pw.Text(
              'Imposto de Renda   /   ${report["year"]}    ·    Exercício ${report["exercise"]}',
              style: style(10, muted),
            ),
          ],
        ),
      ),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Uso privado   /   Conferência auxiliar   ·   ${report["version"]}    ·    Não transmite a declaração',
              style: style(9, muted),
            ),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: style(9, muted),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.Text('Caderno de conferência', style: style(23, ink, bold: true)),
        pw.SizedBox(height: 6),
        pw.Text(report['notice'], style: style(10, muted)),
        pw.SizedBox(height: 8),
        pw.Text(
          'Compare as posições com os documentos de cada instituição. Revise os rendimentos por fonte e as operações pelas notas. A igualdade entre documentos não comprova quitação.',
          style: style(10, ink),
        ),
        for (final section in sections) ...[
          pw.SizedBox(height: 14),
          pw.Text(
            '${section["title"]}   /   ${section["rows"].length}',
            style: style(15, accent, bold: true),
          ),
          if (section['rows'].isEmpty)
            pw.Text(section['empty'], style: style(10, muted)),
          for (final row in (section['rows'] as List).cast<TaxData>()) ...[
            pw.SizedBox(height: 8),
            pw.Text(row['title'], style: style(11, ink, bold: true)),
            pw.Text(row['detail'], style: style(10, muted)),
            pw.Divider(color: PdfColors.grey300, thickness: .5),
          ],
        ],
      ],
    ),
  );
  return doc.save();
}
