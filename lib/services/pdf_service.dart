import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PDFService {
  static Future<Uint8List> generateCoverLetterPdf({
    required String name,
    required String coverLetterText,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                name.isNotEmpty ? name : 'Cover Letter',
                style: pw.TextStyle(
                  fontSize: 20,
                  color: PdfColors.black,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                coverLetterText,
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.black,
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> shareCoverLetterPdf({
    required String name,
    required String coverLetterText,
  }) async {
    final bytes = await generateCoverLetterPdf(
      name: name,
      coverLetterText: coverLetterText,
    );

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'test_step2.pdf',
    );
  }
}