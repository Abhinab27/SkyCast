import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:skycast/services/weather_service.dart';

class LocationService {
  final Logger logger = Logger();
  final WeatherService weatherService;

  LocationService({required this.weatherService});

  /// Check and request location permissions
  Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.whileInUse || 
               result == LocationPermission.always;
      } else if (permission == LocationPermission.deniedForever) {
        logger.w('Location permission permanently denied');
        return false;
      }
      
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      logger.e('Error requesting location permission: $e');
      return false;
    }
  }

  /// Get current device location
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        logger.w('Location permission not granted');
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      logger.i('Got current location: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      logger.e('Error getting current location: $e');
      return null;
    }
  }

  /// Get location name from coordinates
  Future<String> getLocationName({
    required double latitude,
    required double longitude,
  }) async {
    try {
      return await weatherService.reverseGeocode(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (e) {
      logger.e('Error getting location name: $e');
      return 'Unknown Location';
    }
  }

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      logger.e('Error checking location service: $e');
      return false;
    }
  }

  /// Open location settings
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      logger.e('Error opening location settings: $e');
      return false;
    }
  }

  /// Calculate distance between two coordinates
  double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}
