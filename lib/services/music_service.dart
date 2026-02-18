import 'dart:async'; 
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';

class MusicService {
  static final MusicService _instance = MusicService._internal();
  factory MusicService() => _instance;
  MusicService._internal() {
    // Initialize properly for web
    if (kIsWeb) {
      _initializeForWeb();
    }
    
    // Setup audio player event listeners
    _setupAudioListeners();
  }

  AudioPlayer _audioPlayer = AudioPlayer();
  List<Song> _songs = [];
  List<Song> _filteredSongs = [];
  bool _isPlaying = false;
  Song? _currentSong;
  int _currentTime = 0;
  int _totalTime = 0;
  Timer? _playbackTimer;
  bool _isWeb = kIsWeb;
  
  List<Song> get songs => _songs;
  List<Song> get filteredSongs => _filteredSongs;
  set filteredSongs(List<Song> songs) => _filteredSongs = songs;
  bool get isPlaying => _isPlaying;
  Song? get currentSong => _currentSong;
  int get currentTime => _currentTime;
  int get totalTime => _totalTime;

  // Initialize web-specific settings
  void _initializeForWeb() {
    try {
      print('🌐 Initializing for web platform');
      // Set web-specific audio settings
      _audioPlayer.setReleaseMode(ReleaseMode.stop);
      // Create a minimal player instance for web
    } catch (e) {
      print('⚠️ Web audio initialization error: $e');
    }
  }

  // Setup audio player event listeners
  void _setupAudioListeners() {
    // Only set up these listeners for mobile
    if (!kIsWeb) {
      _audioPlayer.onDurationChanged.listen((duration) {
        _totalTime = duration.inSeconds;
      });
      
      _audioPlayer.onPositionChanged.listen((position) {
        _currentTime = position.inSeconds;
      });
      
      _audioPlayer.onPlayerComplete.listen((_) {
        _handlePlaybackComplete();
      });
    }
  }

  // Check if this is the first time running the app
  Future<bool> _isFirstRun() async {
    try {
      if (kIsWeb) return false; // Web doesn't need asset copying
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('music_copied') ?? true;
    } catch (e) {
      return true;
    }
  }

  // Mark that assets have been copied
  Future<void> _markAsCopied() async {
    if (kIsWeb) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('music_copied', false);
  }

  // Copy assets from app bundle to documents directory
  Future<void> _copyAssetsToDocuments() async {
    if (kIsWeb) return; // Skip on web
    
    try {
      final directory = await getApplicationDocumentsDirectory();
      final musicDir = Directory('${directory.path}/music');
      
      if (!await musicDir.exists()) {
        await musicDir.create(recursive: true);
      }

      final assetFiles = [
        'Broken_Angel.mp3',
        'Idhazhin Oram-1.mp3',
        'Kannamma.mp3',
        'Manasellam_Mazhaiye.mp3',
        'Mukkala-Mukkabala.mp3',
        'Oru-Kal.mp3',
        'Senjitaley.mp3',
        'Thangamey.mp3',
        'Yaanji-MassTamilan.com.mp3',
        'Yaen Ennai Pirindhaai 8D _ Adithya Varma _ Dhruv V(MP3_160K).mp3',
      ];

      for (var assetFile in assetFiles) {
        try {
          // Get the asset as a byte data
          final byteData = await rootBundle.load('android/app/src/main/assets/music/$assetFile');
          final buffer = byteData.buffer;
          
          // Save to documents directory
          final file = File('${musicDir.path}/$assetFile');
          if (!await file.exists()) {
            await file.writeAsBytes(buffer.asUint8List(
              byteData.offsetInBytes, 
              byteData.lengthInBytes
            ));
            print('📁 Copied: $assetFile');
          }
        } catch (e) {
          print('⚠️ Error copying $assetFile: $e');
        }
      }
      
      await _markAsCopied();
      print('✅ All assets copied successfully');
    } catch (e) {
      print('❌ Error copying assets: $e');
    }
  }

