import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'dart:convert';
import 'package:skycast/models/weather_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherService {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String geoBaseUrl = 'https://api.openweathermap.org/geo/1.0';
  
  final String apiKey;
  final Logger logger = Logger();

  WeatherService({String? apiKey}) 
    : apiKey = apiKey ?? dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  /// Fetch current weather for a given latitude and longitude
  Future<WeatherData?> getCurrentWeather({
    required double latitude,
    required double longitude,
    required String locationName,
    String units = 'metric',
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/weather?lat=$latitude&lon=$longitude&units=$units&appid=$apiKey',
      );

      logger.i('Fetching current weather from: $url');
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Weather API request timed out'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final weatherData = WeatherData.fromJson(json, locationName);
        logger.i('Successfully fetched weather data for $locationName');
        return weatherData;
      } else if (response.statusCode == 401) {
        logger.e('Invalid API key');
        throw Exception('Invalid API key. Please check your configuration.');
      } else if (response.statusCode == 404) {
        logger.e('Location not found');
        throw Exception('Location not found');
      } else {
        logger.e('API error: ${response.statusCode}');
        throw Exception('Failed to fetch weather data: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching current weather: $e');
      rethrow;
    }
  }

  /// Fetch 5-day forecast for a given latitude and longitude
  Future<List<ForecastDay>> getForecast({
    required double latitude,
    required double longitude,
    String units = 'metric',
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/forecast?lat=$latitude&lon=$longitude&units=$units&appid=$apiKey',
      );

      logger.i('Fetching forecast from: $url');
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Forecast API request timed out'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final list = json['list'] as List<dynamic>;
        
        // Group forecasts by day and get daily high/low
        final Map<String, ForecastDay> dailyForecasts = {};
        
        for (var item in list) {
          final forecast = ForecastDay.fromJson(item as Map<String, dynamic>);
          final dateKey = forecast.getFormattedDate();
          
          if (!dailyForecasts.containsKey(dateKey)) {
            dailyForecasts[dateKey] = forecast;
          } else {
            final existing = dailyForecasts[dateKey]!;
            dailyForecasts[dateKey] = ForecastDay(
              date: forecast.date,
              highTemp: forecast.highTemp > existing.highTemp ? forecast.highTemp : existing.highTemp,
              lowTemp: forecast.lowTemp < existing.lowTemp ? forecast.lowTemp : existing.lowTemp,
              condition: forecast.condition,
              icon: forecast.icon,
              precipitationProb: (forecast.precipitationProb + existing.precipitationProb) ~/ 2,
              windSpeed: (forecast.windSpeed + existing.windSpeed) / 2,
              humidity: (forecast.humidity + existing.humidity) ~/ 2,
            );
          }
        }
        
        logger.i('Successfully fetched forecast data');
        return dailyForecasts.values.toList().take(5).toList();
      } else {
        logger.e('Forecast API error: ${response.statusCode}');
        throw Exception('Failed to fetch forecast: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching forecast: $e');
      rethrow;
    }
  }

  /// Fetch hourly forecast for the next 24 hours
  Future<List<HourlyForecast>> getHourlyForecast({
    required double latitude,
    required double longitude,
    String units = 'metric',
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/forecast?lat=$latitude&lon=$longitude&units=$units&appid=$apiKey',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Hourly forecast API request timed out'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final list = json['list'] as List<dynamic>;
        
        final now = DateTime.now();
        final next24Hours = now.add(const Duration(hours: 24));
        
        final hourlyForecasts = list
            .map((item) => HourlyForecast.fromJson(item as Map<String, dynamic>))
            .where((forecast) => 
              forecast.dateTime.isAfter(now) && 
              forecast.dateTime.isBefore(next24Hours)
            )
            .toList();
        
        logger.i('Successfully fetched hourly forecast data');
        return hourlyForecasts;
      } else {
        throw Exception('Failed to fetch hourly forecast: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching hourly forecast: $e');
      rethrow;
    }
  }

  /// Search for locations by name
  Future<List<LocationData>> searchLocations(String query) async {
    try {
      final url = Uri.parse(
        '$geoBaseUrl/direct?q=$query&limit=5&appid=$apiKey',
      );

      logger.i('Searching locations for: $query');
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Location search request timed out'),
      );

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final locations = list
            .map((item) => LocationData.fromJson(item as Map<String, dynamic>))
            .toList();
        
        logger.i('Found ${locations.length} locations for "$query"');
        return locations;
      } else {
        throw Exception('Failed to search locations: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error searching locations: $e');
      rethrow;
    }
  }

  /// Get UV Index for a location
  Future<int> getUVIndex({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/uvi?lat=$latitude&lon=$longitude&appid=$apiKey',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('UV Index API request timed out'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['value'] as num).toInt();
      } else {
        logger.w('Failed to fetch UV Index: ${response.statusCode}');
        return 0;
      }
    } catch (e) {
      logger.e('Error fetching UV Index: $e');
      return 0;
    }
  }

  /// Reverse geocode coordinates to get location name
  Future<String> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$geoBaseUrl/reverse?lat=$latitude&lon=$longitude&limit=1&appid=$apiKey',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Reverse geocode request timed out'),
      );

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        if (list.isNotEmpty) {
          final location = LocationData.fromJson(list[0] as Map<String, dynamic>);
          return location.getDisplayName();
        }
      }
      return 'Unknown Location';
    } catch (e) {
      logger.e('Error reverse geocoding: $e');
      return 'Unknown Location';
    }
  }
}
