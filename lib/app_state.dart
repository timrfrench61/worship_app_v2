// Swap for Riverpod Bloc, etc. as needed
// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'models/bulletin_entry.dart';
import 'services/auth_service.dart';
import 'services/bulletin_form_controller.dart';

class AppState extends ChangeNotifier {
  final FirebaseFirestore? _firestore;
  final AuthService _authService = AuthService();
  final BulletinFormController _bulletinFormController = BulletinFormController();
  
  List<BulletinEntry> _bulletinEntries = [];
  List<String> _songs = [];
  List<String> _setlist = [];
  String _currentNotification = '';
  bool _autoOpenCurrentBulletin = true; // Setting for auto-opening current bulletin
  String _userRole = 'guest';

  List<BulletinEntry> get bulletinEntries => _bulletinEntries;
  List<String> get songs => _songs;
  List<String> get setlist => _setlist;
  String get currentNotification => _currentNotification;
  bool get autoOpenCurrentBulletin => _autoOpenCurrentBulletin;
  AuthService get authService => _authService;
  String get userRole => _userRole;
  BulletinFormController get bulletinFormController => _bulletinFormController;
  
  // Authentication getters
  User? get currentUser => _authService.currentUser;
  bool get isLoggedIn => currentUser != null;

  AppState() : _firestore = _initializeFirestore() {
    // Listen to authentication state changes
    _authService.authStateChanges.listen(_onAuthStateChanged);
    
    // Set up form controller auto-save
    _bulletinFormController.enableAutoSave(_onAutoSave);
    _bulletinFormController.addListener(_onFormStateChanged);
    
    if (_firestore != null) {
      _listenToBulletinEntries();
      _listenToSongs();
      _listenToSetlist();
      _listenToNotifications();
    } else {
      // Load demo data for platforms without Firebase
      _loadDemoData();
    }
  }

