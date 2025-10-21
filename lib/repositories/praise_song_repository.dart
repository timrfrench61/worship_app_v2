import 'package:worship_app_v2/models/chordpro_song.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'song_repository.dart';

/// Repository for managing all songs in a unified way
class PraiseSongRepository implements SongRepository<PraiseSong> {
  static final PraiseSongRepository _instance = PraiseSongRepository._internal();
  factory PraiseSongRepository() => _instance;
  PraiseSongRepository._internal();

  final List<PraiseSong> _songs = [];
  final Map<String, PraiseSong> _idIndex = {};
  final Map<String, PraiseSong> _titleIndex = {};
  bool _initialized = false;
  // Visible state
  List<PraiseSong> get songs => List.unmodifiable(_songs);

  PraiseSong? _selectedSong;
  PraiseSong? get selectedSong => _selectedSong;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;
  
  @override
  List<PraiseSong> getAllSongs() {
    _ensureInitialized();
    return List.unmodifiable(_songs);
  }

  @override
  int getLength() {
    return _songs.length;
  }
  
  /// Get songs by format
  List<PraiseSong> getSongsByFormat(SongFormat format) {
    return _songs.where((song) => song.format == format).toList();
  }

  /// Get ChordPro songs only
  List<PraiseSong> get chordProSongs => getSongsByFormat(SongFormat.chordPro);


  /// Find song by ID
  PraiseSong? findById(String id) {
    _ensureInitialized();
    return _idIndex[id];
  }

  @override
  PraiseSong? findSongById(String id) {
    _ensureInitialized();
    return _idIndex[id];
  }

  /// Find songs by title with improved fuzzy matching
  List<PraiseSong> findByTitle(String title, {bool exactMatch = false}) {
    final normalizedTitle = _normalizeTitle(title);
    if (exactMatch) {
      return _songs
          .where((song) => _normalizeTitle(song.title) == normalizedTitle)
          .toList();
    }
    // Multi-tiered matching: exact, starts with, contains, fuzzy
    final exact = <PraiseSong>[];
    final startsWith = <PraiseSong>[];
    final contains = <PraiseSong>[];
    final fuzzy = <PraiseSong>[];
    for (final song in _songs) {
      final songTitle = _normalizeTitle(song.title);
      final similarity = _calculateSimilarity(songTitle, normalizedTitle);
      if (songTitle == normalizedTitle) {
        exact.add(song);
      } else if (songTitle.startsWith(normalizedTitle) || normalizedTitle.startsWith(songTitle)) {
        startsWith.add(song);
      } else if (songTitle.contains(normalizedTitle) || normalizedTitle.contains(songTitle)) {
        contains.add(song);
      } else if (similarity > 0.6) { // 60% similarity threshold
        fuzzy.add(song);
      }
    }
    // Sort fuzzy matches by similarity
    fuzzy.sort((a, b) {
      final similarityA = _calculateSimilarity(_normalizeTitle(a.title), normalizedTitle);
      final similarityB = _calculateSimilarity(_normalizeTitle(b.title), normalizedTitle);
      return similarityB.compareTo(similarityA);
    });
    return [...exact, ...startsWith, ...contains, ...fuzzy];
  }

  @override
  PraiseSong? findSongByTitle(String title) {
    _ensureInitialized();
    final normalizedTitle = _normalizeTitle(title);
    try {
      return _songs.firstWhere((song) => _normalizeTitle(song.title) == normalizedTitle);
    } catch (e) {
      return null;
    }
  }

  /// Find songs by key
  List<PraiseSong> findByKey(String key) {
    return _songs.where((song) => song.key == key).toList();
  }

  /// Find songs by artist
  List<PraiseSong> findByArtist(String artist) {
    final normalizedArtist = artist.toLowerCase().trim();
    return _songs.where((song) => 
        song.artist.toLowerCase().contains(normalizedArtist)).toList();
  }

  /// Get songs grouped by key
  Map<String, List<PraiseSong>> get songsByKey {
    final grouped = <String, List<PraiseSong>>{};
    for (final song in _songs) {
      final key = song.key.isEmpty ? 'Unknown' : song.key;
      grouped.putIfAbsent(key, () => []).add(song);
    }
    return grouped;
  }

  /// Get songs grouped by format
  Map<SongFormat, List<PraiseSong>> get songsByFormat {
    final grouped = <SongFormat, List<PraiseSong>>{};
    for (final song in _songs) {
      grouped.putIfAbsent(song.format, () => []).add(song);
    }
    return grouped;
  }

