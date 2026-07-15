import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show Color; // Import Color explicitly
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class PortfolioPdfGenerator {
  Future<void> generateAndShare({
    required String fileName,
    required List<File> photos,
    required List<String> descriptions,
    required List<String> categories,
    required AppColorTheme theme,
    required AppTextTheme textTheme,
  }) async {
    final pdf = pw.Document();

    // Helper to convert Color to PdfColor
    PdfColor toPdfColor(Color color) => PdfColor.fromInt(color.value);

    // Load font
    final fontData = await rootBundle.load(
      'assets/fonts/Montserrat-Regular.ttf',
    );
    final font = pw.Font.ttf(fontData);
    final boldFont =
        font; // Using same font for now as we only have Regular in assets

    // Cover Page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  fileName,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: textTheme.largeTitle.fontSize ?? 28,
                    color: toPdfColor(theme.textPrimary),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Portfolio',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: textTheme.title.fontSize ?? 24,
                    color: toPdfColor(theme.textSecondary),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  '${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: textTheme.text.fontSize ?? 16,
                    color: toPdfColor(theme.textSecondary),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Photos
    for (int i = 0; i < photos.length; i++) {
      final photo = photos[i];
      final description = i < descriptions.length ? descriptions[i] : '';
      final category = i < categories.length ? categories[i] : '';

      final image = pw.MemoryImage(photo.readAsBytesSync());

      // Add page per photo for maximum visibility on mobile
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      constraints: const pw.BoxConstraints(maxHeight: 600),
                      child: pw.Image(image, fit: pw.BoxFit.contain),
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  if (category.isNotEmpty)
                    pw.Text(
                      category,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: textTheme.textMedium.fontSize ?? 20,
                        color: toPdfColor(theme.textPrimary),
                      ),
                    ),
                  if (description.isNotEmpty) ...[
                    pw.SizedBox(height: 8),
                    pw.Text(
                      description,
                      style: pw.TextStyle(
                        font: font,
                        fontSize: textTheme.small.fontSize ?? 14,
                        color: toPdfColor(theme.textSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      );
    }

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/$fileName.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Мое портфолио: $fileName');
  }
}
