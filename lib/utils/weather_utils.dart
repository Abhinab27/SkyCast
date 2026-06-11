import 'package:flutter/material.dart';

class WeatherUtils {
  /// Get Material Design icon for weather condition
  static IconData getWeatherIcon(String condition) {
    final conditionLower = condition.toLowerCase();

    if (conditionLower.contains('clear') || conditionLower.contains('sunny')) {
      return Icons.wb_sunny;
    } else if (conditionLower.contains('cloud')) {
      return Icons.wb_cloudy;
    } else if (conditionLower.contains('rain')) {
      return Icons.cloud_queue;
    } else if (conditionLower.contains('thunder') || conditionLower.contains('storm')) {
      return Icons.flash_on;
    } else if (conditionLower.contains('snow')) {
      return Icons.ac_unit;
    } else if (conditionLower.contains('wind')) {
      return Icons.air;
    } else if (conditionLower.contains('fog') || conditionLower.contains('mist')) {
      return Icons.cloud;
    } else if (conditionLower.contains('drizzle')) {
      return Icons.grain;
    }

    return Icons.wb_sunny;
  }

  /// Get color for weather condition
  static Color getWeatherColor(String condition) {
    final conditionLower = condition.toLowerCase();

    if (conditionLower.contains('clear') || conditionLower.contains('sunny')) {
      return const Color(0xFFFDB813);
    } else if (conditionLower.contains('cloud')) {
      return const Color(0xFFA0A0A0);
    } else if (conditionLower.contains('rain')) {
      return const Color(0xFF4A90E2);
    } else if (conditionLower.contains('thunder') || conditionLower.contains('storm')) {
      return const Color(0xFF2C3E50);
    } else if (conditionLower.contains('snow')) {
      return const Color(0xFFE8F4F8);
    }

    return const Color(0xFF0a7ea4);
  }

  /// Get weather description
  static String getWeatherDescription(String condition) {
    final conditionLower = condition.toLowerCase();

    if (conditionLower.contains('clear') || conditionLower.contains('sunny')) {
      return 'Clear skies';
    } else if (conditionLower.contains('cloud')) {
      return 'Cloudy';
    } else if (conditionLower.contains('rain')) {
      return 'Rainy';
    } else if (conditionLower.contains('thunder') || conditionLower.contains('storm')) {
      return 'Thunderstorm';
    } else if (conditionLower.contains('snow')) {
      return 'Snowy';
    } else if (conditionLower.contains('wind')) {
      return 'Windy';
    } else if (conditionLower.contains('fog') || conditionLower.contains('mist')) {
      return 'Foggy';
    } else if (conditionLower.contains('drizzle')) {
      return 'Drizzle';
    }

    return condition;
  }

  /// Get UV index description
  static String getUVIndexDescription(int uvIndex) {
    if (uvIndex < 3) {
      return 'Low';
    } else if (uvIndex < 6) {
      return 'Moderate';
    } else if (uvIndex < 8) {
      return 'High';
    } else if (uvIndex < 11) {
      return 'Very High';
    } else {
      return 'Extreme';
    }
  }

  /// Get wind speed description
  static String getWindSpeedDescription(double windSpeed) {
    if (windSpeed < 2) {
      return 'Calm';
    } else if (windSpeed < 5) {
      return 'Light breeze';
    } else if (windSpeed < 11) {
      return 'Gentle breeze';
    } else if (windSpeed < 20) {
      return 'Moderate wind';
    } else if (windSpeed < 29) {
      return 'Fresh wind';
    } else if (windSpeed < 39) {
      return 'Strong wind';
    } else if (windSpeed < 47) {
      return 'Gale';
    } else {
      return 'Storm';
    }
  }

  /// Get humidity description
  static String getHumidityDescription(int humidity) {
    if (humidity < 30) {
      return 'Dry';
    } else if (humidity < 60) {
      return 'Comfortable';
    } else if (humidity < 80) {
      return 'Humid';
    } else {
      return 'Very Humid';
    }
  }

  /// Get visibility description
  static String getVisibilityDescription(double visibility) {
    if (visibility < 1) {
      return 'Very Poor';
    } else if (visibility < 4) {
      return 'Poor';
    } else if (visibility < 10) {
      return 'Moderate';
    } else if (visibility < 20) {
      return 'Good';
    } else {
      return 'Excellent';
    }
  }

  /// Format temperature with unit
  static String formatTemperature(double temp, String unit) {
    return '${temp.toStringAsFixed(1)}°$unit';
  }

  /// Format wind speed with unit
  static String formatWindSpeed(double speed, String unit) {
    return '${speed.toStringAsFixed(1)} $unit';
  }

  /// Format pressure with unit
  static String formatPressure(double pressure, String unit) {
    return '${pressure.toStringAsFixed(1)} $unit';
  }
}
