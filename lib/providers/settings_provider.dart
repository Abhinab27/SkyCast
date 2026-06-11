import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

class SettingsProvider extends ChangeNotifier {
  final Logger logger = Logger();
  late SharedPreferences _prefs;

  // Settings keys
  static const String _temperatureUnitKey = 'temperature_unit';
  static const String _windSpeedUnitKey = 'wind_speed_unit';
  static const String _pressureUnitKey = 'pressure_unit';
  static const String _themeModeKey = 'theme_mode';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  // Default values
  String _temperatureUnit = 'C'; // C or F
  String _windSpeedUnit = 'km/h'; // km/h, mph, knots
  String _pressureUnit = 'mb'; // mb, inHg
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;

  // Getters
  String get temperatureUnit => _temperatureUnit;
  String get windSpeedUnit => _windSpeedUnit;
  String get pressureUnit => _pressureUnit;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  SettingsProvider() {
    _initializeSettings();
  }

  /// Initialize settings from SharedPreferences
  Future<void> _initializeSettings() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      
      _temperatureUnit = _prefs.getString(_temperatureUnitKey) ?? 'C';
      _windSpeedUnit = _prefs.getString(_windSpeedUnitKey) ?? 'km/h';
      _pressureUnit = _prefs.getString(_pressureUnitKey) ?? 'mb';
      _notificationsEnabled = _prefs.getBool(_notificationsEnabledKey) ?? true;
      
      final themeModeString = _prefs.getString(_themeModeKey) ?? 'system';
      _themeMode = _parseThemeMode(themeModeString);
      
      logger.i('Settings initialized');
      notifyListeners();
    } catch (e) {
      logger.e('Error initializing settings: $e');
    }
  }

  /// Set temperature unit
  Future<void> setTemperatureUnit(String unit) async {
    if (unit != 'C' && unit != 'F') return;
    
    _temperatureUnit = unit;
    await _prefs.setString(_temperatureUnitKey, unit);
    logger.i('Temperature unit changed to: $unit');
    notifyListeners();
  }

  /// Set wind speed unit
  Future<void> setWindSpeedUnit(String unit) async {
    if (!['km/h', 'mph', 'knots'].contains(unit)) return;
    
    _windSpeedUnit = unit;
    await _prefs.setString(_windSpeedUnitKey, unit);
    logger.i('Wind speed unit changed to: $unit');
    notifyListeners();
  }

  /// Set pressure unit
  Future<void> setPressureUnit(String unit) async {
    if (!['mb', 'inHg'].contains(unit)) return;
    
    _pressureUnit = unit;
    await _prefs.setString(_pressureUnitKey, unit);
    logger.i('Pressure unit changed to: $unit');
    notifyListeners();
  }

  /// Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_themeModeKey, _themeModeToString(mode));
    logger.i('Theme mode changed to: $mode');
    notifyListeners();
  }

  /// Set notifications enabled
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _prefs.setBool(_notificationsEnabledKey, enabled);
    logger.i('Notifications enabled: $enabled');
    notifyListeners();
  }

  /// Convert temperature
  double convertTemperature(double celsius) {
    if (_temperatureUnit == 'F') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  /// Convert wind speed
  double convertWindSpeed(double kmh) {
    switch (_windSpeedUnit) {
      case 'mph':
        return kmh * 0.621371;
      case 'knots':
        return kmh * 0.539957;
      default:
        return kmh;
    }
  }

  /// Convert pressure
  double convertPressure(int mb) {
    if (_pressureUnit == 'inHg') {
      return mb * 0.02953;
    }
    return mb.toDouble();
  }

  /// Parse theme mode from string
  ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Convert theme mode to string
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  /// Get temperature unit symbol
  String getTemperatureSymbol() => _temperatureUnit;

  /// Get wind speed unit symbol
  String getWindSpeedSymbol() => _windSpeedUnit;

  /// Get pressure unit symbol
  String getPressureSymbol() => _pressureUnit;

  /// Reset all settings to defaults
  Future<void> resetSettings() async {
    await _prefs.clear();
    _temperatureUnit = 'C';
    _windSpeedUnit = 'km/h';
    _pressureUnit = 'mb';
    _themeMode = ThemeMode.system;
    _notificationsEnabled = true;
    logger.i('Settings reset to defaults');
    notifyListeners();
  }
}
