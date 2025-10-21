import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show main app if user is authenticated
        if (snapshot.hasData && snapshot.data != null) {
          return FutureBuilder<String>(
            future: authService.getUserRole(),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (roleSnapshot.hasError || !roleSnapshot.hasData) {
                return const Scaffold(
                  body: Center(
                    child: Text('Error retrieving user role'),
                  ),
                );
              }

              final userRole = roleSnapshot.data!;
              return MainScreen(
                userRole: userRole,
                isLoggedIn: true,
              );
            },
          );
        }

        // Show login screen if user is not authenticated
        return const LoginScreen();
      },
    );
  }
}