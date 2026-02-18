// lib/screens/videos_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../services/favorites_service.dart';
import '../services/mood_manager.dart';
import '../utils/adaptive_ui.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  final List<Map<String, dynamic>> _videos = [
    {
      'id': '1',
      'title': 'Morning Meditation',
      'channel': 'Calm Mind',
      'duration': '10:30',
      'views': '1.2M',
      'mood': 'Calm',
      'thumbnail': '🧘',
      'color': Colors.blue,
    },
    {
      'id': '2',
      'title': 'Funny Compilation 2024',
      'channel': 'Laugh Factory',
      'duration': '15:45',
      'views': '5.7M',
      'mood': 'Happy',
      'thumbnail': '😂',
      'color': Colors.yellow,
    },
    {
      'id': '3',
      'title': 'Workout Motivation',
      'channel': 'Fit Life',
      'duration': '8:20',
      'views': '2.3M',
      'mood': 'Energetic',
      'thumbnail': '💪',
      'color': Colors.orange,
    },
    {
      'id': '4',
      'title': 'Nature Sounds',
      'channel': 'Peaceful Earth',
      'duration': '30:00',
      'views': '890K',
      'mood': 'Calm',
      'thumbnail': '🌿',
      'color': Colors.green,
    },
    {
      'id': '5',
      'title': 'Stand-up Comedy',
      'channel': 'Comedy Central',
      'duration': '22:15',
      'views': '3.4M',
      'mood': 'Happy',
      'thumbnail': '🎤',
      'color': Colors.red,
    },
    {
      'id': '6',
      'title': 'Study Focus Music',
      'channel': 'Brain Boost',
      'duration': '1:00:00',
      'views': '1.8M',
      'mood': 'Thoughtful',
      'thumbnail': '📚',
      'color': Colors.deepPurple,
    },
  ];

  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredVideos = [];
  String? _initialMoodFilter;

  @override
  void initState() {
    super.initState();
    _filteredVideos = List.from(_videos);
    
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
        case 'Calm':
          moodFilter = 'Calm';
          break;
        case 'Energetic':
        case 'Excited':
          moodFilter = 'Energetic';
          break;
        case 'Thoughtful':
          moodFilter = 'Thoughtful';
          break;
        case 'Tired':
          moodFilter = 'Calm';
          break;
        default:
          moodFilter = moodManager.selectedMoodType;
      }
      
      if (moodFilter != null) {
        _initialMoodFilter = moodFilter;
        _filterVideos(moodFilter);
      }
    }
  }

  void _filterVideos(String category) {
    setState(() {
      _selectedCategory = category;
      if (category == 'All') {
        _filteredVideos = List.from(_videos);
      } else {
        _filteredVideos = _videos
            .where((video) => video['mood'] == category)
            .toList();
      }
    });
  }

  void _searchVideos(String query) {
    if (query.isEmpty) {
      _filterVideos(_selectedCategory);
    } else {
      setState(() {
        _filteredVideos = _videos
            .where((video) =>
                video['title'].toLowerCase().contains(query.toLowerCase()) ||
                video['channel'].toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  Future<void> _toggleFavorite(Map<String, dynamic> video) async {
    try {
      await FavoritesService.toggleFavorite(
        type: 'video',
        title: video['title'],
        subtitle: video['channel'],
        color: video['color'] ?? Colors.purple,
      );
      
      setState(() {});
      
      AdaptiveUI.showSnackBar(
        context: context,
        message: FavoritesService.isFavorite(video['title'])
          ? '❤️ Added "${video['title']}" to favorites'
          : '💔 Removed "${video['title']}" from favorites',
      );
    } catch (e) {
      print('Error toggling favorite: $e');
    }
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
            const Text('Video Library'),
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
          if (hasMoodSelected)
            isIOS
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    moodManager.clearMood();
                    _filterVideos('All');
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
                    _filterVideos('All');
                  },
                  tooltip: 'Clear mood filter',
                ),
          isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  // Navigate to favorites
                },
                child: Icon(
                  AdaptiveUI.favoriteIcon,
                  size: 22,
                ),
              )
            : IconButton(
                icon: const Icon(Icons.favorite),
                onPressed: () {
                  // Navigate to favorites
                },
              ),
        ];
        
        return isIOS
          ? CupertinoPageScaffold(
              navigationBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Video Library',
                titleWidget: titleWidget,
                actions: actions,
              ) as CupertinoNavigationBar,
              child: _buildBody(hasMoodSelected, selectedMoodType),
            )
          : Scaffold(
              appBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Video Library',
                titleWidget: titleWidget,
                actions: actions,
              ) as AppBar,
              body: _buildBody(hasMoodSelected, selectedMoodType),
            );
      },
    );
  }

  Widget _buildBody(bool hasMoodSelected, String? selectedMoodType) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AdaptiveUI.buildTextField(
            context: context,
            controller: _searchController,
            hintText: 'Search videos...',
            prefixIcon: AdaptiveUI.searchIcon,
            onChanged: _searchVideos,
          ),
        ),
        
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildCategory('All', _selectedCategory == 'All'),
              _buildCategory('Happy', _selectedCategory == 'Happy'),
              _buildCategory('Calm', _selectedCategory == 'Calm'),
              _buildCategory('Energetic', _selectedCategory == 'Energetic'),
              _buildCategory('Thoughtful', _selectedCategory == 'Thoughtful'),
            ],
          ),
        ),
        
        Expanded(
          child: _filteredVideos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        AdaptiveUI.videoIcon,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No videos found',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Try a different search or category',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                )
              : AdaptiveUI.isIOS
                ? _buildCupertinoGrid()
                : _buildMaterialGrid(),
        ),
        
        if (hasMoodSelected && AdaptiveUI.isIOS)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getMoodColor(selectedMoodType).withOpacity(0.9),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AdaptiveUI.videoIcon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Showing ${_filteredVideos.length} ${selectedMoodType} videos',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    moodManager.clearMood();
                    _filterVideos('All');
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
      ],
    );
  }

  Widget _buildMaterialGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: _filteredVideos.length,
      itemBuilder: (context, index) {
        final video = _filteredVideos[index];
        final isFavorite = FavoritesService.isFavorite(video['title']);
        
        return GestureDetector(
          onTap: () {
            AdaptiveUI.showSnackBar(
              context: context,
              message: 'Playing: ${video['title']}',
            );
          },
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: video['color'].withOpacity(0.2),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          video['thumbnail'],
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            video['channel'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${video['views']} views',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '• ${video['duration']}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(video),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFavorite ? AdaptiveUI.favoriteIcon : CupertinoIcons.heart,
                        color: isFavorite ? Colors.red : Colors.grey,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: video['color'].withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      video['mood'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCupertinoGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: _filteredVideos.length,
      itemBuilder: (context, index) {
        final video = _filteredVideos[index];
        final isFavorite = FavoritesService.isFavorite(video['title']);
        
        return GestureDetector(
          onTap: () {
            AdaptiveUI.showSnackBar(
              context: context,
              message: 'Playing: ${video['title']}',
            );
          },
          child: Container(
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
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: video['color'].withOpacity(0.2),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          video['thumbnail'],
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            video['channel'],
                            style: TextStyle(
                              color: CupertinoColors.secondaryLabel,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${video['views']} views',
                                style: TextStyle(
                                  color: CupertinoColors.secondaryLabel,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '• ${video['duration']}',
                                style: TextStyle(
                                  color: CupertinoColors.secondaryLabel,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(video),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                        color: isFavorite ? CupertinoColors.systemRed : CupertinoColors.secondaryLabel,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: video['color'].withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      video['mood'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategory(String text, bool isActive) {
    final isIOS = AdaptiveUI.isIOS;
    
    return GestureDetector(
      onTap: () => _filterVideos(text),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive 
            ? (isIOS ? CupertinoColors.systemBlue : Colors.purple)
            : (isIOS ? CupertinoColors.systemGrey6 : Colors.grey[200]!),
          borderRadius: BorderRadius.circular(20),
          border: isIOS && !isActive
            ? Border.all(color: CupertinoColors.systemGrey4)
            : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : (isIOS ? CupertinoColors.label : Colors.black),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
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
      case 'Thoughtful':
        return Colors.deepPurple;
      default:
        return Colors.purple;
    }
  }
}