  // Load songs
  Future<void> loadSongs() async {
    try {
      print('🎵 Loading songs... (Platform: ${kIsWeb ? 'Web' : 'Mobile'})');
      
      // For web, always return demo songs
      if (kIsWeb) {
        print('🌐 Web platform detected, loading demo songs');
        _createDemoSongs();
        return;
      }

      // For mobile: check if we need to copy assets on first run
      if (await _isFirstRun()) {
        print('🔄 First run detected, copying assets...');
        await _copyAssetsToDocuments();
      }

      // Mobile: try to load real songs from documents directory
      final realSongs = await _loadRealSongs();
      if (realSongs.isNotEmpty) {
        print('🎵 Loaded ${realSongs.length} real songs');
        _songs = realSongs;
        _filteredSongs = List.from(_songs);
        return;
      }
      
      // Fallback to demo if no real songs
      print('📱 No real songs found, using demo');
      _createDemoSongs();
    } catch (e) {
      print('❌ Error loading songs: $e');
      _createDemoSongs();
    }
  }

  // Try to load real MP3 files from device documents directory
  Future<List<Song>> _loadRealSongs() async {
    if (kIsWeb) return []; // Skip on web
    
    try {
      final directory = await getApplicationDocumentsDirectory();
      final musicDir = Directory('${directory.path}/music');
      
      if (!await musicDir.exists()) {
        print('📁 Music directory does not exist');
        return [];
      }

      final files = await musicDir.list().where((file) {
        final path = file.path.toLowerCase();
        return path.endsWith('.mp3') || 
               path.endsWith('.wav') || 
               path.endsWith('.m4a');
      }).toList();

      print('📁 Found ${files.length} audio files');
      
      if (files.isEmpty) return [];

      final songs = await Future.wait(files.map((file) async {
        final fileName = p.basenameWithoutExtension(file.path);
        
        // Parse song info
        String title = _formatSongTitle(fileName);
        String artist = _determineArtist(fileName);
        String mood = _determineMood(fileName);

        return Song(
          id: file.path,
          title: title,
          artist: artist,
          duration: '3:45', // Default duration
          filePath: file.path,
          color: _getMoodColor(mood),
          mood: mood,
          isPlaying: false,
        );
      }));

      return songs;
    } catch (e) {
      print('❌ Error loading real songs: $e');
      return [];
    }
  }

  // Create demo songs (for web or fallback)
  void _createDemoSongs() {
    // Enhanced demo songs with Tamil names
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
    ];

    _songs = demoSongs.map((song) {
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
    }).toList();

