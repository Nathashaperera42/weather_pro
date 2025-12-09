part of 'alerts_bloc.dart';

abstract class AlertsEvent extends Equatable {
  const AlertsEvent();

  @override
  List<Object> get props => [];
}

class FetchWeatherAlerts extends AlertsEvent {
  final double lat;
  final double lon;

  const FetchWeatherAlerts({required this.lat, required this.lon});

  @override
  List<Object> get props => [lat, lon];
}

class FetchAlertsForCity extends AlertsEvent {
  final String city;

  const FetchAlertsForCity(this.city);

  @override
  List<Object> get props => [city];
}