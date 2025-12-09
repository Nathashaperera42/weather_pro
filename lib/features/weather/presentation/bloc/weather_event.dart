part of 'weather_bloc.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object> get props => [];
}

class FetchWeather extends WeatherEvent {
  final String city;

  const FetchWeather(this.city);

  @override
  List<Object> get props => [city];
}

class FetchWeatherByLocation extends WeatherEvent {
  final double lat;
  final double lon;

  const FetchWeatherByLocation({required this.lat, required this.lon});

  @override
  List<Object> get props => [lat, lon];
}

class SearchCitiesEvent extends WeatherEvent {
  final String query;

  const SearchCitiesEvent(this.query);

  @override
  List<Object> get props => [query];
}

class AddToFavorites extends WeatherEvent {
  final String city;

  const AddToFavorites(this.city);

  @override
  List<Object> get props => [city];
}

class RemoveFromFavorites extends WeatherEvent {
  final String city;

  const RemoveFromFavorites(this.city);

  @override
  List<Object> get props => [city];
}

class FetchForecast extends WeatherEvent {
  final String city;

  const FetchForecast(this.city);

  @override
  List<Object> get props => [city];
}

class FetchHourlyForecast extends WeatherEvent {
  final String city;

  const FetchHourlyForecast(this.city);

  @override
  List<Object> get props => [city];
}