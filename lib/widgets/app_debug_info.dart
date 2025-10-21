import 'package:flutter/material.dart';
import '../services/application.dart';

/// Debug widget to display application state information
class AppDebugInfo extends StatelessWidget {
  const AppDebugInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Application.instance;
    final appInfo = app.getAppInfo();
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('App Debug Info'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Application State',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                _buildInfoCard('App Version', appInfo['version']),
                _buildInfoCard('Initialized', appInfo['isInitialized'].toString()),
                _buildInfoCard('Current User', appInfo['currentUser'].isEmpty ? 'Not logged in' : appInfo['currentUser']),
                _buildInfoCard('User Role', appInfo['userRole']),
                _buildInfoCard('Firebase Available', appInfo['firebaseAvailable'].toString()),
                _buildInfoCard('Platform', appInfo['platform']),
                
                const SizedBox(height: 32),
                
                // Action buttons
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        await app.reset();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Application state reset')),
                          );
                        }
                      },
                      child: const Text('Reset App State'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Trigger a refresh by notifying listeners
                        app.notifyListeners();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('App state refreshed')),
                        );
                      },
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
  }

  Widget _buildInfoCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(
                '$label:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(value),
            ),
          ],
        ),
      ),
    );
  }
}

