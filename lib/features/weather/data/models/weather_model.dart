import 'dart:convert';
import 'package:intl/intl.dart';

class WeatherModel {
  final Coord coord;
  final List<Weather> weather;
  final Main main;
  final int visibility;
  final Wind wind;
  final Clouds clouds;
  final int dt;
  final Sys sys;
  final String name;
  final int? timezone;

  WeatherModel({
    required this.coord,
    required this.weather,
    required this.main,
    required this.visibility,
    required this.wind,
    required this.clouds,
    required this.dt,
    required this.sys,
    required this.name,
    this.timezone,
  });

  factory WeatherModel.fromRawJson(String str) =>
      WeatherModel.fromJson(json.decode(str));

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    try {
      // Handle the dt timestamp - it's in seconds, not milliseconds
      int dtValue = json["dt"] ?? 0;
      
      return WeatherModel(
        coord: Coord.fromJson(json["coord"] ?? {}),
        weather: json["weather"] != null
            ? List<Weather>.from(
                (json["weather"] as List).map((x) => Weather.fromJson(x)))
            : [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
        main: Main.fromJson(json["main"] ?? {}),
        visibility: json["visibility"] ?? 10000,
        wind: Wind.fromJson(json["wind"] ?? {}),
        clouds: Clouds.fromJson(json["clouds"] ?? {"all": 0}),
        dt: dtValue, // Keep as seconds
        sys: Sys.fromJson(json["sys"] ?? {}),
        name: json["name"] ?? "Unknown City",
        timezone: json["timezone"],
      );
    } catch (e) {
      print('Error parsing WeatherModel: $e');
      print('JSON that caused error: $json');
      // Return a default model in case of parsing error
      final now = DateTime.now();
      return WeatherModel(
        coord: Coord(lon: 0.0, lat: 0.0),
        weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
        main: Main(
          temp: 20.0,
          feelsLike: 22.0,
          tempMin: 18.0,
          tempMax: 25.0,
          pressure: 1013,
          humidity: 65,
        ),
        visibility: 10000,
        wind: Wind(speed: 0.0, deg: 0),
        clouds: Clouds(all: 0),
        dt: now.millisecondsSinceEpoch ~/ 1000, // Convert to seconds
        sys: Sys(country: "Unknown", sunrise: 0, sunset: 0),
        name: "Unknown City",
      );
    }
  }

  Map<String, dynamic> toJson() => {
        "coord": coord.toJson(),
        "weather": List<dynamic>.from(weather.map((x) => x.toJson())),
        "main": main.toJson(),
        "visibility": visibility,
        "wind": wind.toJson(),
        "clouds": clouds.toJson(),
        "dt": dt,
        "sys": sys.toJson(),
        "name": name,
        "timezone": timezone,
      };

  // Helper methods for display
  String get displayDescription {
    if (weather.isEmpty) return 'Unknown';
    return weather.first.description;
  }

  String get displayTemp {
    return '${main.temp.toStringAsFixed(1)}°';
  }

  DateTime get dateTime {
    // dt is in seconds, multiply by 1000 to get milliseconds
    return DateTime.fromMillisecondsSinceEpoch(dt * 1000);
  }

  String get dayName {
    final date = dateTime;
    final today = DateTime.now();
    
    if (date.year == today.year && 
        date.month == today.month && 
        date.day == today.day) {
      return 'Today';
    }
    
    return DateFormat('EEE').format(date);
  }

  String get shortDayName {
    final date = dateTime;
    final today = DateTime.now();
    
    if (date.year == today.year && 
        date.month == today.month && 
        date.day == today.day) {
      return 'Today';
    }
    
    return DateFormat('E').format(date);
  }

  String get formattedDate {
    return DateFormat('MMM d').format(dateTime);
  }
}

class Coord {
  final double lon;
  final double lat;

  Coord({
    required this.lon,
    required this.lat,
  });

  factory Coord.fromJson(Map<String, dynamic> json) => Coord(
        lon: json["lon"]?.toDouble() ?? 0.0,
        lat: json["lat"]?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        "lon": lon,
        "lat": lat,
      };
}

class Weather {
  final int id;
  final String main;
  final String description;
  final String icon;

  Weather({
    required this.id,
    required this.main,
    required this.description,
    required this.icon,
  });

  factory Weather.fromJson(Map<String, dynamic> json) => Weather(
        id: json["id"] ?? 800,
        main: json["main"] ?? "Clear",
        description: json["description"] ?? "clear sky",
        icon: json["icon"] ?? "01d",
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "main": main,
        "description": description,
        "icon": icon,
      };
}

class Main {
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final int? seaLevel;
  final int? grndLevel;

  Main({
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    this.seaLevel,
    this.grndLevel,
  });

  factory Main.fromJson(Map<String, dynamic> json) => Main(
        temp: (json["temp"] as num?)?.toDouble() ?? 20.0,
        feelsLike: (json["feels_like"] as num?)?.toDouble() ?? 22.0,
        tempMin: (json["temp_min"] as num?)?.toDouble() ?? 18.0,
        tempMax: (json["temp_max"] as num?)?.toDouble() ?? 25.0,
        pressure: json["pressure"] ?? 1013,
        humidity: json["humidity"] ?? 65,
        seaLevel: json["sea_level"],
        grndLevel: json["grnd_level"],
      );

  Map<String, dynamic> toJson() => {
        "temp": temp,
        "feels_like": feelsLike,
        "temp_min": tempMin,
        "temp_max": tempMax,
        "pressure": pressure,
        "humidity": humidity,
        "sea_level": seaLevel,
        "grnd_level": grndLevel,
      };
}

class Wind {
  final double speed;
  final int deg;
  final double? gust;

  Wind({
    required this.speed,
    required this.deg,
    this.gust,
  });

  factory Wind.fromJson(Map<String, dynamic> json) => Wind(
        speed: (json["speed"] as num?)?.toDouble() ?? 0.0,
        deg: json["deg"] ?? 0,
        gust: (json["gust"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "speed": speed,
        "deg": deg,
        "gust": gust,
      };
}

class Clouds {
  final int all;

  Clouds({
    required this.all,
  });

  factory Clouds.fromJson(Map<String, dynamic> json) => Clouds(
        all: json["all"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "all": all,
      };
}

class Sys {
  final String country;
  final int sunrise;
  final int sunset;

  Sys({
    required this.country,
    required this.sunrise,
    required this.sunset,
  });

  factory Sys.fromJson(Map<String, dynamic> json) {
    // For forecast data, sys might only have 'pod' field
    // For current weather, it has 'country', 'sunrise', 'sunset'
    if (json.containsKey('pod')) {
      // This is forecast data
      return Sys(
        country: "Unknown",
        sunrise: 0,
        sunset: 0,
      );
    } else {
      // This is current weather data
      return Sys(
        country: json["country"]?.toString() ?? "Unknown",
        sunrise: json["sunrise"] ?? 0,
        sunset: json["sunset"] ?? 0,
      );
    }
  }

  Map<String, dynamic> toJson() => {
    "country": country,
    "sunrise": sunrise,
    "sunset": sunset,
  };
}