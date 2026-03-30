import '../../../model/artist/artist.dart';
import '../../../model/artist/comment.dart';
 

abstract class ArtistRepository {
  Future<List<Artist>> fetchArtists({bool forceFetch = false});
  
  Future<Artist?> fetchArtistById(String id);

  Future<List<Comment>> fetchCommentsByArtistId(String artistId);

  Future<void> postComment(String artistId, Comment comment);
}
