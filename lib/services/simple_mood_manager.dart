// lib/services/simple_mood_manager.dart
import 'package:flutter/foundation.dart';

class SimpleMoodManager extends ValueNotifier<Map<String, dynamic>?> {
  SimpleMoodManager() : super(null);

  String? get selectedMood => value?['mood'];
  String? get selectedMoodType => value?['type'];
  
  void setMood(String mood) {
    final parts = mood.split(' ');
    String moodType = parts.length >= 2 ? parts[1] : mood;
    
    value = {
      'mood': mood,
      'type': moodType,
    };
    
    if (kDebugMode) {
      print('🎭 Mood set to: $moodType');
    }
  }
  
  void clearMood() {
    value = null;
    if (kDebugMode) {
      print('🎭 Mood cleared');
    }
  }
  
  bool get hasMoodSelected => value != null;
}

// Create a global instance
final simpleMoodManager = SimpleMoodManager();