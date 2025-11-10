// Public PDF downloader that conditionally imports platform implementations.
import 'dart:typed_data';

// Conditional imports: pick the right implementation for the platform.
// The imported files each export a `Future<void> downloadPdf(Uint8List,String)`.
import 'pdf_downloader_stub.dart'
    if (dart.library.io) 'pdf_downloader_io.dart'
    if (dart.library.html) 'pdf_downloader_web.dart' as impl;

/// Public API delegates to the platform-specific implementation above.
Future<void> downloadPdf(Uint8List pdfBytes, String fileName) =>
    impl.downloadPdf(pdfBytes, fileName);
