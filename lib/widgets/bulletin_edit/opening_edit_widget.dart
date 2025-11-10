import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'package:worship_app_v2/repositories/praise_song_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/call_to_worship_editor_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/praise_music_editor.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/prayer_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/scripture_edit_widget.dart';

class OpeningEditWidget extends StatelessWidget {
  final String? praiseSong1Value;
  final String? praiseSong2Value;
  final String? praiseSong3Value;
  final ValueChanged<String?>? onPraiseSong1Changed;
  final ValueChanged<String?>? onPraiseSong2Changed;
  final ValueChanged<String?>? onPraiseSong3Changed;
  final TextEditingController invocationController;
  final TextEditingController hymn1Controller;
  final TextEditingController scripture1Controller;
  final TextEditingController prayerOfConfessionController;
  final TextEditingController assuranceOfPardonController;
  final String callToWorshipValue;
  final ValueChanged<String> onCallToWorshipChanged;

  const OpeningEditWidget({
    super.key,
    this.praiseSong1Value,
    this.praiseSong2Value,
    this.praiseSong3Value,
    this.onPraiseSong1Changed,
    this.onPraiseSong2Changed,
    this.onPraiseSong3Changed,
    required this.invocationController,
    required this.hymn1Controller,
    required this.scripture1Controller,
    required this.prayerOfConfessionController,
    required this.assuranceOfPardonController,
    required this.callToWorshipValue,
    required this.onCallToWorshipChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Convert String? titles to PraiseSong? objects for the new PraiseMusicEditor, null-safe
    final repo = PraiseSongRepository();
    PraiseSong? song1;
    PraiseSong? song2;
    PraiseSong? song3;
    if (praiseSong1Value != null && praiseSong1Value!.isNotEmpty) {
      final matches = repo.findByTitle(praiseSong1Value!, exactMatch: true);
      song1 = matches.isNotEmpty ? matches.first : null;
    }
    if (praiseSong2Value != null && praiseSong2Value!.isNotEmpty) {
      final matches = repo.findByTitle(praiseSong2Value!, exactMatch: true);
      song2 = matches.isNotEmpty ? matches.first : null;
    }
    if (praiseSong3Value != null && praiseSong3Value!.isNotEmpty) {
      final matches = repo.findByTitle(praiseSong3Value!, exactMatch: true);
      song3 = matches.isNotEmpty ? matches.first : null;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),

          // Call to Worship
          CallToWorshipEditorWidget(
            initialValue: callToWorshipValue,
            onChanged: (val) => onCallToWorshipChanged(val),
          ),

          const SizedBox(height: 24),
          // Praise Songs section
          PraiseMusicEditor(
            praiseSong1: song1,
            praiseSong2: song2,
            praiseSong3: song3,
            onPraiseSong1Changed: (ps) => onPraiseSong1Changed?.call(ps?.title),
            onPraiseSong2Changed: (ps) => onPraiseSong2Changed?.call(ps?.title),
            onPraiseSong3Changed: (ps) => onPraiseSong3Changed?.call(ps?.title),
          ),
          const SizedBox(height: 24),

          // Invocation Prayer (editable)
          TextFormField(
            controller: invocationController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Invocation',
              border: OutlineInputBorder(),
              hintText: 'Enter invocation prayer...',
              alignLabelWithHint: true,
              contentPadding: EdgeInsets.all(16),
            ),
          ),

          const SizedBox(height: 32),

          HymnSelectorWidget(
            readOnly: false,
            hintText: 'Search for hymn 1...',
            onHymnSelected: (_) {},
          ),
          const SizedBox(height: 24),

          // Scripture Reading 1 (editable)
          ScriptureEditWidget(
            title: 'SCRIPTURE',
            hintText: 'Enter the first scripture reading (e.g., Psalm 23:1-6)...',
            controller: scripture1Controller,
          ),
          const SizedBox(height: 24),

          // Prayer of Confession (editable)
          TextFormField(
            controller: prayerOfConfessionController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Prayer of Confession',
              border: OutlineInputBorder(),
              hintText: 'Enter prayer of confession...',
              alignLabelWithHint: true,
              contentPadding: EdgeInsets.all(16),
            ),
          ),

          // Add Silent Prayer heading manually since it's part of this flow
          const SizedBox(height: 16),
          FM.BuildHeading2('SILENT PRAYER'),

          const SizedBox(height: 24),

          // Assurance of Pardon
          const PrayerSection.assurance(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

 
