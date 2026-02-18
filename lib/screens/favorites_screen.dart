// lib/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // Add this import
import '../services/favorites_service.dart';
import '../services/mood_manager.dart';
import '../utils/adaptive_ui.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: moodManager,
      builder: (context, moodValue, child) {
        final hasMoodSelected = moodValue != null;
        final selectedMoodType = moodValue?['type'];
        final isIOS = AdaptiveUI.isIOS;
        
        // Create app bar with mood indicator if selected
        List<Widget> actions = [
          if (hasMoodSelected)
            isIOS
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    moodManager.clearMood();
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
                  },
                  tooltip: 'Clear mood filter',
                ),
        ];
        
        Widget titleWidget = hasMoodSelected
          ? Row(
              children: [
                const Text('My Favorites'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getMoodColor(selectedMoodType).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    selectedMoodType!,
                    style: TextStyle(
                      fontSize: 12,
                      color: _getMoodColor(selectedMoodType),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            )
          : const Text('My Favorites');
        
        return isIOS
          ? CupertinoPageScaffold(
              navigationBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'My Favorites',
                titleWidget: titleWidget,
                actions: actions,
              ) as CupertinoNavigationBar,
              child: _buildBody(context, hasMoodSelected, selectedMoodType),
            )
          : Scaffold(
              appBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'My Favorites',
                titleWidget: titleWidget,
                actions: actions,
              ) as AppBar,
              body: _buildBody(context, hasMoodSelected, selectedMoodType),
            );
      },
    );
  }

  Widget _buildBody(BuildContext context, bool hasMoodSelected, String? selectedMoodType) {
    return ValueListenableBuilder(
      valueListenable: FavoritesService.listenable,
      builder: (context, _, child) {
        List favorites = FavoritesService.getAllFavorites();
        
        // Filter favorites by mood if one is selected
        if (hasMoodSelected && selectedMoodType != null) {
          // Simple filtering: if mood is music-related, show music/video items
          if (selectedMoodType == 'Happy' || selectedMoodType == 'Calm' || 
              selectedMoodType == 'Energetic' || selectedMoodType == 'Thoughtful') {
            favorites = favorites.where((fav) {
              final type = fav['type'];
              return type == 'music' || type == 'video';
            }).toList();
          }
        }
        
        if (favorites.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AdaptiveUI.favoriteIcon,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    hasMoodSelected
                      ? 'No favorites matching your mood'
                      : 'No favorites yet',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hasMoodSelected
                      ? 'Try adding some music or videos to favorites'
                      : 'Tap the heart icon on any item to add it here',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        
        return Column(
          children: [
            if (hasMoodSelected)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getMoodColor(selectedMoodType).withOpacity(0.1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AdaptiveUI.favoriteIcon, 
                      color: _getMoodColor(selectedMoodType), 
                      size: 20
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${favorites.length} items matching ${selectedMoodType!} mood',
                      style: TextStyle(
                        color: _getMoodColor(selectedMoodType),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final item = favorites[index];
                  final itemTitle = item['title'] ?? 'Unknown';
                  final itemSubtitle = item['subtitle'] ?? '';
                  final itemColor = item['color'] ?? Colors.purple;
                  final itemType = item['type'] ?? 'unknown';
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: itemColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getTypeIcon(itemType),
                          color: itemColor,
                        ),
                      ),
                      title: Text(
                        itemTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        itemSubtitle,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          await FavoritesService.removeFavorite(itemTitle);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Removed "$itemTitle" from favorites'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Opening $itemTitle'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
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
      case 'Thoughtful':
        return Colors.purple;
      case 'Excited':
        return Colors.red;
      case 'Tired':
        return Colors.blueGrey;
      case 'Sad':
        return Colors.indigo;
      default:
        return Colors.purple;
    }
  }
  
  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'music':
        return Icons.music_note;
      case 'video':
        return Icons.video_library;
      case 'event':
        return Icons.event;
      default:
        return Icons.favorite;
    }
  }
}