  static FirebaseFirestore? _initializeFirestore() {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      print('Firebase Firestore not available: $e');
      return null;
    }
  }

  // Authentication methods
  void _onAuthStateChanged(User? user) async {
    if (user != null) {
      // User signed in, get their role
      _userRole = await _authService.getUserRole();
    } else {
      // User signed out
      _userRole = 'guest';
    }
    notifyListeners();
  }

  // Permission checking methods
  Future<bool> canCreateBulletin() async {
    return await _authService.hasPermission('create_bulletin');
  }

  Future<bool> canEditBulletin() async {
    return await _authService.hasPermission('edit_bulletin');
  }

  Future<bool> canDeleteBulletin() async {
    return await _authService.hasPermission('delete_bulletin');
  }

  Future<bool> canPublishBulletin() async {
    return await _authService.hasPermission('publish_bulletin');
  }

  Future<bool> canArchiveBulletin() async {
    return await _authService.hasPermission('archive_bulletin');
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  // Form controller callbacks
  void _onAutoSave() {
    // TODO: Implement auto-save functionality to Firebase/local storage
    print('Auto-saving bulletin form data...');
  }

  void _onFormStateChanged() {
    // Propagate form controller changes to AppState listeners
    notifyListeners();
  }

  void _loadDemoData() {
    // Demo bulletin entries for testing - including a published one for 9/21/25
    _bulletinEntries = [
      // Current unpublished bulletin (should not show on home screen)
      BulletinEntry(
        id: 'demo1',
        date: DateTime.now(),
        title: 'Sunday Worship Service - Draft',
        callToWorship: 'Come, Let Us Worship',
        praiseSong1: 'After The Music Fades',
        praiseSong2: 'Arms of Love',
        praiseSong3: 'Breathe',
        invocation: 'Opening Prayer',
        hymn1: 'Holy, Holy, Holy',
        scripture1: 'Psalm 23',
        prayerOfConfession: 'Prayer of Confession',
        assuranceOfPardon: 'Assurance of Pardon',
        hymn2: 'Great Is Thy Faithfulness',
        minuteForMission: 'Mission Update',
        scripture2: 'John 3:16',
        sermon: 'God\'s Grace in Action',
        sermonPresenter: 'Pastor Smith',
        sermonAuthor: 'Pastor Smith',
        hymn3: 'Be Thou My Vision',
        prayerOfThePeople: 'Prayer of the People',
        theLordsPrayer: 'The Lord\'s Prayer',
        doxology: 'Doxology',
        dedicationOfGifts: 'Dedication of Gifts',
        benediction: 'Benediction',
        response: 'Congregational Response',
        published: false,
      ),
      // Published bulletin for 9/21/25 (should show on home screen)
      BulletinEntry(
        id: 'demo-published-20250921',
        date: DateTime(2025, 9, 21),
        title: 'Sunday Worship Service - September 21, 2025',
        callToWorship: 'Praise the Lord, All Nations!',
        praiseSong1: 'Come Now Is The Time To Worship',
        praiseSong2: 'Days Of Elijah', 
        praiseSong3: 'Draw Me Close',
        invocation: 'Opening Prayer - Pastor Johnson',
        hymn1: 'Holy, Holy, Holy',
        scripture1: 'Psalm 95:1-7',
        prayerOfConfession: 'Prayer of Confession for Forgiveness',
        assuranceOfPardon: 'God\'s Grace and Mercy Assured',
        hymn2: 'Amazing Grace',
        minuteForMission: 'Local Food Bank Ministry',
        scripture2: 'Matthew 5:14-16',
        sermon: 'Being the Light of the World',
        sermonPresenter: 'Pastor Johnson',
        sermonAuthor: 'Pastor Johnson',
        hymn3: 'This Little Light of Mine',
        prayerOfThePeople: 'Prayers for Our Community',
        theLordsPrayer: 'The Lord\'s Prayer',
        doxology: 'Praise God from Whom All Blessings Flow',
        dedicationOfGifts: 'Dedication of Our Tithes and Offerings',
        benediction: 'Go in Peace to Love and Serve',
        response: 'Thanks Be to God!',
        published: true,
      ),
    ];
    _songs = ['Amazing Grace', 'How Great Thou Art', 'Blessed Assurance'];
    _setlist = ['Opening Prayer', 'Worship Songs', 'Sermon', 'Closing Prayer'];
    _currentNotification = 'Welcome to Worship App!';
    notifyListeners();
  }

  // Bulletin Entries Management
  void _listenToBulletinEntries() {
    if (_firestore == null) return;
    
    _firestore
        .collection('bulletin_entries')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
          scheduleMicrotask(() {
            _bulletinEntries = snapshot.docs
                .map((doc) => BulletinEntry.fromMap(doc.data()))
                .toList();
            notifyListeners();
          });
        });
  }

  Future<void> addBulletinEntry(BulletinEntry entry) async {
    if (_firestore == null) {
      // Add to local list for demo
      _bulletinEntries.insert(0, entry);
      notifyListeners();
      return;
    }
    await _firestore.collection('bulletin_entries').doc(entry.id).set(entry.toMap());
    // Do not call notifyListeners() -- _listenToBulletinEntries handles live updates
  }

  Future<void> updateBulletinEntry(BulletinEntry entry) async {
    if (_firestore == null) {
      // Update local list for demo
      final index = _bulletinEntries.indexWhere((e) => e.id == entry.id);
      if (index != -1) {
        _bulletinEntries[index] = entry;
        notifyListeners();
      }
      return;
    }
    await _firestore.collection('bulletin_entries').doc(entry.id).update(entry.toMap());
  }

  Future<void> deleteBulletinEntry(String entryId) async {
    if (_firestore == null) {
      // Remove from local list for demo
      _bulletinEntries.removeWhere((e) => e.id == entryId);
      notifyListeners();
      return;
    }
    await _firestore.collection('bulletin_entries').doc(entryId).delete();
  }

  // Songs Management
  void _listenToSongs() {
    if (_firestore == null) return;
    
    _firestore
        .collection('songs')
        .orderBy('title')
        .snapshots()
        .listen((snapshot) {
          scheduleMicrotask(() {
            _songs = snapshot.docs
                .map((doc) => doc.data()['title'] as String)
                .toList();
            notifyListeners();
          });
        });
  }

  Future<void> addSong(String songTitle) async {
    if (_firestore == null) {
      // Add to local list for demo
      if (!_songs.contains(songTitle)) {
        _songs.add(songTitle);
        _songs.sort();
        notifyListeners();
      }
      return;
    }
    await _firestore.collection('songs').add({
      'title': songTitle,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // Setlist Management
  void _listenToSetlist() {
    if (_firestore == null) return;
    
    _firestore
        .collection('setlist')
        .orderBy('order')
        .snapshots()
        .listen((snapshot) {
          scheduleMicrotask(() {
            _setlist = snapshot.docs
                .map((doc) => doc.data()['songTitle'] as String)
                .toList();
            notifyListeners();
          });
        });
  }

  Future<void> addToSetlist(String songTitle) async {
    if (_firestore == null) {
      // Add to local list for demo
      _setlist.add(songTitle);
      notifyListeners();
      return;
    }
    final order = _setlist.length;
    await _firestore.collection('setlist').add({
      'songTitle': songTitle,
      'order': order,
      'addedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> clearSetlist() async {
    if (_firestore == null) {
      // Clear local list for demo
      _setlist.clear();
      notifyListeners();
      return;
    }
    final batch = _firestore.batch();
    final snapshot = await _firestore.collection('setlist').get();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Notifications Management
  void _listenToNotifications() {
    if (_firestore == null) return;
    
    _firestore
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
          scheduleMicrotask(() {
            if (snapshot.docs.isNotEmpty) {
              _currentNotification = snapshot.docs.first.data()['message'] as String;
              notifyListeners();
            }
          });
        });
  }

  Future<void> addNotification(String message) async {
    if (_firestore == null) {
      // Update local notification for demo
      _currentNotification = message;
      notifyListeners();
      return;
    }
    await _firestore.collection('notifications').add({
      'message': message,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // Get today's bulletin entry
  BulletinEntry? getTodaysBulletin() {
    final today = DateTime.now();
    try {
      return _bulletinEntries.firstWhere(
        (entry) =>
            entry.date.year == today.year &&
            entry.date.month == today.month &&
            entry.date.day == today.day,
      );
    } catch (e) {
      // No bulletin found for today, return the most recent one if available
      return _bulletinEntries.isNotEmpty ? _bulletinEntries.first : null;
    }
  }

  /// Gets the most current unpublished bulletin entry
  BulletinEntry? getCurrentUnpublishedBulletin() {
    try {
      final unpublishedBulletins = _bulletinEntries.where((entry) => !entry.published).toList();
      
      if (unpublishedBulletins.isEmpty) {
        return null;
      }
      
      // Sort by date (most recent first) and return the first one
      unpublishedBulletins.sort((a, b) => b.date.compareTo(a.date));
      return unpublishedBulletins.first;
    } catch (e) {
      return null;
    }
  }

  /// Gets the most recent published bulletin entry
  BulletinEntry? getMostRecentPublishedBulletin() {
    try {
      final publishedBulletins = _bulletinEntries.where((entry) => entry.published).toList();
      
      if (publishedBulletins.isEmpty) {
        return null;
      }
      
      // Sort by date (most recent first) and return the first one
      publishedBulletins.sort((a, b) => b.date.compareTo(a.date));
      return publishedBulletins.first;
    } catch (e) {
      return null;
    }
  }

  /// Toggles the auto-open current bulletin setting
  void setAutoOpenCurrentBulletin(bool value) {
    _autoOpenCurrentBulletin = value;
    notifyListeners();
  }

  /// Updates the published status of a bulletin entry
  Future<void> updateBulletinPublishedStatus(String bulletinId, bool published) async {
    if (_firestore != null) {
      try {
        // First check if the document exists
        final docRef = _firestore.collection('bulletin_entries').doc(bulletinId);
        final docSnapshot = await docRef.get();
        
        if (docSnapshot.exists) {
          await docRef.update({
            'published': published,
          });
        } else {
          print('Document not found in Firebase: $bulletinId');
          // Remove the bulletin from local state since it doesn't exist in Firebase
          _bulletinEntries.removeWhere((entry) => entry.id == bulletinId);
          notifyListeners();
          throw Exception('This bulletin no longer exists in the database. It has been removed from your view. Please refresh and try again.');
        }
      } catch (e) {
        print('Error updating bulletin published status: $e');
        rethrow; // Re-throw so the UI can handle it
      }
    } else {
      // Update local demo data
      final index = _bulletinEntries.indexWhere((entry) => entry.id == bulletinId);
      if (index != -1) {
        final entry = _bulletinEntries[index];
        _bulletinEntries[index] = BulletinEntry(
          id: entry.id,
          title: entry.title,
          date: entry.date,
          callToWorship: entry.callToWorship,
          praiseSong1: entry.praiseSong1,
          praiseSong2: entry.praiseSong2,
          praiseSong3: entry.praiseSong3,
          invocation: entry.invocation,
          hymn1: entry.hymn1,
          scripture1: entry.scripture1,
          prayerOfConfession: entry.prayerOfConfession,
          assuranceOfPardon: entry.assuranceOfPardon,
          hymn2: entry.hymn2,
          minuteForMission: entry.minuteForMission,
          scripture2: entry.scripture2,
          sermon: entry.sermon,
          sermonPresenter: entry.sermonPresenter,
          sermonAuthor: entry.sermonAuthor,
          hymn3: entry.hymn3,
          prayerOfThePeople: entry.prayerOfThePeople,
          theLordsPrayer: entry.theLordsPrayer,
          doxology: entry.doxology,
          dedicationOfGifts: entry.dedicationOfGifts,
          benediction: entry.benediction,
          response: entry.response,
          published: published,
        );
        notifyListeners();
      }
    }
  }

  /// Updates the archived status of a bulletin entry
  Future<void> updateBulletinArchivedStatus(String bulletinId, bool archived) async {
    if (_firestore != null) {
      try {
        // First check if the document exists
        final docRef = _firestore.collection('bulletin_entries').doc(bulletinId);
        final docSnapshot = await docRef.get();
        
        if (docSnapshot.exists) {
          await docRef.update({
            'archived': archived,
          });
        } else {
          print('Document not found in Firebase: $bulletinId');
          // Remove the bulletin from local state since it doesn't exist in Firebase
          _bulletinEntries.removeWhere((entry) => entry.id == bulletinId);
          notifyListeners();
          throw Exception('This bulletin no longer exists in the database. It has been removed from your view. Please refresh and try again.');
        }
      } catch (e) {
        print('Error updating bulletin archived status: $e');
        rethrow; // Re-throw so the UI can handle it
      }
    } else {
      // Update local demo data
      final index = _bulletinEntries.indexWhere((entry) => entry.id == bulletinId);
      if (index != -1) {
        final entry = _bulletinEntries[index];
        _bulletinEntries[index] = BulletinEntry(
          id: entry.id,
          title: entry.title,
          date: entry.date,
          callToWorship: entry.callToWorship,
          praiseSong1: entry.praiseSong1,
          praiseSong2: entry.praiseSong2,
          praiseSong3: entry.praiseSong3,
          invocation: entry.invocation,
          hymn1: entry.hymn1,
          scripture1: entry.scripture1,
          prayerOfConfession: entry.prayerOfConfession,
          assuranceOfPardon: entry.assuranceOfPardon,
          hymn2: entry.hymn2,
          minuteForMission: entry.minuteForMission,
          scripture2: entry.scripture2,
          sermon: entry.sermon,
          sermonPresenter: entry.sermonPresenter,
          sermonAuthor: entry.sermonAuthor,
          hymn3: entry.hymn3,
          prayerOfThePeople: entry.prayerOfThePeople,
          theLordsPrayer: entry.theLordsPrayer,
          doxology: entry.doxology,
          dedicationOfGifts: entry.dedicationOfGifts,
          benediction: entry.benediction,
          response: entry.response,
          published: entry.published,
          archived: archived,
        );
        notifyListeners();
      }
    }
  }

  /// Cleans up bulletins that exist locally but not in Firebase
  Future<void> cleanupOrphanedBulletins() async {
    if (_firestore == null) return;
    
    final List<BulletinEntry> bulletinsToRemove = [];
    
    for (final bulletin in _bulletinEntries) {
      try {
        final docSnapshot = await _firestore.collection('bulletin_entries').doc(bulletin.id).get();
        if (!docSnapshot.exists) {
          bulletinsToRemove.add(bulletin);
        }
      } catch (e) {
        print('Error checking bulletin ${bulletin.id}: $e');
      }
    }
    
    // Remove orphaned bulletins from local state
    for (final bulletin in bulletinsToRemove) {
      _bulletinEntries.remove(bulletin);
      print('Removed orphaned bulletin: ${bulletin.id} - ${bulletin.title}');
    }
    
    if (bulletinsToRemove.isNotEmpty) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _bulletinFormController.removeListener(_onFormStateChanged);
    _bulletinFormController.dispose();
    super.dispose();
  }
}
