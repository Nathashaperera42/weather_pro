import 'package:weather_pro/features/alerts/data/datasources/alerts_remote_data_source.dart';
import 'package:weather_pro/features/alerts/data/models/alert_model.dart';
import 'package:weather_pro/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:weather_pro/features/weather/data/datasources/weather_remote_data_source.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  final AlertsRemoteDataSource alertsRemoteDataSource;
  final WeatherRemoteDataSource weatherRemoteDataSource;

  AlertsRepositoryImpl({
    required this.alertsRemoteDataSource,
    required this.weatherRemoteDataSource,
  });

  @override
  Future<List<WeatherAlert>> getWeatherAlerts(double lat, double lon) async {
    try {
      return await alertsRemoteDataSource.getWeatherAlerts(lat, lon);
    } catch (e) {
      print('Error fetching alerts: $e');
      return [];
    }
  }

  @override
  Future<List<WeatherAlert>> getAlertsForCity(String city) async {
    try {
  
      final weather = await weatherRemoteDataSource.getCurrentWeather(city);
      final lat = weather.coord.lat;
      final lon = weather.coord.lon;
      
     
      return await getWeatherAlerts(lat, lon);
    } catch (e) {
      print('Error fetching alerts for city: $e');
      return [];
    }
  }
}