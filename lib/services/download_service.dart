// lib/services/download_service.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DownloadService {
  // Opens Masstamilan website with mood-based search
  static Future<void> openMasstamilanWithMood(BuildContext context, String? selectedMood) async {
    try {
      // Use English mood terms for search
      String moodQuery = _getMoodSearchQuery(selectedMood);
      String url = 'https://www.masstamilan.dev/search?q=$moodQuery+songs';
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(
          Uri.parse(url),
          webOnlyWindowName: '_blank',
        );
        _showDownloadInstructions(context, moodQuery);
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      print('Error opening Masstamilan: $e');
      _showErrorDialog(context);
    }
  }

  // Get English search terms based on mood
  static String _getMoodSearchQuery(String? moodType) {
    if (moodType == null) return 'tamil';
    
    switch (moodType.toLowerCase()) {
      case 'happy':
        return 'happy';
      case 'sad':
        return 'sad';
      case 'calm':
        return 'calm';
      case 'energetic':
        return 'energetic';
      case 'thoughtful':
        return 'thoughtful';
      case 'excited':
        return 'excited';
      case 'tired':
        return 'relax';
      case 'angry':
        return 'angry';
      case 'neutral':
        return 'tamil';
      default:
        return moodType.toLowerCase();
    }
  }

  // Show download instructions
  static void _showDownloadInstructions(BuildContext context, String moodQuery) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📥 How to Download Songs'),
        content: SizedBox(
          height: 350,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Follow these steps to download Tamil songs:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                _buildStep('1️⃣', 'Search results for "$moodQuery" songs will open'),
                _buildStep('2️⃣', 'Browse through the song list'),
                _buildStep('3️⃣', 'Click on any song you like'),
                _buildStep('4️⃣', 'Find and click the "Download" button'),
                _buildStep('5️⃣', 'Save the MP3 file to your device'),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '💡 Tips for downloading:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        '• Look for high-quality versions (320kbps)',
                        style: TextStyle(fontSize: 12),
                      ),
                      const Text(
                        '• Check the file size before downloading',
                        style: TextStyle(fontSize: 12),
                      ),
                      const Text(
                        '• Use the search bar for specific artists',
                        style: TextStyle(fontSize: 12),
                      ),
                      Text(
                        '• Songs will save to your Downloads folder',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Start Downloading'),
          ),
        ],
      ),
    );
  }

  static Widget _buildStep(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  static void _showErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('❌ Connection Error'),
        content: const Text(
          'Could not open Masstamilan website.\n\nPlease check:'
          '\n• Your internet connection'
          '\n• If the website is accessible'
          '\n• Try again in a few moments',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}