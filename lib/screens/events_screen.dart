// lib/screens/events_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../services/mood_manager.dart';
import '../utils/adaptive_ui.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final List<Map<String, dynamic>> _events = [
    {
      'id': '1',
      'title': 'Yoga & Meditation',
      'date': 'Today, 6:00 PM',
      'location': 'Central Park',
      'mood': 'Calm',
      'going': true,
    },
    {
      'id': '2',
      'title': 'Live Music Night',
      'date': 'Tomorrow, 8:00 PM',
      'location': 'Downtown Club',
      'mood': 'Excited',
      'going': false,
    },
    {
      'id': '3',
      'title': 'Art Exhibition',
      'date': 'Feb 10, 3:00 PM',
      'location': 'City Museum',
      'mood': 'Thoughtful',
      'going': false,
    },
    {
      'id': '4',
      'title': 'Comedy Show',
      'date': 'Feb 12, 7:30 PM',
      'location': 'Laugh Factory',
      'mood': 'Happy',
      'going': true,
    },
    {
      'id': '5',
      'title': 'Food Festival',
      'date': 'Feb 15, 12:00 PM',
      'location': 'Waterfront',
      'mood': 'Excited',
      'going': false,
    },
  ];

  List<Map<String, dynamic>> _filteredEvents = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredEvents = List.from(_events);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyMoodFilter();
    });
  }

  void _applyMoodFilter() {
    if (moodManager.hasMoodSelected) {
      String? moodFilter;
      switch (moodManager.selectedMoodType) {
        case 'Happy':
          moodFilter = 'Happy';
          break;
        case 'Sad':
        case 'Calm':
          moodFilter = 'Calm';
          break;
        case 'Energetic':
        case 'Excited':
          moodFilter = 'Excited';
          break;
        case 'Thoughtful':
          moodFilter = 'Thoughtful';
          break;
        case 'Tired':
          moodFilter = 'Calm';
          break;
        default:
          moodFilter = moodManager.selectedMoodType;
      }
      
      if (moodFilter != null) {
        _filteredEvents = _events
            .where((event) => event['mood'] == moodFilter)
            .toList();
        setState(() {});
      }
    }
  }

  void _toggleGoing(int index) {
    setState(() {
      _filteredEvents[index]['going'] = !_filteredEvents[index]['going'];
    });
    
    AdaptiveUI.showSnackBar(
      context: context,
      message: _filteredEvents[index]['going'] 
        ? 'You\'re going to "${_filteredEvents[index]['title']}"'
        : 'Removed "${_filteredEvents[index]['title']}" from your events',
    );
  }

  void _searchEvents(String query) {
    if (query.isEmpty) {
      _applyMoodFilter();
    } else {
      setState(() {
        _filteredEvents = _events
            .where((event) =>
                event['title'].toLowerCase().contains(query.toLowerCase()) ||
                event['location'].toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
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
            const Text('Local Events'),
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
                      style: const TextStyle(fontSize: 14),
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
                    _filteredEvents = List.from(_events);
                    setState(() {});
                  },
                  child: const Icon(
                    CupertinoIcons.clear,
                    size: 22,
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.clear_all),
                  onPressed: () {
                    moodManager.clearMood();
                    _filteredEvents = List.from(_events);
                    setState(() {});
                  },
                  tooltip: 'Clear mood filter',
                ),
          isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {},
                child: const Icon(CupertinoIcons.search),
              )
            : IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {},
              ),
          isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {},
                child: const Icon(CupertinoIcons.map),
              )
            : IconButton(
                icon: const Icon(Icons.map),
                onPressed: () {},
              ),
        ];
        
        return isIOS
          ? CupertinoPageScaffold(
              navigationBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Local Events',
                titleWidget: titleWidget,
                actions: actions,
              ) as CupertinoNavigationBar,
              child: _buildBody(context, hasMoodSelected, selectedMoodType),
            )
          : Scaffold(
              appBar: AdaptiveUI.buildAppBar(
                context: context,
                title: 'Local Events',
                titleWidget: titleWidget,
                actions: actions,
              ) as AppBar,
              body: _buildBody(context, hasMoodSelected, selectedMoodType),
              floatingActionButton: FloatingActionButton(
                onPressed: () {
                  AdaptiveUI.showAdaptiveDialog(
                    context: context,
                    title: 'Create Event',
                    content: 'Add your own event to share with others!',
                    confirmText: 'Create',
                    cancelText: 'Cancel',
                    onConfirm: () {
                      AdaptiveUI.showSnackBar(
                        context: context,
                        message: 'Event created successfully!',
                      );
                    },
                  );
                },
                backgroundColor: AdaptiveUI.isIOS
                    ? CupertinoColors.systemPurple
                    : Colors.purple,
                child: Icon(
                  AdaptiveUI.addIcon,
                  color: Colors.white,
                ),
              ),
            );
      },
    );
  }

  Widget _buildBody(BuildContext context, bool hasMoodSelected, String? selectedMoodType) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: AdaptiveUI.buildTextField(
                  context: context,
                  controller: _searchController,
                  hintText: 'Search events...',
                  prefixIcon: AdaptiveUI.searchIcon,
                  onChanged: _searchEvents,
                ),
              ),
              const SizedBox(width: 10),
              AdaptiveUI.buildButton(
                context: context,
                onPressed: () {},
                child: Icon(
                  AdaptiveUI.filterIcon,
                  color: AdaptiveUI.isIOS
                      ? CupertinoColors.systemPurple
                      : Colors.purple,
                ),
              ),
            ],
          ),
        ),
        
        if (hasMoodSelected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getMoodColor(selectedMoodType).withOpacity(0.1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AdaptiveUI.eventIcon, color: _getMoodColor(selectedMoodType), size: 20),
                const SizedBox(width: 10),
                Text(
                  'Showing ${_filteredEvents.length} ${selectedMoodType} events',
                  style: TextStyle(
                    color: _getMoodColor(selectedMoodType),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        
        Expanded(
          child: _filteredEvents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        AdaptiveUI.isIOS ? CupertinoIcons.calendar_badge_minus : Icons.event_busy,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No events found',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        hasMoodSelected
                          ? 'Try clearing the mood filter'
                          : 'Try a different search',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = _filteredEvents[index];
                    final isIOS = AdaptiveUI.isIOS;
                    
                    return isIOS
                      ? _buildCupertinoEventCard(context, event, index)
                      : _buildMaterialEventCard(context, event, index);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMaterialEventCard(BuildContext context, Map<String, dynamic> event, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: _getMoodColor(event['mood']).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getEventIcon(event['mood']),
            color: _getMoodColor(event['mood']),
            size: 30,
          ),
        ),
        title: Text(
          event['title'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(AdaptiveUI.calendarIcon, size: 14),
                const SizedBox(width: 5),
                Text(event['date']),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(AdaptiveUI.locationIcon, size: 14),
                const SizedBox(width: 5),
                Text(event['location']),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _getMoodColor(event['mood']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${event['mood']} mood',
                style: TextStyle(
                  color: _getMoodColor(event['mood']),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                event['going'] ? AdaptiveUI.checkIcon : AdaptiveUI.addIcon,
                color: event['going'] ? Colors.green : Colors.purple,
              ),
              onPressed: () => _toggleGoing(index),
            ),
            Text(
              event['going'] ? 'Going' : 'Interested',
              style: TextStyle(
                fontSize: 10,
                color: event['going'] ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCupertinoEventCard(BuildContext context, Map<String, dynamic> event, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.systemGrey4,
          width: 0.5,
        ),
      ),
      child: CupertinoListTile(
        padding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: _getMoodColor(event['mood']).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getEventIcon(event['mood']),
            color: _getMoodColor(event['mood']),
            size: 30,
          ),
        ),
        title: Text(
          event['title'],
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(AdaptiveUI.calendarIcon, size: 14),
                const SizedBox(width: 5),
                Text(event['date']),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(AdaptiveUI.locationIcon, size: 14),
                const SizedBox(width: 5),
                Text(event['location']),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: _getMoodColor(event['mood']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${event['mood']} mood',
                style: TextStyle(
                  color: _getMoodColor(event['mood']),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _toggleGoing(index),
              child: Icon(
                event['going'] ? AdaptiveUI.checkIcon : CupertinoIcons.add_circled,
                color: event['going'] ? CupertinoColors.systemGreen : CupertinoColors.systemPurple,
                size: 30,
              ),
            ),
            Text(
              event['going'] ? 'Going' : 'Interested',
              style: TextStyle(
                fontSize: 10,
                color: event['going'] 
                  ? CupertinoColors.systemGreen
                  : CupertinoColors.secondaryLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMoodColor(String? mood) {
    switch (mood) {
      case 'Happy': return Colors.yellow;
      case 'Calm': return Colors.blue;
      case 'Excited': return Colors.orange;
      case 'Thoughtful': return Colors.purple;
      default: return Colors.grey;
    }
  }

  IconData _getEventIcon(String mood) {
    switch (mood) {
      case 'Happy': return AdaptiveUI.isIOS ? CupertinoIcons.smiley : Icons.celebration;
      case 'Calm': return AdaptiveUI.isIOS ? CupertinoIcons.wind : Icons.self_improvement;
      case 'Excited': return AdaptiveUI.isIOS ? CupertinoIcons.music_note_2 : Icons.music_note;
      case 'Thoughtful': return AdaptiveUI.isIOS ? CupertinoIcons.pencil : Icons.brush;
      default: return AdaptiveUI.eventIcon;
    }
  }
}