    _filteredSongs = List.from(_songs);
  }

  // Play a song
  Future<void> playSong(Song song) async {
    try {
      print('▶️ Attempting to play: "${song.title}"');
      
      // Stop any currently playing song
      await _stopCurrentPlayback();
      
      // Reset playback timer if exists
      _playbackTimer?.cancel();
      
      _currentSong = song;
      
      // Handle web platform
      if (kIsWeb) {
        print('🌐 Web: Playing "${song.title}" (simulation)');
        return _playWebSong(song);
      }
      
      // Handle mobile with real audio
      return await _playMobileSong(song);
      
    } catch (e) {
      print('❌ Error in playSong: $e');
      // Fallback to web simulation even on mobile if error occurs
      _playWebSong(song);
    }
  }

  // Play song on web (simulation)
  void _playWebSong(Song song) {
    _isPlaying = true;
    song.isPlaying = true;
    
    // Parse duration for simulation
    final durationParts = song.duration.split(':');
    if (durationParts.length == 2) {
      final minutes = int.tryParse(durationParts[0]) ?? 1;
      final seconds = int.tryParse(durationParts[1]) ?? 0;
      _totalTime = minutes * 60 + seconds;
    } else {
      _totalTime = 180; // Default 3 minutes
    }
    
    _currentTime = 0;
    
    // Start simulation timer
    _startPlaybackSimulation();
  }

  // Play song on mobile (real audio)
  Future<void> _playMobileSong(Song song) async {
    // Check if this is a demo song (no file path)
    if (song.filePath.isEmpty) {
      print('📱 Mobile demo: Playing "${song.title}" (simulation)');
      return _playWebSong(song);
    }
    
    print('📱 Mobile: Playing "${song.title}" from ${song.filePath}');
    _isPlaying = true;
    song.isPlaying = true;
    
    try {
      // Try to get actual duration
      try {
        final duration = await _audioPlayer.getDuration();
        _totalTime = (duration ?? const Duration(seconds: 180)).inSeconds;
        print('🎵 Actual duration: $_totalTime seconds');
      } catch (e) {
        print('⚠️ Could not get duration: $e');
        _totalTime = 180;
      }
      
      _currentTime = 0;
      
      // Play actual audio file
      await _audioPlayer.play(DeviceFileSource(song.filePath));
      print('✅ Audio playback started');
      
    } catch (e) {
      print('❌ Error playing audio file: $e');
      // Fallback to simulation
      _playWebSong(song);
    }
  }

  // Start playback simulation timer
  void _startPlaybackSimulation() {
    _playbackTimer?.cancel();
    
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPlaying && _currentTime < _totalTime) {
        _currentTime++;
        
        // Update UI if needed
        // You might want to add a callback or stream here
        
      } else if (_currentTime >= _totalTime) {
        // Song finished
        timer.cancel();
        _handlePlaybackComplete();
      }
    });
  }

  // Handle playback completion
  void _handlePlaybackComplete() {
    _isPlaying = false;
    if (_currentSong != null) {
      _currentSong!.isPlaying = false;
    }
    _currentSong = null;
    _currentTime = 0;
    _playbackTimer?.cancel();
  }

  // Stop current playback
  Future<void> _stopCurrentPlayback() async {
    // Reset all songs' playing status
    for (var song in _songs) {
      song.isPlaying = false;
    }
    
    _isPlaying = false;
    _currentTime = 0;
    _playbackTimer?.cancel();
    
    // Stop audio player (only if we're not on web or if player is active)
    if (!kIsWeb) {
      try {
        // Check if player is actually playing before trying to stop
        final state = _audioPlayer.state;
        if (state == PlayerState.playing) {
          await _audioPlayer.stop();
          print('⏹️ Audio player stopped');
        }
      } catch (e) {
        // Ignore errors when stopping audio player
        print('⚠️ Could not stop audio player: $e');
      }
    }
    
    _currentSong = null;
  }

  // Pause current song
  Future<void> pauseSong() async {
    try {
      print('⏸️ Pausing playback');
      
      _isPlaying = false;
      if (_currentSong != null) {
        _currentSong!.isPlaying = false;
      }
      
      // Cancel simulation timer
      _playbackTimer?.cancel();
      
      // Handle audio player pause for mobile
      if (!kIsWeb) {
        try {
          final state = _audioPlayer.state;
          if (state == PlayerState.playing) {
            await _audioPlayer.pause();
            print('✅ Audio paused');
          }
        } catch (e) {
          print('⚠️ Error pausing audio player: $e');
        }
      }
    } catch (e) {
      print('❌ Error in pauseSong: $e');
    }
  }

  // Stop all songs
  Future<void> stopAll() async {
    await _stopCurrentPlayback();
  }

  // Add songs from device
  Future<void> addSongs(List<File> files) async {
    if (kIsWeb) {
      print('⚠️ Cannot add songs on web platform');
      return;
    }
    
    try {
      final directory = await getApplicationDocumentsDirectory();
      final musicDir = Directory('${directory.path}/music');
      if (!await musicDir.exists()) {
        await musicDir.create(recursive: true);
      }
      
      for (final file in files) {
        final fileName = p.basename(file.path);
        final destination = File('${musicDir.path}/$fileName');
        
        if (!await destination.exists()) {
          await file.copy(destination.path);
          print('➕ Added new song: $fileName');
        }
      }
      
      await loadSongs();
    } catch (e) {
      print('❌ Error adding songs: $e');
    }
  }

  // Search songs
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

  // Helper to format song title nicely
  String _formatSongTitle(String fileName) {
    // Remove file extension
    String title = p.basenameWithoutExtension(fileName);
    
    // Clean up common patterns
    title = title
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll('MassTamilan.com', '')
        .replaceAll('MP3_160K', '')
        .replaceAll(RegExp(r'\d+D'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    
    // Capitalize first letters
    List<String> words = title.split(' ');
    for (int i = 0; i < words.length; i++) {
      if (words[i].isNotEmpty) {
        words[i] = words[i][0].toUpperCase() + words[i].substring(1).toLowerCase();
      }
    }
    
    return words.join(' ');
  }

  // Helper to determine artist from filename
  String _determineArtist(String fileName) {
    final lowerName = fileName.toLowerCase();
    
    if (lowerName.contains('ar rahman')) return 'A.R. Rahman';
    if (lowerName.contains('anirudh')) return 'Anirudh';
    if (lowerName.contains('yuvan')) return 'Yuvan Shankar Raja';
    if (lowerName.contains('harris')) return 'Harris Jayaraj';
    if (lowerName.contains('gvp')) return 'G.V. Prakash';
    if (lowerName.contains('tamil')) return 'Tamil Artist';
    if (lowerName.contains('adithya')) return 'Adithya Varma';
    if (lowerName.contains('dhruv')) return 'Dhruv';
    
    return 'Tamil Music';
  }

  // Helper to determine mood color
  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'Happy': return Colors.yellow.shade700;
      case 'Calm': return Colors.blue.shade700;
      case 'Energetic': return Colors.orange.shade700;
      case 'Focus': return Colors.green.shade700;
      case 'Sleep': return Colors.purple.shade700;
      case 'Sad': return Colors.indigo.shade700;
      case 'Angry': return Colors.red.shade700;
      case 'Tired': return Colors.brown.shade700;
      case 'Thoughtful': return Colors.teal.shade700;
      case 'Excited': return Colors.pink.shade700;
      default: return Colors.grey.shade700;
    }
  }

  String _determineMood(String fileName) {
    final lowerName = fileName.toLowerCase();
    
    if (lowerName.contains('happy') || lowerName.contains('upbeat') || 
        lowerName.contains('yaanji') || lowerName.contains('mukkala')) {
      return 'Happy';
    } else if (lowerName.contains('calm') || lowerName.contains('relax') || 
               lowerName.contains('angel') || lowerName.contains('thangamey')) {
      return 'Calm';
    } else if (lowerName.contains('study') || lowerName.contains('focus')) {
      return 'Focus';
    } else if (lowerName.contains('workout') || lowerName.contains('energy') || 
               lowerName.contains('senjitaley')) {
      return 'Energetic';
    } else if (lowerName.contains('sleep') || lowerName.contains('meditation')) {
      return 'Sleep';
    } else if (lowerName.contains('sad') || lowerName.contains('broken')) {
      return 'Sad';
    } else if (lowerName.contains('excited') || lowerName.contains('party')) {
      return 'Excited';
    } else if (lowerName.contains('thoughtful') || lowerName.contains('kannamma')) {
      return 'Thoughtful';
    } else {
      return 'General';
    }
  }

  // Format seconds to MM:SS
  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  void dispose() {
    print('🔌 Disposing MusicService');
    
    // Cancel any active timer
    _playbackTimer?.cancel();
    
    // Dispose audio player (handle web carefully)
    if (!kIsWeb) {
      try {
        _audioPlayer.dispose();
        print('✅ Audio player disposed');
      } catch (e) {
        print('⚠️ Error disposing audio player: $e');
      }
    }
  }
}