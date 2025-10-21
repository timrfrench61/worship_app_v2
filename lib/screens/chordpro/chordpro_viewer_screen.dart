import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'package:worship_app_v2/widgets/chordpro_viewer_widget.dart';

class ChordProViewerScreen extends StatelessWidget {
  const ChordProViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final id = args?['id'] as String?;
    final assetPath = args?['assetPath'] as String?;
    final title = args?['title'] as String? ?? '';
    final artist = args?['artist'] as String? ?? '';
    final keyVal = args?['key'] as String? ?? '';
    final pageNumber = args?['pageNumber'] as int? ?? 1;

    final praiseSong = PraiseSong(
      id: id ?? '',
      title: title,
      artist: artist,
      key: keyVal,
      ccliLicense: '',
      format: SongFormat.chordPro,
      assetPath: assetPath ?? '',
      pageNumber: pageNumber,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title.isNotEmpty ? title : 'ChordPro Song'),
      ),
      body: ChordProViewerWidget(
        praiseSong: praiseSong,
        fontSize: 16.0,
        showChords: true,
        useMonospaceFont: true,
      ),
    );
  }
}