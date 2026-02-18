import 'dart:convert';
import 'dart:html' if (dart.library.io) 'dart:io' as io;
import 'dart:html' if (dart.library.html) 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WebFavoritesService {
  static const String _storageKey = 'moodmatch_favorites_v2';
  static final ValueNotifier<List<Map<String, dynamic>>> _favoritesNotifier = 
      ValueNotifier<List<Map<String, dynamic>>>([]);
  
  static void _init() {
    if (_favoritesNotifier.value.isEmpty) {
      _favoritesNotifier.value = _loadFavoritesFromStorage();
    }
  }
  
  static List<Map<String, dynamic>> _loadFavoritesFromStorage() {
    try {
      if (!kIsWeb) return [];
      
      final storage = html.window.localStorage;
      final favoritesJson = storage[_storageKey];
      
      if (favoritesJson == null || favoritesJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> parsed = json.decode(favoritesJson);
      return parsed.cast<Map<String, dynamic>>().toList();
    } catch (e) {
      print('❌ Error loading favorites from storage: $e');
      return [];
    }
  }
  
  static Future<void> _saveFavoritesToStorage(List<Map<String, dynamic>> favorites) async {
    try {
      if (!kIsWeb) return;
      
      final storage = html.window.localStorage;
      storage[_storageKey] = json.encode(favorites);
      _favoritesNotifier.value = List.from(favorites);
      
      print('✅ Web: Saved ${favorites.length} favorites to localStorage');
    } catch (e) {
      print('❌ Error saving to localStorage: $e');
    }
  }
  
  static Future<void> addFavorite({
    required String type,
    required String title,
    required String subtitle,
    required Color color,
  }) async {
    _init();
    
    try {
      final favorites = List<Map<String, dynamic>>.from(_favoritesNotifier.value);
      
      // Check if already exists
      if (favorites.any((fav) => fav['title'] == title)) {
        print('⚠️ Item already in favorites: $title');
        return;
      }
      
      final newFavorite = {
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'color': color.value,
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      favorites.add(newFavorite);
      await _saveFavoritesToStorage(favorites);
      
      print('✅ Web: Added favorite: $title');
    } catch (e) {
      print('❌ Web favorite error: $e');
    }
  }
  
  static Future<void> removeFavorite(String title) async {
    _init();
    
    try {
      final favorites = List<Map<String, dynamic>>.from(_favoritesNotifier.value);
      favorites.removeWhere((fav) => fav['title'] == title);
      await _saveFavoritesToStorage(favorites);
      
      print('✅ Web: Removed favorite: $title');
    } catch (e) {
      print('❌ Web remove error: $e');
    }
  }
  
  static bool isFavorite(String title) {
    _init();
    
    try {
      return _favoritesNotifier.value.any((fav) => fav['title'] == title);
    } catch (e) {
      print('❌ Web check error: $e');
      return false;
    }
  }
  
  static List<Map<String, dynamic>> getAllFavorites() {
    _init();
    
    try {
      return _favoritesNotifier.value.map((fav) {
        return {
          'type': fav['type'],
          'title': fav['title'],
          'subtitle': fav['subtitle'],
          'color': Color(fav['color'] as int),
          'icon': _getIcon(fav['type'] as String),
          'createdAt': DateTime.parse(fav['createdAt'] as String),
        };
      }).toList();
    } catch (e) {
      print('❌ Web get all error: $e');
      return [];
    }
  }
  
  static Future<void> clearAll() async {
    try {
      await _saveFavoritesToStorage([]);
      print('✅ Web: Cleared all favorites');
    } catch (e) {
      print('❌ Web clear error: $e');
    }
  }
  
  static int get count {
    _init();
    return _favoritesNotifier.value.length;
  }
  
  static ValueListenable<List<Map<String, dynamic>>> get listenable {
    _init();
    return _favoritesNotifier;
  }
  
  static Future<void> toggleFavorite({
    required String type,
    required String title,
    required String subtitle,
    required Color color,
  }) async {
    _init();
    
    if (isFavorite(title)) {
      await removeFavorite(title);
      print('📝 Web: Removed $title from favorites');
    } else {
      await addFavorite(
        type: type,
        title: title,
        subtitle: subtitle,
        color: color,
      );
      print('📝 Web: Added $title to favorites');
    }
  }
  
  static IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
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