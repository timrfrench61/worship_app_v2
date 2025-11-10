import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/bloc/bulletin_form_bloc.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/scripture_edit_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/sermon_edit_widget.dart';

class HearingEditWidget extends StatelessWidget {
  final TextEditingController hymn2Controller;
  final TextEditingController scripture2Controller;
  final TextEditingController minuteForMissionController;
  final TextEditingController sermonController;
  final TextEditingController sermonPresenterController;
  final TextEditingController sermonAuthorController;
  final TextEditingController hymn3Controller;

  const HearingEditWidget({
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
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section description
          const SizedBox(height: 16),
          BuiltHymnSelectorWidget(number:2, hymnControllerText: hymn2Controller.text),
          const SizedBox(height: 16),
          FM.BuildHeading2('PASSING OF THE PEACE'),
          const SizedBox(height: 16),
          FM.BuildHeading2('MINUTE FOR MISSION'),
          const SizedBox(height: 16),

          // Scripture Reading 2
          ScriptureEditWidget(
            title: 'SCRIPTURE',
            hintText:
                'Enter the second scripture reading (e.g., Matthew 5:1-12)...',
          ),

          const SizedBox(height: 24),

          // Sermon
          SermonEditWidget(),
          const SizedBox(height: 24),
          BuiltHymnSelectorWidget(number:3, hymnControllerText: hymn3Controller.text),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
