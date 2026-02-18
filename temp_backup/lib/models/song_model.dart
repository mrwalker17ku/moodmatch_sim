import 'package:flutter/material.dart';

class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String duration;
  final String filePath;
  final Color? color;
  final String? mood;
  bool isPlaying;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    required this.duration,
    required this.filePath,
    this.color,
    this.mood,
    this.isPlaying = false,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: map['title'] ?? 'Unknown Title',
      artist: map['artist'] ?? 'Unknown Artist',
      album: map['album'],
      duration: map['duration'] ?? '0:00',
      filePath: map['filePath'] ?? '',
      color: map['color'] ?? Colors.grey,
      mood: map['mood'],
      isPlaying: map['isPlaying'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'duration': duration,
      'filePath': filePath,
      'mood': mood,
      'isPlaying': isPlaying,
    };
  }
}