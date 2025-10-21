import 'package:flutter/material.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/repositories/praise_song_repository.dart';
import 'package:worship_app_v2/widgets/bulletin/bulletin_header_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/info_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/hearing_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/responding_tab_widget.dart';

import 'package:worship_app_v2/widgets/bulletin/overview_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/responding_tab_widget.dart';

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

    // ignore: unused_local_variable
    final praiseSongs = [
      bulletin.praiseSong1,
      bulletin.praiseSong2,
      bulletin.praiseSong3,
    ].whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    // Optionally preload songs here if a bloc is available
    // context.read<SongPreloadBloc>().add(PreloadSongs(titles: praiseSongs));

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
                // Edit action placeholder - wire to editor route if you add one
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
                          OverviewTabWidget(bulletin: bulletin),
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
