import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/praise_song_selector.dart';

/// A composite component that handles the praise songs section of the opening tab.
class PraiseMusicEditor extends StatelessWidget {
  final PraiseSong? praiseSong1;
  final PraiseSong? praiseSong2;
  final PraiseSong? praiseSong3;
  final ValueChanged<PraiseSong?>? onPraiseSong1Changed;
  final ValueChanged<PraiseSong?>? onPraiseSong2Changed;
  final ValueChanged<PraiseSong?>? onPraiseSong3Changed;

  const PraiseMusicEditor({
    super.key,
    this.praiseSong1,
    this.praiseSong2,
    this.praiseSong3,
    this.onPraiseSong1Changed,
    this.onPraiseSong2Changed,
    this.onPraiseSong3Changed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FM.BuildHeading2('Praise Music'),
        const SizedBox(height: 8),
        PraiseSongSelector(
          label: 'Praise Song 1',
          selectedPraiseSong: praiseSong1,
          onPraiseSongSelected: onPraiseSong1Changed ?? (_) {},
        ),
        const SizedBox(height: 8),
        PraiseSongSelector(
          label: 'Praise Song 2',
          selectedPraiseSong: praiseSong2,
          onPraiseSongSelected: onPraiseSong2Changed ?? (_) {},
        ),
        const SizedBox(height: 8),
        PraiseSongSelector(
          label: 'Praise Song 3',
          selectedPraiseSong: praiseSong3,
          onPraiseSongSelected: onPraiseSong3Changed ?? (_) {},
        ),
      ],
    );
  }
}