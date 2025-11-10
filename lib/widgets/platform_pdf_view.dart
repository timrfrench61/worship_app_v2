import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
// 'dart:typed_data' imports are unnecessary when using ByteData/Uint8List via foundation

// Import platform-specific PDF viewers
import 'package:flutter_pdfview/flutter_pdfview.dart' as mobile_pdf;
import 'package:pdfx/pdfx.dart' as web_pdf;
import 'package:path_provider/path_provider.dart';

class PlatformPdfView extends StatefulWidget {
  final String assetPath;
  final String title;
  final String chordKey;
  final Function(int)? onPageChanged;
  final Function(int)? onDocumentLoaded;

  const PlatformPdfView({
    super.key,
    required this.assetPath,
    required this.title,
    this.chordKey = '',
    this.onPageChanged,
    this.onDocumentLoaded,
  });

  @override
  State<PlatformPdfView> createState() => PlatformPdfViewState();
}

class PlatformPdfViewState extends State<PlatformPdfView> {
  // Mobile PDF (flutter_pdfview)
  String? _localPdfPath;
  mobile_pdf.PDFViewController? _mobilePdfController;
  
  // Web PDF (pdfx)
  web_pdf.PdfController? _webPdfController;
  
  bool _isLoading = true;
  String? _error;
  int _currentPage = 0;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _initializePdf();
  }

  @override
  void dispose() {
    _webPdfController?.dispose();
    super.dispose();
  }

  Future<void> _initializePdf() async {
    try {
      if (kIsWeb) {
        await _initializeWebPdf();
      } else {
        await _initializeMobilePdf();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load PDF: $e';
      });
    }
  }

  Future<void> _initializeWebPdf() async {
    try {
      // Load PDF from assets for web
      final ByteData data = await rootBundle.load(widget.assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      
      _webPdfController = web_pdf.PdfController(
        document: web_pdf.PdfDocument.openData(bytes),
      );
      
      // Wait for document to load
      final document = await _webPdfController!.document;
      final pageCount = document.pagesCount;
      
      setState(() {
        _totalPages = pageCount;
        _isLoading = false;
      });
      
      widget.onDocumentLoaded?.call(pageCount);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load PDF for web: $e';
      });
    }
  }

  Future<void> _initializeMobilePdf() async {
    try {
      // Load PDF from assets and copy to temporary location for mobile
      final ByteData data = await rootBundle.load(widget.assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      
      final Directory tempDir = await getTemporaryDirectory();
      final String fileName = widget.assetPath.split('/').last;
      final File tempFile = File('${tempDir.path}/$fileName');
      
      await tempFile.writeAsBytes(bytes);
      
      setState(() {
        _localPdfPath = tempFile.path;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load PDF for mobile: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading chord chart...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading PDF',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _initializePdf();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Return appropriate PDF viewer based on platform
    if (kIsWeb) {
      return _buildWebPdfView();
    } else {
      return _buildMobilePdfView();
    }
  }

  Widget _buildWebPdfView() {
    if (_webPdfController == null) {
      return const Center(child: Text('PDF controller not initialized'));
    }

    return web_pdf.PdfView(
      controller: _webPdfController!,
      onPageChanged: (page) {
        setState(() {
          _currentPage = page - 1; // pdfx uses 1-based indexing
        });
        widget.onPageChanged?.call(page - 1);
      },
      onDocumentLoaded: (document) {
        // Document already loaded in initialization
      },
      scrollDirection: Axis.vertical,
    );
  }

  Widget _buildMobilePdfView() {
    if (_localPdfPath == null) {
      return const Center(child: Text('PDF path not available'));
    }

    return mobile_pdf.PDFView(
      filePath: _localPdfPath!,
      swipeHorizontal: false,
      autoSpacing: false,
      pageFling: false,
      onRender: (pages) {
        setState(() {
          _totalPages = pages ?? 0;
        });
        widget.onDocumentLoaded?.call(pages ?? 0);
      },
      onError: (error) {
        setState(() {
          _error = error.toString();
        });
      },
      onPageError: (page, error) {
        setState(() {
          _error = 'Error on page $page: $error';
        });
      },
      onViewCreated: (mobile_pdf.PDFViewController pdfViewController) {
        _mobilePdfController = pdfViewController;
      },
      onPageChanged: (int? page, int? total) {
        setState(() {
          _currentPage = page ?? 0;
          _totalPages = total ?? 0;
        });
        widget.onPageChanged?.call(page ?? 0);
      },
    );
  }

  // Public methods for controlling the PDF
  void goToPage(int page) {
    if (kIsWeb) {
      _webPdfController?.jumpToPage(page + 1); // pdfx uses 1-based indexing
    } else {
      _mobilePdfController?.setPage(page);
    }
  }

  void nextPage() {
    if (_currentPage < _totalPages - 1) {
      goToPage(_currentPage + 1);
    }
  }

  void previousPage() {
    if (_currentPage > 0) {
      goToPage(_currentPage - 1);
    }
  }

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
}