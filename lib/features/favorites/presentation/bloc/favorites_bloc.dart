import 'package:flutter_bloc/flutter_bloc.dart';

part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc() : super(FavoritesLoaded(_initialCities, [])) {
    on<AddFavorite>(_onAddFavorite);
    on<RemoveFavorite>(_onRemoveFavorite);
    on<ToggleFavorite>(_onToggleFavorite);
    on<MarkAllAsRead>(_onMarkAllAsRead);
    on<MarkAsRead>(_onMarkAsRead);
  }

  static final List<Map<String, dynamic>> _initialCities = [
   
   
    {
      'name': 'London',
      'country': 'UK',
      'temp': 15,
      'condition': 'Rainy',
      'icon': 'rain',
      'isFavorite': true,
    },
    {
      'name': 'Tokyo',
      'country': 'Japan',
      'temp': 22,
      'condition': 'Clear',
      'icon': 'sun',
      'isFavorite': true,
    },
  ];

  List<Map<String, dynamic>> _favoriteCities = List.from(_initialCities);
  List<String> _unreadFavorites = [];

  void _onAddFavorite(AddFavorite event, Emitter<FavoritesState> emit) {
    String cityKey = '${event.city['name']}_${event.city['country']}';
    
    if (!_favoriteCities.any((c) => 
        c['name'] == event.city['name'] && c['country'] == event.city['country'])) {
      _favoriteCities.add(event.city);
    
      _unreadFavorites.add(cityKey);
      emit(FavoritesLoaded(List.from(_favoriteCities), List.from(_unreadFavorites)));
    }
  }

  void _onRemoveFavorite(RemoveFavorite event, Emitter<FavoritesState> emit) {
    String cityKey = '${event.cityName}_${event.country}';
    _favoriteCities.removeWhere((city) => 
        city['name'] == event.cityName && city['country'] == event.country);
   
    _unreadFavorites.remove(cityKey);
    emit(FavoritesLoaded(List.from(_favoriteCities), List.from(_unreadFavorites)));
  }

  void _onToggleFavorite(ToggleFavorite event, Emitter<FavoritesState> emit) {
    final index = event.index;
    if (index >= 0 && index < _favoriteCities.length) {
      _favoriteCities[index]['isFavorite'] = !_favoriteCities[index]['isFavorite'];
      emit(FavoritesLoaded(List.from(_favoriteCities), List.from(_unreadFavorites)));
    }
  }

  void _onMarkAllAsRead(MarkAllAsRead event, Emitter<FavoritesState> emit) {
    _unreadFavorites.clear();
    emit(FavoritesLoaded(List.from(_favoriteCities), List.from(_unreadFavorites)));
  }

  void _onMarkAsRead(MarkAsRead event, Emitter<FavoritesState> emit) {
    String cityKey = '${event.cityName}_${event.country}';
    _unreadFavorites.remove(cityKey);
    emit(FavoritesLoaded(List.from(_favoriteCities), List.from(_unreadFavorites)));
  }

  List<Map<String, dynamic>> get favoriteCities => List.from(_favoriteCities);
  List<String> get unreadFavorites => List.from(_unreadFavorites);
  int get unreadCount => _unreadFavorites.length;
  
  bool isCityFavorite(String cityName, String country) {
    return _favoriteCities.any((city) => 
        city['name'] == cityName && city['country'] == country && city['isFavorite'] == true);
  }
}