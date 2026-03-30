import 'package:flutter/material.dart';
import '../../../../data/repositories/artist/artist_repository.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../../model/artist/artist.dart';
import '../../../../model/artist/comment.dart';
import '../../../../model/songs/song.dart';
import '../../../utils/async_value.dart';

class ArtistDetailViewModel extends ChangeNotifier {
  final Artist artist;
  final SongRepository songRepository;
  final ArtistRepository artistRepository;

  AsyncValue<List<Song>> songs = AsyncValue.loading();
  AsyncValue<List<Comment>> comments = AsyncValue.loading();

  ArtistDetailViewModel({
    required this.artist,
    required this.songRepository,
    required this.artistRepository,
  }) {
    fetchData();
  }

  Future<void> fetchData() async {
    songs = AsyncValue.loading();
    comments = AsyncValue.loading();
    notifyListeners();

    try {
      final fetchedSongs = await songRepository.fetchSongsByArtistId(artist.id);
      songs = AsyncValue.success(fetchedSongs);
    } catch (e) {
      songs = AsyncValue.error(e);
    }

    try {
      final fetchedComments = await artistRepository.fetchCommentsByArtistId(artist.id);
      comments = AsyncValue.success(fetchedComments);
    } catch (e) {
      comments = AsyncValue.error(e);
    }

    notifyListeners();
  }

  Future<void> addComment(String content) async {
    if (content.trim().isEmpty) return;

    final newComment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      createdAt: DateTime.now(),
    );

    try {
      await artistRepository.postComment(artist.id, newComment);
      
      // Update local state after success
      if (comments.state == AsyncValueState.success) {
        final currentComments = List<Comment>.from(comments.data!);
        currentComments.add(newComment);
        comments = AsyncValue.success(currentComments);
        notifyListeners();
      } else {
        fetchData();
      }
    } catch (e) {
      print("Error adding comment: $e");
    }
  }
}
