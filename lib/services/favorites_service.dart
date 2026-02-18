// lib/services/favorites_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FavoritesService {
  static const String _storageKey = 'moodmatch_favorites';
  static final ValueNotifier<List<Map<String, dynamic>>> _favoritesNotifier = 
      ValueNotifier<List<Map<String, dynamic>>>([]);
  
  static void _init() {
    if (_favoritesNotifier.value.isEmpty) {
      _favoritesNotifier.value = _loadFavorites();
    }
  }
  
  static List<Map<String, dynamic>> _loadFavorites() {
    // For web, we'll use a simple in-memory list
    // In a real app, you'd use localStorage or IndexedDB
    return [];
  }
  
  static Future<void> _saveFavorites(List<Map<String, dynamic>> favorites) async {
    _favoritesNotifier.value = List.from(favorites);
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
      
      if (favorites.any((fav) => fav['title'] == title)) {
        return;
      }
      
      favorites.add({
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'color': color.value,
        'createdAt': DateTime.now().toIso8601String(),
        'icon': _getIcon(type),
      });
      
      await _saveFavorites(favorites);
      
    } catch (e) {
      print('Error adding favorite: $e');
    }
  }
  
  static Future<void> removeFavorite(String title) async {
    _init();
    
    try {
      final favorites = List<Map<String, dynamic>>.from(_favoritesNotifier.value);
      favorites.removeWhere((fav) => fav['title'] == title);
      await _saveFavorites(favorites);
      
    } catch (e) {
      print('Error removing favorite: $e');
    }
  }
  
  static bool isFavorite(String title) {
    _init();
    return _favoritesNotifier.value.any((fav) => fav['title'] == title);
  }
  
  static List<Map<String, dynamic>> getAllFavorites() {
    _init();
    return _favoritesNotifier.value.map((fav) {
      return {
        'type': fav['type'],
        'title': fav['title'],
        'subtitle': fav['subtitle'],
        'color': Color(fav['color'] as int),
        'icon': fav['icon'],
        'createdAt': DateTime.parse(fav['createdAt'] as String),
      };
    }).toList();
  }
  
  static Future<void> clearAll() async {
    await _saveFavorites([]);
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
    } else {
      await addFavorite(
        type: type,
        title: title,
        subtitle: subtitle,
        color: color,
      );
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