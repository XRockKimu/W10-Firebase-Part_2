import '../../../model/songs/song.dart';

abstract class SongRepository {
  Future<List<Song>> fetchSongs({bool forceFetch = false});
  
  Future<Song?> fetchSongById(String id);

  Future<List<Song>> fetchSongsByArtistId(String artistId);
}
