import 'dart:convert';

import 'package:http/http.dart' as http;
 
import '../../../model/artist/artist.dart';
import '../../../model/artist/comment.dart';
import '../../dtos/artist_dto.dart';
import '../../dtos/comment_dto.dart';
import 'artist_repository.dart';

class ArtistRepositoryFirebase implements ArtistRepository {
  final Uri artistsUri = Uri.https(
    'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/artists.json',
  );

  List<Artist>? _cachedArtists;

  @override
  Future<List<Artist>> fetchArtists({bool forceFetch = false}) async {
    if (!forceFetch && _cachedArtists != null) {
      return _cachedArtists!;
    }

    final http.Response response = await http.get(artistsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> songJson = json.decode(response.body);

      List<Artist> result = [];
      for (final entry in songJson.entries) {
        result.add(ArtistDto.fromJson(entry.key, entry.value));
      }
      _cachedArtists = result;
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load posts');
    }
  }

  @override
  Future<Artist?> fetchArtistById(String id) async {}

  @override
  Future<List<Comment>> fetchCommentsByArtistId(String artistId) async {
    final Uri commentsUri = Uri.https(
      'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/artists/$artistId/comments.json',
    );

    final response = await http.get(commentsUri);

    if (response.statusCode == 200) {
      if (response.body == 'null') return [];
      Map<String, dynamic> jsonMap = json.decode(response.body);
      return jsonMap.entries.map((e) => CommentDto.fromJson(e.key, e.value)).toList();
    } else {
      throw Exception('Failed to load comments');
    }
  }

  @override
  Future<void> postComment(String artistId, Comment comment) async {
    final Uri commentsUri = Uri.https(
      'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/artists/$artistId/comments.json',
    );

    final response = await http.post(
      commentsUri,
      body: json.encode(CommentDto.toJson(comment)),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to post comment');
    }
  }
}
