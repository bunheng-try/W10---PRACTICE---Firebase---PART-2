import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  static const String _host =
      'test-a2a77-default-rtdb.asia-southeast1.firebasedatabase.app';

  final Uri songsUri = Uri.https(_host, '/songs.json');

  // URI for a single song: /songs/{songId}.json
  Uri _songUri(String songId) => Uri.https(_host, '/songs/$songId.json');

  // URI for just the likes field: /songs/{songId}/likes.json
  // We PUT only this field so we don't overwrite the rest of the song
  Uri _songLikesUri(String songId) =>
      Uri.https(_host, '/songs/$songId/likes.json');

  @override
  Future<List<Song>> fetchSongs() async {
    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> songsJson = json.decode(response.body);
      List<Song> result = [];
      for (final entry in songsJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      throw Exception('Failed to load songs');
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

  // NEW: HTTP PUT to update only the likes field
  @override
  Future<Song> likeSong(String songId, int currentLikes) async {
    final int newLikes = currentLikes + 1;

    // PUT the new likes value at /songs/{songId}/likes.json
    final http.Response response = await http.put(
      _songLikesUri(songId),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(newLikes),
    );

    if (response.statusCode == 200) {
      // Fetch the full updated song to return to the ViewModel
      final Song? updatedSong = await fetchSongById(songId);
      if (updatedSong != null) return updatedSong;
    }

    throw Exception('Failed to like song $songId');
  }
}
