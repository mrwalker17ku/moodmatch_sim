import 'dart:async';
import 'package:flutter/material.dart';
import 'screens/music_screen.dart';
import 'screens/videos_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/events_screen.dart';
import 'utils/sri_lanka_time.dart';  // Import the Sri Lankan time helper

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    print('=== FLUTTER ERROR ===');
    print('Error: ${details.exceptionAsString()}');
  };

  print('=== MOODMATCH APP STARTING ===');
  runApp(const MoodMatchApp());
}

class MoodMatchApp extends StatelessWidget {
  const MoodMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoodMatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/music': (context) => const MusicScreen(),
        '/videos': (context) => const VideosScreen(),
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool showMoodCards = false;
  String? selectedMood;
  bool _showBottomNav = false;
  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;

  final List<Widget> _screens = [
    Container(),
    const MusicScreen(),
    const VideosScreen(),
    const EventsScreen(),
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _updateTime();
    // Update time every minute
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateTime();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = SriLankaTime.amPmTime;
        _currentDate = SriLankaTime.formattedDate;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _updateSelectedMood(String mood) {
    setState(() {
      selectedMood = mood;
      _showBottomNav = true;
    });
  }

  void _showMoodSelection() {
    setState(() {
      showMoodCards = true;
      _showBottomNav = true;
    });
  }

  void _goBackToStart() {
    setState(() {
      showMoodCards = false;
      selectedMood = null;
      _showBottomNav = false;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedIndex == 0 
          ? _buildHomeContent()
          : _screens[_selectedIndex],
      bottomNavigationBar: _showBottomNav ? _buildBottomNavBar() : null,
    );
  }

  Widget _buildHomeContent() {
    return HomeContentScreen(
      selectedMood: selectedMood,
      showMoodCards: showMoodCards,
      onMoodSelected: _updateSelectedMood,
      onGetStarted: _showMoodSelection,
      onBackToStart: _goBackToStart,
      currentTime: _currentTime,
      currentDate: _currentDate,
    );
  }

  BottomNavigationBar _buildBottomNavBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.purple,
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.music_note),
          label: 'Music',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.video_library),
          label: 'Videos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.event),
          label: 'Events',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}

/// REDESIGNED Home Content Screen
class HomeContentScreen extends StatelessWidget {
  final String? selectedMood;
  final bool showMoodCards;
  final Function(String)? onMoodSelected;
  final VoidCallback? onGetStarted;
  final VoidCallback? onBackToStart;
  final String currentTime;
  final String currentDate;
  
  const HomeContentScreen({
    Key? key,
    this.selectedMood,
    this.showMoodCards = false,
    this.onMoodSelected,
    this.onGetStarted,
    this.onBackToStart,
    required this.currentTime,
    required this.currentDate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F0F23),
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // App Header
            _buildAppHeader(),
            
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      
                      // Show selected mood OR Get Started content OR mood cards
                      if (selectedMood != null && selectedMood!.isNotEmpty)
                        _buildSelectedMoodContent(context)
                      else if (!showMoodCards)
                        _buildGetStartedContent()
                      else
                        _buildMoodSelection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFFFA36C)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.sentiment_satisfied_alt,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MoodMatch',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Entertainment & Lifestyle',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8A8DA1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          
          // Time Display with Sri Lankan Time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Color(0xFFFFA36C),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentTime,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Sri Lanka Time',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFFFFA36C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Text(
                      currentDate,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'GMT+5:30',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGetStartedContent() {
    return Column(
      children: [
        const SizedBox(height: 40),
        // Hero Image/Icon
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFFA36C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6B6B).withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.sentiment_satisfied_alt,
            color: Colors.white,
            size: 100,
          ),
        ),
        const SizedBox(height: 40),
        
        const Text(
          'How are you\nfeeling today?',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 20),
        
        Text(
          'Select your current mood to get personalized entertainment recommendations',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 50),
        
