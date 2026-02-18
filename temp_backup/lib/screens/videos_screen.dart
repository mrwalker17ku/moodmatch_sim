import 'package:flutter/material.dart';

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
    },
    {
      'id': '2',
      'title': 'Funny Compilation 2024',
      'channel': 'Laugh Factory',
      'duration': '15:45',
      'views': '5.7M',
      'mood': 'Happy',
      'thumbnail': '😂',
    },
    {
      'id': '3',
      'title': 'Workout Motivation',
      'channel': 'Fit Life',
      'duration': '8:20',
      'views': '2.3M',
      'mood': 'Energetic',
      'thumbnail': '💪',
    },
    {
      'id': '4',
      'title': 'Nature Sounds',
      'channel': 'Peaceful Earth',
      'duration': '30:00',
      'views': '890K',
      'mood': 'Calm',
      'thumbnail': '🌿',
    },
    {
      'id': '5',
      'title': 'Stand-up Comedy',
      'channel': 'Comedy Central',
      'duration': '22:15',
      'views': '3.4M',
      'mood': 'Happy',
      'thumbnail': '🎤',
    },
    {
      'id': '6',
      'title': 'Study Focus Music',
      'channel': 'Brain Boost',
      'duration': '1:00:00',
      'views': '1.8M',
      'mood': 'Thoughtful',
      'thumbnail': '📚',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Library'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search videos...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          
          // Categories
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategory('All', true),
                _buildCategory('Happy'),
                _buildCategory('Calm'),
                _buildCategory('Energetic'),
                _buildCategory('Thoughtful'),
                _buildCategory('Funny'),
              ],
            ),
          ),
          
          // Video Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: _videos.length,
              itemBuilder: (context, index) {
                final video = _videos[index];
                return Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Thumbnail
                      Container(
                        height: 100,
                        color: Colors.purple.withOpacity(0.2),
                        child: Center(
                          child: Text(
                            video['thumbnail'],
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ),
                      
                      // Video Info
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
                                  '${video['views']} views',  // FIXED: Added view count
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '• ${video['duration']}',  // FIXED: Added duration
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(String text, [bool isActive = false]) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? Colors.purple : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}