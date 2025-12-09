import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:weather_pro/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_pro/features/search/presentation/screens/search_screen.dart';
import 'package:weather_pro/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:weather_pro/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:weather_pro/core/theme/app_theme.dart';
import 'package:weather_pro/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchSuggestions = false;
  bool _isSearching = false;
  
  
  List<Map<String, dynamic>> _recentSearches = [
   
    {
      'name': 'Tokyo', 
      'country': 'Japan',
      'temp': 25, 
      'condition': 'Cloudy',
      'emoji': '☁️',
      'color': const Color(0xFF45B7D1),
      'lastSearched': '1 hour ago'
    },
   
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _showSearchSuggestions = _searchFocusNode.hasFocus;
      });
    });
    
   
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherBloc>().add(const FetchWeather('Colombo'));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _addToRecentSearches(String query, String country, double temp, String condition) {
    if (query.isEmpty) return;
    
   
    int existingIndex = _recentSearches.indexWhere((city) => 
        city['name'].toString().toLowerCase() == query.toLowerCase());

    if (existingIndex != -1) {
    
      setState(() {
        Map<String, dynamic> existingCity = _recentSearches[existingIndex];
        existingCity['lastSearched'] = 'Just now';
        existingCity['temp'] = temp;
        existingCity['condition'] = condition;
        existingCity['country'] = country;
        _recentSearches.removeAt(existingIndex);
        _recentSearches.insert(0, existingCity);
      });
    } else {
     
      final newCity = {
        'name': query,
        'country': country,
        'temp': temp,
        'condition': condition,
        'emoji': _getWeatherEmoji(condition),
        'color': Colors.primaries[Random().nextInt(Colors.primaries.length)],
        'lastSearched': 'Just now'
      };

      setState(() {
        _recentSearches.insert(0, newCity);
        
        
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: SafeArea(
        child: Stack(
          children: [
            BlocConsumer<WeatherBloc, WeatherState>(
              listener: (context, state) {
                if (state is WeatherError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                } else if (state is WeatherLoaded) {
                  
                  _addToRecentSearches(
                    state.weather.location,
                    state.weather.country,
                    state.weather.temperature,
                    state.weather.description,
                  );
                }
              },
              builder: (context, state) {
                return Column(
                  children: [
                   
                    _buildTopBar(context, state),
                    
                  
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCurrentWeatherCard(state),
                              const SizedBox(height: 25),

                              _buildHourlyForecast(state),
                              const SizedBox(height: 25),

                              _buildSevenDayForecast(state),
                              const SizedBox(height: 25),

                          
                              SizedBox(
                                height: 250,
                                child: _buildTemperatureChart(state),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            
           
            if (_showSearchSuggestions)
              Positioned.fill(
                child: _buildSearchOverlay(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, WeatherState state) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, favoritesState) {
        int unreadCount = 0;
        
        if (favoritesState is FavoritesLoaded) {
          unreadCount = favoritesState.unreadFavorites.length;
        } else {
          unreadCount = context.read<FavoritesBloc>().unreadCount;
        }

        String location = "Colombo, Sri Lanka";
        String date = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
        String weatherStatus = "Partly Cloudy";

        if (state is WeatherLoaded) {
          location = "${state.weather.location}, ${state.weather.country}";
          date = DateFormat('EEEE, MMMM d, yyyy').format(state.weather.date);
          weatherStatus = state.weather.description;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColor,
                AppTheme.primaryColor.withOpacity(0.95),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.15),
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              // Location and Date Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            location,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  // Weather Status
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _getWeatherEmoji(weatherStatus),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          weatherStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search Bar
              Row(
                children: [
                  Expanded(
                    child: _buildEnhancedSearchBar(),
                  ),
                  const SizedBox(width: 12),

                  // Favorites Button with Notification
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.favorite_border,
                              color: Colors.white, size: 22),
                          onPressed: () {
                            context.read<FavoritesBloc>().add(MarkAllAsRead());
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const FavoritesScreen()),
                            );
                          },
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            child: Text(
                              unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Menu Button
                  const SizedBox(width: 8),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.menu, 
                          color: Colors.white, size: 22),
                      onPressed: () {
                        _showMenu(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedSearchBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.15),
            Colors.white.withOpacity(0.08),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(_isSearching ? 0.4 : 0.2),
          width: _isSearching ? 1.5 : 1,
        ),
        boxShadow: _isSearching
            ? [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search city or location...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 15,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Icon(
                    Icons.search_rounded,
                    color: Colors.white.withOpacity(0.7),
                    size: 22,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _isSearching = value.isNotEmpty;
                });
              },
              onTap: () {
                setState(() {
                  _showSearchSuggestions = true;
                });
              },
              onSubmitted: (value) {
                _performSearch(value);
              },
            ),
          ),
          if (_searchController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.close,
                      color: Colors.white, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _isSearching = false;
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchOverlay() {
    final suggestions = _searchController.text.isEmpty
        ? _recentSearches
        : _recentSearches
            .where((city) => city['name']
                .toString()
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()))
            .toList();

    return GestureDetector(
      onTap: () {
        _searchFocusNode.unfocus();
        setState(() {
          _showSearchSuggestions = false;
        });
      },
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: Column(
          children: [
            
            SizedBox(
              height: 140, 
              child: GestureDetector(
                onTap: () {}, 
              ),
            ),
            
            
            Expanded(
              child: GestureDetector(
                onTap: () {}, 
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.98),
                        AppTheme.primaryColor.withOpacity(0.95),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                     
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Recent Searches'
                                  : 'Search Results',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Your recently searched locations'
                                  : 'Found ${suggestions.length} results',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                    
                      Expanded(
                        child: suggestions.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                itemCount: suggestions.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final city = suggestions[index];
                                  return _buildEnhancedSuggestionItem(city);
                                },
                              ),
                      ),

                    
                      if (_searchController.text.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '💡 Search Tips',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try searching by city name, country, or zip code',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                      
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _searchFocusNode.unfocus();
                              setState(() {
                                _showSearchSuggestions = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _searchController.text.isEmpty
                  ? Icons.history
                  : Icons.search_off,
              color: Colors.white.withOpacity(0.4),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'No recent searches'
                : 'No results found',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              _searchController.text.isEmpty
                  ? 'Start by searching for a city to see it here'
                  : 'Try a different search term',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedSuggestionItem(Map<String, dynamic> city) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          _searchController.text = city['name'];
          _performSearch(city['name']);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
             
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      city['color'].withOpacity(0.8),
                      city['color'].withOpacity(0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    city['emoji'],
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      city['country'],
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Colors.white.withOpacity(0.4),
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          city['lastSearched'],
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

             
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${city['temp'].toStringAsFixed(1)}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    city['condition'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'View',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _performSearch(String query) {
    if (query.isNotEmpty) {
     
      setState(() {
        _showSearchSuggestions = false;
        _isSearching = true;
      });
      
     
      context.read<WeatherBloc>().add(FetchWeather(query));
      
     
      _searchFocusNode.unfocus();
      _searchController.clear();
      
     
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.search, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Fetching weather for "$query"',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(top: 60),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
             
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              
            
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.favorite,
                      label: 'Favorites',
                      subtitle: 'Manage your saved locations',
                      iconColor: Colors.red,
                      onTap: () {
                        Navigator.pop(context);
                        context.read<FavoritesBloc>().add(MarkAllAsRead());
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const FavoritesScreen()),
                        );
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.notifications,
                      label: 'Weather Alerts',
                      subtitle: 'Get notified about severe weather',
                      iconColor: Colors.orange,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AlertsScreen()),
                        );
                      },
                    ),
                    
                    _buildMenuItem(
                      icon: Icons.air,
                      label: 'Air Quality',
                      subtitle: 'Check air pollution levels',
                      iconColor: Colors.green,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SearchScreen()),
                        );
                      },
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

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.white.withOpacity(0.5),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard(WeatherState state) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, favoritesState) {
        final favoritesBloc = context.read<FavoritesBloc>();
        
        
        String location = "Colombo";
        String country = "Sri Lanka";
        double temperature = 23.0;
        double feelsLike = 25.0;
        String description = "Partly Cloudy";
        String emoji = "⛅";
        int humidity = 65;
        double windSpeed = 9.0;
        double pressure = 1013.0;
        double precipitation = 30.0;

        if (state is WeatherLoaded) {
          location = state.weather.location;
          country = state.weather.country;
          temperature = state.weather.temperature;
          feelsLike = state.weather.feelsLike;
          description = state.weather.description;
          emoji = _getWeatherEmoji(description);
          humidity = state.weather.humidity;
          windSpeed = state.weather.windSpeed;
          pressure = state.weather.pressure;
          precipitation = 0.0; 
        }

        final isFavorite = favoritesBloc.isCityFavorite(location, country);
        
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFF3E1FA0)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          DateFormat('MMM d, yyyy | hh:mm a').format(
                            state is WeatherLoaded 
                              ? state.weather.date 
                              : DateTime.now()
                          ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (isFavorite) {
                        favoritesBloc.add(RemoveFavorite(location, country));
                      } else {
                        favoritesBloc.add(AddFavorite({
                          'name': location,
                          'country': country,
                          'temp': temperature,
                          'condition': description,
                          'icon': 'sun_cloud',
                          'isFavorite': true,
                        }));
                      }
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !isFavorite ? 'Added to Favorites!' : 'Removed from Favorites!',
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: !isFavorite ? Colors.green : Colors.red,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFavorite ? "Added to Favorites" : "Add to Favorites",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: isFavorite ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 50),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${temperature.toStringAsFixed(1)}°",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Feels like ${feelsLike.toStringAsFixed(1)}°",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildWeatherStat("${precipitation.toStringAsFixed(0)}%", "Precipitation", "💧"),
                  _buildWeatherStat("${humidity.toStringAsFixed(0)}%", "Humidity", "💦"),
                  _buildWeatherStat("${windSpeed.toStringAsFixed(1)} km/h", "Wind", "💨"),
                  _buildWeatherStat("${pressure.toStringAsFixed(0)} hPa", "Pressure", "📊"),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeatherStat(String value, String label, String emoji) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyForecast(WeatherState state) {
  List<Map<String, dynamic>> hours = [];
  
  if (state is WeatherLoaded && state.hourlyForecast.isNotEmpty) {
    print('Building hourly forecast with ${state.hourlyForecast.length} items');
    
    // Use real hourly forecast data
    for (int i = 0; i < state.hourlyForecast.length && i < 8; i++) {
      final forecast = state.hourlyForecast[i];
      final time = DateFormat('h a').format(forecast.date);
      final displayTime = i == 0 ? 'Now' : time;
      
      hours.add({
        'time': displayTime,
        'temp': '${forecast.temp.toStringAsFixed(0)}°',
        'icon': _getWeatherEmojiFromDescription(forecast.description),
        'precip': '${forecast.precipitation.toStringAsFixed(0)}%',
        'forecast': forecast,
      });
    }
  } else {
    print('Using dummy hourly forecast data');
   
    hours = [
      {'time': 'Now', 'temp': '23°', 'icon': 'sun_cloud', 'precip': '10%'},
      {'time': '1 PM', 'temp': '24°', 'icon': 'sun', 'precip': '5%'},
      {'time': '2 PM', 'temp': '25°', 'icon': 'sun', 'precip': '0%'},
      {'time': '3 PM', 'temp': '24°', 'icon': 'cloud', 'precip': '15%'},
      {'time': '4 PM', 'temp': '23°', 'icon': 'sun_cloud', 'precip': '20%'},
      {'time': '5 PM', 'temp': '22°', 'icon': 'rain', 'precip': '40%'},
      {'time': '6 PM', 'temp': '21°', 'icon': 'rain', 'precip': '50%'},
      {'time': '7 PM', 'temp': '20°', 'icon': 'thunder', 'precip': '60%'},
    ];
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Hourly Forecast",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                
                if (state is WeatherLoaded) {
                  context.read<WeatherBloc>().add(FetchHourlyForecast(state.weather.location));
                }
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Next 24 hours',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 140,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: hours.length,
          itemBuilder: (context, index) {
            final hour = hours[index];
            return Container(
              width: 80,
              margin: EdgeInsets.only(
                left: index == 0 ? 8 : 0,
                right: 12,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    hour['time']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  _getWeatherIcon(hour['icon']!, size: 36),
                  Column(
                    children: [
                      Text(
                        hour['temp']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.water_drop,
                            color: Colors.blue,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            hour['precip']!,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );
}


 Widget _buildSevenDayForecast(WeatherState state) {
  List<Map<String, dynamic>> forecast = [];
  
  if (state is WeatherLoaded && state.forecast.isNotEmpty) {
    print('Building 7-day forecast with ${state.forecast.length} items');
    
   
    for (int i = 0; i < state.forecast.length && i < 7; i++) {
      final dayForecast = state.forecast[i];
      print('Forecast ${i}: ${dayForecast.date} - ${dayForecast.temp}°C');
      
      forecast.add({
        'day': i == 0 
          ? 'Today' 
          : DateFormat('EEE').format(dayForecast.date),
        'emoji': _getWeatherEmoji(dayForecast.description),
        'high': '${dayForecast.tempMax.toStringAsFixed(0)}°',
        'low': '${dayForecast.tempMin.toStringAsFixed(0)}°',
        'temp': '${dayForecast.temp.toStringAsFixed(0)}°',
        'condition': dayForecast.description,
        'precip': '${dayForecast.precipitation.toStringAsFixed(0)}%',
        'date': dayForecast.date,
      });
    }
  } else {
    print(' Using dummy forecast data');
   
    forecast = [
      {'day': 'Today', 'emoji': '⛅', 'high': '24°', 'low': '18°', 'precip': '30%'},
      {'day': 'Tue', 'emoji': '☀️', 'high': '26°', 'low': '19°', 'precip': '10%'},
      {'day': 'Wed', 'emoji': '☁️', 'high': '23°', 'low': '17°', 'precip': '40%'},
      {'day': 'Thu', 'emoji': '🌧️', 'high': '22°', 'low': '16°', 'precip': '80%'},
      {'day': 'Fri', 'emoji': '⛈️', 'high': '21°', 'low': '15°', 'precip': '90%'},
      {'day': 'Sat', 'emoji': '☁️', 'high': '23°', 'low': '17°', 'precip': '20%'},
      {'day': 'Sun', 'emoji': '☀️', 'high': '25°', 'low': '18°', 'precip': '5%'},
    ];
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "7-Day Forecast",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                
                if (state is WeatherLoaded) {
                  context.read<WeatherBloc>().add(FetchForecast(state.weather.location));
                }
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View all',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          children: forecast.map((day) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: day == forecast.last
                    ? BorderSide.none 
                    : BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      day['day']!,
                      style: TextStyle(
                        color: day['day'] == 'Today' 
                          ? Colors.white 
                          : Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        fontWeight: day['day'] == 'Today' 
                          ? FontWeight.bold 
                          : FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    day['emoji']!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  SizedBox(
                    width: 60,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.water_drop,
                          color: Colors.blue,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          day['precip']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          day['high']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          day['low']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

  Widget _getWeatherIcon(String iconName, {double size = 40}) {
    String emoji = _getWeatherEmoji(iconName);
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.7),
        ),
      ),
    );
  }

 Widget _buildTemperatureChart(WeatherState state) {
  List<Map<String, dynamic>> data = [];
  
  
  if (state is WeatherLoaded && state.forecast.isNotEmpty) {
    print('📈 Building temperature chart with ${state.forecast.length} forecasts');
    
    
    int daysToShow = state.forecast.length > 7 ? 7 : state.forecast.length;
    
    for (int i = 0; i < daysToShow; i++) {
      final forecast = state.forecast[i];
      print(' Day ${i}: High: ${forecast.tempMax}°, Low: ${forecast.tempMin}°');
      
     
      data.add({
        'day': i == 0 ? 'Today' : DateFormat('EEE').format(forecast.date),
        'temp': forecast.temp.toDouble(),
        'high': forecast.tempMax.toDouble(),
        'low': forecast.tempMin.toDouble(),
      });
    }
  } else {
    print('Using dummy temperature chart data');
    
    data = [
      {'day': 'Mon', 'temp': 23.0, 'high': 24.0, 'low': 18.0},
      {'day': 'Tue', 'temp': 25.0, 'high': 26.0, 'low': 19.0},
      {'day': 'Wed', 'temp': 24.0, 'high': 23.0, 'low': 17.0},
      {'day': 'Thu', 'temp': 26.0, 'high': 22.0, 'low': 16.0},
      {'day': 'Fri', 'temp': 23.0, 'high': 21.0, 'low': 15.0},
      {'day': 'Sat', 'temp': 22.0, 'high': 23.0, 'low': 17.0},
      {'day': 'Sun', 'temp': 24.0, 'high': 25.0, 'low': 18.0},
    ];
  }

 
  double minTemp = 0.0;
  double maxTemp = 0.0;
  
  if (data.isNotEmpty) {
    try {
      minTemp = data.map((d) => d['low'] as double).reduce((a, b) => a < b ? a : b) - 2;
      maxTemp = data.map((d) => d['high'] as double).reduce((a, b) => a > b ? a : b) + 2;
    } catch (e) {
      print('Error calculating chart min/max: $e');
    
      minTemp = 0.0;
      maxTemp = 30.0;
    }
  } else {
    minTemp = 0.0;
    maxTemp = 30.0;
  }

  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Weekly Temperature Chart",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: data.isNotEmpty ? SfCartesianChart(
            plotAreaBorderWidth: 0,
            primaryXAxis: CategoryAxis(
              majorGridLines: const MajorGridLines(width: 0),
              axisLine: const AxisLine(width: 0),
              labelStyle: const TextStyle(color: Colors.white70),
            ),
            primaryYAxis: NumericAxis(
              minimum: minTemp,
              maximum: maxTemp,
              majorGridLines: const MajorGridLines(width: 0),
              axisLine: const AxisLine(width: 0),
              labelStyle: const TextStyle(color: Colors.white70),
            ),
            series: <CartesianSeries>[
              
              SplineSeries<Map<String, dynamic>, String>(
                dataSource: data,
                xValueMapper: (data, _) => data['day'] as String,
                yValueMapper: (data, _) => data['high'] as double,
                name: 'High',
                color: Colors.orange,
                width: 3,
                markerSettings: const MarkerSettings(
                  isVisible: true,
                  shape: DataMarkerType.circle,
                  borderWidth: 2,
                  borderColor: Colors.white,
                  color: Colors.orange,
                ),
              ),
            
              SplineSeries<Map<String, dynamic>, String>(
                dataSource: data,
                xValueMapper: (data, _) => data['day'] as String,
                yValueMapper: (data, _) => data['low'] as double,
                name: 'Low',
                color: Colors.blue,
                width: 3,
                markerSettings: const MarkerSettings(
                  isVisible: true,
                  shape: DataMarkerType.circle,
                  borderWidth: 2,
                  borderColor: Colors.white,
                  color: Colors.blue,
                ),
              ),
            ],
          ) : Center(
            child: Text(
              'No temperature data available',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
  
  String _getWeatherEmoji(String description) {
    description = description.toLowerCase();
    
    if (description.contains('clear')) {
      return '☀️';
    } else if (description.contains('sun')) {
      return '☀️';
    } else if (description.contains('cloud')) {
      return '☁️';
    } else if (description.contains('rain')) {
      if (description.contains('light')) {
        return '🌦️';
      } else if (description.contains('heavy')) {
        return '🌧️';
      }
      return '🌧️';
    } else if (description.contains('thunder') || description.contains('storm')) {
      return '⛈️';
    } else if (description.contains('snow')) {
      return '❄️';
    } else if (description.contains('fog') || description.contains('mist')) {
      return '🌫️';
    } else if (description.contains('wind')) {
      return '💨';
    } else if (description.contains('haze')) {
      return '🌫️';
    } else {
      return '⛅';
    }
  }
}
String _getWeatherEmojiFromDescription(String description) {
  description = description.toLowerCase();
  
  if (description.contains('clear')) return '☀️';
  if (description.contains('sun')) return '☀️';
  if (description.contains('few clouds')) return '⛅';
  if (description.contains('scattered clouds')) return '🌤️';
  if (description.contains('broken clouds')) return '☁️';
  if (description.contains('overcast clouds')) return '☁️';
  if (description.contains('cloud')) return '☁️';
  if (description.contains('light rain')) return '🌦️';
  if (description.contains('moderate rain')) return '🌧️';
  if (description.contains('heavy rain')) return '⛈️';
  if (description.contains('rain')) return '🌧️';
  if (description.contains('thunderstorm')) return '⛈️';
  if (description.contains('thunder')) return '⛈️';
  if (description.contains('storm')) return '⛈️';
  if (description.contains('light snow')) return '🌨️';
  if (description.contains('snow')) return '❄️';
  if (description.contains('heavy snow')) return '☃️';
  if (description.contains('sleet')) return '🌨️';
  if (description.contains('freezing rain')) return '🧊';
  if (description.contains('fog')) return '🌫️';
  if (description.contains('mist')) return '🌫️';
  if (description.contains('haze')) return '🌫️';
  if (description.contains('smoke')) return '💨';
  if (description.contains('dust')) return '💨';
  if (description.contains('sand')) return '💨';
  if (description.contains('ash')) return '🌋';
  if (description.contains('squall')) return '💨';
  if (description.contains('tornado')) return '🌪️';
  if (description.contains('drizzle')) return '🌧️';
  return '🌤️';
}