part of 'weather_bloc.dart';

abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final WeatherEntity weather;
  final List<ForecastEntity> forecast;
  final List<ForecastEntity> hourlyForecast;
  final List<String> favorites;

  const WeatherLoaded({
    required this.weather,
    required this.forecast,
    required this.hourlyForecast,
    required this.favorites,
  });

  @override
  List<Object> get props => [weather, forecast, hourlyForecast, favorites];
}

class SearchResultsLoaded extends WeatherState {
  final List<WeatherEntity> cities;

  const SearchResultsLoaded({required this.cities});

  @override
  List<Object> get props => [cities];
}

class WeatherError extends WeatherState {
  final String message;

  const WeatherError(this.message);

  @override
  List<Object> get props => [message];
}