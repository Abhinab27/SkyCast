import 'package:intl/intl.dart';

class WeatherData {
  final double temperature;
  final double feelsLike;
  final String condition;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int windDegree;
  final int uvIndex;
  final double visibility;
  final int pressure;
  final String location;
  final DateTime lastUpdated;
  final double latitude;
  final double longitude;

  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.windDegree,
    required this.uvIndex,
    required this.visibility,
    required this.pressure,
    required this.location,
    required this.lastUpdated,
    required this.latitude,
    required this.longitude,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json, String locationName) {
    return WeatherData(
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      condition: json['weather'][0]['main'] as String,
      icon: json['weather'][0]['icon'] as String,
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      windDegree: json['wind']['deg'] as int? ?? 0,
      uvIndex: 0, // Will be fetched from UV Index API
      visibility: ((json['visibility'] as int) / 1000).toDouble(),
      pressure: json['main']['pressure'] as int,
      location: locationName,
      lastUpdated: DateTime.now(),
      latitude: (json['coord']['lat'] as num).toDouble(),
      longitude: (json['coord']['lon'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'feelsLike': feelsLike,
    'condition': condition,
    'icon': icon,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'windDegree': windDegree,
    'uvIndex': uvIndex,
    'visibility': visibility,
    'pressure': pressure,
    'location': location,
    'lastUpdated': lastUpdated.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
  };

  String getWindDirection() {
    final directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', 'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'];
    final index = ((windDegree + 11.25) / 22.5).toInt() % 16;
    return directions[index];
  }

  String getFormattedTime() {
    return DateFormat('HH:mm').format(lastUpdated);
  }
}

class ForecastDay {
  final String date;
  final double highTemp;
  final double lowTemp;
  final String condition;
  final String icon;
  final int precipitationProb;
  final double windSpeed;
  final int humidity;

  ForecastDay({
    required this.date,
    required this.highTemp,
    required this.lowTemp,
    required this.condition,
    required this.icon,
    required this.precipitationProb,
    required this.windSpeed,
    required this.humidity,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: json['dt_txt'] as String,
      highTemp: (json['main']['temp_max'] as num).toDouble(),
      lowTemp: (json['main']['temp_min'] as num).toDouble(),
      condition: json['weather'][0]['main'] as String,
      icon: json['weather'][0]['icon'] as String,
      precipitationProb: ((json['pop'] as num) * 100).toInt(),
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
    );
  }

  String getFormattedDate() {
    final dateTime = DateTime.parse(date);
    return DateFormat('EEE, MMM d').format(dateTime);
  }

  String getFormattedTime() {
    final dateTime = DateTime.parse(date);
    return DateFormat('HH:mm').format(dateTime);
  }
}

class HourlyForecast {
  final DateTime dateTime;
  final double temperature;
  final String condition;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int precipitationProb;

  HourlyForecast({
    required this.dateTime,
    required this.temperature,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.precipitationProb,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      dateTime: DateTime.parse(json['dt_txt'] as String),
      temperature: (json['main']['temp'] as num).toDouble(),
      condition: json['weather'][0]['main'] as String,
      icon: json['weather'][0]['icon'] as String,
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      precipitationProb: ((json['pop'] as num) * 100).toInt(),
    );
  }

  String getFormattedTime() {
    return DateFormat('HH:mm').format(dateTime);
  }

  String getFormattedDate() {
    return DateFormat('MMM d').format(dateTime);
  }
}

class LocationData {
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String state;

  LocationData({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    required this.state,
  });

  String getDisplayName() {
    if (state.isNotEmpty) {
      return '$name, $state, $country';
    }
    return '$name, $country';
  }

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      name: json['name'] as String,
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lon'] as num).toDouble(),
      country: json['country'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }
}
