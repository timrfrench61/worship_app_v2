import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:worship_app_v2/screens/bulletin/bulletin_detail_screen.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';




class HomeScreen extends StatelessWidget {

  //final dynamic mostRecentPublishedBulletin;
  //final dynamic currentUnpublishedBulletin;
  //final String currentNotification;  
  const HomeScreen({
    super.key,
    //required this.mostRecentPublishedBulletin,
    //required this.currentUnpublishedBulletin,
    //required this.currentNotification,
  });


  @override
  Widget build(BuildContext context) {
    return Scaffold(  
        appBar: AppBar(
          title: const Text("Worship Bulletin"),
          actions: [
            IconButton(
              icon: const Icon(Icons.info),
              onPressed: () => Navigator.pushNamed(context, '/information'),
              tooltip: 'Information',
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              tooltip: 'Settings',
            ),
          ],
        ),
        body:  //const WelcomeSection(),
        _buildBody(context),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(
            context,
            '/bulletin-detail',
            arguments: BulletinEntry.empty(),
          ),
          icon: const Icon(Icons.add),
          label: const Text("Add Entry"),
        ),
      );
  }  

  Widget _buildBody(BuildContext context) {
      //return _buildWelcomeSection(context);
      return _buildBulletinSubScreen(context);
  }

  Widget _buildBulletinSubScreen(BuildContext context) {
    return BulletinDetailScreen(
      todaysBulletin: Application.appState.getMostRecentPublishedBulletin(),
        );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to Worship',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, MMMM d, yyyy').format(today),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],                 
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Access',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildQuickAccessCard(
                  context,
                  'Bulletin View',
                  Icons.article,
                  Colors.blue,
                  () => Navigator.pushNamed(context, '/bulletin-list'),
                ),
                _buildQuickAccessCard(
                  context,
                  'Songbook',
                  Icons.queue_music,
                  Colors.green,
                  () => Navigator.pushNamed(context, '/songbook'),
                ),
                _buildQuickAccessCard(
                  context,
                  'Song Display',
                  Icons.music_note,
                  Colors.orange,
                  () => Navigator.pushNamed(context, '/song-display'),
                ),
                _buildQuickAccessCard(
                  context,
                  'Notifications',
                  Icons.notifications,
                  Colors.red,
                  () => Navigator.pushNamed(context, '/notifications'),
                ),
                _buildQuickAccessCard(
                  context,
                  'Information',
                  Icons.info,
                  Colors.teal,
                  () => Navigator.pushNamed(context, '/information'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
