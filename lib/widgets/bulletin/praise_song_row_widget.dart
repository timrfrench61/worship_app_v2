import 'package:flutter/material.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/praise_song_selector.dart';

class PraiseSongRowWidget extends StatelessWidget {
  final String title;
  final String label;
  const PraiseSongRowWidget({super.key, required this.title, required this.label});

  @override
  Widget build(BuildContext context) {
    final matches = Application.instance.praiseSongRepository.findByTitle(title);
    final selectedSong = matches.isNotEmpty ? matches.first : null;
    return Row(
      children: [
        Expanded(
          child: PraiseSongSelector(
            label: label,
            selectedPraiseSong: selectedSong,
            onPraiseSongSelected: (praiseSong) {
              debugPrint('GOT HERE Parent: Received selected song "${praiseSong?.title}"');
        // if (!readOnly && praiseSong != null) {
        //   final field = _getPraiseSongField(label);
        //   if (field != null) {
        //     context.read<BulletinFormBloc>().add(
        //       UpdateBulletinField(field: field, value: praiseSong.title),
        //     );
        //   }
        // }
      },
            readOnly: true,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'View Praise Song Details',
          onPressed: () {
            if (selectedSong != null) {
              Navigator.pushNamed(
                context,
                '/songbook-filtered',
                arguments: {'songIds': [selectedSong.id]},
              );
            } else {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(title),
                  content: const Text('Song details not found.'),
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
