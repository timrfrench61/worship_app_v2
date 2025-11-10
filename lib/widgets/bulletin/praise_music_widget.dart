import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/praise_song_selector.dart';


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/bloc/bulletin_form_bloc.dart';

class PraiseMusicWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  final bool readOnly;
  const PraiseMusicWidget({super.key, required this.bulletin, this.readOnly = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeaderRow(context),
        const SizedBox(height: 8),
        if (bulletin.praiseSong1.isNotEmpty) _buildPraiseSongSelector(context, 'Praise Song 1', bulletin.praiseSong1),
        if (bulletin.praiseSong2.isNotEmpty) _buildPraiseSongSelector(context, 'Praise Song 2', bulletin.praiseSong2),
        if (bulletin.praiseSong3.isNotEmpty) _buildPraiseSongSelector(context, 'Praise Song 3', bulletin.praiseSong3),
      ],
    );
  }

  Widget _buildHeaderRow(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            '* PRAISE MUSIC',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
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
    );
  }

  Widget _buildPraiseSongSelector(BuildContext context, String label, String songTitle) {
    final repo = Application.instance.praiseSongRepository;
    final matches = repo.findByTitle(songTitle, exactMatch: true);
    final selectedPraiseSong = matches.isNotEmpty ? matches.first : null;
    return PraiseSongSelector(
      label: label,
      selectedPraiseSong: selectedPraiseSong,
      onPraiseSongSelected: (praiseSong) {
        debugPrint('GOT HERE Parent: Received selected song "${praiseSong?.title}"');
        if (!readOnly && praiseSong != null) {
          final field = _getPraiseSongField(label);
          if (field != null) {
            context.read<BulletinFormBloc>().add(
              UpdateBulletinField(field: field, value: praiseSong.title),
            );
          }
        }
      },
      readOnly: readOnly,
    );
  }

  String? _getPraiseSongField(String label) {
    switch (label) {
      case 'Praise Song 1':
        return 'praiseSong1';
      case 'Praise Song 2':
        return 'praiseSong2';
      case 'Praise Song 3':
        return 'praiseSong3';
      default:
        return null;
    }
  }
}
