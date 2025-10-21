import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:worship_app_v2/models/chordpro_song.dart';


class ChordProViewer extends StatefulWidget {
  final ChordproSong song;
  final String? transposeToKey;
  final double fontSize;
  final bool showChords;
  final bool showNavigationButtons;
  final bool? useMonospaceFont;
  final ValueChanged<double>? onFontSizeChanged;
  final ValueChanged<bool>? onShowChordsChanged;
  final ValueChanged<bool>? onMonospaceFontChanged;

  const ChordProViewer({
    super.key,
    required this.song,
    this.transposeToKey,
    this.fontSize = 16.0,
    this.showChords = true,
    this.showNavigationButtons = true,
    this.useMonospaceFont,
    this.onFontSizeChanged,
    this.onShowChordsChanged,
    this.onMonospaceFontChanged,
  });

  @override
  State<ChordProViewer> createState() => _ChordProViewerState();
}

class _ChordProViewerState extends State<ChordProViewer> {
  late double _fontSize;
  late bool _showChords;
  late bool _useMonospaceFont;
  String? _currentKey;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _showChords = widget.showChords;
    _useMonospaceFont = widget.useMonospaceFont ?? widget.showChords; // Use parent setting or default to monospace when chords are shown
    _currentKey = widget.transposeToKey ?? widget.song.key;
  }

  @override
  void didUpdateWidget(ChordProViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update internal state when parent parameters change
    if (widget.fontSize != oldWidget.fontSize) {
      _fontSize = widget.fontSize;
    }
    if (widget.showChords != oldWidget.showChords) {
      _showChords = widget.showChords;
    }
    if (widget.useMonospaceFont != oldWidget.useMonospaceFont) {
      _useMonospaceFont = widget.useMonospaceFont ?? widget.showChords;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with song info and controls
        _buildHeader(),
        const SizedBox(height: 16),
        
        // Song content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...widget.song.sections.map(_buildSection),
                
                // CCLI and Copyright information
                if ((widget.song.ccli?.isNotEmpty ?? false) || (widget.song.copyright?.isNotEmpty ?? false))
                  _buildCopyrightSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Artist
          Text(
            widget.song.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (widget.song.artist.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.song.displayArtist,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
          
          const SizedBox(height: 12),
          
          // Controls row (conditionally shown)
          if (widget.showNavigationButtons)
            Row(
            children: [
              // Key info
              if (widget.song.key.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Key: ${_currentKey ?? widget.song.displayKey}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              const SizedBox(width: 12),
              
              // Tempo info
              if ((widget.song.tempo?.isNotEmpty ?? false))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '♩ = ${widget.song.tempo}',
                    style: TextStyle(
                      color: Colors.blue[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              const Spacer(),
              
              // Controls
              Row(
                children: [
                  // Font size controls
                  IconButton(
                    icon: const Icon(Icons.text_decrease),
                    onPressed: () {
                      setState(() {
                        _fontSize = (_fontSize - 2).clamp(12.0, 24.0);
                      });
                      widget.onFontSizeChanged?.call(_fontSize);
                    },
                    tooltip: 'Decrease Font Size',
                  ),
                  Text('${_fontSize.round()}pt'),
                  IconButton(
                    icon: const Icon(Icons.text_increase),
                    onPressed: () {
                      setState(() {
                        _fontSize = (_fontSize + 2).clamp(12.0, 24.0);
                      });
                      widget.onFontSizeChanged?.call(_fontSize);
                    },
                    tooltip: 'Increase Font Size',
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Toggle chords
                  IconButton(
                    icon: Icon(_showChords ? Icons.music_note : Icons.music_off),
                    onPressed: () {
                      setState(() {
                        _showChords = !_showChords;
                        // Auto-switch to monospace when showing chords for better alignment
                        if (_showChords) {
                          _useMonospaceFont = true;
                        }
                      });
                      widget.onShowChordsChanged?.call(_showChords);
                      if (_showChords) {
                        widget.onMonospaceFontChanged?.call(true);
                      }
                    },
                    tooltip: _showChords ? 'Hide Chords' : 'Show Chords',
                  ),
                  
                  // Font toggle (Monospace vs Proportional)
                  IconButton(
                    icon: Icon(_useMonospaceFont ? Icons.font_download : Icons.text_fields),
                    onPressed: () {
                      setState(() {
                        _useMonospaceFont = !_useMonospaceFont;
                      });
                      widget.onMonospaceFontChanged?.call(_useMonospaceFont);
                    },
                    tooltip: _useMonospaceFont ? 'Switch to Proportional Font' : 'Switch to Monospace Font (Courier)',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(ChordProSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Text(
            section.label ?? section.displayType,
            style: TextStyle(
              fontSize: _fontSize + 2,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          
          // Section lines
          ...section.lines.map(_buildLine),
        ],
      ),
    );
  }

  Widget _buildLine(ChordProLine line) {
    // Handle comments
    if (line.isComment) {
      return _buildCommentLine(line);
    }

    // Handle lyrics-only lines (no chords)
    if (line.segments.isEmpty || !line.hasChords) {
      return _buildLyricsOnlyLine(line);
    }

    // Handle lines with chords and lyrics
    return _buildChordLyricsLine(line);
  }

  Widget _buildCommentLine(ChordProLine line) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        line.comment ?? '',
        style: _useMonospaceFont 
          ? GoogleFonts.courierPrime(
              fontSize: _fontSize - 2,
              fontStyle: FontStyle.italic,
              color: Colors.grey[600],
            )
          : TextStyle(
              fontSize: _fontSize - 2,
              fontStyle: FontStyle.italic,
              color: Colors.grey[600],
            ),
      ),
    );
  }

  Widget _buildLyricsOnlyLine(ChordProLine line) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        line.lyrics,
        style: _useMonospaceFont 
          ? GoogleFonts.courierPrime(
              fontSize: _fontSize,
              height: 1.4,
            )
          : TextStyle(
              fontSize: _fontSize,
              height: 1.4,
            ),
      ),
    );
  }

  Widget _buildChordLyricsLine(ChordProLine line) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chords row (only shown if chords are enabled)
          if (_showChords) _buildChordsRow(line),
          
          // Lyrics row (always shown)
          _buildLyricsRow(line),
        ],
      ),
    );
  }

  Widget _buildChordsRow(ChordProLine line) {
    String chordLine = _buildAlignedChordString(line);
    
    return Text(
      chordLine,
      style: GoogleFonts.courierPrime(
        fontSize: _fontSize - 1,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
        letterSpacing: 1.1, // Slightly wider spacing to better match lyrics
      ),
    );
  }

  Widget _buildLyricsRow(ChordProLine line) {
    String lyricsLine = _buildAlignedLyricsString(line);
    
    return Text(
      lyricsLine.trimRight(),
      style: GoogleFonts.courierPrime(
        fontSize: _fontSize,
        height: 1.2,
        letterSpacing: 0.5, // Match the chord spacing exactly
      ),
    );
  }

  String _buildAlignedChordString(ChordProLine line) {
    String chordLine = '';
    
    // Build chord line with proper alignment
    for (var segment in line.segments) {
      String chord = segment.chord;
      String lyrics = segment.lyrics;
      
      // Determine the width needed for this segment
      int segmentWidth = chord.length > lyrics.length ? chord.length : lyrics.length;
      
      // Add chord, left-aligned in the segment width
      chordLine += chord.padRight(segmentWidth);
    }
    
    return chordLine;
  }

  String _buildAlignedLyricsString(ChordProLine line) {
    String lyricsLine = '';
    
    // Build lyrics line with proper alignment
    for (var segment in line.segments) {
      String chord = segment.chord;
      String lyrics = segment.lyrics;
      
      // Determine the width needed for this segment
      int segmentWidth = chord.length > lyrics.length ? chord.length : lyrics.length;
      
      // Add lyrics, left-aligned in the segment width
      lyricsLine += lyrics.padRight(segmentWidth);
    }
    
    return lyricsLine;
  }

  Widget _buildCopyrightSection() {
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((widget.song.ccli?.isNotEmpty ?? false)) ...[
              Text(
                'CCLI Song # ${widget.song.ccli ?? ''}',
                style: TextStyle(
                  fontSize: _fontSize - 2,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
          ],
          
          if ((widget.song.copyright?.isNotEmpty ?? false)) ...[
              Text(
                widget.song.copyright ?? '',
                style: TextStyle(
                  fontSize: _fontSize - 2,
                  color: Colors.grey[700],
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
          ],
          
          if (widget.song.ccliLicense.isNotEmpty) ...[
            Text(
              'CCLI License # ${widget.song.ccliLicense}',
              style: TextStyle(
                fontSize: _fontSize - 2,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ],
        ],
      ),
    );
  }
}