        // Get Started Button
        ElevatedButton(
          onPressed: onGetStarted,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFFFF6B6B),
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
          child: const Text(
            'GET STARTED',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Mood Examples
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ['😊 Happy', '😢 Sad', '🎉 Excited', '😴 Tired', '🤔 Thoughtful']
              .map((mood) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Text(
                      mood,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildMoodSelection() {
    final List<Map<String, dynamic>> moods = [
      {'emoji': '😊', 'title': 'Happy', 'color': 0xFFFF6B6B},
      {'emoji': '😢', 'title': 'Sad', 'color': 0xFF2196F3},
      {'emoji': '😠', 'title': 'Angry', 'color': 0xFFFFC107},
      {'emoji': '😴', 'title': 'Tired', 'color': 0xFF4CAF50},
      {'emoji': '🤔', 'title': 'Thoughtful', 'color': 0xFF9C27B0},
      {'emoji': '🎉', 'title': 'Excited', 'color': 0xFFFF9800},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your current mood',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Choose how you feel to get personalized recommendations',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 40),
        
        // Mood Cards Grid
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 1.2,
          children: moods.map((mood) {
            return GestureDetector(
              onTap: () => onMoodSelected?.call('${mood['emoji']} ${mood['title']}'),
              child: Container(
                decoration: BoxDecoration(
                  color: Color(mood['color'] as int).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Color(mood['color'] as int).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      mood['emoji'] as String,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      mood['title'] as String,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        
        const SizedBox(height: 40),
        
        // Back Button
        Center(
          child: ElevatedButton(
            onPressed: onBackToStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withOpacity(0.3)),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text('Back to Start'),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedMoodContent(BuildContext context) {
    final moodEmoji = selectedMood!.split(' ')[0];
    final moodTitle = selectedMood!.split(' ')[1];
    
    return Column(
      children: [
        // Selected Mood Display
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Mood Selected!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                moodEmoji,
                style: const TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 5),
              Text(
                moodTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                _getMoodDescription(selectedMood!),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Recommendation Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFFA36C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Your Recommendations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                _getRecommendation(selectedMood!),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Quick Actions Title
        const Row(
          children: [
            Icon(
              Icons.flash_on,
              color: Color(0xFFFFA36C),
            ),
            SizedBox(width: 10),
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Action Buttons
        Wrap(
          spacing: 15,
          runSpacing: 15,
          children: [
            _buildActionButton(
              icon: Icons.music_note,
              label: 'Music',
              color: const Color(0xFFFF6B6B),
              onTap: () {
                final parentState = context.findAncestorStateOfType<_HomeScreenState>();
                parentState?._onItemTapped(1);
              },
            ),
            _buildActionButton(
              icon: Icons.video_library,
              label: 'Videos',
              color: const Color(0xFF2196F3),
              onTap: () {
                final parentState = context.findAncestorStateOfType<_HomeScreenState>();
                parentState?._onItemTapped(2);
              },
            ),
            _buildActionButton(
              icon: Icons.event,
              label: 'Events',
              color: const Color(0xFF4CAF50),
              onTap: () {
                final parentState = context.findAncestorStateOfType<_HomeScreenState>();
                parentState?._onItemTapped(3);
              },
            ),
            _buildActionButton(
              icon: Icons.favorite,
              label: 'Favorites',
              color: const Color(0xFF9C27B0),
              onTap: () {
                final parentState = context.findAncestorStateOfType<_HomeScreenState>();
                parentState?._onItemTapped(4);
              },
            ),
          ],
        ),
        
        const SizedBox(height: 40),
        
        // Start Over Button
        ElevatedButton(
          onPressed: onBackToStart,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withOpacity(0.3)),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh, size: 20),
              SizedBox(width: 10),
              Text(
                'Start Over',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMoodDescription(String mood) {
    switch (mood) {
      case '😊 Happy':
        return 'Feeling joyful and positive! Perfect for fun content.';
      case '😢 Sad':
        return 'Feeling down? Let us lift your spirits.';
      case '😠 Angry':
        return 'Need to release some tension? We have suggestions.';
      case '😴 Tired':
        return 'Time to relax and unwind with calming content.';
      case '🤔 Thoughtful':
        return 'In a reflective mood? Explore meaningful content.';
      case '🎉 Excited':
        return 'Full of energy! Let\'s keep the excitement going!';
      default:
        return 'Your current emotional state';
    }
  }

  String _getRecommendation(String mood) {
    switch (mood) {
      case '😊 Happy':
        return 'Perfect! Check out upbeat music playlists, comedy shows, and fun events happening nearby.';
      case '😢 Sad':
        return 'We recommend calming instrumental music, inspirational short films, and relaxing meditation sessions.';
      case '😠 Angry':
        return 'Try high-energy workout music, intense action movies, or stress-relief breathing exercises.';
      case '😴 Tired':
        return 'How about some ambient sounds, ASMR videos, or calming nature documentaries?';
      case '🤔 Thoughtful':
        return 'Explore insightful podcasts, documentary series, and philosophical content.';
      case '🎉 Excited':
        return 'Awesome! Check out dance music, thrilling movie trailers, and exciting local events!';
      default:
        return 'Explore content perfectly tailored to your current mood and preferences.';
    }
  }
}