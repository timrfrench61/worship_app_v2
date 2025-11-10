import 'package:flutter/material.dart';
import '../widgets/platform_pdf_view.dart';
import '../widgets/fullscreen_pdf_view.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  Map<String, dynamic>? args;
  int _currentPage = 0;
  int _totalPages = 0;
  final GlobalKey<PlatformPdfViewState> _pdfViewKey = GlobalKey<PlatformPdfViewState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
  }

  @override
  Widget build(BuildContext context) {
    final title = args?['title'] ?? 'Chord Chart';
    final key = args?['key'] ?? '';
    final assetPath = args?['assetPath'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18),
            ),
            if (key.isNotEmpty)
              Text(
                'Key: $key',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // Show PDF info dialog
              _showPdfInfo();
            },
            tooltip: 'PDF Info',
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen),
            onPressed: () {
              // Toggle fullscreen mode
              _toggleFullscreen();
            },
            tooltip: 'Fullscreen',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share functionality
              _shareChordChart();
            },
            tooltip: 'Share',
          ),
        ],
      ),
      body: _buildBody(assetPath),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addToSetlist(title, key),
  tooltip: 'Add to Songbook',
        child: const Icon(Icons.playlist_add),
      ),
    );
  }

  Widget _buildBody(String assetPath) {
    return Column(
      children: [
        // PDF page info
        if (_totalPages > 0)
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Page ${_currentPage + 1} of $_totalPages'),
                Row(
                  children: [
                    IconButton(
                      onPressed: _currentPage > 0 ? _previousPage : null,
                      icon: const Icon(Icons.navigate_before),
                      tooltip: 'Previous Page',
                    ),
                    IconButton(
                      onPressed: _currentPage < _totalPages - 1 ? _nextPage : null,
                      icon: const Icon(Icons.navigate_next),
                      tooltip: 'Next Page',
                    ),
                  ],
                ),
              ],
            ),
          ),
        // Platform-aware PDF Viewer
        Expanded(
          child: PlatformPdfView(
            key: _pdfViewKey,
            assetPath: assetPath,
            title: args?['title'] ?? 'Chord Chart',
            chordKey: args?['key'] ?? '',
            onPageChanged: (page) {
              setState(() {
                _currentPage = page;
              });
            },
            onDocumentLoaded: (totalPages) {
              setState(() {
                _totalPages = totalPages;
              });
            },
          ),
        ),
      ],
    );
  }



  void _toggleFullscreen() {
    // Navigate to fullscreen PDF view
    final assetPath = args?['assetPath'] as String?;
    if (assetPath != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FullscreenPdfView(
            assetPath: assetPath,
            title: args?['title'] ?? 'Chord Chart',
            chordKey: args?['key'] ?? '',
          ),
        ),
      );
    }
  }

  void _shareChordChart() {
    final title = args?['title'] ?? 'Chord Chart';
    final key = args?['key'] ?? '';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing "$title"${key.isNotEmpty ? " (Key: $key)" : ""} - Coming soon!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _addToSetlist(String title, String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
  content: Text('Added "$title" to songbook!'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'View Songbook',
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/songbook');
          },
        ),
      ),
    );
  }



  void _previousPage() {
    _pdfViewKey.currentState?.previousPage();
  }

  void _nextPage() {
    _pdfViewKey.currentState?.nextPage();
  }

  void _showPdfInfo() {
    final title = args?['title'] ?? 'Chord Chart';
    final key = args?['key'] ?? '';
    final assetPath = args?['assetPath'] ?? '';
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: const Icon(Icons.info_outline, color: Colors.blue),
          title: const Text('PDF Information'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow('Title:', title),
                if (key.isNotEmpty) _buildInfoRow('Key:', key),
                _buildInfoRow('File Path:', assetPath),
                if (_totalPages > 0) _buildInfoRow('Total Pages:', '$_totalPages'),
                if (_totalPages > 0) _buildInfoRow('Current Page:', '${_currentPage + 1}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}