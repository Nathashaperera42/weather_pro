import 'package:weather_pro/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_pro/features/weather/domain/entities/weather_entity.dart';

class GetWeather {
  final WeatherRepository repository;

  GetWeather(this.repository);

  Future<WeatherEntity> call(String city) async {
    return await repository.getCurrentWeather(city);
  }
}

class GetWeatherForecast {
  final WeatherRepository repository;

  GetWeatherForecast(this.repository);

  Future<List<ForecastEntity>> call(String city) async {
    return await repository.getWeatherForecast(city);
  }
}

class GetHourlyForecast {
  final WeatherRepository repository;

  GetHourlyForecast(this.repository);

  Future<List<ForecastEntity>> call(String city) async {
    return await repository.getHourlyForecast(city);
  }
}

class SearchCities {
  final WeatherRepository repository;

  SearchCities(this.repository);

  Future<List<WeatherEntity>> call(String query) async {
    return await repository.searchCities(query);
  }
}

class GetWeatherByLocation {
  final WeatherRepository repository;

  GetWeatherByLocation(this.repository);

  Future<WeatherEntity> call(double lat, double lon) async {
    return await repository.getWeatherByLocation(lat, lon);
  }
}