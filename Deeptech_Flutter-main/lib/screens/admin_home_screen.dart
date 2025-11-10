import 'package:flutter/material.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final TextEditingController _postController = TextEditingController();
  String _selectedPostType = 'Workshop';
  int _pendingReports = 5; // Example value

  // Example news items
  final List<Map<String, String>> newsItems = [
    {'title': 'Major Drug Bust in Downtown', 'time': '2 hours ago'},
    {'title': 'New Prevention Program Launched', 'time': '5 hours ago'},
  ];

  // Example tasks
  final List<Map<String, dynamic>> tasks = [
    {
      'title': 'Community Patrol',
      'description': 'Regular patrol in sector 7',
      'status': 'in-progress'
    },
    {
      'title': 'School Awareness Program',
      'description': 'Drug awareness session at City High',
      'status': 'pending'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isPortrait = constraints.maxWidth < 600;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Row 1: News and Awareness Section
                Expanded(
                  flex: 2,
                  child: isPortrait ? _buildVerticalLayout() : _buildHorizontalLayout(),
                ),

                // Row 2: Review Reports Button
                Expanded(
                  flex: 1,
                  child: Center(
                    child: Stack(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            // Implement review reports screen navigation
                          },
                          icon: const Icon(Icons.report_problem, size: 32),
                          label: const Text(
                            'Review Reports',
                            style: TextStyle(fontSize: 24),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                        if (_pendingReports > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                _pendingReports.toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Row 3: Placeholder Map and Tasks
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      // Column 1: Placeholder for Map
                      Expanded(
                        child: Card(
                          color: Colors.grey[850],
                          elevation: 8,
                          child: const Center(
                            child: Text(
                              'Map functionality coming soon',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Column 2: Community Tasks
                      Expanded(
                        child: Card(
                          color: Colors.grey[850],
                          elevation: 8,
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Community Tasks',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: tasks.length,
                                        itemBuilder: (context, index) {
                                          return Card(
                                            color: Colors.grey[800],
                                            child: ListTile(
                                              title: Text(
                                                tasks[index]['title'],
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              subtitle: Text(
                                                tasks[index]['description'],
                                                style: TextStyle(color: Colors.grey[400]),
                                              ),
                                              trailing: _buildStatusChip(tasks[index]['status']),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 16,
                                right: 16,
                                child: FloatingActionButton(
                                  onPressed: () {
                                    // Implement add task functionality
                                  },
                                  backgroundColor: Colors.teal,
                                  child: const Icon(Icons.add),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVerticalLayout() {
    return Column(
      children: [
        Expanded(
          child: Card(
            color: Colors.grey[850],
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Latest News',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: newsItems.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.newspaper, color: Colors.blue),
                          title: Text(
                            newsItems[index]['title']!,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            newsItems[index]['time']!,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Card(
            color: Colors.grey[850],
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create Announcement',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    value: _selectedPostType,
                    dropdownColor: Colors.grey[850],
                    style: const TextStyle(color: Colors.white),
                    items: ['Workshop', 'Rally', 'Meeting', 'Alert']
                        .map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedPostType = newValue!;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _postController,
                      maxLines: 1,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Enter announcement details...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: const OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey[700]!),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 30,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Implement post functionality
                      },
                      icon: const Icon(Icons.send),
                      label: const Text('Post Announcement'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalLayout() {
    return Row(
      children: [
    // Column 1: News List
    Expanded(
    child: Card(
    color: Colors.grey[850],
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Latest News',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: newsItems.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.newspaper, color: Colors.blue),
                    title: Text(
                      newsItems[index]['title']!,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      newsItems[index]['time']!,
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
    ),
    const SizedBox(width: 16),

    // Column 2: Statistics
    Expanded(
    child: Card(
    color: Colors.grey[850],
    elevation: 8,
    child: Padding(
    padding: const EdgeInsets.all(12.0),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    const Text(
    'Statistics',
    style: TextStyle(
    color: Colors.white,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    ),
    ),
    const SizedBox(height: 12),
    _buildStatisticItem(
    Icons.trending_down,
    'Drug Cases',
    '15% decrease this month',
    Colors.green,
    ),
    _buildStatisticItem(
    Icons.group,
    'Community Reports',
    '127 active contributors',
    Colors.blue,
    ),
    ],
    ),
    ),
    ),
    ),
    const SizedBox(width: 16),

    // Column 3: Post Creation
    Expanded(
    child: Card(
    color: Colors.grey[850],
    elevation: 8,
    child: Padding(
    padding: const EdgeInsets.all(30.0),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    const Text(
    'Create Announcement',
    style: TextStyle(
    color: Colors.white,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    ),
    ),
    const SizedBox(height: 12),
    DropdownButton<String>(
    value: _selectedPostType,
    dropdownColor: Colors.grey[850],
    style: const TextStyle(color: Colors.white),
    items: ['Workshop', 'Rally', 'Meeting', 'Alert']
        .map((String value) {
    return DropdownMenuItem<String>(
    value: value,
    child: Text(value),
    );
    }).toList(),
    onChanged: (String? newValue) {
    setState(() {
    _selectedPostType = newValue!;
    });
    },
    ),
      const SizedBox(height: 20),
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: _postController,
          maxLines: 1,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter announcement details...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[700]!),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Center(
        child: ElevatedButton.icon(
          onPressed: () {
            // Implement post functionality
            if (_postController.text.isNotEmpty) {
              // Example logic to handle post creation
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Posted: ${_postController.text}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
              _postController.clear();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Please enter announcement details.',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          icon: const Icon(Icons.send),
          label: const Text('Post Announcement'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
      ),
    ],
    ),
    ),
    ),
    ),
      ],
    );
  }

  Widget _buildStatisticItem(
      IconData icon, String title, String subtitle, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    switch (status) {
      case 'in-progress':
        chipColor = Colors.orange;
        break;
      case 'pending':
        chipColor = Colors.red;
        break;
      case 'completed':
        chipColor = Colors.green;
        break;
      default:
        chipColor = Colors.grey;
    }

    return Chip(
      label: Text(
        status.toUpperCase(),
        style: const TextStyle(color: Colors.white),
      ),
      backgroundColor: chipColor,
    );
  }
}

