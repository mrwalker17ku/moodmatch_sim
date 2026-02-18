import 'package:flutter/material.dart';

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

  void _toggleGoing(int index) {
    setState(() {
      _events[index]['going'] = !_events[index]['going'];
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _events[index]['going'] 
            ? 'You\'re going to "${_events[index]['title']}"'  // FIXED: Added event title
            : 'Removed "${_events[index]['title']}" from your events',  // FIXED: Added event title
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Events'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search events...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.tune, color: Colors.purple),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          
          // Events List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _events.length,
              itemBuilder: (context, index) {
                final event = _events[index];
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
                            const Icon(Icons.calendar_today, size: 14),
                            const SizedBox(width: 5),
                            Text(event['date']),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14),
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
                            '${event['mood']} mood',  // FIXED: Added mood text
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
                            event['going'] ? Icons.check_circle : Icons.add_circle,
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
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Create Event'),
              content: const Text('Add your own event to share with others!'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Event created successfully!')),
                    );
                  },
                  child: const Text('Create'),
                ),
              ],
            ),
          );
        },
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Color _getMoodColor(String mood) {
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
      case 'Happy': return Icons.celebration;
      case 'Calm': return Icons.self_improvement;
      case 'Excited': return Icons.music_note;
      case 'Thoughtful': return Icons.brush;
      default: return Icons.event;
    }
  }
}