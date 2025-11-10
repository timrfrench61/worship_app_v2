import 'package:flutter/material.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';
import '../services/app_settings.dart';

/// Example of how to use AppSettings in a widget
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListenableBuilder(
        listenable: AppSettings(),
        builder: (context, child) {
          final settings = AppSettings();
          return ListView(
            children: [
              SwitchListTile(
                title: const Text('Auto-open Current Bulletin'),
                subtitle: const Text('Automatically open today\'s bulletin on app start'),
                value: settings.autoOpenCurrentBulletin,
                onChanged: (value) => settings.setAutoOpenCurrentBulletin(value),
              ),
              ListTile(
                title: const Text('Current Notification'),
                subtitle: Text(settings.currentNotification.isEmpty
                    ? 'No notifications'
                    : settings.currentNotification),
                trailing: settings.currentNotification.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => settings.clearNotification(),
                      )
                    : null,
              ),
              ListTile(
                title: const Text('User Status'),
                subtitle: Text('${settings.isLoggedIn ? "Logged in" : "Guest"} (${settings.userRole})'),
              ),
              if (settings.currentUser != null)
                ListTile(
                  title: const Text('User Email'),
                  subtitle: Text(settings.currentUser?.email ?? 'No email'),
                ),
              ListTile(
                title: const Text('Reset Settings'),
                leading: const Icon(Icons.restore),
                onTap: () async {
                  await settings.reset();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings reset to defaults')),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
      currentIndex: 3,
    );
  }
}