import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_pro/core/injection_container.dart';
import 'package:weather_pro/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_pro/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:weather_pro/features/alerts/presentation/bloc/alerts_bloc.dart';
import 'package:weather_pro/features/home/presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DependencyInjection.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WeatherBloc>(
          create: (context) => DependencyInjection.weatherBloc,
        ),
        BlocProvider<FavoritesBloc>(
          create: (context) => DependencyInjection.favoritesBloc,
        ),
        BlocProvider<AlertsBloc>(
          create: (context) => DependencyInjection.alertsBloc,
        ),
      ],
      child: MaterialApp(
        title: 'Weather Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Inter',
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}