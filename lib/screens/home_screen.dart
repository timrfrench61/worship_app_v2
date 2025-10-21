import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/widgets/welcome_section.dart';
import '../bloc/bulletin/bulletin_bloc.dart';
import '../bloc/bulletin/bulletin_event.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
  });


  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return AppScaffold(
        appBar: AppBar(
          title: const Text("Worship Bulletin"),
          actions: [
            IconButton(
              icon: const Icon(Icons.bug_report),
              onPressed: () => Navigator.pushNamed(context, '/bug-report'),
              tooltip: 'Bug Report',
            ),
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
              tooltip: 'Notifications',
            ),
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
        body:  const WelcomeSection(),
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

  

}