  /// Add a new song
  void addSong(PraiseSong song) {
    _ensureInitialized();
    if (_idIndex.containsKey(song.id)) return;
    _songs.add(song);
    _idIndex[song.id] = song;
    _titleIndex[song.title] = song;
  }

  /// Remove a song
  bool removeSong(String id) {
    _ensureInitialized();
    final initialLength = _songs.length;
    _songs.removeWhere((song) => song.id == id);
    _idIndex.remove(id);
    // remove from title index as well
    _titleIndex.removeWhere((_, v) => v.id == id);
    return _songs.length < initialLength;
  }

  /// Update an existing song
  bool updateSong(PraiseSong updatedSong) {
    _ensureInitialized();
    final index = _songs.indexWhere((song) => song.id == updatedSong.id);
    if (index != -1) {
      _songs[index] = updatedSong;
      _idIndex[updatedSong.id] = updatedSong;
      _titleIndex[updatedSong.title] = updatedSong;
      return true;
    }
    return false;
  }

  /// Initialize with default songs
  void _ensureInitialized() {
    if (_initialized) return;

    // Mark as initialized before loading to avoid re-entrant calls
    // (addSong calls _ensureInitialized and that would trigger recursion)
    _initialized = true;
    _loadSongs();
  }

  void _loadSongs() {
  var index = 0;

  final songsToAdd = <Map<String, dynamic>>[
    {'title': 'After The Music Fades', 'page': 3, 'asset': 'chordpro/after_the_music_fades.chordpro'},
    {'title': 'Amazing Love', 'page': 4, 'asset': 'chordpro/amazing_love.chordpro'},
    {'title': 'Arms of Love', 'page': 5, 'asset': 'chordpro/arms_of_love.chordpro'},
    {'title': 'Be Exalted', 'page': 6, 'asset': 'chordpro/be_exalted.chordpro'},
    {'title': 'Be Glorified', 'page': 7, 'asset': 'chordpro/be_glorified.chordpro'},
    {'title': 'Better Is One Day', 'page': 8, 'asset': 'chordpro/better_is_one_day.chordpro'},
    {'title': 'Breathe', 'page': 10, 'asset': 'chordpro/breathe.chordpro'},
    {'title': 'Come Let Us Worship and Bow Down', 'page': 11, 'asset': 'chordpro/come_let_us_worship_and_bow_down.chordpro'},
    {'title': 'Come, Now Is The Time To Worship', 'page': 12, 'asset': 'chordpro/come_now_is_the_time_to_worship.chordpro'},
    {'title': 'Create In Me a Clean Heart', 'page': 13, 'asset': 'chordpro/create_in_me_a_cleane_heart.chordpro'},
    {'title': 'Cry of My Heart', 'page': 14, 'asset': 'chordpro/cry_of_my_heart.chordpro'},
    {'title': 'Days of Elijah', 'page': 15, 'asset': 'chordpro/days_of_elijah.chordpro'},
    {'title': 'Did You Feel the Mountains Tremble?', 'page': 17, 'asset': 'chordpro/did_you_feel_the_mountains_tremble.chordpro'},
    {'title': 'Draw Me Close', 'page': 19, 'asset': 'chordpro/draw_me_close.chordpro'},
    {'title': 'For You are Good (I Cry Out)', 'page': 20, 'asset': 'chordpro/for_you_are_good.chordpro'},
    {'title': 'Forever', 'page': 22, 'asset': 'chordpro/forever.chordpro'},
    {'title': 'Give Thanks', 'page': 23, 'asset': 'chordpro/give_thanks.chordpro'},
    {'title': 'Glorious Day Living He Loved Me', 'page': 24, 'asset': 'chordpro/glorious_day.chordpro'},
    {'title': 'God Of Wonders', 'page': 26, 'asset': 'chordpro/god_of_wonders.chordpro'},
    {'title': 'Good to Me', 'page': 28, 'asset': 'chordpro/good_to_me.chordpro'},
    {'title': 'Goodness of God', 'page': 29, 'asset': 'chordpro/goodness_of_god.chordpro'},
    {'title': 'Here I am to Worship', 'page': 31, 'asset': 'chordpro/here_i_am_to_worship.chordpro'},
    {'title': 'Hosanna', 'page': 32, 'asset': 'chordpro/hosanna.chordpro'},
    {'title': 'Holy Is The Lord', 'page': 34, 'asset': 'chordpro/holy_is_the_lord.chordpro'},
    {'title': 'How Great Is Our God', 'page': 35, 'asset': 'chordpro/how_great_is_our_god.chordpro'},
    {'title': 'I Could Sing of Your Love Forever', 'page': 37, 'asset': 'chordpro/i_could_sing_of_your_love_forever.chordpro'},
    {'title': 'I Will Follow', 'page': 38, 'asset': 'chordpro/i_will_follow.chordpro'},
    {'title': 'Jesus, All For Jesus', 'page': 40, 'asset': 'chordpro/jesus_all_for_jesus.chordpro'},
    {'title': 'Let It Rise', 'page': 41, 'asset': 'chordpro/let_it_rise.chordpro'},
    {'title': 'Light The Fire Again', 'page': 42, 'asset': 'chordpro/light_the_fire_again.chordpro'},
    {'title': 'Lord, I Lift Your Name on High', 'page': 43, 'asset': 'chordpro/lord_i_lift_your_name_on_high.chordpro'},
    {'title': 'Mighty to Save', 'page': 44, 'asset': 'chordpro/mighty_to_save.chordpro'},
    {'title': 'More Love, More Power', 'page': 46, 'asset': 'chordpro/more_love_more_power.chordpro'},
    {'title': 'Praise Adonai', 'page': 47, 'asset': 'chordpro/praise_adonai.chordpro'},
    {'title': 'Once Again', 'page': 48, 'asset': 'chordpro/once_again.chordpro'},
    {'title': 'Open the Eyes of My Heart', 'page': 50, 'asset': 'chordpro/open_the_eyes_of_my_heart.chordpro'},
    {'title': 'Shine Jesus Shine', 'page': 51, 'asset': 'chordpro/shine_jesus_shine.chordpro'},
    {'title': 'Shout to the Lord', 'page': 53, 'asset': 'chordpro/shout_to_the_lord.chordpro'},
    {'title': 'Shout to the North', 'page': 54, 'asset': 'chordpro/shout_to_the_north.chordpro'},
    {'title': 'Step by Step (O God, You are my God)', 'page': 56, 'asset': 'chordpro/step_by_step.chordpro'},
    {'title': 'Sweet Presence of Jesus', 'page': 57, 'asset': 'chordpro/sweet_presence_of_jesus.chordpro'},
    {'title': 'That\'s Why We Praise Him', 'page': 58, 'asset': 'chordpro/thats_why_we_praise_him.chordpro'},
    {'title': 'The Heart of Worship', 'page': 60, 'asset': 'chordpro/the_heart_of_worship.chordpro'},
    {'title': 'This is Amazing Grace', 'page': 61, 'asset': 'chordpro/amazing_grace.chordpro'},
    {'title': 'We Fall Down', 'page': 63, 'asset': 'chordpro/we_fall_down.chordpro'},
    {'title': 'Your Grace Is Enough', 'page': 64, 'asset': 'chordpro/your_grace_is_enough.chordpro'},
  ];

  for (final s in songsToAdd) {
    addSong(ChordproSong(
      id: (index++).toString(),
      format: SongFormat.chordPro,
      title: s['title'] as String,
      pageNumber: s['page'] as int,
      assetPath: s.containsKey('asset') ? s['asset'] as String : '',
      sections: [],
    ));
  }
}
  List<PraiseSong> searchPraiseSongs(String query) {
    _ensureInitialized();
    if (query.isEmpty) return List.unmodifiable(_songs);
    return _songs.where((song) => song.title.toLowerCase().contains(query.toLowerCase())).toList();
  }
  @override
  List<PraiseSong> searchSongs(String query) {
    return searchPraiseSongs(query);
  }

  PraiseSong? searchPraiseSongsByTitle(String title) {
    _ensureInitialized();
    return _titleIndex[title];
  }



  String _normalizeTitle(String title) {
    return title.toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '') // Remove punctuation
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize whitespace
        .trim();
  }

  double _calculateSimilarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    
    final longer = a.length > b.length ? a : b;
    final shorter = a.length > b.length ? b : a;
    
    if (longer.isEmpty) return 1.0;
    
    final editDistance = _levenshteinDistance(longer, shorter);
    return (longer.length - editDistance) / longer.length;
  }

  int _levenshteinDistance(String a, String b) {
    final matrix = List.generate(
      a.length + 1,
      (i) => List.generate(b.length + 1, (j) => 0),
    );

    for (int i = 0; i <= a.length; i++) {
      matrix[i][0] = i;
    }
    
    for (int j = 0; j <= b.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[a.length][b.length];
  }
  
  Future<void> preloadParsedChordProSongs([List<String>? titles]) async {
    // Delegate the preloading logic to the SongPreloadBloc
    throw UnimplementedError('Use SongPreloadBloc for preloading songs.');
  }
}

// Parser moved to `lib/services/chordpro_parser.dart`
