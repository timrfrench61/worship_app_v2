// ChordPro song model that extends PraiseSong with chord parsing capabilities
import 'package:worship_app_v2/models/praise_song.dart';

class ChordproSong extends PraiseSong {
  // ChordPro-specific fields
  final List<ChordProSection> sections;
  final Map<String, String> metadata;

  ChordproSong({
    required super.id,
    required super.title,
    super.artist = '',
    super.key = '',
    super.tempo,
    super.timeSignature,
    super.ccli,
    super.ccliLicense = '',
    super.copyright,
    super.format = SongFormat.chordPro,
    required super.assetPath,
    super.pageNumber = 1,
    this.sections = const [],
    this.metadata = const {},
  });

  /// Get lyrics without chords (for preview/search)
  String get lyricsOnly {
    final buffer = StringBuffer();
    for (final section in sections) {
      if (section.label != null) {
        buffer.writeln('[${section.displayType}${section.label!.isNotEmpty ? ' - ${section.label}' : ''}]');
      }
      for (final line in section.lines) {
        if (line.isComment) {
          buffer.writeln('# ${line.comment}');
        } else {
          buffer.writeln(line.lyrics);
        }
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  factory ChordproSong.fromChordPro(String chordProText, {
    required String id,
    required String assetPath,
  }) {
    final parser = ChordProParser();
    return parser.parse(chordProText, id: id, assetPath: assetPath);
  }

  /// Create a ChordproSong from a PraiseSong with empty sections
  factory ChordproSong.fromPraiseSong(PraiseSong praiseSong) {
    return ChordproSong(
      id: praiseSong.id,
      title: praiseSong.title,
      artist: praiseSong.artist,
      key: praiseSong.key,
      tempo: praiseSong.tempo,
      timeSignature: praiseSong.timeSignature,
      ccli: praiseSong.ccli,
      ccliLicense: praiseSong.ccliLicense,
      copyright: praiseSong.copyright,
      format: praiseSong.format,
      assetPath: praiseSong.assetPath,
      pageNumber: praiseSong.pageNumber,
      sections: [], // Empty sections for basic songs
      metadata: {},
    );
  }

  /// Display-friendly artist name
  String get displayArtist => artist.isNotEmpty ? artist : 'Unknown Artist';
  
  /// Display-friendly key
  String get displayKey => key.isNotEmpty ? key : 'Unknown';
  
  /// Whether this song has chord information
  bool get hasChords => format == SongFormat.chordPro || key.isNotEmpty;
  
  /// Whether this song is ChordPro format
  bool get isChordPro => format == SongFormat.chordPro;

  /// Get all unique chords used in this song
  Set<String> get allChords {
    final chords = <String>{};
    for (final section in sections) {
      for (final line in section.lines) {
        for (final segment in line.segments) {
          if (segment.chord.isNotEmpty) {
            chords.add(segment.chord);
          }
        }
      }
    }
    return chords;
  }

  /// Get the song structure as a list of section types
  List<String> get structure {
    return sections.map((s) => s.displayType).toList();
  }

  /// Create a copy with updated values
  ChordproSong copyWith({
    String? id,
    String? title,
    String? artist,
    String? key,
    String? tempo,
    String? timeSignature,
    String? ccli,
    String? ccliLicense,
    String? copyright,
    SongFormat? format,
    String? assetPath,
    int? pageNumber,
    List<ChordProSection>? sections,
    Map<String, String>? metadata,
  }) {
    return ChordproSong(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      key: key ?? this.key,
      tempo: tempo ?? this.tempo,
      timeSignature: timeSignature ?? this.timeSignature,
      ccli: ccli ?? this.ccli,
      ccliLicense: ccliLicense ?? this.ccliLicense,
      copyright: copyright ?? this.copyright,
      format: format ?? this.format,
      assetPath: assetPath ?? this.assetPath,
      pageNumber: pageNumber ?? this.pageNumber,
      sections: sections ?? this.sections,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChordproSong && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ChordproSong(id: $id, title: $title, key: $key, format: $format)';

  static ChordproSong empty() {
    return ChordproSong(
      id: '',
      title: '',
      assetPath: '',
      sections: [],
    );
  }
}

class ChordProSection {
  final String type; // verse, chorus, bridge, etc.
  final String? label; // optional label like "Verse 1"
  final List<ChordProLine> lines;

  ChordProSection({
    required this.type,
    this.label,
    required this.lines,
  });

  String get displayType {
    switch (type.toLowerCase()) {
      case 'verse':
        return 'Verse';
      case 'chorus':
        return 'Chorus';
      case 'bridge':
        return 'Bridge';
      case 'pre-chorus':
        return 'Pre-Chorus';
      case 'intro':
        return 'Intro';
      case 'outro':
        return 'Outro';
      case 'instrumental':
        return 'Instrumental';
      default:
        return type;
    }
  }
}

class ChordProLine {
  final List<ChordProSegment> segments;
  final bool isComment;
  final String? comment;

  ChordProLine({
    required this.segments,
    this.isComment = false,
    this.comment,
  });

  bool get hasChords => segments.any((segment) => segment.chord.isNotEmpty);
  String get lyrics => segments.map((s) => s.lyrics).join('');
}

class ChordProSegment {
  final String chord;
  final String lyrics;

  ChordProSegment({
    required this.chord,
    required this.lyrics,
  });
}

class ChordProParser {
  ChordproSong parse(String chordProText, {required String id, required String assetPath}) {
    final lines = chordProText.split('\n');
    final metadata = <String, String>{};
    final sections = <ChordProSection>[];
    
    String songTitle = '';
    String songArtist = '';
    String songKey = '';
    String songTempo = '';
    String songTimeSignature = '';
    String songCcli = '';
    String songCcliLicense = '';
    String songCopyright = '';
    
    String? currentSectionType;
    String? currentSectionLabel;
    List<ChordProLine> currentLines = [];

    void finishSection() {
      if (currentSectionType != null && currentLines.isNotEmpty) {
        sections.add(ChordProSection(
          type: currentSectionType,
          label: currentSectionLabel,
          lines: List.from(currentLines),
        ));
        currentLines.clear();
      }
    }

    for (String rawLine in lines) {
      final line = rawLine.trim();
      
      if (line.isEmpty) {
        if (currentLines.isNotEmpty) {
          currentLines.add(ChordProLine(segments: [ChordProSegment(chord: '', lyrics: '')]));
        }
        continue;
      }

      // Parse directives (support directives both with and without ':' value)
      if (line.startsWith('{') && line.endsWith('}')) {
        final directive = line.substring(1, line.length - 1).trim();
        final colonIndex = directive.indexOf(':');
        final directiveKey = (colonIndex != -1 ? directive.substring(0, colonIndex) : directive).trim().toLowerCase();
        final value = (colonIndex != -1 ? directive.substring(colonIndex + 1).trim() : '');

        switch (directiveKey) {
          case 'title':
          case 't':
            songTitle = value;
            break;
          case 'artist':
          case 'subtitle':
          case 'st':
            songArtist = value;
            break;
          case 'key':
            songKey = value;
            break;
          case 'tempo':
            songTempo = value;
            break;
          case 'time':
            songTimeSignature = value;
            break;
          case 'ccli':
            songCcli = value;
            break;
          case 'ccli_license':
            songCcliLicense = value;
            break;
          case 'copyright':
            songCopyright = value;
            break;
          case 'start_of_verse':
          case 'sov':
            finishSection();
            currentSectionType = 'verse';
            currentSectionLabel = value.isNotEmpty ? value : null;
            break;
          case 'start_of_chorus':
          case 'soc':
            finishSection();
            currentSectionType = 'chorus';
            currentSectionLabel = value.isNotEmpty ? value : null;
            break;
          case 'start_of_bridge':
          case 'sob':
            finishSection();
            currentSectionType = 'bridge';
            currentSectionLabel = value.isNotEmpty ? value : null;
            break;
          case 'end_of_verse':
          case 'eov':
          case 'end_of_chorus':
          case 'eoc':
          case 'end_of_bridge':
          case 'eob':
            finishSection();
            currentSectionType = null;
            currentSectionLabel = null;
            break;
          default:
            if (directiveKey.isNotEmpty) metadata[directiveKey] = value;
        }
        continue;
      }

      // Parse comment lines
      if (line.startsWith('#')) {
        currentLines.add(ChordProLine(
          segments: [],
          isComment: true,
          comment: line.substring(1).trim(),
        ));
        continue;
      }

      // Parse chord/lyric lines
      currentSectionType ??= 'verse';

      final segments = _parseChordLine(line);
      currentLines.add(ChordProLine(segments: segments));
    }

    finishSection();

    return ChordproSong(
      id: id,
      title: songTitle,
      artist: songArtist,
      key: songKey,
      tempo: songTempo.isNotEmpty ? songTempo : null,
      timeSignature: songTimeSignature.isNotEmpty ? songTimeSignature : null,
      ccli: songCcli.isNotEmpty ? songCcli : null,
      ccliLicense: songCcliLicense,
      copyright: songCopyright.isNotEmpty ? songCopyright : null,
      assetPath: assetPath,
      pageNumber: 1,
      sections: sections,
      metadata: metadata,
    );
  }

  List<ChordProSegment> _parseChordLine(String line) {
    final segments = <ChordProSegment>[];
    final regex = RegExp(r'\[([^\]]*)\]([^\[]*)', caseSensitive: false);
    final matches = regex.allMatches(line);

    int lastEnd = 0;
    
    for (final match in matches) {
      // Add any text before this chord
      if (match.start > lastEnd) {
        final beforeText = line.substring(lastEnd, match.start);
        if (beforeText.isNotEmpty) {
          segments.add(ChordProSegment(chord: '', lyrics: beforeText));
        }
      }
      
      final chord = match.group(1) ?? '';
      final lyrics = match.group(2) ?? '';
      segments.add(ChordProSegment(chord: chord, lyrics: lyrics));
      
      lastEnd = match.end;
    }
    
    // Add any remaining text
    if (lastEnd < line.length) {
      final remainingText = line.substring(lastEnd);
      if (remainingText.isNotEmpty) {
        segments.add(ChordProSegment(chord: '', lyrics: remainingText));
      }
    }
    
    // If no chords found, treat entire line as lyrics
    if (segments.isEmpty) {
      segments.add(ChordProSegment(chord: '', lyrics: line));
    }
    
    return segments;
  }
}
