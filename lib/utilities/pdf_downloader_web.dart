// Web implementation for PDF download
// This file intentionally imports `dart:html` and is only used on web builds.
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:typed_data';

/// Internal implementation used via conditional import.
Future<void> downloadPdf(Uint8List pdfBytes, String fileName) async {
  final blob = html.Blob([pdfBytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: url);
  anchor.setAttribute('download', fileName);
  anchor.click();

  html.Url.revokeObjectUrl(url);
}