import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show Color; // Import Color explicitly
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class PriceListPdfGenerator {
  Future<void> generateAndShare({
    required String title,
    required List<Map<String, String>> items,
    required AppColorTheme theme,
    required AppTextTheme textTheme,
  }) async {
    final pdf = pw.Document();

    PdfColor toPdfColor(Color color) => PdfColor.fromInt(color.value);

    // Load font
    final fontData = await rootBundle.load(
      'assets/fonts/Montserrat-Regular.ttf',
    );
    final font = pw.Font.ttf(fontData);
    final boldFont = font; // Using same font for simplicity

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 28,
                    color: toPdfColor(theme.textPrimary),
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Прайс-лист',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 18,
                    color: toPdfColor(theme.textSecondary),
                  ),
                ),
              ),
              pw.SizedBox(height: 30),

              // Table
              pw.Table(
                border: pw.TableBorder.all(
                  color: toPdfColor(theme.divider),
                  width: 1,
                ),
                children: [
                  // Header Row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: toPdfColor(theme.divider),
                    ),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Услуга',
                          style: pw.TextStyle(font: boldFont, fontSize: 16),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Цена',
                          style: pw.TextStyle(font: boldFont, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  // Data Rows
                  ...items.map((item) {
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item['name'] ?? '',
                            style: pw.TextStyle(font: font, fontSize: 14),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item['price'] ?? '',
                            style: pw.TextStyle(font: font, fontSize: 14),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),

              pw.Spacer(),
              pw.Align(
                alignment: pw.Alignment.bottomRight,
                child: pw.Text(
                  'Сформировано в Focus',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 10,
                    color: toPdfColor(theme.textSecondary),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/$title.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Мой прайс-лист: $title',
      subject: title,
    );
  }
}
