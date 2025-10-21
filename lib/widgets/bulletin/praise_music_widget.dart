import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/screens/songbook_screen.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/bulletin/praise_song_row_widget.dart';

class PraiseMusicWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const PraiseMusicWidget({super.key, required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('* PRAISE MUSIC', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ElevatedButton.icon(
              icon: const Icon(Icons.library_music),
              label: const Text('All'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                textStyle: const TextStyle(fontSize: 14),
              ),
              onPressed: () {
                final repo = Application.instance.praiseSongRepository;
                final ids = [
                  bulletin.praiseSong1,
                  bulletin.praiseSong2,
                  bulletin.praiseSong3,
                ]
                  .where((t) => t.isNotEmpty)
                  .map((t) {
                    final exact = repo.findByTitle(t, exactMatch: true);
                    if (exact.isNotEmpty) return exact.first.id;
                    final fuzzy = repo.findByTitle(t);
                    return fuzzy.isNotEmpty ? fuzzy.first.id : null;
                  })
                  .whereType<String>()
                  .toList();
                Navigator.pushNamed(
                  context,
                  '/songbook-filtered',
                  arguments: {'songIds': ids},
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (bulletin.praiseSong1.isNotEmpty)
          PraiseSongRowWidget(title: bulletin.praiseSong1, label: 'Praise Song 1'),
        if (bulletin.praiseSong2.isNotEmpty)
          PraiseSongRowWidget(title: bulletin.praiseSong2, label: 'Praise Song 2'),
        if (bulletin.praiseSong3.isNotEmpty)
          PraiseSongRowWidget(title: bulletin.praiseSong3, label: 'Praise Song 3'),
      ],
    );
  }
}
