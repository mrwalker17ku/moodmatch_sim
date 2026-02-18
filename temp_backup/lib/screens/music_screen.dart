import 'package:flutter/foundation.dart'; // ADD THIS IMPORT
import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../services/music_service.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  final MusicService _musicService = MusicService();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  final List<Map<String, dynamic>> _musicCategories = [
    {
      'title': 'All Songs',
      'icon': Icons.music_note,
      'color': Colors.purple,
      'filter': 'all',
    },
    {
      'title': 'Happy',
      'icon': Icons.sentiment_very_satisfied,
      'color': Colors.yellow,
      'filter': 'Happy',
    },
    {
      'title': 'Calm',
      'icon': Icons.nightlight_round,
      'color': Colors.blue,
      'filter': 'Calm',
    },
    {
      'title': 'Energy',
      'icon': Icons.fitness_center,
      'color': Colors.orange,
      'filter': 'Energetic',
    },
    {
      'title': 'Focus',
      'icon': Icons.school,
      'color': Colors.green,
      'filter': 'Focus',
    },
    {
      'title': 'Sleep',
      'icon': Icons.bedtime,
      'color': Colors.deepPurple,
      'filter': 'Sleep',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSongs();
    // Refresh UI every second to show progress
    _startTimer();
  }

  Future<void> _loadSongs() async {
    await _musicService.loadSongs();
    setState(() {
      _isLoading = false;
    });
  }

  void _startTimer() {
    // Update UI every second to show progress bar
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _musicService.isPlaying) {
        setState(() {});
        _startTimer();
      }
    });
  }

  void _playSong(Song song) async {
    await _musicService.playSong(song);
    setState(() {});
    _startTimer();
    
    // Show snackbar with web/mobile specific message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.music_note, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                kIsWeb 
                  ? '🎵 Web Demo: Playing "${song.title}" (Simulation)'
                  : '🎵 Playing: ${song.title}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        backgroundColor: kIsWeb ? Colors.orange : Colors.purple, // Different color for web
      ),
    );
  }

  void _pauseSong() async {
    await _musicService.pauseSong();
    setState(() {});
  }

  void _searchSongs(String query) {
    _musicService.searchSongs(query);
    setState(() {});
  }

  void _filterByCategory(String filter) {
    setState(() {
      if (filter == 'all') {
        _musicService.filteredSongs = List.from(_musicService.songs);
      } else {
        _musicService.filteredSongs = _musicService.songs
            .where((song) => song.mood == filter)
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _musicService.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎵 Music Player'),
        backgroundColor: Colors.purple,
        elevation: 0,
        // Add web demo badge to app bar
        actions: kIsWeb ? [
          Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.computer, size: 14, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'WEB DEMO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ] : null,
      ),
      
      // Add persistent web demo footer
      persistentFooterButtons: kIsWeb ? [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade700, Colors.orange.shade900],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Web Demo: Music playback is simulated. Mobile app supports local MP3 files.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.info_outline, color: Colors.white, size: 18),
            ],
          ),
        )
      ] : null,
      
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.purple),
                  SizedBox(height: 20),
                  Text(
                    'Loading Music Library...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Welcome Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.purple.withOpacity(0.2),
                            child: const Icon(Icons.music_note, color: Colors.purple),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MoodMatch Music Player',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple,
                                  ),
                                ),
                                Text(
                                  '${_musicService.songs.length} ${kIsWeb ? 'demo' : ''} songs • Tap to ${kIsWeb ? 'simulate playback' : 'play'}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: kIsWeb ? Colors.orange.withOpacity(0.1) : Colors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: kIsWeb ? Colors.orange : Colors.purple,
                              ),
                            ),
                            child: Text(
                              kIsWeb ? 'WEB DEMO' : 'MOBILE READY',
                              style: TextStyle(
                                color: kIsWeb ? Colors.orange : Colors.purple,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search songs, artists...',
                          prefixIcon: const Icon(Icons.search, color: Colors.purple),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                        ),
                        onChanged: _searchSongs,
                      ),
                    ],
                  ),
                ),

                // Categories
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Browse by Mood',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _musicCategories.length,
                          itemBuilder: (context, index) {
                            final category = _musicCategories[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Material(
                                borderRadius: BorderRadius.circular(15),
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _filterByCategory(category['filter']),
                                  borderRadius: BorderRadius.circular(15),
                                  child: Container(
                                    width: 85,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: category['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(
                                        color: category['color'].withOpacity(0.3),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(category['icon'], 
                                            color: category['color'], size: 28),
                                        const SizedBox(height: 6),
                                        Text(
                                          category['title'],
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: category['color'],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Songs List
                Expanded(
                  child: _musicService.filteredSongs.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 60, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text(
                                'No songs found',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Try a different search',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _musicService.filteredSongs.length,
                          itemBuilder: (context, index) {
                            final song = _musicService.filteredSongs[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: song.color?.withOpacity(0.2) ?? Colors.grey.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    song.isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: song.color ?? Colors.grey,
                                    size: 24,
                                  ),
                                ),
                                title: Text(
                                  song.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      song.artist,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: song.color?.withOpacity(0.1) ?? Colors.grey.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            song.mood ?? 'General',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: song.color ?? Colors.grey,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '• ${song.duration}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      song.isPlaying ? Icons.pause : Icons.play_arrow,
                                      color: Colors.purple,
                                      size: 24,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (song.isPlaying) {
                                      _pauseSong();
                                    } else {
                                      _playSong(song);
                                    }
                                  },
                                ),
                                onTap: () {
                                  if (song.isPlaying) {
                                    _pauseSong();
                                  } else {
                                    _playSong(song);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),

                // Now Playing Bar
                if (_musicService.isPlaying && _musicService.currentSong != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: const Border(
                        top: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _musicService.currentSong!.color?.withOpacity(0.2) ?? Colors.purple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.music_note,
                                color: _musicService.currentSong!.color ?? Colors.purple,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _musicService.currentSong!.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        _musicService.currentSong!.artist,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (kIsWeb) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: Colors.orange.withOpacity(0.3)),
                                          ),
                                          child: const Text(
                                            'Simulation',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.orange,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.purple.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.pause,
                                  color: Colors.purple,
                                  size: 20,
                                ),
                              ),
                              onPressed: _pauseSong,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Progress bar
                        Row(
                          children: [
                            Text(
                              _musicService.formatTime(_musicService.currentTime),
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: LinearProgressIndicator(
                                  value: _musicService.totalTime > 0 
                                      ? _musicService.currentTime / _musicService.totalTime 
                                      : 0,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _musicService.currentSong!.color ?? Colors.purple,
                                  ),
                                  minHeight: 4,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            Text(
                              _musicService.currentSong!.duration,
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}