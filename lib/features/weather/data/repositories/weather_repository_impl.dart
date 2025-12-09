import 'package:weather_pro/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_pro/features/weather/domain/entities/weather_entity.dart';
import 'package:weather_pro/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_pro/features/weather/data/models/weather_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;

  WeatherRepositoryImpl({required this.remoteDataSource});

  @override
  Future<WeatherEntity> getCurrentWeather(String city) async {
    try {
      final weatherModel = await remoteDataSource.getCurrentWeather(city);
      return _mapToWeatherEntity(weatherModel);
    } catch (e) {
      throw Exception('Failed to fetch weather: $e');
    }
  }

  @override
  Future<List<ForecastEntity>> getWeatherForecast(String city) async {
    try {
      final forecastModels = await remoteDataSource.getForecast(city);
      
      if (forecastModels.isEmpty) {
        return [];
      }
      
      // Get daily forecasts (one per day at midday)
      final dailyForecasts = _extractDailyForecasts(forecastModels);
      return dailyForecasts;
    } catch (e) {
      print('Forecast error: $e');
      throw Exception('Failed to fetch forecast: $e');
    }
  }

  @override
  Future<List<ForecastEntity>> getHourlyForecast(String city) async {
    try {
      final forecastModels = await remoteDataSource.getForecast(city);
      
      if (forecastModels.isEmpty) {
        return [];
      }
      
      // Get next 8 forecasts (next 24 hours at 3-hour intervals)
      final hourlyForecasts = forecastModels
          .take(8) // Next 8 intervals = 24 hours
          .map(_mapToForecastEntity)
          .toList();
      
      return hourlyForecasts;
    } catch (e) {
      print('Hourly forecast error: $e');
      return [];
    }
  }

  List<ForecastEntity> _extractDailyForecasts(List<WeatherModel> forecastModels) {
    final dailyForecasts = <ForecastEntity>[];
    final processedDays = <String>{};
    
    // Sort by time
    forecastModels.sort((a, b) => a.dt.compareTo(b.dt));
    
    for (var model in forecastModels) {
      final date = DateTime.fromMillisecondsSinceEpoch(model.dt * 1000);
      final dayKey = '${date.year}-${date.month}-${date.day}';
      
      // Only take one forecast per day (around 12:00 PM)
      if (!processedDays.contains(dayKey) && date.hour >= 11 && date.hour <= 14) {
        dailyForecasts.add(_mapToForecastEntity(model));
        processedDays.add(dayKey);
        
        // Stop when we have 7 days
        if (dailyForecasts.length >= 7) {
          break;
        }
      }
    }
    
    // If we don't have enough midday forecasts, add whatever we have
    if (dailyForecasts.length < 7) {
      for (var model in forecastModels) {
        final date = DateTime.fromMillisecondsSinceEpoch(model.dt * 1000);
        final dayKey = '${date.year}-${date.month}-${date.day}';
        
        if (!processedDays.contains(dayKey)) {
          dailyForecasts.add(_mapToForecastEntity(model));
          processedDays.add(dayKey);
          
          if (dailyForecasts.length >= 7) {
            break;
          }
        }
      }
    }
    
    return dailyForecasts;
  }

  @override
  Future<List<WeatherEntity>> searchCities(String query) async {
    try {
      final searchResults = await remoteDataSource.searchCities(query);
      return searchResults.map((model) => _mapToWeatherEntity(model)).toList();
    } catch (e) {
      print('Search error: $e');
      return [];
    }
  }

  @override
  Future<WeatherEntity> getWeatherByLocation(double lat, double lon) async {
    try {
      final weatherModel = await remoteDataSource.getWeatherByCoordinates(lat, lon);
      return _mapToWeatherEntity(weatherModel);
    } catch (e) {
      throw Exception('Failed to fetch location weather: $e');
    }
  }

  WeatherEntity _mapToWeatherEntity(WeatherModel model) {
    return WeatherEntity(
      location: model.name,
      temperature: model.main.temp,
      feelsLike: model.main.feelsLike,
      humidity: model.main.humidity,
      windSpeed: model.wind.speed,
      description: model.weather.isNotEmpty ? model.weather.first.description : "Unknown",
      icon: model.weather.isNotEmpty ? model.weather.first.icon : "01d",
      date: DateTime.fromMillisecondsSinceEpoch(model.dt * 1000), // Convert seconds to milliseconds
      pressure: model.main.pressure.toDouble(),
      visibility: model.visibility,
      tempMin: model.main.tempMin,
      tempMax: model.main.tempMax,
      sunrise: model.sys.sunrise,
      sunset: model.sys.sunset,
      country: model.sys.country,
    );
  }

  ForecastEntity _mapToForecastEntity(WeatherModel model) {
    return ForecastEntity(
      date: DateTime.fromMillisecondsSinceEpoch(model.dt * 1000), // Convert seconds to milliseconds
      temp: model.main.temp,
      tempMin: model.main.tempMin,
      tempMax: model.main.tempMax,
      description: model.weather.isNotEmpty ? model.weather.first.description : "Unknown",
      icon: model.weather.isNotEmpty ? model.weather.first.icon : "01d",
      humidity: model.main.humidity,
      windSpeed: model.wind.speed,
      precipitation: _calculatePrecipitation(model),
    );
  }

  double _calculatePrecipitation(WeatherModel model) {
    if (model.weather.isEmpty) return 0.0;
    
    final weatherId = model.weather.first.id;
    
    // Weather IDs from OpenWeatherMap
    if (weatherId >= 200 && weatherId < 300) {
      return 80.0; // Thunderstorm
    } else if (weatherId >= 300 && weatherId < 400) {
      return 40.0; // Drizzle
    } else if (weatherId >= 500 && weatherId < 600) {
      return weatherId == 500 ? 30.0 : 70.0; // Rain
    } else if (weatherId >= 600 && weatherId < 700) {
      return 50.0; // Snow
    } else if (weatherId >= 700 && weatherId < 800) {
      return 10.0; // Atmosphere (mist, fog, etc.)
    } else if (weatherId == 800) {
      return 0.0; // Clear
    } else if (weatherId > 800) {
      return 20.0; // Clouds
    }
    
    return 0.0;
  }
}