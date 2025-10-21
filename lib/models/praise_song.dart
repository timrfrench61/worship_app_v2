class PraiseSong {
  final String id;  
  final String title;
  final String artist;
  final String key;
  final String? tempo;
  final String? timeSignature;
  final String? ccli;
  final String ccliLicense;
  final String? copyright;
  final SongFormat format;
  final String assetPath;  
  final int pageNumber;

  PraiseSong({
    required this.id,
    required this.title,
    required this.artist,
    required this.key,
    required this.ccliLicense,
    required this.format,
    required this.assetPath,
    required this.pageNumber,
    this.tempo,
    this.timeSignature,
    this.ccli,
    this.copyright,
  });

  @override
  String toString() => 'SongModel(id: $id, title: $title, key: $key, format: $format)';

  


  
}


/// Represents the different formats of songs supported
enum SongFormat {
  chordPro('ChordPro', '.chordpro'),
  pdf('PDF', '.pdf'),
  lyrics('Lyrics Only', '.txt');

  const SongFormat(this.displayName, this.extension);
  final String displayName;
  final String extension;
}