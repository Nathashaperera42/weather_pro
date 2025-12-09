import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:weather_pro/core/constants/api_constants.dart';
import 'package:weather_pro/features/weather/data/models/weather_model.dart';
import 'package:weather_pro/features/alerts/data/models/alert_model.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherModel> getCurrentWeather(String city);
  Future<List<WeatherModel>> getForecast(String city);
  Future<List<WeatherModel>> searchCities(String query);
  Future<WeatherModel> getWeatherByCoordinates(double lat, double lon);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;

  WeatherRemoteDataSourceImpl({required this.dio});

  @override
  Future<WeatherModel> getCurrentWeather(String city) async {
    try {
      log('Fetching current weather for: $city', name: 'WeatherAPI');

      final response = await dio.get(
        ApiConstants.currentWeather,
        queryParameters: {
          'q': city,
          'appid': ApiConstants.apiKey,
          'units': 'metric',
          'lang': 'en',
        },
      );

      if (response.statusCode == 200) {
        log('Current weather fetched successfully', name: 'WeatherAPI');
        return WeatherModel.fromJson(response.data);
      } else {
        log(
          ' Failed to load weather: ${response.statusCode}',
          name: 'WeatherAPI',
        );
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      log(' Exception in getCurrentWeather: $e', name: 'WeatherAPI');
      rethrow;
    }
  }

  @override
  Future<List<WeatherModel>> getForecast(String city) async {
    try {
      log('Fetching forecast for: $city', name: 'WeatherAPI');

      final response = await dio.get(
        ApiConstants.forecast,
        queryParameters: {
          'q': city,
          'appid': ApiConstants.apiKey,
          'units': 'metric',
          'cnt': 40, 
        },
      );

      if (response.statusCode == 200) {
        log('Forecast data received', name: 'WeatherAPI');

        
        log('Response keys: ${response.data.keys}', name: 'WeatherAPI');

      
        if (response.data['list'] == null) {
          log('Forecast list is null', name: 'WeatherAPI');
          log('Full response: ${response.data}', name: 'WeatherAPI');
          return [];
        }

        final List<dynamic> forecastList = response.data['list'];
        log(
          'Raw forecast list length: ${forecastList.length}',
          name: 'WeatherAPI',
        );

        if (forecastList.isEmpty) {
          log('Forecast list is empty', name: 'WeatherAPI');
          return [];
        }

       
        final allForecasts = <WeatherModel>[];
        for (var json in forecastList) {
          try {
            final model = WeatherModel.fromJson(json);
            if (model.weather.isNotEmpty) {
              allForecasts.add(model);
            }
          } catch (e) {
            log(' Error parsing forecast item: $e', name: 'WeatherAPI');
            log('Problematic JSON: $json', name: 'WeatherAPI');
            continue;
          }
        }

        log(
          '📊 Successfully parsed ${allForecasts.length} forecast entries',
          name: 'WeatherAPI',
        );
        return allForecasts;
      } else {
        log(
          ' Failed to load forecast: ${response.statusCode}',
          name: 'WeatherAPI',
        );
        log(' Response data: ${response.data}', name: 'WeatherAPI');
        throw Exception(
          'Failed to load forecast: ${response.statusCode} - ${response.data}',
        );
      }
    } catch (e) {
      log(' Exception in getForecast: $e', name: 'WeatherAPI');
      rethrow;
    }
  }

  @override
  Future<List<WeatherModel>> searchCities(String query) async {
    try {
      log(' Searching cities for: $query', name: 'WeatherAPI');

      final response = await dio.get(
        '${ApiConstants.geoBaseUrl}${ApiConstants.directGeocoding}',
        queryParameters: {'q': query, 'limit': 5, 'appid': ApiConstants.apiKey},
      );

      if (response.statusCode == 200) {
        final List<dynamic> locations = response.data;
        log('Found ${locations.length} locations', name: 'WeatherAPI');

        if (locations.isEmpty) {
          return [];
        }

        
        final results = <WeatherModel>[];
        for (var location in locations) {
          try {
            final cityName = location['name'] ?? query;
            final weather = await getCurrentWeather(cityName);
            results.add(weather);
          } catch (e) {
            log(
              ' Failed to get weather for ${location['name']}: $e',
              name: 'WeatherAPI',
            );
          }
        }

        return results;
      } else {
        log(
          'Failed to search cities: ${response.statusCode}',
          name: 'WeatherAPI',
        );
        throw Exception('Failed to search cities: ${response.statusCode}');
      }
    } catch (e) {
      log(' Exception in searchCities: $e', name: 'WeatherAPI');
      return [];
    }
  }
  
 

  @override
  Future<WeatherModel> getWeatherByCoordinates(double lat, double lon) async {
    try {
      log(
        '📍 Fetching weather for coordinates: $lat, $lon',
        name: 'WeatherAPI',
      );

      final response = await dio.get(
        ApiConstants.currentWeather,
        queryParameters: {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'appid': ApiConstants.apiKey,
          'units': 'metric',
          'lang': 'en',
        },
      );

      if (response.statusCode == 200) {
        log('✅ Location weather fetched successfully', name: 'WeatherAPI');
        return WeatherModel.fromJson(response.data);
      } else {
        log(
          '❌ Failed to load location weather: ${response.statusCode}',
          name: 'WeatherAPI',
        );
        throw Exception(
          'Failed to load location weather: ${response.statusCode}',
        );
      }
    } catch (e) {
      log(' Exception in getWeatherByCoordinates: $e', name: 'WeatherAPI');
      rethrow;
    }
  }
}
