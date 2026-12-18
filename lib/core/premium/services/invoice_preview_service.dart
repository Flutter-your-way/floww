import 'package:flutter/foundation.dart';
import 'package:printing/printing.dart';

class InvoicePreviewService {
  const InvoicePreviewService();

  static const double _dpi = 160;

  Future<List<Uint8List>> rasterize(Uint8List pdfBytes) async {
    final pages = <Uint8List>[];
    await for (final page in Printing.raster(pdfBytes, dpi: _dpi)) {
      pages.add(await page.toPng());
    }
    return pages;
  }
}
