// lib/main.dart - FIXED VERSION (Fixed overflow issue)
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:page_transition/page_transition.dart';

// Import screens
import 'screens/music_screen.dart';
import 'screens/videos_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/events_screen.dart';
import 'utils/sri_lanka_time.dart';
import 'services/mood_manager.dart';
import 'utils/adaptive_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('?? MOODMATCH APP STARTING');

  try {
    // Initialize Hive with timeout
    // FavoritesService initialized on demand
    print('? App initialized with Hive');
  } catch (e) {
    print('?? Hive initialization failed: $e');
    print('?? Using fallback storage');
  }

  // Set up error handling
  FlutterError.onError = (details) {
    print('? FLUTTER ERROR: ${details.exceptionAsString()}');
    print('?? Stack: ${details.stack}');
  };

  // Run app
  runApp(const MoodMatchApp());
}

class MoodMatchApp extends StatelessWidget {
  const MoodMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isIOS = AdaptiveUI.isIOS;

    if (isIOS) {
      return CupertinoApp(
        title: 'MoodMatch',
        debugShowCheckedModeBanner: false,
        theme: const CupertinoThemeData(
          brightness: Brightness.light,
          primaryColor: Color(0xFF6C63FF),
          barBackgroundColor: CupertinoColors.systemBackground,
          scaffoldBackgroundColor: CupertinoColors.systemBackground,
          textTheme: CupertinoTextThemeData(
            primaryColor: Color(0xFF6C63FF),
          ),
        ),
        home: const HomeScreen(),
        routes: {
          '/music': (context) => const MusicScreen(),
          '/videos': (context) => const VideosScreen(),
          '/events': (context) => const EventsScreen(),
          '/favorites': (context) => const FavoritesScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
      );
    } else {
      return MaterialApp(
        title: 'MoodMatch',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            titleTextStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            hintStyle: TextStyle(color: Colors.grey[500]),
            labelStyle: const TextStyle(color: Colors.black87),
          ),
        ),
        home: const HomeScreen(),
        routes: {
          '/music': (context) => const MusicScreen(),
          '/videos': (context) => const VideosScreen(),
          '/events': (context) => const EventsScreen(),
          '/favorites': (context) => const FavoritesScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
      );
    }
  }
}

