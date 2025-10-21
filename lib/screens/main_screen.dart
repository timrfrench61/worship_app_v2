import 'package:flutter/material.dart';
import 'home_screen.dart';

class MainScreen extends StatelessWidget {
  final String userRole;
  final bool isLoggedIn;

  const MainScreen({
    super.key,
    required this.userRole,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    // Show loading while user role is being determined
    if (userRole == 'guest' && isLoggedIn) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Show the main home screen
    return const HomeScreen();
  }
}