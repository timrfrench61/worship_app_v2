import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/models/chordpro_song.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/chordpro_viewer.dart';
import 'package:flutter/services.dart' show rootBundle;
//import 'package:worship_app/models/song_model.dart';

class SongbookScreen extends StatefulWidget {
  const SongbookScreen({super.key});

  @override
  State<SongbookScreen> createState() => _SongbookScreenState();
}

class _SongbookScreenState extends State<SongbookScreen> {
  PageController _pageController = PageController();
  int _currentIndex = 0;
  String _search = '';
  final bool _showChords = true;
  final bool _useMonospaceFont = true;
  final double _fontSize = 16.0;
  bool _showIndexPage = true;
  bool _filteredMode = false;

  @override
  void initState() {
    super.initState();
    // If arguments contain songIds, set filtered mode and disable index page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final filterSongIds = args?['songIds'] as List<String>?;
      if (filterSongIds != null && filterSongIds.isNotEmpty) {
        setState(() {
          _filteredMode = true;
          _showIndexPage = false;
          _currentIndex = 0;
          _pageController = PageController(initialPage: 0);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // return BlocBuilder<SongbookBloc, SongbookState>(
    //   builder: (context, state) {
    //     if (state.status == SongbookStatus.loading) {
    //       return const Center(child: CircularProgressIndicator());
    //     } else if (state.status == SongbookStatus.loaded) {
  // Ensure repository is initialized before accessing songs
    final allChordProSongs = Application.instance.praiseSongRepository.getAllSongs();
    // Get filter from arguments every build
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final filterSongIds = args?['songIds'] as List<String>?;
    List<PraiseSong> filteredSongs;
    bool filteredMode = filterSongIds != null && filterSongIds.isNotEmpty;
    if (filteredMode) {
      filteredSongs = filterSongIds
        .map((id) => Application.instance.praiseSongRepository.findSongById(id))
        .whereType<PraiseSong>()
        .toList();
    } else {
      filteredSongs = allChordProSongs;
    }
    filteredSongs = filteredSongs.where((song) {
      final query = _search.toLowerCase();
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query);
    }).toList();
    // If filtered, preserve the order of songIds
    if (filteredMode && filterSongIds != null) {
      final idOrder = Map.fromEntries(filterSongIds.asMap().entries.map((e) => MapEntry(e.value, e.key)));
      filteredSongs.sort((a, b) => (idOrder[a.id] ?? 0).compareTo(idOrder[b.id] ?? 0));
    } else {
      filteredSongs.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }
    final showIndexPage = _filteredMode ? false : _showIndexPage;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Songbook',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (_currentIndex == 0 && _showIndexPage)
              const Text(
                'Song Index',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              )
            else if (filteredSongs.isNotEmpty && !_showIndexPage)
              Text(
                '${_currentIndex + 1} of ${filteredSongs.length}: ${filteredSongs[_currentIndex].title}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              )
            else if (filteredSongs.isNotEmpty &&
                _showIndexPage &&
                _currentIndex > 0)
              Text(
                '$_currentIndex of ${filteredSongs.length}: ${filteredSongs[_currentIndex - 1].title}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          if (_currentIndex == 0 && _showIndexPage)
            IconButton(
              icon: const Icon(Icons.list_alt),
              onPressed: () => setState(() => _showIndexPage = false),
              tooltip: 'Hide Index',
            )
          else
            IconButton(
              icon: const Icon(Icons.toc),
              onPressed: () {
                setState(() {
                  _showIndexPage = true;
                  _currentIndex = 0;
                });
                _goToSong(0);
              },
              tooltip: 'Show Index',
            ),
          TextButton.icon(
            icon: const Icon(Icons.library_music, color: Colors.white),
            label: const Text(
              'View All With Chords',
              style: TextStyle(color: Colors.white),
            ),
            onPressed: () {
              final allTitles = filteredSongs.map((s) => s.title).toList();
              Navigator.pushNamed(
                context,
                '/multi-song-chordpro-viewer',
                arguments: {'songTitles': allTitles},
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.skip_previous),
            onPressed: _currentIndex > 0
                ? () => _goToSong(_currentIndex - 1)
                : null,
            tooltip: 'Previous Song',
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            onPressed:
                (!_showIndexPage && _currentIndex < filteredSongs.length - 1) ||
                    (_showIndexPage && _currentIndex < filteredSongs.length)
                ? () => _goToSong(_currentIndex + 1)
                : null,
            tooltip: 'Next Song',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by title, artist, or lyrics...',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                setState(() {
                  _search = value;
                  _currentIndex = 0;
                  _showIndexPage = true; // Show index when searching
                });
              },
            ),
          ),
        ),
      ),
      body: filteredSongs.isEmpty
          ? const Center(child: Text('No songs found'))
          : PageView.builder(
              controller: _pageController,
              itemCount: showIndexPage
                  ? filteredSongs.length + 1
                  : filteredSongs.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                // Show index page as first page when enabled
                if (showIndexPage && index == 0) {
                  return _buildIndexPage(filteredSongs);
                }

                // Adjust index for song pages when index page is shown
                final songIndex = showIndexPage ? index - 1 : index;
                final praiseSong = filteredSongs[songIndex];
                return FutureBuilder<ChordproSong>(
                  future: _loadChordproSong(praiseSong),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text('Error loading song: \n${snapshot.error}'),
                      );
                    } else if (!snapshot.hasData) {
                      return const Center(child: Text('No song data'));
                    }
                    return ChordProViewer(
                      song: snapshot.data!,
                      fontSize: _fontSize,
                      showChords: _showChords,
                      useMonospaceFont: _useMonospaceFont,
                      showNavigationButtons: true,
                    );
                  },
                );
              },
            ),
    );
  }

  Future<ChordproSong> _loadChordproSong(PraiseSong praiseSong) async {
    if (praiseSong.assetPath.isNotEmpty) {
      try {
        final chordProText = await rootBundle.loadString(praiseSong.assetPath);
        return ChordproSong.fromChordPro(
          chordProText,
          id: praiseSong.id,
          assetPath: praiseSong.assetPath,
        );
      } catch (e) {
        // Fallback to metadata-only song if asset not found
        return ChordproSong.fromPraiseSong(praiseSong);
      }
    } else {
      return ChordproSong.fromPraiseSong(praiseSong);
    }
  }

  Widget _buildIndexPage(List<PraiseSong> songs) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Song Index',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Total Songs: ${songs.length}',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                final pageNumber =
                    index + 1; // Page number in songbook (index page is 0)

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        pageNumber.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: song.artist.isNotEmpty
                        ? Text(
                            song.artist +
                                (song.key.isNotEmpty
                                    ? ' • Key: ${song.key}'
                                    : ''),
                            style: const TextStyle(fontSize: 12),
                          )
                        : (song.key.isNotEmpty
                              ? Text(
                                  'Key: ${song.key}',
                                  style: const TextStyle(fontSize: 12),
                                )
                              : null),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () {
                      // Navigate to the song page
                      final targetIndex = _showIndexPage ? index + 1 : index;
                      _goToSong(targetIndex);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _goToSong(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}
