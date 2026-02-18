// lib/services/simple_favorites_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SimpleFavoritesService {
  static final List<Map<String, dynamic>> _favorites = [];
  static final ValueNotifier<List<Map<String, dynamic>>> _notifier = 
      ValueNotifier<List<Map<String, dynamic>>>(_favorites);
  
  static Future<void> addFavorite({
    required String type,
    required String title,
    required String subtitle,
    required Color color,
  }) async {
    if (_favorites.any((fav) => fav['title'] == title)) {
      return;
    }
    
    _favorites.add({
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'color': color,
      'icon': _getIcon(type),
      'createdAt': DateTime.now(),
    });
    
    _notifier.value = List.from(_favorites);
  }
  
  static Future<void> removeFavorite(String title) async {
    _favorites.removeWhere((fav) => fav['title'] == title);
    _notifier.value = List.from(_favorites);
  }
  
  static bool isFavorite(String title) {
    return _favorites.any((fav) => fav['title'] == title);
  }
  
  static List<Map<String, dynamic>> getAllFavorites() {
    return List.from(_favorites);
  }
  
  static Future<void> clearAll() async {
    _favorites.clear();
    _notifier.value = [];
  }
  
  static int get count {
    return _favorites.length;
  }
  
  static ValueListenable<List<Map<String, dynamic>>> get listenable {
    return _notifier;
  }
  
  static Future<void> toggleFavorite({
    required String type,
    required String title,
    required String subtitle,
    required Color color,
  }) async {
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