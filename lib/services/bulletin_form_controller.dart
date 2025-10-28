import 'dart:async';
import 'package:flutter/material.dart';
import '../models/bulletin_entry.dart';

/// Centralized form controller that manages all TextEditingControllers
/// for the bulletin editing interface. This provides:
/// - Unified state management
/// - Automatic controller disposal
/// - Form validation capabilities
/// - Auto-save functionality
/// - State persistence across navigation
class BulletinFormController extends ChangeNotifier {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _boolValues = {};
  final Map<String, String> _validationErrors = {};
  final Map<String, bool> _requiredFields = {};
  
  // Auto-save functionality
  Timer? _autoSaveTimer;
  final Duration _autoSaveInterval = const Duration(seconds: 5);
  VoidCallback? _onAutoSave;

  // Form state tracking
  bool _hasUnsavedChanges = false;
  bool _isLoading = false;

  // Public getters
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  bool get isLoading => _isLoading;
  Map<String, String> get validationErrors => Map.unmodifiable(_validationErrors);

  /// Gets or creates a TextEditingController for the given field key
  TextEditingController getController(String key) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController();
      _controllers[key]!.addListener(() => _onFieldChanged(key));
    }
    return _controllers[key]!;
  }

  /// Updates a field value and triggers change notifications
  void updateField(String key, String value) {
    final controller = getController(key);
    if (controller.text != value) {
      controller.text = value;
      _onFieldChanged(key);
    }
  }

  /// Marks a field as required for validation
  void setFieldRequired(String key, bool required) {
    _requiredFields[key] = required;
    _validateField(key);
  }

  /// Validates a specific field
  bool _validateField(String key) {
    _validationErrors.remove(key);
    
    if (_requiredFields[key] == true) {
      final value = getController(key).text.trim();
      if (value.isEmpty) {
        _validationErrors[key] = 'This field is required';
        notifyListeners();
        return false;
      }
    }
    
    notifyListeners();
    return true;
  }

  /// Validates all fields
  bool validateAll() {
    bool isValid = true;
    for (final key in _controllers.keys) {
      if (!_validateField(key)) {
        isValid = false;
      }
    }
    return isValid;
  }

  /// Gets validation error for a field
  String? getValidationError(String key) {
    return _validationErrors[key];
  }

  /// Loads form data from a BulletinEntry
  void loadFromBulletin(BulletinEntry bulletin) {
    _isLoading = true;
    notifyListeners();

    // Opening Tab fields
    updateField('callToWorship', bulletin.callToWorship);
    updateField('praiseSong1', bulletin.praiseSong1);
    updateField('praiseSong2', bulletin.praiseSong2);
    updateField('praiseSong3', bulletin.praiseSong3);
    updateField('invocation', bulletin.invocation);
    updateField('hymn1', bulletin.hymn1);
    updateField('scripture1', bulletin.scripture1);
    updateField('prayerOfConfession', bulletin.prayerOfConfession);
    updateField('assuranceOfPardon', bulletin.assuranceOfPardon);

    // Hearing God's Word Tab fields
    updateField('hymn2', bulletin.hymn2);
    updateField('scripture2', bulletin.scripture2);
    updateField('minuteForMission', bulletin.minuteForMission);
    updateField('sermon', bulletin.sermon);
    updateField('sermonPresenter', bulletin.sermonPresenter);
    updateField('sermonAuthor', bulletin.sermonAuthor);
    updateField('hymn3', bulletin.hymn3);

    // Responding to God's Call Tab fields
    updateField('prayerOfThePeople', bulletin.prayerOfThePeople);
    updateField('lordsPrayer', bulletin.theLordsPrayer);
    updateField('doxology', bulletin.doxology);
    updateField('dedicationOfGifts', bulletin.dedicationOfGifts);
    updateField('benediction', bulletin.benediction);
    updateField('response', bulletin.response);

    // Set required fields
    setFieldRequired('sermon', true);
    setFieldRequired('sermonPresenter', true);

  // Boolean fields
  _boolValues['communionService'] = bulletin.communionService;

    _hasUnsavedChanges = false;
    _isLoading = false;
    notifyListeners();
  }

  /// Exports current form data to a BulletinEntry
  BulletinEntry toBulletinEntry({
    required String id,
    required String title,
    required DateTime date,
    bool published = false,
    bool archived = false,
  }) {
    return BulletinEntry(
      id: id,
      title: title,
      date: date,
      published: published,
      archived: archived,
      
      // Opening Tab
      callToWorship: getController('callToWorship').text.trim(),
      praiseSong1: getController('praiseSong1').text.trim(),
      praiseSong2: getController('praiseSong2').text.trim(),
      praiseSong3: getController('praiseSong3').text.trim(),
      invocation: getController('invocation').text.trim(),
      hymn1: getController('hymn1').text.trim(),
      scripture1: getController('scripture1').text.trim(),
      prayerOfConfession: getController('prayerOfConfession').text.trim(),
      assuranceOfPardon: getController('assuranceOfPardon').text.trim(),

      // Hearing God's Word Tab
      hymn2: getController('hymn2').text.trim(),
      scripture2: getController('scripture2').text.trim(),
      minuteForMission: getController('minuteForMission').text.trim(),
      sermon: getController('sermon').text.trim(),
      sermonPresenter: getController('sermonPresenter').text.trim(),
      sermonAuthor: getController('sermonAuthor').text.trim(),
      hymn3: getController('hymn3').text.trim(),

      // Responding to God's Call Tab
      prayerOfThePeople: getController('prayerOfThePeople').text.trim(),
      theLordsPrayer: getController('lordsPrayer').text.trim(),
      doxology: getController('doxology').text.trim(),
      dedicationOfGifts: getController('dedicationOfGifts').text.trim(),
      benediction: getController('benediction').text.trim(),
      response: getController('response').text.trim(),
      communionService: _boolValues['communionService'] ?? false,
    );
  }

  /// Sets up auto-save functionality
  void enableAutoSave(VoidCallback onSave) {
    _onAutoSave = onSave;
    _startAutoSaveTimer();
  }

  void disableAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
    _onAutoSave = null;
  }

  void _startAutoSaveTimer() {
    _autoSaveTimer?.cancel();
    if (_hasUnsavedChanges && _onAutoSave != null) {
      _autoSaveTimer = Timer(_autoSaveInterval, () {
        _onAutoSave!();
        _hasUnsavedChanges = false;
        notifyListeners();
        _startAutoSaveTimer(); // Restart timer for next auto-save
      });
    }
  }

  void _onFieldChanged(String key) {
    _validateField(key);
    if (!_hasUnsavedChanges) {
      _hasUnsavedChanges = true;
      notifyListeners();
      if (_onAutoSave != null) {
        _startAutoSaveTimer();
      }
    }
  }

  /// Manually triggers a save (used for immediate saves)
  void save() {
    if (_onAutoSave != null) {
      _onAutoSave!();
      _hasUnsavedChanges = false;
      notifyListeners();
    }
  }

  /// Gets all form data as a map organized by tabs
  Map<String, dynamic> getAllFormData() {
    return {
      'openingTab': {
        'callToWorship': getController(BulletinFormFields.callToWorship).text,
        'praiseSong1': getController(BulletinFormFields.praiseSong1).text,
        'praiseSong2': getController(BulletinFormFields.praiseSong2).text,
        'praiseSong3': getController(BulletinFormFields.praiseSong3).text,
        'invocation': getController(BulletinFormFields.invocation).text,
        'hymn1': getController(BulletinFormFields.hymn1).text,
        'scripture1': getController(BulletinFormFields.scripture1).text,
        'prayerOfConfession': getController(BulletinFormFields.prayerOfConfession).text,
        'assuranceOfPardon': getController(BulletinFormFields.assuranceOfPardon).text,
      },
      'musicTab': {
        'hymn2': getController(BulletinFormFields.hymn2).text,
        'hymn3': getController(BulletinFormFields.hymn3).text,
      },
      'ministryTab': {
        'scripture2': getController(BulletinFormFields.scripture2).text,
        'minuteForMission': getController(BulletinFormFields.minuteForMission).text,
        'sermon': getController(BulletinFormFields.sermon).text,
        'sermonPresenter': getController(BulletinFormFields.sermonPresenter).text,
        'sermonAuthor': getController(BulletinFormFields.sermonAuthor).text,
        'prayerOfThePeople': getController(BulletinFormFields.prayerOfThePeople).text,
        'lordsPrayer': getController(BulletinFormFields.lordsPrayer).text,
        'doxology': getController(BulletinFormFields.doxology).text,
        'dedicationOfGifts': getController(BulletinFormFields.dedicationOfGifts).text,
        'benediction': getController(BulletinFormFields.benediction).text,
        'response': getController(BulletinFormFields.response).text,
      },
    };
  }

  /// Gets a boolean value for a field (e.g., toggles like communionService)
  bool getBool(String key) {
    return _boolValues[key] ?? false;
  }

  /// Sets a boolean value for a field and notifies listeners
  void setBool(String key, bool value) {
    if (_boolValues[key] != value) {
      _boolValues[key] = value;
      _hasUnsavedChanges = true;
      notifyListeners();
    }
  }

  /// Resets the form to initial state
  void reset() {
    for (final controller in _controllers.values) {
      controller.clear();
    }
    _validationErrors.clear();
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  @override
  void dispose() {
    // Cancel auto-save timer
    _autoSaveTimer?.cancel();
    
    // Dispose all controllers
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _validationErrors.clear();
    _requiredFields.clear();
    
    super.dispose();
  }
}

