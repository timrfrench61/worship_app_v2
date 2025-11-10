import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/call_to_worship_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/invocation_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/prayer_of_confession_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/praise_music_widget.dart';

class OpeningTabWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  const OpeningTabWidget({super.key, required this.bulletin});
  final isReadOnly=true;

  Widget _buildCallToWorship(BuildContext context){
      return CallToWorshipWidget(
          bulletin.callToWorship,
          initialValue: bulletin.callToWorship,
          onChanged: (_) {}, // read-only here, provide noop handler
          required: false,
          isReadOnly: false,
        );
  }



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FM.BuildHeading2('WELCOME AND ANNOUCEMENTS'),
            const SizedBox(height: 16),
            _buildCallToWorship(context),
            const SizedBox(height: 16),
            PraiseMusicWidget(bulletin: bulletin),
            const SizedBox(height: 16),
            FM.BuildHeading2('* INVOCATION'),
            const SizedBox(height: 16),
            FM.BuildHeading2('* HYMN ${Application.hymnRepository.findSongByTitle(bulletin.hymn1)}'),
            const SizedBox(height: 16),
            FM.BuildHeading2('SCRIPTURE ${bulletin.scripture1}'),
            const SizedBox(height: 16),
            PrayerOfConfessionWidget(
              initialValue: bulletin.prayerOfConfession,
              readOnly: isReadOnly,
            ),
            const SizedBox(height: 8),
            FM.BuildHeading2('SILENT PRAYER'),
            const SizedBox(height: 16),
            FM.BuildHeading2('ASSURANCE OF PARDON'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}