// Premium MoodCard with Hover Effect Simulation
class PremiumMoodCard extends StatefulWidget {
  final String mood;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  const PremiumMoodCard({
    super.key,
    required this.mood,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  @override
  State<PremiumMoodCard> createState() => _PremiumMoodCardState();
}

class _PremiumMoodCardState extends State<PremiumMoodCard> {
  bool _isHovered = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 400;
    
    final baseWidth = isLargeScreen ? 180.0 : 165.0;
    final baseHeight = isLargeScreen ? 180.0 : 165.0;
    final hoverWidth = isLargeScreen ? 190.0 : 175.0;
    final hoverHeight = isLargeScreen ? 190.0 : 175.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isTapped = true),
      onTapUp: (_) => setState(() => _isTapped = false),
      onTapCancel: () => setState(() => _isTapped = false),
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() {
          _isHovered = false;
          _isTapped = false;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _isHovered ? hoverWidth : baseWidth,
          height: _isHovered ? hoverHeight : baseHeight,
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.color,
                Color.lerp(widget.color, Colors.black, 0.1)!,
              ],
            ),
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isHovered ? 0.6 : 0.4),
                blurRadius: _isHovered ? 30.0 : 20.0,
                spreadRadius: _isHovered ? 4.0 : 2.0,
                offset: Offset(0, _isHovered ? 18.0 : 12.0),
              ),
              if (_isTapped)
                BoxShadow(
                  color: widget.color.withOpacity(0.8),
                  blurRadius: 35.0,
                  spreadRadius: 6.0,
                  offset: const Offset(0, 8.0),
                ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(_isHovered ? 0.4 : 0.3),
              width: _isHovered ? 4.0 : 3.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isHovered ? 100.0 : 90.0,
                height: _isHovered ? 100.0 : 90.0,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(_isHovered ? 0.4 : 0.3),
                  borderRadius: BorderRadius.circular(_isHovered ? 50.0 : 45.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(_isHovered ? 0.3 : 0.2),
                      blurRadius: _isHovered ? 20.0 : 15.0,
                      spreadRadius: _isHovered ? 4.0 : 3.0,
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: _isHovered ? 1.4 : 1.0,
                    child: Text(
                      widget.emoji,
                      style: TextStyle(
                        fontSize: _isHovered ? 56.0 : 48.0,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  fontSize: _isHovered ? 28.0 : 24.0,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(_isHovered ? 0.5 : 0.4),
                      blurRadius: _isHovered ? 8.0 : 6.0,
                      offset: const Offset(2, 2),
                    ),
                  ],
                  letterSpacing: 0.5,
                ),
                child: Text(
                  widget.mood.toUpperCase(),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool showMoodCards = false;
  String? selectedMood;
  bool _showBottomNav = false;
  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final List<Widget> _screens = [
    Container(), // Placeholder for Home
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
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateTime();
    });

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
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
      _showBottomNav = true;
    });
  }

  void _updateSelectedMood(String mood) {
    setState(() {
      selectedMood = mood;
      _showBottomNav = true;
    });

    // Update the global MoodManager
    moodManager.setMood(mood);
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
      _showBottomNav = true;
      _selectedIndex = 0;
    });

    // Clear the global MoodManager
    moodManager.clearMood();
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = AdaptiveUI.isIOS;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _selectedIndex == 0
                  ? FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: _buildHomeContent(),
                      ),
                    )
                  : _screens[_selectedIndex],
            ),
            if (_showBottomNav) _buildBottomNavBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: HomeContentScreen(
        selectedMood: selectedMood,
        showMoodCards: showMoodCards,
        onMoodSelected: _updateSelectedMood,
        onGetStarted: _showMoodSelection,
        onBackToStart: _goBackToStart,
        currentTime: _currentTime,
        currentDate: _currentDate,
      ),
    );
  }

  Widget _buildBottomNavBar() {
    final isIOS = AdaptiveUI.isIOS;

    if (isIOS) {
      return Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemBackground,
          border: const Border(
            top: BorderSide(
              color: CupertinoColors.systemGrey4,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: CupertinoTabBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            backgroundColor: CupertinoColors.systemBackground,
            activeColor: const Color(0xFF6C63FF),
            inactiveColor: CupertinoColors.systemGrey,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.house),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.music_note),
                label: 'Music',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.play_rectangle),
                label: 'Videos',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.calendar),
                label: 'Events',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.heart),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            selectedItemColor: const Color(0xFF6C63FF),
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            showUnselectedLabels: true,
            elevation: 0,
            backgroundColor: Colors.white,
            onTap: _onItemTapped,
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 0
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 0 ? Icons.home_filled : Icons.home_outlined,
                    size: 24,
                  ),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 1
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 1
                        ? Icons.music_note
                        : Icons.music_note_outlined,
                    size: 24,
                  ),
                ),
                label: 'Music',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 2
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 2
                        ? Icons.video_library
                        : Icons.video_library_outlined,
                    size: 24,
                  ),
                ),
                label: 'Videos',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 3
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 3 ? Icons.event : Icons.event_outlined,
                    size: 24,
                  ),
                ),
                label: 'Events',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 4
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 4
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 24,
                  ),
                ),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _selectedIndex == 5
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _selectedIndex == 5
                        ? Icons.person
                        : Icons.person_outline,
                    size: 24,
                  ),
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    }
  }
}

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
    final isIOS = AdaptiveUI.isIOS;
    final size = MediaQuery.of(context).size;
    final isLargeScreen = size.width > 400;

    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.white,
            const Color(0xFF6C63FF).withOpacity(0.05),
          ],
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Header - FIXED OVERFLOW
            _buildAppHeader(context),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Content
                  if (selectedMood != null && selectedMood!.isNotEmpty)
                    _buildSelectedMoodContent(context)
                  else if (!showMoodCards)
                    _buildGetStartedContent(context)
                  else
                    _buildMoodSelection(context),

                  const SizedBox(height: 40),

                  // Featured Content
                  if (selectedMood == null && !showMoodCards)
                    _buildFeaturedContent(context),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16), // Reduced from 20 to 16
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.3),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.psychology,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MoodMatch',
                                style: TextStyle(
                                  fontSize: 24, // Reduced from 28
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'Emotional Wellness',
                                style: TextStyle(
                                  fontSize: 12, // Reduced from 13
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 10),
              
              // Time Container - Made more compact
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.4, // Limit width
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // Reduced
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16), // Reduced from 20
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                      blurRadius: 10, // Reduced
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currentTime,
                      style: const TextStyle(
                        fontSize: 14, // Reduced from 18
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'GMT+5:30',
                      style: TextStyle(
                        fontSize: 10, // Reduced from 11
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currentDate,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGetStartedContent(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),

        // Hero Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24), // Reduced from 30
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24), // Reduced from 28
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.3),
                blurRadius: 25, // Reduced
                spreadRadius: 3, // Reduced
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 100, // Reduced from 120
                height: 100, // Reduced from 120
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Icon(
                  Icons.emoji_emotions_outlined,
                  color: Colors.white,
                  size: 50, // Reduced from 60
                ),
              ),
              const SizedBox(height: 20), // Reduced from 25

              const Text(
                'How are you feeling today?',
                style: TextStyle(
                  fontSize: 26, // Reduced from 32
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12), // Reduced from 15

              const Text(
                'Select your mood and get personalized recommendations.',
                style: TextStyle(
                  fontSize: 14, // Reduced from 16
                  color: Colors.white70,
                  height: 1.4, // Reduced from 1.5
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 25), // Reduced from 30

              ElevatedButton(
                onPressed: onGetStarted,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6C63FF),
                  elevation: 6, // Reduced
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32, // Reduced
                    vertical: 16, // Reduced
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14), // Reduced
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16, // Reduced
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Get Started'),
                    SizedBox(width: 8), // Reduced
                    Icon(Icons.arrow_forward, size: 18), // Reduced
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25), // Reduced from 30

        // Quick Mood Preview
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Popular Moods',
            style: TextStyle(
              fontSize: 18, // Reduced
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),

        const SizedBox(height: 12), // Reduced

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            spacing: 8, // Reduced
            runSpacing: 8, // Reduced
            children: ['😊 Happy', '😌 Calm', '🎉 Excited', '🤔 Thoughtful', '😴 Tired']
                .map((mood) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, // Reduced
                        vertical: 10, // Reduced
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14), // Reduced
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8, // Reduced
                            offset: const Offset(0, 3), // Reduced
                          ),
                        ],
                      ),
                      child: Text(
                        mood,
                        style: const TextStyle(
                          fontSize: 13, // Reduced
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMoodSelection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 400;

    final List<Map<String, dynamic>> moods = [
      {
        'emoji': '😊',
        'title': 'Happy',
        'color': const Color(0xFFFFD166),
      },
      {
        'emoji': '😢',
        'title': 'Sad',
        'color': const Color(0xFF6A93FF),
      },
      {
        'emoji': '😠',
        'title': 'Angry',
        'color': const Color(0xFFFF6B6B),
      },
      {
        'emoji': '😴',
        'title': 'Tired',
        'color': const Color(0xFF4ECDC4),
      },
      {
        'emoji': '🤔',
        'title': 'Thoughtful',
        'color': const Color(0xFF9D4EDD),
      },
      {
        'emoji': '🎉',
        'title': 'Excited',
        'color': const Color(0xFFFF6B6B),
      },
      {
        'emoji': '😌',
        'title': 'Calm',
        'color': const Color(0xFF4ECDC4),
      },
      {
        'emoji': '😐',
        'title': 'Neutral',
        'color': const Color(0xFF95A5A6),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Select your current mood',
            style: TextStyle(
              fontSize: 24, // Reduced
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Choose how you feel right now',
            style: TextStyle(
              fontSize: 14, // Reduced
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 25), // Reduced

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isLargeScreen ? 2 : 2,
            crossAxisSpacing: 12, // Reduced
            mainAxisSpacing: 12, // Reduced
            childAspectRatio: isLargeScreen ? 0.85 : 0.9,
          ),
          itemCount: moods.length,
          itemBuilder: (context, index) {
            final mood = moods[index];
            return PremiumMoodCard(
              mood: mood['title'] as String,
              emoji: mood['emoji'] as String,
              color: mood['color'] as Color,
              onTap: () => onMoodSelected?.call('${mood['emoji']} ${mood['title']}'),
            );
          },
        ),

        const SizedBox(height: 30),

        Center(
          child: OutlinedButton(
            onPressed: onBackToStart,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF6C63FF)),
              padding: const EdgeInsets.symmetric(
                horizontal: 32, // Reduced
                vertical: 14, // Reduced
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14), // Reduced
              ),
              textStyle: const TextStyle(
                fontSize: 14, // Reduced
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back, size: 18), // Reduced
                SizedBox(width: 6), // Reduced
                Text('Back to Start'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedMoodContent(BuildContext context) {
    final moodEmoji = selectedMood!.split(' ')[0];
    final moodTitle = selectedMood!.split(' ')[1];
    final moodColor = _getMoodColor(moodTitle);
    final moodGradient = _getMoodGradient(moodTitle);

    return Column(
      children: [
        // Mood Confirmation Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24), // Reduced
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: moodGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24), // Reduced
            boxShadow: [
              BoxShadow(
                color: moodGradient[0].withOpacity(0.3),
                blurRadius: 25, // Reduced
                offset: const Offset(0, 12), // Reduced
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 90, // Reduced
                height: 90, // Reduced
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(45), // Reduced
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 45, // Reduced
                ),
              ),
              const SizedBox(height: 16), // Reduced
              const Text(
                'Mood Selected!',
                style: TextStyle(
                  fontSize: 22, // Reduced
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12), // Reduced
              Text(
                moodEmoji,
                style: const TextStyle(fontSize: 56), // Reduced
              ),
              const SizedBox(height: 8), // Reduced
              Text(
                moodTitle,
                style: const TextStyle(
                  fontSize: 28, // Reduced
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12), // Reduced
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  _getMoodDescription(selectedMood!),
                  style: const TextStyle(
                    fontSize: 14, // Reduced
                    color: Colors.white70,
                    height: 1.4, // Reduced
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25), // Reduced

        // Recommendations
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20), // Reduced
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20), // Reduced
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20, // Reduced
                offset: const Offset(0, 8), // Reduced
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8), // Reduced
                    decoration: BoxDecoration(
                      color: moodColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10), // Reduced
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: moodColor,
                    ),
                  ),
                  const SizedBox(width: 12), // Reduced
                  const Text(
                    'Your Recommendations',
                    style: TextStyle(
                      fontSize: 18, // Reduced
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16), // Reduced
              Text(
                _getRecommendation(selectedMood!),
                style: const TextStyle(
                  fontSize: 14, // Reduced
                  color: Colors.black87,
                  height: 1.5, // Reduced
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25), // Reduced

        // Quick Actions
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20, // Reduced
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 12), // Reduced
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            spacing: 12, // Reduced
            runSpacing: 12, // Reduced
            children: [
              _buildActionButton(
                icon: Icons.music_note,
                label: 'Music',
                gradient: const [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const MusicScreen(),
                    ),
                  );
                },
              ),
              _buildActionButton(
                icon: Icons.video_library,
                label: 'Videos',
                gradient: const [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const VideosScreen(),
                    ),
                  );
                },
              ),
              _buildActionButton(
                icon: Icons.event,
                label: 'Events',
                gradient: const [Color(0xFF4ECDC4), Color(0xFF44A08D)],
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const EventsScreen(),
                    ),
                  );
                },
              ),
              _buildActionButton(
                icon: Icons.favorite,
                label: 'Favorites',
                gradient: const [Color(0xFFFFD166), Color(0xFFFFB347)],
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const FavoritesScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 25), // Reduced

        // Reset Button
        Center(
          child: ElevatedButton(
            onPressed: onBackToStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: moodColor,
              elevation: 3, // Reduced
              padding: const EdgeInsets.symmetric(
                horizontal: 32, // Reduced
                vertical: 14, // Reduced
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14), // Reduced
                side: BorderSide(color: moodColor, width: 2),
              ),
              textStyle: const TextStyle(
                fontSize: 14, // Reduced
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, size: 18), // Reduced
                SizedBox(width: 8), // Reduced
                Text('Choose Different Mood'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Featured Today',
            style: TextStyle(
              fontSize: 20, // Reduced
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 12), // Reduced

        SizedBox(
          height: 180, // Reduced
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _buildFeaturedItem(
                title: 'Morning Meditation',
                subtitle: 'Start your day with peace',
                icon: Icons.self_improvement,
                color: const Color(0xFF4ECDC4),
              ),
              _buildFeaturedItem(
                title: 'Upbeat Playlist',
                subtitle: 'Energy booster tracks',
                icon: Icons.music_note,
                color: const Color(0xFFFFD166),
              ),
              _buildFeaturedItem(
                title: 'Comedy Specials',
                subtitle: 'Laugh out loud collection',
                icon: Icons.emoji_emotions,
                color: const Color(0xFFFF6B6B),
              ),
              _buildFeaturedItem(
                title: 'Documentaries',
                subtitle: 'Expand your knowledge',
                icon: Icons.school,
                color: const Color(0xFF6C63FF),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 140, // Reduced
      margin: const EdgeInsets.only(right: 12), // Reduced
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18), // Reduced
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12, // Reduced
            offset: const Offset(0, 6), // Reduced
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18), // Reduced
        child: InkWell(
          borderRadius: BorderRadius.circular(18), // Reduced
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16), // Reduced
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 45, // Reduced
                  height: 45, // Reduced
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10), // Reduced
                  ),
                  child: Icon(icon, color: Colors.white, size: 24), // Reduced
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14, // Reduced
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4), // Reduced
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12, // Reduced
                        color: Colors.white.withOpacity(0.8),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90, // Reduced
        padding: const EdgeInsets.all(16), // Reduced
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18), // Reduced
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 12, // Reduced
              offset: const Offset(0, 6), // Reduced
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 28, // Reduced
            ),
            const SizedBox(height: 8), // Reduced
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12, // Reduced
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
        return 'Feeling joyful and positive! Perfect time for uplifting content and cheerful experiences.';
      case '😢 Sad':
        return 'We understand. Let us provide comforting content to help lift your spirits.';
      case '😠 Angry':
        return 'Need to release tension? We have calming and soothing recommendations for you.';
      case '😴 Tired':
        return 'Time to relax and unwind. Enjoy peaceful and restorative content.';
      case '🤔 Thoughtful':
        return 'Perfect for introspection and learning. Explore meaningful content that inspires.';
      case '🎉 Excited':
        return 'Full of energy! Let\'s keep the good vibes going with exciting experiences.';
      case '😌 Calm':
        return 'Peaceful and serene. Enjoy content that maintains your tranquil state.';
      case '😐 Neutral':
        return 'Balanced and centered. Explore diverse content that matches your current state.';
      default:
        return 'Your current emotional state guides our personalized recommendations.';
    }
  }

  String _getRecommendation(String mood) {
    switch (mood) {
      case '😊 Happy':
        return 'Perfect! Check out upbeat music playlists, comedy shows, dance tutorials, and fun local events happening near you.';
      case '😢 Sad':
        return 'We recommend calming instrumental music, inspirational short films, comforting podcasts, and relaxing meditation sessions.';
      case '😠 Angry':
        return 'Try high-energy workout music, intense action movies, or stress-relief breathing exercises and guided meditations.';
      case '😴 Tired':
        return 'How about some ambient sounds, ASMR videos, calming nature documentaries, or gentle yoga sessions?';
      case '🤔 Thoughtful':
        return 'Explore insightful podcasts, documentary series, philosophical content, and art exhibitions.';
      case '🎉 Excited':
        return 'Awesome! Check out dance music, thrilling movie trailers, adventure sports videos, and exciting local events!';
      case '😌 Calm':
        return 'Enjoy peaceful ambient music, nature sounds, meditation guides, and relaxing art content.';
      case '😐 Neutral':
        return 'Explore a variety of content including podcasts, music playlists, short films, and educational videos.';
      default:
        return 'We\'ve curated content perfectly tailored to your current mood and preferences.';
    }
  }

  Color _getMoodColor(String moodTitle) {
    switch (moodTitle) {
      case 'Happy':
        return const Color(0xFFFFD166);
      case 'Sad':
        return const Color(0xFF6A93FF);
      case 'Angry':
        return const Color(0xFFFF6B6B);
      case 'Tired':
        return const Color(0xFF4ECDC4);
      case 'Thoughtful':
        return const Color(0xFF9D4EDD);
      case 'Excited':
        return const Color(0xFFFF6B6B);
      case 'Calm':
        return const Color(0xFF4ECDC4);
      case 'Neutral':
        return const Color(0xFF95A5A6);
      default:
        return const Color(0xFF6C63FF);
    }
  }

  List<Color> _getMoodGradient(String moodTitle) {
    switch (moodTitle) {
      case 'Happy':
        return [const Color(0xFFFFD166), const Color(0xFFFFB347)];
      case 'Sad':
        return [const Color(0xFF6A93FF), const Color(0xFF8A5FFF)];
      case 'Angry':
        return [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)];
      case 'Tired':
        return [const Color(0xFF4ECDC4), const Color(0xFF44A08D)];
      case 'Thoughtful':
        return [const Color(0xFF9D4EDD), const Color(0xFF6C63FF)];
      case 'Excited':
        return [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)];
      case 'Calm':
        return [const Color(0xFF4ECDC4), const Color(0xFF44A08D)];
      case 'Neutral':
        return [const Color(0xFF95A5A6), const Color(0xFF7F8C8D)];
      default:
        return [const Color(0xFF6C63FF), const Color(0xFF9D4EDD)];
    }
  }
}