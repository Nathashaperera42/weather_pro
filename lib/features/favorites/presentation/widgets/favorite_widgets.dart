import 'package:flutter/material.dart';

class FavoriteCityCard extends StatelessWidget {
  final Map<String, dynamic> city;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onCardTap;

  const FavoriteCityCard({
    super.key,
    required this.city,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCardTap,
      child: Card(
        color: Colors.white.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isFavorite ? Colors.red.withOpacity(0.5) : Colors.white.withOpacity(0.2),
            width: isFavorite ? 2 : 1,
          ),
        ),
        elevation: 4,
        child: Stack(
          children: [
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white,
                  size: 20,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              city['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${city['country']} • ${city['condition']}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Image.asset(
                        'assets/weather_icons/${city['icon']}.png',
                        height: 50,
                        width: 50,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${city['temp']}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Feels like ${city['feelsLike'] ?? city['temp']}°',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.arrow_upward, color: Colors.orange, size: 16),
                              Text(
                                '${city['tempMax'] ?? city['temp']}°',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.arrow_downward, color: Colors.blue, size: 16),
                              Text(
                                '${city['tempMin'] ?? city['temp']}°',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeatherStat('Humidity', '${city['humidity'] ?? 65}%', Icons.water_drop),
                      _buildWeatherStat('Wind', '${city['windSpeed'] ?? 9} km/h', Icons.air),
                      _buildWeatherStat('Pressure', '${city['pressure'] ?? 1013} hPa', Icons.speed),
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

  Widget _buildWeatherStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class FavoriteEmptyState extends StatelessWidget {
  final VoidCallback onAddFavorite;

  const FavoriteEmptyState({super.key, required this.onAddFavorite});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.favorite_border,
            color: Colors.white70,
            size: 80,
          ),
          const SizedBox(height: 20),
          const Text(
            'No Favorite Cities',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Add your favorite cities to see their weather at a glance',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: onAddFavorite,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.white.withOpacity(0.3)),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20),
                SizedBox(width: 8),
                Text('Add Favorite City'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteQuickActions extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onReorder;
  final VoidCallback onShare;

  const FavoriteQuickActions({
    super.key,
    required this.onRefresh,
    required this.onReorder,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            Icons.refresh,
            'Refresh',
            onRefresh,
          ),
          _buildActionButton(
            Icons.sort,
            'Reorder',
            onReorder,
          ),
          _buildActionButton(
            Icons.share,
            'Share',
            onShare,
          ),
          _buildActionButton(
            Icons.delete,
            'Clear All',
            () {
            
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: onTap,
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class FavoriteReorderWidget extends StatefulWidget {
  final List<Map<String, dynamic>> cities;
  final Function(int, int) onReorder;

  const FavoriteReorderWidget({
    super.key,
    required this.cities,
    required this.onReorder,
  });

  @override
  State<FavoriteReorderWidget> createState() => _FavoriteReorderWidgetState();
}

class _FavoriteReorderWidgetState extends State<FavoriteReorderWidget> {
  late List<Map<String, dynamic>> _cities;

  @override
  void initState() {
    super.initState();
    _cities = List.from(widget.cities);
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _cities.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }
          final item = _cities.removeAt(oldIndex);
          _cities.insert(newIndex, item);
        });
        widget.onReorder(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final city = _cities[index];
        return Card(
          key: Key(city['name']),
          color: Colors.white.withOpacity(0.1),
          child: ListTile(
            leading: const Icon(Icons.drag_handle, color: Colors.white70),
            title: Text(
              city['name'],
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              '${city['country']} • ${city['temp']}°',
              style: const TextStyle(color: Colors.white70),
            ),
            trailing: Icon(
              Icons.favorite,
              color: Colors.red,
            ),
          ),
        );
      },
    );
  }
}