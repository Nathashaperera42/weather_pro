import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:weather_pro/core/constants/alert_constants.dart';
import 'package:weather_pro/features/alerts/data/models/alert_model.dart';

abstract class AlertsRemoteDataSource {
  Future<List<WeatherAlert>> getWeatherAlerts(double lat, double lon);
}

class AlertsRemoteDataSourceImpl implements AlertsRemoteDataSource {
  final Dio dio;

  AlertsRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<WeatherAlert>> getWeatherAlerts(double lat, double lon) async {
    try {
      log(
        '⚠️ Fetching weather alerts for coordinates: $lat, $lon',
        name: 'AlertsAPI',
      );

      final response = await dio.get(
          '${AlertConstants.baseUrl}/forecast.json',
        queryParameters: {
          'key': AlertConstants.apiKey,
          'q': '$lat,$lon', 
          'days': 1, 
          'alerts': 'yes',
        },
      );

      if (response.statusCode == 200) {
        log('Alerts data received', name: 'AlertsAPI');

          final alertsJson = response.data['forecast']?['forecastday']?[0]?['alerts'] as List?;

        if (alertsJson == null || alertsJson.isEmpty) {
          log('No weather alerts for this location', name: 'AlertsAPI');
          return [];
        }

        final alerts = alertsJson
            .map((json) => WeatherAlert.fromJson(json))
            .toList();

        log('⚠️ Found ${alerts.length} weather alerts', name: 'AlertsAPI');
        return alerts;
      } else {
        log(
          'Failed to load alerts: ${response.statusCode}',
          name: 'AlertsAPI',
        );
        throw Exception(
          'Failed to load weather alerts: ${response.statusCode}',
        );
      }
    } catch (e) {
      log('Exception in getWeatherAlerts: $e', name: 'AlertsAPI');
      return [];
    }
  }
}