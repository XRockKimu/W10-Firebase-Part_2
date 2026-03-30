import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/artist/artist_repository.dart';
import '../../../data/repositories/songs/song_repository.dart';
import '../../../model/artist/artist.dart';
import '../../../model/artist/comment.dart';
import '../../../model/songs/song.dart';
import '../../utils/async_value.dart';
import '../../widgets/song/song_tile.dart';
import 'view_model/artist_detail_view_model.dart';
import 'widgets/comment_tile.dart';

class ArtistDetailScreen extends StatelessWidget {
  final Artist artist;

  const ArtistDetailScreen({super.key, required this.artist});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ArtistDetailViewModel(
        artist: artist,
        songRepository: context.read<SongRepository>(),
        artistRepository: context.read<ArtistRepository>(),
      ),
      child: const ArtistDetailContent(),
    );
  }
}

class ArtistDetailContent extends StatefulWidget {
  const ArtistDetailContent({super.key});

  @override
  State<ArtistDetailContent> createState() => _ArtistDetailContentState();
}

class _ArtistDetailContentState extends State<ArtistDetailContent> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment(ArtistDetailViewModel vm) {
    if (_commentController.text.trim().isNotEmpty) {
      vm.addComment(_commentController.text);
      _commentController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ArtistDetailViewModel>();


    return Scaffold(
      appBar: AppBar(
        title: Text(vm.artist.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(vm.artist),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("Songs", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            _buildSongsList(vm.songs),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("Comments", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            _buildCommentsList(vm.comments),
            const SizedBox(height: 100), // Space for bottom sheet
          ],
        ),
      ),
      bottomSheet: _buildCommentForm(vm),
    );
  }

  Widget _buildHeader(Artist artist) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(artist.imageUrl.toString()),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
        ),
        child: Center(
          child: Text(
            artist.name,
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildSongsList(AsyncValue<List<Song>> asyncSongs) {
    switch (asyncSongs.state) {
      case AsyncValueState.loading:
        return const Center(child: CircularProgressIndicator());
      case AsyncValueState.error:
        return Center(child: Text("Error loading songs: ${asyncSongs.error}"));
      case AsyncValueState.success:
        final songs = asyncSongs.data!;
        if (songs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("No songs found for this artist."),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            return SongTile(song: songs[index]);
          },
        );
    }
  }

  Widget _buildCommentsList(AsyncValue<List<Comment>> asyncComments) {
    switch (asyncComments.state) {
      case AsyncValueState.loading:
        return const Center(child: CircularProgressIndicator());
      case AsyncValueState.error:
        return Center(child: Text("Error loading comments: ${asyncComments.error}"));
      case AsyncValueState.success:
        final comments = asyncComments.data!;
        if (comments.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text("No comments yet. Be the first to comment!"),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: comments.length,
          itemBuilder: (context, index) {
            return CommentTile(comment: comments[index]);
          },
        );
    }
  }

  Widget _buildCommentForm(ArtistDetailViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: "Add a comment...",
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () => _submitComment(vm),
            icon: const Icon(Icons.send, color: Colors.blue),
          ),
        ],
      ),
    );
  }
}
