import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/sermon_widget.dart';

class HearingTabWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const HearingTabWidget({super.key, required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          HymnSelectorWidget(
            label: 'HYMN',
            selectedHymn: HymnRepository.parseHymnFromText(bulletin.hymn2 ?? ''),
            onHymnSelected: (_) {},
            readOnly: true,
          ),
            const SizedBox(height: 16),
            FM.BuildHeading2('PASSING OF THE PEACE'),
            const SizedBox(height: 16),
            FM.BuildHeading2('MINUTE FOR MISSION'),
            const SizedBox(height: 16),
            if (bulletin.scripture1.isNotEmpty) ...[
              FM.BuildHeading2('SCRIPTURE ${bulletin.scripture2}'),
              const SizedBox(height: 8),
            ],
            if (bulletin.sermon.isNotEmpty) ...[
              SermonWidget(bulletin: bulletin),
            ],
          HymnSelectorWidget(
            label: 'HYMN',
            selectedHymn: HymnRepository.parseHymnFromText(bulletin.hymn3 ?? ''),
            onHymnSelected: (_) {},
            readOnly: true,
          ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}


