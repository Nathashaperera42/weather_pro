import 'package:weather_pro/features/alerts/data/models/alert_model.dart';

abstract class AlertsRepository {
  Future<List<WeatherAlert>> getWeatherAlerts(double lat, double lon);
  Future<List<WeatherAlert>> getAlertsForCity(String city);
 
}