/// Field key constants for type safety and consistency
class BulletinFormFields {
  // Opening Tab
  static const String callToWorship = 'callToWorship';
  static const String praiseSong1 = 'praiseSong1';
  static const String praiseSong2 = 'praiseSong2';
  static const String praiseSong3 = 'praiseSong3';
  static const String invocation = 'invocation';
  static const String hymn1 = 'hymn1';
  static const String scripture1 = 'scripture1';
  static const String prayerOfConfession = 'prayerOfConfession';
  static const String assuranceOfPardon = 'assuranceOfPardon';

  // Hearing God's Word Tab
  static const String hymn2 = 'hymn2';
  static const String scripture2 = 'scripture2';
  static const String minuteForMission = 'minuteForMission';
  static const String sermon = 'sermon';
  static const String sermonPresenter = 'sermonPresenter';
  static const String sermonAuthor = 'sermonAuthor';
  static const String hymn3 = 'hymn3';

  // Responding to God's Call Tab
  static const String prayerOfThePeople = 'prayerOfThePeople';
  static const String lordsPrayer = 'lordsPrayer';
  static const String doxology = 'doxology';
  static const String dedicationOfGifts = 'dedicationOfGifts';
  static const String benediction = 'benediction';
  static const String response = 'response';
  static const String communionService = 'communionService';
}