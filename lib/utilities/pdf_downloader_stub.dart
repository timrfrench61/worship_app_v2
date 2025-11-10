// Stub implementation for platforms that don't support PDF download
import 'dart:typed_data';

Future<void> downloadPdf(Uint8List pdfBytes, String fileName) async {
  // No-op implementation for unsupported platforms
  throw UnsupportedError('PDF download not supported on this platform');
}