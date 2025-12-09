part of 'favorites_bloc.dart';

abstract class FavoritesState {}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<Map<String, dynamic>> cities;
  final List<String> unreadFavorites;
  
  FavoritesLoaded(this.cities, this.unreadFavorites);
}