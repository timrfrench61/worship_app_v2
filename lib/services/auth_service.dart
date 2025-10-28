// ignore_for_file: avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current user
  User? get currentUser => _auth.currentUser;

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } catch (e) {
      print('Sign in error: $e');
      rethrow;
    }
  }

  // Register with email and password
  Future<UserCredential?> registerWithEmailAndPassword(
    String email, 
    String password, 
    String displayName,
    {String role = 'user'}
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name
      await credential.user?.updateDisplayName(displayName);
      
      // Create user document in Firestore
      await _firestore.collection('users').doc(credential.user?.uid).set({
        'email': email,
        'displayName': displayName,
        'role': role, // 'admin', 'editor', 'user'
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
      
      return credential;
    } catch (e) {
      print('Registration error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      print('📧 Sending password reset email to: $email');
      
      // Validate email format
      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
        throw Exception('invalid-email');
      }
      
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent successfully');
      
    } on FirebaseAuthException catch (e) {
      print('🔥 Firebase Auth Error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No account found with email: $email');
        case 'invalid-email':
          throw Exception('Invalid email address format');
        case 'too-many-requests':
          throw Exception('Too many password reset attempts. Please try again later.');
        default:
          throw Exception('Failed to send password reset email: ${e.message}');
      }
    } catch (e) {
      print('❌ General password reset error: $e');
      if (e.toString().contains('invalid-email')) {
        rethrow;
      }
      throw Exception('Network error. Please check your internet connection and try again.');
    }
  }

  // Get user role from Firestore
  Future<String> getUserRole() async {
    final user = currentUser;
    if (user == null) return 'guest';
    
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data()?['role'] ?? 'user';
      }
      return 'user';
    } catch (e) {
      print('Error getting user role: $e');
      return 'user';
    }
  }

Future<void> updateLastLogin() async {
  final user = currentUser;
  if (user != null) {
    final userDoc = _firestore.collection('users').doc(user.uid);
    try {
      final docSnapshot = await userDoc.get();
      if (docSnapshot.exists) {
        await userDoc.update({
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Create the document if it doesn't exist
        await userDoc.set({
          'email': user.email,
          'displayName': user.displayName ?? '',
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error updating last login: $e');
    }
  }
}

  // Check if user has permission to perform action
  Future<bool> hasPermission(String action) async {
    final role = await getUserRole();
    
    switch (action) {
      case 'create_bulletin':
      case 'edit_bulletin':
      case 'delete_bulletin':
        return ['admin', 'editor'].contains(role);
      case 'publish_bulletin':
      case 'archive_bulletin':
        return role == 'admin';
      case 'view_bulletin':
      case 'view_songs':
        return ['admin', 'editor', 'user'].contains(role);
      default:
        return false;
    }
  }
}