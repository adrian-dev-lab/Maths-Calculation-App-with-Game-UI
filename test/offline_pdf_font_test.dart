import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled Myanmar font can generate a PDF without network access',
    () async {
      final latinFontData = await rootBundle.load(
        'assets/fonts/Roboto-Regular.ttf',
      );
      final myanmarFontData = await rootBundle.load(
        'assets/fonts/NotoSansMyanmar-Regular.ttf',
      );
      final latinFont = pw.Font.ttf(latinFontData);
      final myanmarFont = pw.Font.ttf(myanmarFontData);
      final document = pw.Document(
        theme: pw.ThemeData.withFont(
          base: latinFont,
          bold: latinFont,
          fontFallback: [myanmarFont],
        ),
      );
      document.addPage(
        pw.Page(build: (_) => pw.Text('MGA သင်္ချာမှတ်တမ်း ၁၂၃')),
      );

      final bytes = await document.save();
      expect(bytes, isNotEmpty);
    },
  );
}
