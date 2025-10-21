abstract class SongRepository<T> {
  List<T> getAllSongs();
  T? findSongByTitle(String title);
  T? findSongById(String id);
  List<T> searchSongs(String query);
  int getLength();
}
