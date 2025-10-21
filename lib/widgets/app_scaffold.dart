import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app_state.dart';
import '../services/auth_service.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final AppBar? appBar;
  final FloatingActionButton? floatingActionButton;
  final int currentIndex;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.currentIndex = 0,
  });

  Future<void> _showSignOutDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Sign Out'),
              onPressed: () async {
                // Capture navigator and messenger before awaiting to avoid
                // using BuildContext across async gaps (analyzer warning).
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);

                navigator.pop();
                try {
                  await AuthService().signOut();
                  // After signing out, navigate back to the root so the
                  // AuthWrapper at '/' can show the login screen.
                  navigator.pushNamedAndRemoveUntil('/', (route) => false);
                } catch (e) {
                  // Show an error to the user if sign-out failed
                  messenger.showSnackBar(
                    SnackBar(content: Text('Failed to sign out: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: SingleChildScrollView(
            child: FutureBuilder(
              future: AuthService().getUserRole(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                final userRole = snapshot.data ?? 'guest';
                final isLoggedIn = AuthService().currentUser != null;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'More Options',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    
                    // User information
                    if (isLoggedIn) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person, color: Colors.blue[700]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AuthService().currentUser?.displayName ?? 'User',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    AuthService().currentUser?.email ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    'Role: ${userRole.toUpperCase()}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    
                    // Menu items
                    // ListTile(
                    //   leading: const Icon(Icons.library_music),
                    //   title: const Text('Song Library'),
                    //   onTap: () {
                    //     Navigator.pop(context);
                    //     Navigator.pushNamed(context, '/song-library');
                    //   },
                    // ),
                    // ListTile(
                    //   leading: const Icon(Icons.music_note),
                    //   title: const Text('Song Display'),
                    //   onTap: () {
                    //     Navigator.pop(context);
                    //     Navigator.pushNamed(context, '/song-display');
                    //   },
                    // ),
                    // ListTile(
                    //   leading: const Icon(Icons.piano),
                    //   title: const Text('Band Chord Charts'),
                    //   // Removed navigation target for Band Chord Charts — link kept for discoverability but disabled
                    //   onTap: () {
                    //     Navigator.pop(context);
                    //     ScaffoldMessenger.of(context).showSnackBar(
                    //       const SnackBar(content: Text('Band Chord Charts have been removed. Use the Song Library instead.')),
                    //     );
                    //   },
                    // ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: const Text('Settings'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/settings');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.info),
                      title: const Text('Information'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/information');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.bug_report),
                      title: const Text('Bug Report'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/bug-report');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.notifications),
                      title: const Text('Notifications'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/notifications');
                      },
                    ),
                    
                    // TEMPORARY: BLoC Testing Options
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.architecture, color: Colors.blue),
                      title: const Text('🏗️ BLoC Architecture Demo', style: TextStyle(color: Colors.blue)),
                      subtitle: const Text('See all new BLoCs in action'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/bloc-demo');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.science, color: Colors.orange),
                      title: const Text('🧪 Test BLoC Songbook', style: TextStyle(color: Colors.orange)),
                      subtitle: const Text('New BLoC-based implementation'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/songbook-bloc');
                      },
                    ),
                    
                    // Sign out option
                    if (isLoggedIn) ...[
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
                        onTap: () async {
                          Navigator.pop(context);
                          await AuthService().signOut();
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: 'Bulletin',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.queue_music),
            label: 'Songbook',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
        currentIndex: currentIndex,
        onTap: (index) {
          // Handle navigation based on index
          switch (index) {
            case 0:
              if (ModalRoute.of(context)?.settings.name != '/') {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              }
              break;
            case 1:
              if (ModalRoute.of(context)?.settings.name != '/bulletin-list') {
                Navigator.pushNamedAndRemoveUntil(context, '/bulletin-list', (route) => route.settings.name == '/');
              }
              break;
            case 2:
              if (ModalRoute.of(context)?.settings.name != '/songbook') {
                Navigator.pushNamedAndRemoveUntil(context, '/songbook', (route) => route.settings.name == '/');
              }
              break;
            case 3:
              _showMoreOptions(context);
              break;
          }
        },
      ),
    );
  }
}