import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  static const String _host =
      'w10-practice-firebase2-77a96-default-rtdb.firebaseio.com';
  final Uri songsUri = Uri.https(_host, '/songs.json');
  Uri _songUri(String songId) => Uri.https(_host, '/songs/$songId.json');

  Uri _songLikesUri(String songId) =>
      Uri.https(_host, '/songs/$songId/likes.json');

  @override
  Future<List<Song>> fetchSongs() async {
    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> songJson = json.decode(response.body);

      List<Song> result = [];
      for (final entry in songJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load posts');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {
    final http.Response response = await http.get(_songUri(id));
    if (response.statusCode == 200) {
      Map<String, dynamic> songJson = json.decode(response.body);
      return SongDto.fromJson(id, songJson);
    } else {
      throw Exception('Failed to fetch song $id');
    }
  }

  @override
  Future<Song> likeSong(String songId, int currentLikes) async {
    final int newLikes = currentLikes + 1;
    final http.Response response = await http.put(
      _songLikesUri(songId),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(newLikes),
    );
    if (response.statusCode == 200) {
      final Song? updatedSong = await fetchSongById(songId);
      if (updatedSong != null) return updatedSong;
    }
    throw Exception('Failed to like song $songId');
  }
  
}
