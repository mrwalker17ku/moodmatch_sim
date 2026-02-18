// lib/services/simple_music_service.dart
import 'package:flutter/material.dart';
import '../models/song_model.dart';

class SimpleMusicService {
  final List<Song> _songs = [];
  List<Song> _filteredSongs = [];
  bool _isPlaying = false;
  Song? _currentSong;
  
  List<Song> get songs => _songs;
  List<Song> get filteredSongs => _filteredSongs;
  set filteredSongs(List<Song> songs) => _filteredSongs = songs;
  bool get isPlaying => _isPlaying;
  Song? get currentSong => _currentSong;

  Future<void> loadSongs() async {
    print('🎵 Loading web demo songs');
    _createDemoSongs();
  }

  void _createDemoSongs() {
    final demoSongs = [
      {
        'id': '1',
        'title': 'Broken Angel',
        'artist': 'Tamil Melody',
        'duration': '4:15',
        'mood': 'Sad',
        'color': Colors.indigo,
      },
      {
        'id': '2',
        'title': 'Kannamma',
        'artist': 'Romantic Hits',
        'duration': '3:45',
        'mood': 'Calm',
        'color': Colors.purple,
      },
      {
        'id': '3',
        'title': 'Yaanji',
        'artist': 'Mass Tamilan',
        'duration': '3:20',
        'mood': 'Happy',
        'color': Colors.yellow,
      },
      {
        'id': '4',
        'title': 'Thangamey',
        'artist': 'Love Songs',
        'duration': '4:05',
        'mood': 'Thoughtful',
        'color': Colors.teal,
      },
      {
        'id': '5',
        'title': 'Mukkala Mukkabala',
        'artist': 'Party Hits',
        'duration': '3:55',
        'mood': 'Energetic',
        'color': Colors.orange,
      },
    ];

    _songs.clear();
    _songs.addAll(demoSongs.map((song) {
      return Song(
        id: song['id'] as String,
        title: song['title'] as String,
        artist: song['artist'] as String,
        duration: song['duration'] as String,
        color: song['color'] as Color,
        mood: song['mood'] as String,
        isPlaying: false,
      );
    }));

    _filteredSongs = List.from(_songs);
    print('✅ Loaded ${_songs.length} demo songs for web');
  }

  Future<void> playSong(Song song) async {
    print('▶️ Web: Playing "${song.title}" (simulation)');
    
    // Stop any current playback
    for (var s in _songs) {
      s.isPlaying = false;
    }
    
    _isPlaying = true;
    song.isPlaying = true;
    _currentSong = song;
  }

  Future<void> pauseSong() async {
    print('⏸️ Web: Pausing playback');
    _isPlaying = false;
    if (_currentSong != null) {
      _currentSong!.isPlaying = false;
    }
    _currentSong = null;
  }

  void searchSongs(String query) {
    if (query.isEmpty) {
      _filteredSongs = List.from(_songs);
    } else {
      _filteredSongs = _songs.where((song) {
        return song.title.toLowerCase().contains(query.toLowerCase()) ||
               song.artist.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }

  void dispose() {
    print('🔌 Disposing SimpleMusicService');
  }
}