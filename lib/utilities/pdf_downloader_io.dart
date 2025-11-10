// Desktop/Mobile IO implementation for PDF download
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

Future<void> downloadPdf(Uint8List pdfBytes, String fileName) async {
  try {
    final directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
  } catch (e) {
    throw Exception('Failed to save PDF: $e');
  }
}