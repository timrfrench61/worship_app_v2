import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/scripture_edit_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/sermon_edit_widget.dart';

class HearingGodsWordEditWidget extends StatefulWidget {
  final TextEditingController hymn2Controller;
  final TextEditingController scripture2Controller;
  final TextEditingController minuteForMissionController;
  final TextEditingController sermonController;
  final TextEditingController sermonPresenterController;
  final TextEditingController sermonAuthorController;
  final TextEditingController hymn3Controller;

  const HearingGodsWordEditWidget({
    super.key,
    required this.hymn2Controller,
    required this.scripture2Controller,
    required this.minuteForMissionController,
    required this.sermonController,
    required this.sermonPresenterController,
    required this.sermonAuthorController,
    required this.hymn3Controller,
  });

  @override
  State<HearingGodsWordEditWidget> createState() =>
      _HearingGodsWordTabWidgetState();
}

class _HearingGodsWordTabWidgetState extends State<HearingGodsWordEditWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section description
          const SizedBox(height: 16),

          HymnSelectorWidget(
            readOnly: false,
            label: 'HYMN 2',
            hintText: 'Search hymnss...',
            onHymnSelected: (_) {},
          ),
          const SizedBox(height: 16),
          FM.BuildHeading2('PASSING OF THE PEACE'),
          const SizedBox(height: 16),
          FM.BuildHeading2('MINUTE FOR MISSION'),
          const SizedBox(height: 16),

          // Scripture Reading 2
          ScriptureEditWidget(
            title: 'SCRIPTURE READING 2',
            labelText: '',
            hintText:
                'Enter the second scripture reading (e.g., Matthew 5:1-12)...',
          ),

          const SizedBox(height: 24),

          // Sermon
          SermonEditWidget(),

          const SizedBox(height: 24),

          // Hymn 3 (Offering/Commitment)
          HymnSelectorWidget(
            readOnly: false,
            label: 'HYMN 3',
            hintText: 'Search hymns...',
            onHymnSelected: (_) {},
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
