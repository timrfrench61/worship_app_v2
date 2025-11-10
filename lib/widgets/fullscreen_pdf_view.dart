import 'package:flutter/material.dart';
import 'platform_pdf_view.dart';

class FullscreenPdfView extends StatefulWidget {
  final String assetPath;
  final String title;
  final String chordKey;

  const FullscreenPdfView({
    super.key,
    required this.assetPath,
    required this.title,
    this.chordKey = '',
  });

  @override
  State<FullscreenPdfView> createState() => _FullscreenPdfViewState();
}

class _FullscreenPdfViewState extends State<FullscreenPdfView> {
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isReady = false;
  bool _controlsVisible = true;
  double _currentZoom = 1.0;
  final GlobalKey<PlatformPdfViewState> _pdfViewKey = GlobalKey<PlatformPdfViewState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _controlsVisible = !_controlsVisible;
              });
            },
            child: PlatformPdfView(
              key: _pdfViewKey,
              assetPath: widget.assetPath,
              title: widget.title,
              chordKey: widget.chordKey,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              onDocumentLoaded: (totalPages) {
                setState(() {
                  _totalPages = totalPages;
                  _isReady = true;
                });
              },
            ),
          ),
          
          // Top controls
          AnimatedOpacity(
            opacity: _controlsVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.chordKey.isNotEmpty)
                              Text(
                                'Key: ${widget.chordKey}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 14,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // Bottom controls
          AnimatedOpacity(
            opacity: _controlsVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_left, 
                                         color: Colors.white, size: 32),
                          onPressed: _currentPage > 0 ? _previousPage : null,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, 
                            vertical: 8.0
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _isReady ? '${_currentPage + 1} / $_totalPages' : 'Loading...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_right, 
                                         color: Colors.white, size: 32),
                          onPressed: _currentPage < _totalPages - 1 ? _nextPage : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Zoom controls
          AnimatedOpacity(
            opacity: _controlsVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Positioned(
              right: 16,
              top: MediaQuery.of(context).size.height * 0.4,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.zoom_in, color: Colors.white, size: 24),
                      onPressed: _zoomIn,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        '${(_currentZoom * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.zoom_out, color: Colors.white, size: 24),
                      onPressed: _zoomOut,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _previousPage() {
    _pdfViewKey.currentState?.previousPage();
  }

  void _nextPage() {
    _pdfViewKey.currentState?.nextPage();
  }

  void _zoomIn() {
    // Note: setZoom is not available in flutter_pdfview
    // This is a placeholder for future zoom functionality
    setState(() {
      _currentZoom = (_currentZoom + 0.25).clamp(0.5, 3.0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Zoom: ${(_currentZoom * 100).round()}%'),
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  void _zoomOut() {
    // Note: setZoom is not available in flutter_pdfview
    // This is a placeholder for future zoom functionality
    setState(() {
      _currentZoom = (_currentZoom - 0.25).clamp(0.5, 3.0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Zoom: ${(_currentZoom * 100).round()}%'),
        duration: const Duration(milliseconds: 800),
      ),
    );
  }
}
