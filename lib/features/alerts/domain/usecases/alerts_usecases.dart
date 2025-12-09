import 'package:weather_pro/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:weather_pro/features/alerts/data/models/alert_model.dart';

class GetWeatherAlerts {
  final AlertsRepository repository;

  GetWeatherAlerts(this.repository);

  Future<List<WeatherAlert>> call(double lat, double lon) async {
    return await repository.getWeatherAlerts(lat, lon);
  }
}

class GetAlertsForCity {
  final AlertsRepository repository;

  GetAlertsForCity(this.repository);

  Future<List<WeatherAlert>> call(String city) async {
    return await repository.getAlertsForCity(city);
  }
}