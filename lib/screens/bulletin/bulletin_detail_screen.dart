import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/widgets/bulletin/bulletin_header_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/info_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/tabs/hearing_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/tabs/responding_tab_widget.dart';

import 'package:worship_app_v2/widgets/bulletin/tabs/opening_tab_widget.dart';

/// Named route screen for showing bulletin details.
/// Expects the bulletin object to be passed via `RouteSettings.arguments`.
class BulletinDetailScreen extends StatelessWidget {
  final bool isPdf;  

  const BulletinDetailScreen({Key? key, this.isPdf = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bulletin')),
        body: const Center(child: Text('No bulletin found')),
      );
    }

    final bulletin = args as BulletinEntry;

    // Merge of BulletinTabbedSubScreen into this screen so the route is self-contained
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(bulletin.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/bulletin-detail-edit',
                  arguments: bulletin,
                );
              },
              tooltip: 'Edit Bulletin',
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Card(
            margin: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                BulletinHeaderWidget(
                  bulletin: bulletin,
                  isPdf: isPdf,
                ),

                // Tab Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: const TabBar(
                    tabs: [
                      Tab(text: '*'),
                      Tab(text: 'Hearing God\'s Word'),
                      Tab(text: 'Responding to God\'s Call'),
                      Tab(text: 'Church Information'),
                    ],
                  ),
                ),
                // Tab Content - give it a height based on viewport
                SizedBox(
                  height: MediaQuery.of(context).size.height - 20,
                  child: TabBarView(
                    children: [
                          OpeningTabWidget(bulletin: bulletin),
                          HearingTabWidget(bulletin: bulletin),
                          RespondingTabWidget(bulletin: bulletin, showCommunion: bulletin.communionService),
                          InfoTabWidget(bulletin: bulletin),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
