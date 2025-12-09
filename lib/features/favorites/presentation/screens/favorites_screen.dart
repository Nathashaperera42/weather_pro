import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_pro/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:weather_pro/features/favorites/presentation/widgets/favorite_empty_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: CustomScrollView(
        slivers: [
         
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            expandedHeight: 180,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E40AF), Color(0xFF1E3A8A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              title: const Text(
                'Favorite Cities',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              centerTitle: true,
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              BlocBuilder<FavoritesBloc, FavoritesState>(
                builder: (context, state) {
                  int unreadCount = 0;
                  if (state is FavoritesLoaded) {
                    unreadCount = state.unreadFavorites.length;
                  } else {
                    unreadCount = context.read<FavoritesBloc>().unreadCount;
                  }

                  if (unreadCount > 0) {
                    return Stack(
                      children: [
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.notifications, color: Colors.white),
                          ),
                          onPressed: () => _showMarkAllAsReadDialog(context),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),

          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                 
                  _buildStatsSection(context),
                  const SizedBox(height: 24),

                 
                  _buildFavoritesList(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) {
        List<Map<String, dynamic>> favoriteCities = [];

        if (state is FavoritesLoaded) {
          favoriteCities = state.cities;
        } else {
          favoriteCities = context.read<FavoritesBloc>().favoriteCities;
        }

        final sunnyCount = favoriteCities
            .where((city) => city['condition']?.toString().toLowerCase().contains('sunny') == true)
            .length;
        final avgTemp = favoriteCities.isNotEmpty
            ? (favoriteCities.map((c) => (c['temp'] as num).toDouble()).reduce((a, b) => a + b) /
                    favoriteCities.length)
                .round()
            : 0;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.location_city,
                value: favoriteCities.length.toString(),
                label: 'Cities',
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.wb_sunny,
                value: '$sunnyCount/${favoriteCities.length}',
                label: 'Sunny Days',
                color: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.thermostat,
                value: '${avgTemp}°',
                label: 'Avg Temp',
                color: const Color(0xFFEF4444),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesList(BuildContext context) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) {
        List<Map<String, dynamic>> favoriteCities = [];
        List<String> unreadFavorites = [];

        if (state is FavoritesLoaded) {
          favoriteCities = state.cities;
          unreadFavorites = state.unreadFavorites;
        } else {
          favoriteCities = context.read<FavoritesBloc>().favoriteCities;
          unreadFavorites = context.read<FavoritesBloc>().unreadFavorites;
        }

        if (favoriteCities.isEmpty) {
          return FavoriteEmptyState(
            onAddFavorite: () => Navigator.pop(context),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Favorite Locations',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (unreadFavorites.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _showMarkAllAsReadDialog(context),
                    icon: const Icon(Icons.done_all, size: 16, color: Color(0xFF3B82F6)),
                    label: const Text(
                      'Mark all read',
                      style: TextStyle(color: Color(0xFF3B82F6)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: favoriteCities.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final city = favoriteCities[index];
                final cityKey = '${city['name']}_${city['country']}';
                final isUnread = unreadFavorites.contains(cityKey);

                return _buildCityCard(city, index, context, isUnread);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCityCard(
    Map<String, dynamic> city,
    int index,
    BuildContext context,
    bool isUnread,
  ) {
    return GestureDetector(
      onTap: () {
        if (isUnread) {
          context.read<FavoritesBloc>().add(
                MarkAsRead(city['name'], city['country']),
              );
        }
      
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E293B),
              const Color(0xFF334155),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
           
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                 
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _buildWeatherIcon(city['condition']),
                  ),
                  const SizedBox(width: 16),
                  
               
               
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              city['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (isUnread)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3B82F6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          city['country'],
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _getConditionIcon(city['condition']),
                              color: Colors.white.withOpacity(0.7),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              city['condition'],
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 14,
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
                        '${city['temp']}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                         
                         
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(
                                city['isFavorite'] ? Icons.favorite : Icons.favorite_border,
                                color: city['isFavorite'] ? Colors.red : Colors.white70,
                                size: 20,
                              ),
                              onPressed: () {
                                context.read<FavoritesBloc>().add(ToggleFavorite(index));
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                        
                        
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              onPressed: () => _showDeleteDialog(context, city),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherIcon(String condition) {
   
   
    if (condition.toLowerCase().contains('sunny')) {
      return const Icon(Icons.wb_sunny, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('cloud')) {
      return const Icon(Icons.cloud, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('rain')) {
      return const Icon(Icons.grain, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('snow')) {
      return const Icon(Icons.ac_unit, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('wind')) {
      return const Icon(Icons.air, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('storm') || 
               condition.toLowerCase().contains('thunder')) {
      return const Icon(Icons.flash_on, color: Colors.white, size: 40);
    } else if (condition.toLowerCase().contains('clear')) {
      return const Icon(Icons.nights_stay, color: Colors.white, size: 40);
    } else {
      return const Icon(Icons.cloud_queue, color: Colors.white, size: 40);
    }
  }

  IconData _getConditionIcon(String condition) {
    if (condition.toLowerCase().contains('sunny')) return Icons.wb_sunny;
    if (condition.toLowerCase().contains('cloud')) return Icons.cloud;
    if (condition.toLowerCase().contains('rain')) return Icons.grain;
    if (condition.toLowerCase().contains('snow')) return Icons.ac_unit;
    if (condition.toLowerCase().contains('wind')) return Icons.air;
    if (condition.toLowerCase().contains('storm') || 
        condition.toLowerCase().contains('thunder')) return Icons.flash_on;
    if (condition.toLowerCase().contains('clear')) return Icons.nights_stay;
    return Icons.cloud_queue;
  }

  void _showDeleteDialog(BuildContext context, Map<String, dynamic> city) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Remove ${city['name']}?',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          'This city will be removed from your favorites',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              context.read<FavoritesBloc>().add(
                    RemoveFavorite(city['name'], city['country']),
                  );
              Navigator.pop(context);
              _showSnackBar(context, '${city['name']} removed from favorites');
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _showMarkAllAsReadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Mark all as read?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'All notification indicators will be cleared',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              context.read<FavoritesBloc>().add(MarkAllAsRead());
              Navigator.pop(context);
              _showSnackBar(context, 'All favorites marked as read');
            },
            child: const Text('Mark All Read'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF3B82F6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}