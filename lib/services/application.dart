import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:worship_app_v2/app_state.dart';
import 'package:worship_app_v2/firebase_options.dart';
import 'app_settings.dart';
import 'auth_service.dart';
import 'package:worship_app_v2/repositories/praise_song_repository.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';

/// Application singleton that manages global app state and services
class Application with ChangeNotifier {
  // Global repositories (read-only, loaded once)
  late final PraiseSongRepository praiseSongRepository;
  static HymnRepository hymnRepository=HymnRepository();
  static Application? _instance;
  static AppState? _appState;
  static Application get instance => _instance ??= Application._internal();
  static AppState get appState => _appState ??= AppState();

  Application._internal();

  // Core services
  FirebaseFirestore? _firestore;
  late AppSettings _appSettings;
  late AuthService _authService;
  
  // App state
  bool _isInitialized = false;
  String _currentUser = '';
  String _userRole = 'guest';
  String _appVersion = '1.0.0';
  
  // Getters
  FirebaseFirestore? get firestore => _firestore;
  AppSettings get appSettings => _appSettings;
  AuthService get authService => _authService;
  bool get isInitialized => _isInitialized;
  String get currentUser => _currentUser;
  String get userRole => _userRole;
  String get appVersion => _appVersion;
  
  // Global repositories
  PraiseSongRepository? _praiseSongRepository;
  HymnRepository? _hymnRepository;
  
  /// Initialize the application and all core services
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      debugPrint('🚀 Initializing Application...');
      
      // Initialize Firebase
      await _initializeFirebase();
      
      // Initialize core services
      await _initializeServices();
      
      // Set up listeners
      _setupListeners();
      
      _isInitialized = true;
      debugPrint('✅ Application initialized successfully');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Application initialization failed: $e');
      rethrow;
    }
  }

  /// Initialize Firebase services
  Future<void> _initializeFirebase() async {
    try {
      // Use explicit options on platforms that require them (web, desktop)
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firestore = FirebaseFirestore.instance;
      debugPrint('✅ Firebase initialized');
    } catch (e) {
      debugPrint('⚠️ Firebase not available: $e');
      // Continue without Firebase for unsupported platforms
    }
  }

  /// Initialize core application services
  Future<void> _initializeServices() async {
    // Initialize AppSettings
    _appSettings = AppSettings();
    await _appSettings.initialize();
    debugPrint('✅ AppSettings initialized');

    // Initialize AuthService
    _authService = AuthService();
    debugPrint('✅ AuthService initialized');

    // Initialize global repositories (read-only)
    praiseSongRepository = PraiseSongRepository();
    hymnRepository = HymnRepository();
    // Optionally trigger initial load
    praiseSongRepository.getAllSongs();
    hymnRepository.getAllSongs();
    debugPrint('✅ PraiseSongRepository and HymnRepository initialized');
  }

  /// Set up listeners for service changes
  void _setupListeners() {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) async {
      _currentUser = user?.email ?? '';
      
      if (user != null) {
        // Cache the user email for convenience
        await _appSettings.setLastUserEmail(user.email ?? '');
        // Update and cache the user role
        await _updateUserRole();
      } else {
        // User logged out - clear cached data if not keeping signed in
        if (!_appSettings.keepMeSignedIn) {
          await _appSettings.clearUserData();
        }
      }
      
      notifyListeners();
    });
    
    // Listen to app settings changes
    _appSettings.addListener(() {
      notifyListeners();
    });
  }

  /// Update user role based on current user
  Future<void> _updateUserRole() async {
    if (_currentUser.isEmpty) {
      _userRole = 'guest';
      await _appSettings.setCachedUserRole('guest');
    } else {
      try {
        _userRole = await _authService.getUserRole();
        // Cache the role to avoid future Firestore calls
        await _appSettings.setCachedUserRole(_userRole);
      } catch (e) {
        // Use cached role if available, otherwise fallback
        _userRole = _appSettings.cachedUserRole != 'guest' 
            ? _appSettings.cachedUserRole 
            : 'user';
        debugPrint('⚠️ Failed to get user role, using cached: $_userRole');
      }
    }
  }

  /// Get app information
  Map<String, dynamic> getAppInfo() {
    return {
      'version': _appVersion,
      'isInitialized': _isInitialized,
      'currentUser': _currentUser,
      'userRole': _userRole,
      'firebaseAvailable': _firestore != null,
      'platform': defaultTargetPlatform.name,
      'praiseSongsLoaded': praiseSongRepository.getLength(),
      'hymnsLoaded': hymnRepository.getLength()
    };
  }

  /// Reset application state (useful for testing or logout)
  Future<void> reset() async {
    debugPrint('🔄 Resetting application state...');
    
    _currentUser = '';
    _userRole = 'guest';
    
    // Reset services
    await _appSettings.reset();
    
    notifyListeners();
    debugPrint('✅ Application state reset');
  }

  /// Logout user and optionally clear cached data
  Future<void> logout({bool clearCache = false}) async {
    debugPrint('🚪 Logging out user...');
    
    await _authService.signOut();
    
    if (clearCache) {
      await _appSettings.clearUserData();
    }
    
    _currentUser = '';
    _userRole = 'guest';
    
    notifyListeners();
    debugPrint('✅ User logged out');
  }

  /// Dispose of resources
  @override
  void dispose() {
    debugPrint('🔚 Disposing Application singleton');
    super.dispose();
  }

  /// Singleton factory method for easy access
  factory Application() => instance;
}