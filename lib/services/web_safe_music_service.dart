import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/song_model.dart';

class WebSafeMusicService {
  final List<Song> _songs = [];
  List<Song> _filteredSongs = [];
  bool _isPlaying = false;
  Song? _currentSong;
  int _currentTime = 0;
  int _totalTime = 0;
  Timer? _playbackTimer;
  
  List<Song> get songs => _songs;
  List<Song> get filteredSongs => _filteredSongs;
  set filteredSongs(List<Song> songs) => _filteredSongs = songs;
  bool get isPlaying => _isPlaying;
  Song? get currentSong => _currentSong;
  int get currentTime => _currentTime;
  int get totalTime => _totalTime;

  Future<void> loadSongs() async {
    print('🎵 Loading web-safe demo songs');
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
      {
        'id': '6',
        'title': 'Senjitaley',
        'artist': 'Modern Tamil',
        'duration': '3:40',
        'mood': 'Excited',
        'color': Colors.pink,
      },
      {
        'id': '7',
        'title': 'Idhazhin Oram',
        'artist': 'Tamil Classics',
        'duration': '4:30',
        'mood': 'Thoughtful',
        'color': Colors.blueGrey,
      },
      {
        'id': '8',
        'title': 'Manasellam Mazhaiye',
        'artist': 'Melody Queen',
        'duration': '4:10',
        'mood': 'Calm',
        'color': Colors.cyan,
      },
      {
        'id': '9',
        'title': 'Oru Kal',
        'artist': 'Tamil Love',
        'duration': '3:50',
        'mood': 'Happy',
        'color': Colors.yellow.shade700,
      },
      {
        'id': '10',
        'title': 'Yaen Ennai Pirindhaai',
        'artist': 'Adithya Varma',
        'duration': '4:25',
        'mood': 'Sad',
        'color': Colors.indigo.shade400,
      },
    ];

    _songs.clear();
    _songs.addAll(demoSongs.map((song) {
      return Song(
        id: song['id'] as String,
        title: song['title'] as String,
        artist: song['artist'] as String,
        duration: song['duration'] as String,
        filePath: '', // Empty for demo
        color: song['color'] as Color,
        mood: song['mood'] as String,
        isPlaying: false,
      );
    }));

    _filteredSongs = List.from(_songs);
    print('✅ Loaded ${_songs.length} demo songs for web');
  }

  Future<void> playSong(Song song) async {
    try {
      print('▶️ Web: Playing "${song.title}" (simulation)');
      
      // Stop any current playback
      await _stopCurrentPlayback();
      
      _currentSong = song;
      _isPlaying = true;
      song.isPlaying = true;
      
      // Parse duration for simulation
      _parseDuration(song.duration);
      
      _currentTime = 0;
      
      // Start playback simulation
      _playbackTimer?.cancel();
      _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_isPlaying && _currentTime < _totalTime) {
          _currentTime++;
          // Update UI if needed
        } else if (_currentTime >= _totalTime) {
          timer.cancel();
          _handlePlaybackComplete();
        }
      });
      
    } catch (e) {
      print('❌ Error in playSong: $e');
      _isPlaying = false;
      song.isPlaying = false;
    }
  }

  void _parseDuration(String duration) {
    try {
      final parts = duration.split(':');
      if (parts.length == 2) {
        final minutes = int.tryParse(parts[0]) ?? 1;
        final seconds = int.tryParse(parts[1]) ?? 0;
        _totalTime = minutes * 60 + seconds;
      } else {
        _totalTime = 180; // Default 3 minutes
      }
    } catch (e) {
      _totalTime = 180;
    }
  }

  Future<void> pauseSong() async {
    print('⏸️ Web: Pausing playback');
    _isPlaying = false;
    if (_currentSong != null) {
      _currentSong!.isPlaying = false;
    }
    _playbackTimer?.cancel();
  }

  Future<void> _stopCurrentPlayback() async {
    for (var song in _songs) {
      song.isPlaying = false;
    }
    _isPlaying = false;
    _currentTime = 0;
    _playbackTimer?.cancel();
    _currentSong = null;
  }

  void _handlePlaybackComplete() {
    _isPlaying = false;
    if (_currentSong != null) {
      _currentSong!.isPlaying = false;
    }
    _currentSong = null;
    _currentTime = 0;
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

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  void dispose() {
    print('🔌 Disposing WebSafeMusicService');
    _playbackTimer?.cancel();
  }
}