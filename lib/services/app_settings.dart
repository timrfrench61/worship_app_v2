import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Application-level singleton for managing simple settings
class AppSettings extends ChangeNotifier {
  static final AppSettings _instance = AppSettings._internal();
  factory AppSettings() => _instance;
  AppSettings._internal();

  SharedPreferences? _prefs;
  
  // Settings
  bool _autoOpenCurrentBulletin = true;
  String _currentNotification = '';
  bool _keepMeSignedIn = true;
  String _lastUserEmail = '';
  String _cachedUserRole = 'guest';
  
  // Auth state (Firebase handles this, we just expose it)
  User? get currentUser => FirebaseAuth.instance.currentUser;
  bool get isLoggedIn => currentUser != null;
  String get userRole => isLoggedIn ? _cachedUserRole : 'guest';
  
  // Getters
  bool get autoOpenCurrentBulletin => _autoOpenCurrentBulletin;
  String get currentNotification => _currentNotification;
  bool get keepMeSignedIn => _keepMeSignedIn;
  String get lastUserEmail => _lastUserEmail;
  String get cachedUserRole => _cachedUserRole;

  /// Initialize settings - call this at app startup
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadSettings();
    
    // Listen to auth changes
    FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    if (_prefs == null) return;
    
    _autoOpenCurrentBulletin = _prefs!.getBool('autoOpenCurrentBulletin') ?? true;
    _currentNotification = _prefs!.getString('currentNotification') ?? '';
    _keepMeSignedIn = _prefs!.getBool('keepMeSignedIn') ?? true;
    _lastUserEmail = _prefs!.getString('lastUserEmail') ?? '';
    _cachedUserRole = _prefs!.getString('cachedUserRole') ?? 'guest';
    
    notifyListeners();
  }

  /// Update auto-open bulletin setting
  Future<void> setAutoOpenCurrentBulletin(bool value) async {
    _autoOpenCurrentBulletin = value;
    await _prefs?.setBool('autoOpenCurrentBulletin', value);
    notifyListeners();
  }

  /// Update current notification
  Future<void> setCurrentNotification(String notification) async {
    _currentNotification = notification;
    await _prefs?.setString('currentNotification', notification);
    notifyListeners();
  }

  /// Clear notification
  Future<void> clearNotification() async {
    await setCurrentNotification('');
  }

  /// Update keep me signed in setting
  Future<void> setKeepMeSignedIn(bool value) async {
    _keepMeSignedIn = value;
    await _prefs?.setBool('keepMeSignedIn', value);
    notifyListeners();
  }

  /// Update last user email (for convenience)
  Future<void> setLastUserEmail(String email) async {
    _lastUserEmail = email;
    await _prefs?.setString('lastUserEmail', email);
    notifyListeners();
  }

  /// Cache user role to avoid Firestore calls
  Future<void> setCachedUserRole(String role) async {
    _cachedUserRole = role;
    await _prefs?.setString('cachedUserRole', role);
    notifyListeners();
  }

  /// Clear user data (on logout)
  Future<void> clearUserData() async {
    _lastUserEmail = '';
    _cachedUserRole = 'guest';
    await _prefs?.remove('lastUserEmail');
    await _prefs?.remove('cachedUserRole');
    notifyListeners();
  }

  /// Reset all settings to defaults
  Future<void> reset() async {
    await _prefs?.clear();
    _autoOpenCurrentBulletin = true;
    _currentNotification = '';
    _keepMeSignedIn = true;
    _lastUserEmail = '';
    _cachedUserRole = 'guest';
    notifyListeners();
  }
}