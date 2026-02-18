// lib/models/song_model.dart
import 'package:flutter/material.dart';

class Song {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final Color? color;
  final String mood;
  bool isPlaying;
  final String filePath; // Add this field

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.color,
    required this.mood,
    required this.filePath, // Add this parameter
    this.isPlaying = false,
  });
}