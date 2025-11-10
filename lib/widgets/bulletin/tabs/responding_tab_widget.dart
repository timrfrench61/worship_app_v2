import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/response_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/sacrament_widget.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';

class RespondingTabWidget extends StatelessWidget {
  final BulletinEntry bulletin;
  final bool showCommunion;
  const RespondingTabWidget({super.key, required this.bulletin, this.showCommunion = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showCommunion) ...[
            const SacramentWidget(),
            const SizedBox(height: 16),
          ],
          FM.BuildHeading2("PRAYERS OF THE PEOPLE"),
          const SizedBox(height: 16),
          FM.BuildHeading2("THE LORD'S PRAYER"),
          const SizedBox(height: 16),
          // Doxology
          FM.BuildHeading2("* DOXOLOGY (625)"),
          const SizedBox(height: 16),
          FM.BuildHeading2("DEDICATION OF OUR GIFTS TO GOD"),
          const SizedBox(height: 16),
          FM.BuildHeading2("* BENEDICTION"),
          const SizedBox(height: 16),
          ResponseWidget(
            selectedHymn: HymnRepository.parseHymnFromText(bulletin.response),
            readOnly: true,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
