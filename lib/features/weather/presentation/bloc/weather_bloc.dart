import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:weather_pro/features/weather/domain/entities/weather_entity.dart';
import 'package:weather_pro/features/weather/domain/usecases/get_weather.dart';


part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeather getWeather;
  final GetWeatherForecast getWeatherForecast;
  final GetHourlyForecast getHourlyForecast;
  final SearchCities searchCities;
  final GetWeatherByLocation getWeatherByLocation;

  List<String> favorites = [];
  List<ForecastEntity> hourlyForecast = [];

  WeatherBloc({
    required this.getWeather,
    required this.getWeatherForecast,
    required this.getHourlyForecast,
    required this.searchCities,
    required this.getWeatherByLocation,
  }) : super(WeatherInitial()) {
    on<FetchWeather>((event, emit) async {
      emit(WeatherLoading());
      try {
        final weather = await getWeather(event.city);
        final forecast = await getWeatherForecast(event.city);
        final hourly = await getHourlyForecast(event.city);
        hourlyForecast = hourly;
        emit(
          WeatherLoaded(
            weather: weather,
            forecast: forecast,
            hourlyForecast: hourly,
            favorites: favorites,
          ),
        );
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });

    on<FetchWeatherByLocation>((event, emit) async {
      emit(WeatherLoading());
      try {
        final weather = await getWeatherByLocation(event.lat, event.lon);
        final forecast = await getWeatherForecast(weather.location);
        final hourly = await getHourlyForecast(weather.location);
        hourlyForecast = hourly;
        emit(
          WeatherLoaded(
            weather: weather,
            forecast: forecast,
            hourlyForecast: hourly,
            favorites: favorites,
          ),
        );
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });

    on<SearchCitiesEvent>((event, emit) async {
      emit(WeatherLoading());
      try {
        final cities = await searchCities(event.query);
        emit(SearchResultsLoaded(cities: cities));
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });

    on<AddToFavorites>((event, emit) {
      if (!favorites.contains(event.city)) {
        favorites.add(event.city);
        if (state is WeatherLoaded) {
          emit(
            WeatherLoaded(
              weather: (state as WeatherLoaded).weather,
              forecast: (state as WeatherLoaded).forecast,
              hourlyForecast: (state as WeatherLoaded).hourlyForecast,
              favorites: favorites,
            ),
          );
        }
      }
    });

    on<RemoveFromFavorites>((event, emit) {
      favorites.remove(event.city);
      if (state is WeatherLoaded) {
        emit(
          WeatherLoaded(
            weather: (state as WeatherLoaded).weather,
            forecast: (state as WeatherLoaded).forecast,
            hourlyForecast: (state as WeatherLoaded).hourlyForecast,
            favorites: favorites,
          ),
        );
      }
    });

    on<FetchForecast>((event, emit) async {
      emit(WeatherLoading());
      try {
        final forecast = await getWeatherForecast(event.city);
        if (state is WeatherLoaded) {
          emit(
            WeatherLoaded(
              weather: (state as WeatherLoaded).weather,
              forecast: forecast,
              hourlyForecast: (state as WeatherLoaded).hourlyForecast,
              favorites: favorites,
            ),
          );
        }
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });

    on<FetchHourlyForecast>((event, emit) async {
      try {
        final hourly = await getHourlyForecast(event.city);
        hourlyForecast = hourly;
        if (state is WeatherLoaded) {
          emit(
            WeatherLoaded(
              weather: (state as WeatherLoaded).weather,
              forecast: (state as WeatherLoaded).forecast,
              hourlyForecast: hourly,
              favorites: favorites,
            ),
          );
        }
      } catch (e) {
        print('Hourly forecast error: $e');
      }
    });
  }
}