// lib/screens/music_screen.dart
import 'dart:async'; 
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/song_model.dart';
import '../services/web_safe_music_service.dart';
import '../services/favorites_service.dart';
import '../services/mood_manager.dart';
import '../utils/adaptive_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/download_service.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  final WebSafeMusicService _musicService = WebSafeMusicService();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String? _initialMoodFilter;
  Timer? _uiUpdateTimer;

  final List<Map<String, dynamic>> _musicCategories = [
    {
      'title': 'All Songs',
      'icon': AdaptiveUI.musicIcon,
      'color': Colors.purple,
      'filter': 'all',
    },
    {
      'title': 'Happy',
      'icon': AdaptiveUI.isIOS ? CupertinoIcons.smiley : Icons.sentiment_very_satisfied,
      'color': Colors.yellow,
      'filter': 'Happy',
    },
    {
      'title': 'Calm',
      'icon': AdaptiveUI.isIOS ? CupertinoIcons.moon : Icons.nightlight_round,
      'color': Colors.blue,
      'filter': 'Calm',
    },
    {
      'title': 'Energy',
      'icon': AdaptiveUI.isIOS ? CupertinoIcons.bolt : Icons.fitness_center,
      'color': Colors.orange,
      'filter': 'Energetic',
    },
    {
      'title': 'Focus',
      'icon': AdaptiveUI.isIOS ? CupertinoIcons.book : Icons.school,
      'color': Colors.green,
      'filter': 'Focus',
    },
    {
      'title': 'Sleep',
      'icon': AdaptiveUI.isIOS ? CupertinoIcons.bed_double : Icons.bedtime,
      'color': Colors.deepPurple,
      'filter': 'Sleep',
    },
  ];

  Future<void> _openDownloadWebsite() async {
    final isIOS = AdaptiveUI.isIOS;
    
    if (moodManager.hasMoodSelected) {
      final moodType = moodManager.selectedMoodType!;
      await DownloadService.openMasstamilanWithMood(context, moodType);
    } else {
      if (isIOS) {
        await _showCupertinoMoodSelection();
      } else {
        await _showMaterialMoodSelection();
      }
    }
  }

  Future<void> _showCupertinoMoodSelection() async {
    final moods = [
      {'title': 'Happy', 'emoji': '😊'},
      {'title': 'Sad', 'emoji': '😢'},
      {'title': 'Calm', 'emoji': '😌'},
      {'title': 'Energetic', 'emoji': '⚡'},
      {'title': 'Thoughtful', 'emoji': '🤔'},
      {'title': 'Excited', 'emoji': '🎉'},
      {'title': 'Tired', 'emoji': '😴'},
      {'title': 'Angry', 'emoji': '😠'},
    ];

    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Select Mood for Download'),
        message: const Text('Choose a mood to find matching Tamil songs'),
        actions: moods.map((mood) {
          return CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(context);
              await DownloadService.openMasstamilanWithMood(context, mood['title'] as String);
            },
            child: Row(
              children: [
                Text(mood['emoji'] as String),
                const SizedBox(width: 10),
                Text(mood['title'] as String),
              ],
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _showMaterialMoodSelection() async {
    final moods = [
      {'title': 'Happy', 'emoji': '😊', 'color': Colors.yellow},
      {'title': 'Sad', 'emoji': '😢', 'color': Colors.blue},
      {'title': 'Calm', 'emoji': '😌', 'color': Colors.blue},
      {'title': 'Energetic', 'emoji': '⚡', 'color': Colors.orange},
      {'title': 'Thoughtful', 'emoji': '🤔', 'color': Colors.purple},
      {'title': 'Excited', 'emoji': '🎉', 'color': Colors.red},
      {'title': 'Tired', 'emoji': '😴', 'color': Colors.blueGrey},
      {'title': 'Angry', 'emoji': '😠', 'color': Colors.red},
    ];

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Mood for Download',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Choose a mood to find matching Tamil songs',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: moods.map((mood) {
                return GestureDetector(
                  onTap: () async {
                    Navigator.pop(context);
                    await DownloadService.openMasstamilanWithMood(context, mood['title'] as String);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: (mood['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: (mood['color'] as Color).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(mood['emoji'] as String),
                        const SizedBox(width: 8),
                        Text(mood['title'] as String),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadSongs();
    _startUITimer();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyInitialMoodFilter();
    });
  }

  void _applyInitialMoodFilter() {
    if (moodManager.hasMoodSelected) {
      String? moodFilter;
      switch (moodManager.selectedMoodType) {
        case 'Happy':
          moodFilter = 'Happy';
          break;
        case 'Sad':
          moodFilter = 'Calm';
          break;
        case 'Calm':
          moodFilter = 'Calm';
          break;
        case 'Energetic':
        case 'Excited':
          moodFilter = 'Energetic';
          break;
        case 'Thoughtful':
          moodFilter = 'Focus';
          break;
        case 'Tired':
          moodFilter = 'Sleep';
          break;
        case 'Angry':
          moodFilter = 'Energetic';
          break;
        default:
          moodFilter = 'all';
      }
      
      if (moodFilter != null) {
        _initialMoodFilter = moodFilter;
        _filterByCategory(moodFilter);
      }
    }
  }

  Future<void> _loadSongs() async {
    await _musicService.loadSongs();
    
    if (_initialMoodFilter != null) {
      _filterByCategory(_initialMoodFilter!);
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  void _startUITimer() {
    _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted && _musicService.isPlaying) {
        setState(() {});
      }
    });
  }

  void _playSong(Song song) async {
    await _musicService.playSong(song);
    setState(() {});
    
    AdaptiveUI.showSnackBar(
      context: context,
      message: '🎵 Playing "${song.title}"',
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

  Future<void> _toggleFavorite(Song song) async {
    try {
      await FavoritesService.toggleFavorite(
        type: 'music',
        title: song.title,
        subtitle: song.artist,
        color: song.color ?? Colors.orange,
      );
      
      setState(() {});
      
      AdaptiveUI.showSnackBar(
        context: context,
        message: FavoritesService.isFavorite(song.title)
          ? '❤️ Added "${song.title}" to favorites'
          : '💔 Removed "${song.title}" from favorites',
      );
    } catch (e) {
      print('Error toggling favorite: $e');
    }
  }

  @override
  void dispose() {
    _musicService.dispose();
    _searchController.dispose();
    _uiUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: moodManager,
      builder: (context, moodValue, child) {
        final hasMoodSelected = moodValue != null;
        final selectedMood = moodValue?['mood'];
        final selectedMoodType = moodValue?['type'];
        final isIOS = AdaptiveUI.isIOS;
        
        Widget titleWidget = Row(
          children: [
            const Text('🎵 Music Player'),
            if (hasMoodSelected) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getMoodColor(selectedMoodType).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      selectedMood!.split(' ')[0],
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      selectedMoodType!,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getMoodColor(selectedMoodType),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
        
        List<Widget> actions = [
          isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _openDownloadWebsite,
                child: Icon(
                  CupertinoIcons.cloud_download,
                  size: 22,
                  color: CupertinoColors.systemBlue,
                ),
              )
            : IconButton(
                icon: const Icon(Icons.download),
                onPressed: _openDownloadWebsite,
                tooltip: 'Download Tamil songs',
              ),
          
          if (hasMoodSelected)
            isIOS
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    moodManager.clearMood();
                    _filterByCategory('all');
                  },
                  child: Icon(
                    AdaptiveUI.clearIcon,
                    size: 22,
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.clear_all),
                  onPressed: () {
                    moodManager.clearMood();
                    _filterByCategory('all');
                  },
                  tooltip: 'Clear mood filter',
                ),
        ];
        
        final appBar = AdaptiveUI.buildAppBar(
          context: context,
          title: 'Music Player',
          titleWidget: titleWidget,
          actions: actions,
          backgroundColor: isIOS ? null : Colors.purple,
        );
        
        final body = _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    isIOS
                      ? const CupertinoActivityIndicator()
                      : const CircularProgressIndicator(color: Colors.purple),
                    const SizedBox(height: 20),
                    Text(
                      'Loading Music Library...',
                      style: TextStyle(
                        color: isIOS ? CupertinoColors.label : Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView( // CHANGED: Wrap entire content in SingleChildScrollView
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: (isIOS ? CupertinoColors.systemGrey6 : Colors.purple).withOpacity(0.1),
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
                                backgroundColor: (isIOS ? CupertinoColors.systemBlue : Colors.purple).withOpacity(0.2),
                                child: Icon(
                                  AdaptiveUI.musicIcon,
                                  color: isIOS ? CupertinoColors.systemBlue : Colors.purple,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'MoodMatch Music Player',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: isIOS ? CupertinoColors.label : Colors.purple,
                                      ),
                                    ),
                                    Text(
                                      '${_musicService.songs.length} songs • Tap to play',
                                      style: TextStyle(
                                        color: isIOS ? CupertinoColors.secondaryLabel : Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(left: 10),
                                child: isIOS
                                  ? CupertinoButton(
                                      onPressed: _openDownloadWebsite,
                                      padding: const EdgeInsets.all(10),
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.green,
                                      child: const Row(
                                        children: [
                                          Icon(CupertinoIcons.cloud_download, size: 18, color: Colors.white),
                                          SizedBox(width: 6),
                                          Text(
                                            'Get Songs',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ElevatedButton.icon(
                                      onPressed: _openDownloadWebsite,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 3,
                                      ),
                                      icon: const Icon(Icons.download, size: 18),
                                      label: const Text(
                                        'Get Songs',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          AdaptiveUI.buildTextField(
                            context: context,
                            controller: _searchController,
                            hintText: 'Search songs, artists...',
                            prefixIcon: AdaptiveUI.searchIcon,
                            onChanged: _searchSongs,
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Browse by Mood',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isIOS ? CupertinoColors.label : Colors.black87,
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
                                final isActive = _initialMoodFilter == category['filter'] ||
                                    (!hasMoodSelected && category['filter'] == 'all');
                                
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
                                          color: isActive 
                                              ? category['color'].withOpacity(0.3)
                                              : category['color'].withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(15),
                                          border: Border.all(
                                            color: isActive 
                                                ? category['color']
                                                : category['color'].withOpacity(0.3),
                                            width: isActive ? 2 : 1,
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

                    _musicService.filteredSongs.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    AdaptiveUI.searchIcon,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No songs found',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Try a different search or mood filter',
                                    style: TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: isIOS
                              ? _buildCupertinoSongList()
                              : _buildMaterialSongList(),
                          ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              );
        
        List<Widget>? persistentFooterButtons;
        if (hasMoodSelected) {
          persistentFooterButtons = [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getMoodColor(selectedMoodType).withOpacity(0.8),
                    _getMoodColor(selectedMoodType).withOpacity(0.6),
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AdaptiveUI.filterIcon,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Showing ${_musicService.filteredSongs.length} ${selectedMoodType} songs',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      moodManager.clearMood();
                      _filterByCategory('all');
                    },
                    child: Icon(
                      AdaptiveUI.clearIcon,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ];
        }
        
        return isIOS
          ? CupertinoPageScaffold(
              navigationBar: appBar as CupertinoNavigationBar,
              child: body,
            )
          : Scaffold(
              appBar: appBar as AppBar,
              body: body,
              persistentFooterButtons: persistentFooterButtons,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: _openDownloadWebsite,
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.download),
                label: const Text('Get Songs'),
                elevation: 4,
              ),
            );
      },
    );
  }

  Widget _buildMaterialSongList() {
    return ListView.builder(
      shrinkWrap: true, // CHANGED: Added shrinkWrap
      physics: const NeverScrollableScrollPhysics(), // CHANGED: Disable scrolling
      itemCount: _musicService.filteredSongs.length,
      itemBuilder: (context, index) {
        final song = _musicService.filteredSongs[index];
        final isFavorite = FavoritesService.isFavorite(song.title);
        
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
                song.isPlaying ? AdaptiveUI.pauseIcon : AdaptiveUI.playIcon,
                color: song.color ?? Colors.grey,
                size: 24,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    song.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _toggleFavorite(song),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      isFavorite ? AdaptiveUI.favoriteIcon : CupertinoIcons.heart,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ],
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
                  song.isPlaying ? AdaptiveUI.pauseIcon : AdaptiveUI.playIcon,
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
    );
  }

  Widget _buildCupertinoSongList() {
    return ListView.builder(
      shrinkWrap: true, // CHANGED: Added shrinkWrap
      physics: const NeverScrollableScrollPhysics(), // CHANGED: Disable scrolling
      itemCount: _musicService.filteredSongs.length,
      itemBuilder: (context, index) {
        final song = _musicService.filteredSongs[index];
        final isFavorite = FavoritesService.isFavorite(song.title);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: CupertinoColors.systemBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: CupertinoColors.systemGrey4,
              width: 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CupertinoListTile(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: song.color?.withOpacity(0.2) ?? CupertinoColors.systemGrey6,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                song.isPlaying ? AdaptiveUI.pauseIcon : AdaptiveUI.playIcon,
                color: song.color ?? CupertinoColors.systemGrey,
                size: 24,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    song.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _toggleFavorite(song),
                  child: Icon(
                    isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                    color: isFavorite ? CupertinoColors.systemRed : CupertinoColors.systemGrey,
                    size: 20,
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.artist,
                  style: TextStyle(
                    fontSize: 14,
                    color: CupertinoColors.secondaryLabel,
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
                        color: song.color?.withOpacity(0.1) ?? CupertinoColors.systemGrey6,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        song.mood ?? 'General',
                        style: TextStyle(
                          fontSize: 11,
                          color: song.color ?? CupertinoColors.systemGrey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${song.duration}',
                      style: TextStyle(
                        fontSize: 12,
                        color: CupertinoColors.secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                if (song.isPlaying) {
                  _pauseSong();
                } else {
                  _playSong(song);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  song.isPlaying ? AdaptiveUI.pauseIcon : AdaptiveUI.playIcon,
                  color: CupertinoColors.systemBlue,
                  size: 24,
                ),
              ),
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
    );
  }

  Color _getMoodColor(String? moodType) {
    switch (moodType) {
      case 'Happy':
        return Colors.yellow;
      case 'Calm':
        return Colors.blue;
      case 'Energetic':
        return Colors.orange;
      case 'Focus':
        return Colors.green;
      case 'Sleep':
        return Colors.deepPurple;
      case 'Excited':
        return Colors.red;
      case 'Thoughtful':
        return Colors.purple;
      case 'Tired':
        return Colors.blueGrey;
      case 'Sad':
        return Colors.indigo;
      case 'Angry':
        return Colors.red.shade800;
      default:
        return Colors.purple;
    }
  }
}