import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/call_to_worship_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/invocation_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/prayer_of_confession_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/praise_music_widget.dart';

class OverviewTabWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const OverviewTabWidget({super.key, required this.bulletin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FM.BuildHeading2('WELCOME AND ANNOUCEMENTS'),
          const SizedBox(height: 16),
          if (bulletin.callToWorship.isNotEmpty) ...[
            CallToWorshipWidget(
              bulletin.callToWorship,
              initialValue: bulletin.callToWorship,
              onChanged: (_) {}, // read-only here, provide noop handler
              required: false,
              editable: false,
            ),
            const SizedBox(height: 8),
          ],
          PraiseMusicWidget(bulletin: bulletin),
          const SizedBox(height: 8),
          InvocationWidget(readOnly:true),
          const SizedBox(height: 8),
          HymnSelectorWidget(
            label: 'HYMN',
            selectedHymn: HymnRepository.parseHymnFromText(bulletin.hymn1 ?? ''),
            onHymnSelected: (_) {},
            readOnly: true,
          ),
          const SizedBox(height: 8),
          PrayerOfConfessionWidget(readOnly:true),   
          const SizedBox(height: 8),   
          FM.BuildHeading2('SILENT PRAYER'),   
          const SizedBox(height: 16),   
          FM.BuildHeading2('ASSURANCE OF PARDON'),       
          const SizedBox(height: 8),   
        ],
      ),
    );
  }
}