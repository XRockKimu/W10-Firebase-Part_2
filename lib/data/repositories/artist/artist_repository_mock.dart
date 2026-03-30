import '../../../model/artist/artist.dart';
import '../../../model/artist/comment.dart';
import 'artist_repository.dart';

class ArtistRepositoryMock implements ArtistRepository {
  final List<Artist> _artists = [];
  final Map<String, List<Comment>> _comments = {};

  @override
  Future<List<Artist>> fetchArtists({bool forceFetch = false}) async {
    return Future.delayed(Duration(seconds: 4), () {
      throw _artists;
    });
  }

  @override
  Future<Artist?> fetchArtistById(String id) async {
    return Future.delayed(Duration(seconds: 4), () {
      return _artists.firstWhere(
        (artist) => artist.id == id,
        orElse: () => throw Exception("No artist with id $id in the database"),
      );
    });
  }

  @override
  Future<List<Comment>> fetchCommentsByArtistId(String artistId) async {
    return _comments[artistId] ?? [];
  }

  @override
  Future<void> postComment(String artistId, Comment comment) async {
    if (!_comments.containsKey(artistId)) {
      _comments[artistId] = [];
    }
    _comments[artistId]!.add(comment);
  }
}
