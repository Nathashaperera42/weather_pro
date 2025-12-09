import 'package:flutter/material.dart';
import 'package:weather_pro/core/theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _recentCities = [
    {'name': 'Mumbai', 'temp': 28, 'condition': 'Sunny'},
    {'name': 'Delhi', 'temp': 30, 'condition': 'Clear'},
    {'name': 'Bangalore', 'temp': 25, 'condition': 'Rainy'},
    {'name': 'Chennai', 'temp': 32, 'condition': 'Humid'},
    {'name': 'Kolkata', 'temp': 29, 'condition': 'Cloudy'},
  ];

  @override
  void initState() {
    super.initState();
    // Set initial query if provided
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      // Trigger search if there's an initial query
      _performSearch(widget.initialQuery!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Search City',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search for a city...',
                        hintStyle: TextStyle(color: Colors.white60),
                      ),
                      onChanged: (value) {
                        _performSearch(value);
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.my_location, color: Colors.white),
                    onPressed: () {
                      // Get current location
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Search Results or Recent Cities
            Expanded(
              child: _searchController.text.isEmpty
                  ? _buildRecentCities()
                  : _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Cities',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: _recentCities.length,
            itemBuilder: (context, index) {
              final city = _recentCities[index];
              return _buildCityCard(city);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    // This is where you would show search results
    // For now, we'll show a placeholder
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search,
            color: Colors.white70,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            'Searching for "${_searchController.text}"',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Results will appear here',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCityCard(Map<String, dynamic> city) {
    return Card(
      color: Colors.white.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white.withOpacity(0.2),
          child: const Icon(Icons.location_on, color: Colors.white),
        ),
        title: Text(
          city['name'],
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        subtitle: Text(
          city['condition'],
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${city['temp']}°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        onTap: () {
          // Navigate to city weather details
        },
      ),
    );
  }

  void _performSearch(String query) {
    // Implement your search logic here
    // This could filter the _recentCities list or make an API call
    if (query.isNotEmpty) {
      // For now, just update the UI
      setState(() {});
    }
  }
}