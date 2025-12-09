import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:weather_pro/features/alerts/domain/usecases/alerts_usecases.dart';
import 'package:weather_pro/features/alerts/data/models/alert_model.dart';

part 'alerts_event.dart';
part 'alerts_state.dart';

class AlertsBloc extends Bloc<AlertsEvent, AlertsState> {
  final GetWeatherAlerts getWeatherAlerts;
  final GetAlertsForCity getAlertsForCity;

  AlertsBloc({
    required this.getWeatherAlerts,
    required this.getAlertsForCity,
  }) : super(AlertsInitial()) {
    on<FetchWeatherAlerts>((event, emit) async {
      emit(AlertsLoading());
      try {
        final alerts = await getWeatherAlerts(event.lat, event.lon);
        emit(AlertsLoaded(alerts: alerts));
      } catch (e) {
        emit(AlertsError(message: e.toString()));
      }
    });

    on<FetchAlertsForCity>((event, emit) async {
      emit(AlertsLoading());
      try {
        final alerts = await getAlertsForCity(event.city);
        emit(AlertsLoaded(alerts: alerts));
      } catch (e) {
        emit(AlertsError(message: e.toString()));
      }
    });
  }
}