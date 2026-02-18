// lib/screens/simple_music_screen.dart
import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/song_model.dart';
import '../services/simple_music_service.dart';
import '../services/simple_favorites_service.dart';
import '../services/simple_mood_manager.dart';
import '../utils/simple_adaptive_ui.dart';
import '../utils/adaptive_ui.dart'; // Add this import
import '../services/simple_download_service.dart';

class SimpleMusicScreen extends StatefulWidget {
  const SimpleMusicScreen({super.key});

  @override
  State<SimpleMusicScreen> createState() => _SimpleMusicScreenState();
}

class _SimpleMusicScreenState extends State<SimpleMusicScreen> {
  final SimpleMusicService _musicService = SimpleMusicService();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    await _musicService.loadSongs();
    setState(() {
      _isLoading = false;
    });
  }

  void _playSong(Song song) async {
    await _musicService.playSong(song);
    setState(() {});
    
    SimpleAdaptiveUI.showSnackBar(
      context: context,
      message: '🎵 Playing "${song.title}" (Web Demo)',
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

  Future<void> _toggleFavorite(Song song) async {
    await SimpleFavoritesService.toggleFavorite(
      type: 'music',
      title: song.title,
      subtitle: song.artist,
      color: song.color,
    );
    
    setState(() {});
    
    SimpleAdaptiveUI.showSnackBar(
      context: context,
      message: SimpleFavoritesService.isFavorite(song.title)
        ? '❤️ Added "${song.title}" to favorites'
        : '💔 Removed "${song.title}" from favorites',
    );
  }

  // Download method
  Future<void> _openDownloadWebsite() async {
    if (simpleMoodManager.hasMoodSelected) {
      await SimpleDownloadService.openMasstamilanWithMood(
        context, 
        simpleMoodManager.selectedMoodType
      );
    } else {
      // Show simple mood selection
      final moods = ['Happy', 'Sad', 'Calm', 'Energetic', 'Thoughtful', 'Excited'];
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select Mood for Download'),
          content: SizedBox(
            height: 300,
            child: ListView.builder(
              itemCount: moods.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(moods[index]),
                  onTap: () {
                    Navigator.pop(context);
                    SimpleDownloadService.openMasstamilanWithMood(context, moods[index]);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = SimpleAdaptiveUI.isIOS;
    
    return isIOS
      ? CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: const Text('Music Player'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _openDownloadWebsite,
              child: const Icon(CupertinoIcons.cloud_download),
            ),
          ),
          child: _buildBody(context),
        )
      : Scaffold(
          appBar: AppBar(
            title: const Text('Music Player'),
            actions: [
              IconButton(
                icon: const Icon(Icons.download),
                onPressed: _openDownloadWebsite,
              ),
            ],
          ),
          body: _buildBody(context),
        );
  }

  Widget _buildBody(BuildContext context) {
    return _isLoading
      ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SimpleAdaptiveUI.isIOS
                ? const CupertinoActivityIndicator()
                : const CircularProgressIndicator(),
              const SizedBox(height: 20),
              const Text('Loading Music...'),
            ],
          ),
        )
      : Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SimpleAdaptiveUI.buildTextField(
                context: context,
                controller: _searchController,
                hintText: 'Search songs...',
                prefixIcon: Icons.search,
                onChanged: _searchSongs,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _openDownloadWebsite,
                      icon: const Icon(Icons.download),
                      label: const Text('Download Tamil Songs'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _musicService.filteredSongs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.music_note, size: 60, color: Colors.grey),
                        const SizedBox(height: 10),
                        const Text('No songs found'),
                        const SizedBox(height: 5),
                        const Text('Try a different search'),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _openDownloadWebsite,
                          icon: const Icon(Icons.download),
                          label: const Text('Download Tamil Songs'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _musicService.filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = _musicService.filteredSongs[index];
                      final isFavorite = SimpleFavoritesService.isFavorite(song.title);
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: song.color.withOpacity(0.2),
                            child: Icon(
                              song.isPlaying ? Icons.pause : Icons.play_arrow,
                              color: song.color,
                            ),
                          ),
                          title: Text(song.title),
                          subtitle: Text(song.artist),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : Colors.grey,
                                ),
                                onPressed: () => _toggleFavorite(song),
                              ),
                              IconButton(
                                icon: Icon(song.isPlaying ? Icons.pause : Icons.play_arrow),
                                onPressed: () {
                                  if (song.isPlaying) {
                                    _pauseSong();
                                  } else {
                                    _playSong(song);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        );
  }
}