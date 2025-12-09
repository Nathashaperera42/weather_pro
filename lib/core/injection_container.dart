import 'package:dio/dio.dart';
import 'package:weather_pro/core/constants/api_constants.dart';
import 'package:weather_pro/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_pro/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_pro/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_pro/features/weather/domain/usecases/get_weather.dart';
import 'package:weather_pro/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_pro/features/favorites/presentation/bloc/favorites_bloc.dart';

import 'package:weather_pro/features/alerts/data/datasources/alerts_remote_data_source.dart';
import 'package:weather_pro/features/alerts/data/repositories/alerts_repository_impl.dart';
import 'package:weather_pro/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:weather_pro/features/alerts/domain/usecases/alerts_usecases.dart';
import 'package:weather_pro/features/alerts/presentation/bloc/alerts_bloc.dart';

class DependencyInjection {
  static late Dio _dio;
  static late WeatherRemoteDataSource _weatherRemoteDataSource;
  static late AlertsRemoteDataSource _alertsRemoteDataSource; 
  static late WeatherRepository _weatherRepository;
  static late GetWeather _getWeather;
  static late GetWeatherForecast _getWeatherForecast;
  static late GetHourlyForecast _getHourlyForecast;
  static late SearchCities _searchCities;
  static late GetWeatherByLocation _getWeatherByLocation;
  
  static WeatherBloc? _weatherBloc;
  static FavoritesBloc? _favoritesBloc;
  
 
  static late AlertsRepository _alertsRepository;
  static late GetWeatherAlerts _getWeatherAlerts;
  static late GetAlertsForCity _getAlertsForCity;
  static AlertsBloc? _alertsBloc;

  static Future<void> init() async {
    
    _dio = Dio()
      ..options = BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
        },
      )
      ..interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));

   
    _weatherRemoteDataSource = WeatherRemoteDataSourceImpl(dio: _dio);
    _alertsRemoteDataSource = AlertsRemoteDataSourceImpl(dio: _dio);

  
    _weatherRepository = WeatherRepositoryImpl(
      remoteDataSource: _weatherRemoteDataSource,
    );
    
    _alertsRepository = AlertsRepositoryImpl(
      alertsRemoteDataSource: _alertsRemoteDataSource,
      weatherRemoteDataSource: _weatherRemoteDataSource,
    );

 
    _getWeather = GetWeather(_weatherRepository);
    _getWeatherForecast = GetWeatherForecast(_weatherRepository);
    _getHourlyForecast = GetHourlyForecast(_weatherRepository);
    _searchCities = SearchCities(_weatherRepository);
    _getWeatherByLocation = GetWeatherByLocation(_weatherRepository);
    
    
    _getWeatherAlerts = GetWeatherAlerts(_alertsRepository);
    _getAlertsForCity = GetAlertsForCity(_alertsRepository);
  }

  static WeatherBloc get weatherBloc {
    _weatherBloc ??= WeatherBloc(
      getWeather: _getWeather,
      getWeatherForecast: _getWeatherForecast,
      getHourlyForecast: _getHourlyForecast,
      searchCities: _searchCities,
      getWeatherByLocation: _getWeatherByLocation,
    );
    return _weatherBloc!;
  }

  static FavoritesBloc get favoritesBloc {
    _favoritesBloc ??= FavoritesBloc();
    return _favoritesBloc!;
  }

  static AlertsBloc get alertsBloc {
    _alertsBloc ??= AlertsBloc(
      getWeatherAlerts: _getWeatherAlerts,
      getAlertsForCity: _getAlertsForCity,
    );
    return _alertsBloc!;
  }

  static void reset() {
    _weatherBloc?.close();
    _weatherBloc = null;
    _favoritesBloc?.close();
    _favoritesBloc = null;
    _alertsBloc?.close();
    _alertsBloc = null;
  }
}