part of 'favorites_bloc.dart';

abstract class FavoritesEvent {}

class AddFavorite extends FavoritesEvent {
  final Map<String, dynamic> city;
  
  AddFavorite(this.city);
}

class RemoveFavorite extends FavoritesEvent {
  final String cityName;
  final String country;
  
  RemoveFavorite(this.cityName, this.country);
}

class ToggleFavorite extends FavoritesEvent {
  final int index;
  
  ToggleFavorite(this.index);
}

class MarkAllAsRead extends FavoritesEvent {}

class MarkAsRead extends FavoritesEvent {
  final String cityName;
  final String country;
  
  MarkAsRead(this.cityName, this.country);
}