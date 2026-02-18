// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../services/favorites_service.dart';
import '../services/mood_manager.dart';
import '../utils/adaptive_ui.dart';
import '../utils/sri_lanka_time.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // Add this import to access HomeScreen

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Alex Johnson';
  String userEmail = 'alex@example.com';
  DateTime joinDate = DateTime.now().subtract(const Duration(days: 45));
  bool _darkMode = false; // Add dark mode state
  
  final List<Map<String, dynamic>> moodHistory = [
    {'mood': '😊 Happy', 'date': 'Today, 10:30 AM', 'activity': 'Listened to music', 'color': Color(0xFFFFD166)},
    {'mood': '🤔 Thoughtful', 'date': 'Yesterday, 3:15 PM', 'activity': 'Watched documentary', 'color': Color(0xFF9D4EDD)},
    {'mood': '🎉 Excited', 'date': 'Feb 4, 2024', 'activity': 'Attended concert', 'color': Color(0xFFFF6B6B)},
    {'mood': '😌 Calm', 'date': 'Feb 3, 2024', 'activity': 'Meditation session', 'color': Color(0xFF4ECDC4)},
    {'mood': '😴 Tired', 'date': 'Feb 2, 2024', 'activity': 'Late night work', 'color': Color(0xFF95A5A6)},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadDarkMode(); // Load dark mode preference
  }

  // Load saved user data from storage
  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('user_name');
      final savedEmail = prefs.getString('user_email');
      
      if (savedName != null && savedName.isNotEmpty) {
        userName = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        userEmail = savedEmail;
      }
      
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  // Load dark mode preference
  Future<void> _loadDarkMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDarkMode = prefs.getBool('dark_mode');
      
      if (savedDarkMode != null) {
        setState(() {
          _darkMode = savedDarkMode;
        });
      }
    } catch (e) {
      print('Error loading dark mode: $e');
    }
  }

  // Save user data to storage
  Future<void> _saveUserData(String name, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  // Save dark mode preference
  Future<void> _saveDarkMode(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('dark_mode', value);
    } catch (e) {
      print('Error saving dark mode: $e');
    }
  }

  // Toggle dark mode
  void _toggleDarkMode(bool value) {
    setState(() {
      _darkMode = value;
    });
    _saveDarkMode(value);
  }

  // Get favorite count from FavoritesService
  int get favoritesCount => FavoritesService.count;
  
  // Calculate streak (simulated)
  int get currentStreak {
    final now = DateTime.now();
    final joinDifference = now.difference(joinDate).inDays;
    return joinDifference > 30 ? 30 : (joinDifference ~/ 3) + 1;
  }
  
  // Get total moods (simulated - moods + favorites)
  int get totalMoods => moodHistory.length + favoritesCount;

  // Colors for dark mode
  Color _getBackgroundColor() {
    return _darkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return _darkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getTextColor() {
    return _darkMode ? Colors.white : Colors.black;
  }

  Color _getSecondaryTextColor() {
    return _darkMode ? Colors.grey[400]! : Colors.grey[600]!;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: moodManager,
      builder: (context, moodValue, child) {
        final hasMoodSelected = moodValue != null;
        final selectedMood = moodValue?['mood'];
        final selectedMoodType = moodValue?['type'];
        final isIOS = AdaptiveUI.isIOS;
        
        Widget titleWidget = Row(
          children: [
            Text(
              'Profile',
              style: TextStyle(color: _getTextColor()),
            ),
            if (hasMoodSelected) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getMoodColor(selectedMoodType).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      selectedMood!.split(' ')[0],
                      style: TextStyle(fontSize: 14, color: _getTextColor()),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      selectedMoodType!,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getMoodColor(selectedMoodType),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
        
        List<Widget> actions = [
          if (hasMoodSelected)
            isIOS
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    moodManager.clearMood();
                  },
                  child: Icon(
                    AdaptiveUI.clearIcon,
                    size: 22,
                    color: _darkMode ? Colors.white : null,
                  ),
                )
              : IconButton(
                  icon: Icon(Icons.clear_all, color: _darkMode ? Colors.white : null),
                  onPressed: () {
                    moodManager.clearMood();
                  },
                  tooltip: 'Clear mood filter',
                ),
          isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _showEditProfileDialog(),
                child: Icon(
                  CupertinoIcons.pencil,
                  color: _darkMode ? Colors.white : null,
                ),
              )
            : IconButton(
                icon: Icon(Icons.edit, color: _darkMode ? Colors.white : null),
                onPressed: () => _showEditProfileDialog(),
              ),
        ];
        
        return isIOS
          ? CupertinoPageScaffold(
              backgroundColor: _darkMode ? CupertinoColors.darkBackgroundGray : CupertinoColors.systemBackground,
              navigationBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Profile',
                titleWidget: titleWidget,
                actions: actions,
                backgroundColor: _darkMode ? CupertinoColors.darkBackgroundGray : null,
              ) as CupertinoNavigationBar,
              child: _buildBody(context, hasMoodSelected, selectedMoodType),
            )
          : Scaffold(
              backgroundColor: _getBackgroundColor(),
              appBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Profile',
                titleWidget: titleWidget,
                actions: actions,
                backgroundColor: _darkMode ? Color(0xFF121212) : Colors.white,
              ) as AppBar,
              body: _buildBody(context, hasMoodSelected, selectedMoodType),
            );
      },
    );
  }

  Widget _buildBody(BuildContext context, bool hasMoodSelected, String? selectedMoodType) {
    return ValueListenableBuilder(
      valueListenable: FavoritesService.listenable,
      builder: (context, _, child) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header with Gradient (keeps gradient even in dark mode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF6C63FF), const Color(0xFF9D4EDD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // Profile Image
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(60),
                        border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // User Info
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    
                    const SizedBox(height: 5),
                    
                    Text(
                      userEmail,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    
                    const SizedBox(height: 10),
                    
                    // Member Since
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Member since ${_formatDate(joinDate)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Stats Cards (keeps gradient colors)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.emoji_emotions,
                        value: totalMoods.toString(),
                        label: 'Moods',
                        gradient: [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.favorite,
                        value: favoritesCount.toString(),
                        label: 'Favorites',
                        gradient: [const Color(0xFF6C63FF), const Color(0xFF9D4EDD)],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.flash_on,
                        value: '$currentStreak days',
                        label: 'Streak',
                        gradient: [const Color(0xFF4ECDC4), const Color(0xFF44A08D)],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _getTextColor(),
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      childAspectRatio: 1.2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        _buildQuickAction(
                          'View Favorites', 
                          Icons.favorite, 
                          const Color(0xFFFF6B6B), 
                          () => _navigateToFavorites(context)
                        ),
                        _buildQuickAction(
                          'Clear All', 
                          Icons.delete, 
                          const Color(0xFFFFD166), 
                          () => _showClearAllDialog(context)
                        ),
                        _buildQuickAction(
                          'Export Data', 
                          Icons.download, 
                          const Color(0xFF4ECDC4), 
                          () => _exportData(context)
                        ),
                        _buildQuickAction(
                          'Settings', 
                          Icons.settings, 
                          const Color(0xFF6C63FF), 
                          () => _showSettings(context)
                        ),
                        _buildQuickAction(
                          'Help', 
                          Icons.help, 
                          const Color(0xFF9D4EDD), 
                          () => _showHelpDialog(context)
                        ),
                        _buildQuickAction(
                          'About', 
                          Icons.info, 
                          const Color(0xFF95A5A6), 
                          () => _showAboutDialog(context)
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Mood History
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Mood History',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _getTextColor(),
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    ...moodHistory.map((entry) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: _getCardColor(),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _darkMode 
                            ? [] // No shadow in dark mode
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                          border: _darkMode 
                            ? Border.all(color: Colors.grey[800]!)
                            : null,
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: entry['color'].withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: entry['color'].withOpacity(0.3)),
                            ),
                            child: Center(
                              child: Text(
                                entry['mood'].toString().split(' ')[0],
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          title: Text(
                            entry['mood'].toString().replaceAll(RegExp(r'[^a-zA-Z]'), ''),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _getTextColor(),
                            ),
                          ),
                          subtitle: Text(
                            entry['date'],
                            style: TextStyle(color: _getSecondaryTextColor()),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: entry['color'].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              entry['activity'],
                              style: TextStyle(
                                color: entry['color'],
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),

              // Favorites Summary
              if (favoritesCount > 0) ...[
                const SizedBox(height: 30),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [const Color(0xFF6C63FF), const Color(0xFF9D4EDD)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$favoritesCount items in favorites',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Music: ${_countByType('music')} • Videos: ${_countByType('video')} • Events: ${_countByType('event')}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Colors.white),
                          onPressed: () => _navigateToFavorites(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // Settings Section - UPDATED DARK MODE SWITCH
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _getTextColor(),
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    Container(
                      decoration: BoxDecoration(
                        color: _getCardColor(),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: _darkMode 
                          ? [] 
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                        border: _darkMode 
                          ? Border.all(color: Colors.grey[800]!)
                          : null,
                      ),
                      child: Column(
                        children: [
                          _buildSettingItem(
                            icon: Icons.notifications,
                            title: 'Notifications',
                            trailing: Switch(
                              value: true,
                              onChanged: (value) {},
                              activeColor: const Color(0xFF6C63FF),
                            ),
                          ),
                          _buildDivider(),
                          // Updated Dark Mode switch - NOW WORKING
                          _buildSettingItem(
                            icon: Icons.dark_mode,
                            title: 'Dark Mode',
                            trailing: Switch(
                              value: _darkMode,
                              onChanged: _toggleDarkMode, // This is the fix
                              activeColor: const Color(0xFF6C63FF),
                            ),
                          ),
                          _buildDivider(),
                          _buildSettingItem(
                            icon: Icons.privacy_tip,
                            title: 'Privacy & Data',
                            onTap: () => _showPrivacyDialog(context),
                          ),
                          _buildDivider(),
                          _buildSettingItem(
                            icon: Icons.help,
                            title: 'Help & Support',
                            onTap: () => _showHelpDialog(context),
                          ),
                          _buildDivider(),
                          _buildSettingItem(
                            icon: Icons.delete_forever,
                            title: 'Clear All Data',
                            color: const Color(0xFFFF6B6B),
                            onTap: () => _showClearAllDataDialog(context),
                          ),
                          _buildDivider(),
                          _buildSettingItem(
                            icon: Icons.logout,
                            title: 'Log Out',
                            color: const Color(0xFFFF6B6B),
                            onTap: () => _showLogoutDialog(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // App Info
              Center(
                child: Column(
                  children: [
                    Text(
                      'MoodMatch v1.0.0',
                      style: TextStyle(color: _getSecondaryTextColor(), fontSize: 14),
                    ),
                    Text(
                      '© 2024 MoodMatch Entertainment',
                      style: TextStyle(color: _getSecondaryTextColor(), fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    Color? color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: color ?? (_darkMode ? Colors.white70 : const Color(0xFF6C63FF)),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? _getTextColor(),
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 0,
      color: _darkMode ? Colors.grey[800] : Colors.grey[200],
      indent: 20,
      endIndent: 20,
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.year}';
  }

  Color _getMoodColor(String? moodType) {
    switch (moodType) {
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
      default:
        return const Color(0xFF6C63FF);
    }
  }

  int _countByType(String type) {
    final favorites = FavoritesService.getAllFavorites();
    return favorites.where((fav) => fav['type'] == type).length;
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: userName);
    final emailController = TextEditingController(text: userEmail);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Edit Profile',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFF6C63FF),
                child: const Icon(Icons.person, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: TextStyle(color: _darkMode ? Colors.grey[400] : null),
                  prefixIcon: Icon(Icons.person, color: _darkMode ? Colors.grey[400] : null),
                  border: OutlineInputBorder(),
                  filled: _darkMode,
                  fillColor: _darkMode ? Colors.grey[900] : null,
                ),
                controller: nameController,
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  labelStyle: TextStyle(color: _darkMode ? Colors.grey[400] : null),
                  prefixIcon: Icon(Icons.email, color: _darkMode ? Colors.grey[400] : null),
                  border: OutlineInputBorder(),
                  filled: _darkMode,
                  fillColor: _darkMode ? Colors.grey[900] : null,
                ),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : null),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                userName = nameController.text.trim();
                userEmail = emailController.text.trim();
              });
              _saveUserData(userName, userEmail);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Profile updated successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _navigateToFavorites(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Clear All Favorites',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: Text(
          'This will remove all items from your favorites. This action cannot be undone.',
          style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : null),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await FavoritesService.clearAll();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All favorites cleared'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD166)),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _exportData(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data export feature coming soon!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Settings',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.language, color: _darkMode ? Colors.grey[400] : null),
                title: Text(
                  'Language',
                  style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
                ),
                trailing: Text(
                  'English',
                  style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
                ),
              ),
              ListTile(
                leading: Icon(Icons.volume_up, color: _darkMode ? Colors.grey[400] : null),
                title: Text(
                  'Sound Settings',
                  style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
                ),
              ),
              ListTile(
                leading: Icon(Icons.notifications, color: _darkMode ? Colors.grey[400] : null),
                title: Text(
                  'Notification Preferences',
                  style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
                ),
              ),
              ListTile(
                leading: Icon(Icons.privacy_tip, color: _darkMode ? Colors.grey[400] : null),
                title: Text(
                  'Privacy Settings',
                  style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : null),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Privacy & Data',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Text(
            '• Your mood data is stored locally on your device\n'
            '• Favorites are saved in local storage\n'
            '• No data is sent to external servers\n'
            '• You can clear all data anytime from settings\n'
            '\nMoodMatch respects your privacy and keeps all data secure.',
            style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : null),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Help & Support',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '📱 How to use MoodMatch:',
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 10),
              Text(
                '1. Select your current mood on the home screen',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '2. Get personalized recommendations',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '3. Tap the heart icon to add to favorites',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '4. Access favorites from the bottom navigation',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              const SizedBox(height: 20),
              Text(
                '❓ Need more help?',
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
              Text(
                'Contact: support@moodmatch.com',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : null),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'About MoodMatch',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MoodMatch v1.0.0',
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 10),
              Text(
                'An intelligent entertainment app that matches content to your mood.',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              const SizedBox(height: 10),
              Text(
                'Features:',
                style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
              ),
              Text(
                '• Mood-based recommendations',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '• Music, videos, and events',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '• Favorites system',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              Text(
                '• Local data storage',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Clear All Data',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This will permanently delete:',
                style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.delete, size: 16, color: _darkMode ? Colors.grey[400] : Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    'All favorites',
                    style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.delete, size: 16, color: _darkMode ? Colors.grey[400] : Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    'All mood history',
                    style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.delete, size: 16, color: _darkMode ? Colors.grey[400] : Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    'User preferences',
                    style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                'This action cannot be undone!',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Clear favorites
                await FavoritesService.clearAll();
                
                // Clear shared preferences
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                
                // Reset local state
                setState(() {
                  userName = 'Alex Johnson';
                  userEmail = 'alex@example.com';
                  _darkMode = false;
                });
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data cleared successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error clearing data: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All Data'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _darkMode ? Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Log Out',
          style: TextStyle(color: _darkMode ? Colors.white : Colors.black),
        ),
        content: Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: _darkMode ? Colors.grey[400] : Colors.black),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Clear any sensitive data (optional)
                final prefs = await SharedPreferences.getInstance();
                // Keep only essential preferences if needed
                await prefs.remove('user_name');
                await prefs.remove('user_email');
                
                Navigator.pop(context);
                
                // Navigate back to HomeScreen with reset state
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(),
                  ),
                  (route) => false, // Remove all routes
                );
                
                // Show logout confirmation message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logged out successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error during logout: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B6B)),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}