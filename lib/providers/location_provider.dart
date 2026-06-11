import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:skycast/services/location_service.dart';
import 'package:skycast/services/weather_service.dart';
import 'package:logger/logger.dart';

class LocationProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  late final LocationService _locationService;
  final Logger logger = Logger();

  Position? _currentLocation;
  String _currentLocationName = 'Getting location...';
  bool _isLoadingLocation = false;
  String? _locationError;
  bool _locationPermissionGranted = false;

  // Getters
  Position? get currentLocation => _currentLocation;
  String get currentLocationName => _currentLocationName;
  bool get isLoadingLocation => _isLoadingLocation;
  String? get locationError => _locationError;
  bool get locationPermissionGranted => _locationPermissionGranted;

  LocationProvider() {
    _locationService = LocationService(weatherService: _weatherService);
    _initializeLocation();
  }

  /// Initialize location on startup
  Future<void> _initializeLocation() async {
    await getCurrentLocation();
  }

  /// Get current device location
  Future<void> getCurrentLocation() async {
    try {
      _isLoadingLocation = true;
      _locationError = null;
      notifyListeners();

      // Check if location services are enabled
      final isEnabled = await _locationService.isLocationServiceEnabled();
      if (!isEnabled) {
        _locationError = 'Location services are disabled';
        _isLoadingLocation = false;
        notifyListeners();
        return;
      }

      // Request permission and get location
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        _currentLocation = position;

        // Get location name
        _currentLocationName = await _locationService.getLocationName(
          latitude: position.latitude,
          longitude: position.longitude,
        );

        _locationPermissionGranted = true;
        logger.i('Location obtained: $_currentLocationName');
      } else {
        _locationError = 'Unable to get current location';
        _currentLocationName = 'Location unavailable';
      }

      _isLoadingLocation = false;
      notifyListeners();
    } catch (e) {
      logger.e('Error getting current location: $e');
      _locationError = e.toString();
      _isLoadingLocation = false;
      notifyListeners();
    }
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      final granted = await _locationService.requestLocationPermission();
      _locationPermissionGranted = granted;
      notifyListeners();
      return granted;
    } catch (e) {
      logger.e('Error requesting location permission: $e');
      return false;
    }
  }

  /// Open location settings
  Future<void> openLocationSettings() async {
    try {
      await _locationService.openLocationSettings();
    } catch (e) {
      logger.e('Error opening location settings: $e');
    }
  }

  /// Clear location error
  void clearLocationError() {
    _locationError = null;
    notifyListeners();
  }
}
