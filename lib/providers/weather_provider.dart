import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:skycast/models/weather_model.dart';
import 'package:skycast/services/weather_service.dart';
import 'package:logger/logger.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final Logger logger = Logger();

  WeatherData? _currentWeather;
  List<ForecastDay> _forecast = [];
  List<HourlyForecast> _hourlyForecast = [];
  
  bool _isLoading = false;
  String? _error;
  
  double? _currentLatitude;
  double? _currentLongitude;
  String _currentLocationName = 'Current Location';

  // Getters
  WeatherData? get currentWeather => _currentWeather;
  List<ForecastDay> get forecast => _forecast;
  List<HourlyForecast> get hourlyForecast => _hourlyForecast;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double? get currentLatitude => _currentLatitude;
  double? get currentLongitude => _currentLongitude;
  String get currentLocationName => _currentLocationName;

  /// Update location and fetch weather data
  void updateLocation(
    Position? position,
    String? locationName,
  ) {
    if (position == null) return;
    
    // Only update and fetch if the location has actually changed
    if (_currentLatitude == position.latitude && 
        _currentLongitude == position.longitude &&
        _currentLocationName == locationName) {
      return;
    }

    _currentLatitude = position.latitude;
    _currentLongitude = position.longitude;
    _currentLocationName = locationName ?? 'Current Location';

    // Use microtask to avoid "setState() called during build" error
    Future.microtask(() => fetchWeather());
  }

  /// Fetch current weather and forecast
  Future<void> fetchWeather() async {
    if (_currentLatitude == null || _currentLongitude == null) {
      _error = 'Location not available';
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Fetch current weather
      final weather = await _weatherService.getCurrentWeather(
        latitude: _currentLatitude!,
        longitude: _currentLongitude!,
        locationName: _currentLocationName,
      );

      if (weather != null) {
        _currentWeather = weather;
      }

      // Fetch forecast
      final forecastData = await _weatherService.getForecast(
        latitude: _currentLatitude!,
        longitude: _currentLongitude!,
      );
      _forecast = forecastData;

      // Fetch hourly forecast
      final hourlyData = await _weatherService.getHourlyForecast(
        latitude: _currentLatitude!,
        longitude: _currentLongitude!,
      );
      _hourlyForecast = hourlyData;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      logger.e('Error fetching weather: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search for locations
  Future<List<LocationData>> searchLocations(String query) async {
    try {
      return await _weatherService.searchLocations(query);
    } catch (e) {
      logger.e('Error searching locations: $e');
      return [];
    }
  }

  /// Set weather for a specific location
  Future<void> setWeatherForLocation({
    required LocationData location,
  }) async {
    _currentLatitude = location.latitude;
    _currentLongitude = location.longitude;
    _currentLocationName = location.getDisplayName();

    await fetchWeather();
  }

  /// Refresh weather data
  Future<void> refreshWeather() async {
    await fetchWeather();
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
