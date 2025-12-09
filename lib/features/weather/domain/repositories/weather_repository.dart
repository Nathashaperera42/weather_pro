 import 'package:weather_pro/features/weather/domain/entities/weather_entity.dart';
 import 'package:weather_pro/features/alerts/data/models/alert_model.dart';


abstract class WeatherRepository {
  Future<WeatherEntity> getCurrentWeather(String city);
  Future<List<ForecastEntity>> getWeatherForecast(String city);
  Future<List<ForecastEntity>> getHourlyForecast(String city);
  Future<List<WeatherEntity>> searchCities(String query);
  Future<WeatherEntity> getWeatherByLocation(double lat, double lon);
    
}