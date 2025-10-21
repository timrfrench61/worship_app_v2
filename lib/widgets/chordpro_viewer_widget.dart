import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';
import 'package:worship_app_v2/models/chordpro_song.dart';
import 'package:worship_app_v2/models/praise_song.dart';

class ChordProViewerWidget extends StatefulWidget {
  final PraiseSong praiseSong;
  final String? transposeToKey;
  final double fontSize;
  final bool showChords;
  final bool showNavigationButtons;
  final bool? useMonospaceFont;
  final ValueChanged<double>? onFontSizeChanged;
  final ValueChanged<bool>? onShowChordsChanged;
  final ValueChanged<bool>? onMonospaceFontChanged;

  const ChordProViewerWidget({
    super.key,
    required this.praiseSong,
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
  State<ChordProViewerWidget> createState() => _ChordProViewerWidgetState();
}

class _ChordProViewerWidgetState extends State<ChordProViewerWidget> {
  late double _fontSize;
  late bool _showChords;
  late bool _useMonospaceFont;
  String? _currentKey;
  ChordproSong? _song;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _showChords = widget.showChords;
    _useMonospaceFont = widget.useMonospaceFont ?? widget.showChords;
    _currentKey = widget.transposeToKey ?? widget.praiseSong.key;
    _loadChordproSong(widget.praiseSong);
  }

  @override
  void didUpdateWidget(ChordProViewerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fontSize != oldWidget.fontSize) {
      _fontSize = widget.fontSize;
    }
    if (widget.showChords != oldWidget.showChords) {
      _showChords = widget.showChords;
    }
    if (widget.useMonospaceFont != oldWidget.useMonospaceFont) {
      _useMonospaceFont = widget.useMonospaceFont ?? widget.showChords;
    }
    if (widget.praiseSong != oldWidget.praiseSong) {
      _loadChordproSong(widget.praiseSong);
    }
  }

  Future<void> _loadChordproSong(PraiseSong praiseSong) async {
    if (praiseSong.assetPath.isNotEmpty) {
      try {
        final chordProText = await rootBundle.loadString(praiseSong.assetPath);
        setState(() {
          _song = ChordproSong.fromChordPro(
            chordProText,
            id: praiseSong.id,
            assetPath: praiseSong.assetPath,
          );
        });
      } catch (e) {
        setState(() {
          _song = ChordproSong.fromPraiseSong(praiseSong);
        });
      }
    } else {
      setState(() {
        _song = ChordproSong.fromPraiseSong(praiseSong);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_song == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_song!.sections.isEmpty) {
      return Center(child: Text('No ChordPro content available for this song.'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ..._song!.sections.map(_buildSection),
                if ((_song!.ccli?.isNotEmpty ?? false) || (_song!.copyright?.isNotEmpty ?? false))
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
          Text(
            _song!.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_song!.artist.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _song!.displayArtist,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (widget.showNavigationButtons)
            Row(
              children: [
                if (_song!.key.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Key: ${_currentKey ?? _song!.displayKey}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                if ((_song!.tempo?.isNotEmpty ?? false))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '♩ = ${_song!.tempo}',
                      style: TextStyle(
                        color: Colors.blue[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const Spacer(),
                Row(
                  children: [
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
                    IconButton(
                      icon: Icon(_showChords ? Icons.music_note : Icons.music_off),
                      onPressed: () {
                        setState(() {
                          _showChords = !_showChords;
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
          Text(
            section.label ?? section.displayType,
            style: TextStyle(
              fontSize: _fontSize + 2,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          ...section.lines.map(_buildLine),
        ],
      ),
    );
  }

  Widget _buildLine(ChordProLine line) {
    if (line.isComment) {
      return _buildCommentLine(line);
    }
    if (line.segments.isEmpty || !line.hasChords) {
      return _buildLyricsOnlyLine(line);
    }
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
          if (_showChords) _buildChordsRow(line),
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
        letterSpacing: 1.1,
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
        letterSpacing: 0.5,
      ),
    );
  }

  String _buildAlignedChordString(ChordProLine line) {
    String chordLine = '';
    for (var segment in line.segments) {
      String chord = segment.chord;
      String lyrics = segment.lyrics;
      int segmentWidth = chord.length > lyrics.length ? chord.length : lyrics.length;
      chordLine += chord.padRight(segmentWidth);
    }
    return chordLine;
  }

  String _buildAlignedLyricsString(ChordProLine line) {
    String lyricsLine = '';
    for (var segment in line.segments) {
      String chord = segment.chord;
      String lyrics = segment.lyrics;
      int segmentWidth = chord.length > lyrics.length ? chord.length : lyrics.length;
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
          if ((_song!.ccli?.isNotEmpty ?? false)) ...[
            Text(
              'CCLI Song # ${_song!.ccli ?? ''}',
              style: TextStyle(
                fontSize: _fontSize - 2,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
          ],
          if ((_song!.copyright?.isNotEmpty ?? false)) ...[
            Text(
              _song!.copyright ?? '',
              style: TextStyle(
                fontSize: _fontSize - 2,
                color: Colors.grey[700],
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_song!.ccliLicense.isNotEmpty) ...[
            Text(
              'CCLI License # ${_song!.ccliLicense}',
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
