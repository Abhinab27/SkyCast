# WeatherPro Forecast - Architecture & Design Documentation

## 🏛️ Architecture Overview

The Weather Forecast application follows a **layered architecture** pattern with clear separation of concerns. This design ensures scalability, testability, and maintainability.

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                   │
│  (Screens, Widgets, UI Components)                      │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                   State Management                      │
│  (Provider, ChangeNotifier)                             │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                   Business Logic                        │
│  (Services, Models, Utilities)                          │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                   Data Layer                            │
│  (APIs, Local Storage, Caching)                         │
└─────────────────────────────────────────────────────────┘
```

## 📦 Layer Breakdown

### 1. Presentation Layer

**Location**: `lib/screens/`, `lib/widgets/`

**Responsibility**: Display data to users and capture user interactions

**Components**:
- **Screens**: Full-page views (HomeScreen, SettingsScreen)
- **Widgets**: Reusable UI components (CurrentWeatherWidget, ForecastWidget)
- **Theme**: Material Design configuration (AppTheme)

**Key Principles**:
- Widgets are stateless when possible
- UI logic is minimal; business logic lives in providers
- Responsive design using MediaQuery and layout builders

### 2. State Management Layer

**Location**: `lib/providers/`

**Responsibility**: Manage application state and notify listeners of changes

**Providers**:

#### WeatherProvider
- Manages current weather and forecast data
- Handles weather API calls
- Provides weather search functionality
- Notifies UI of data changes

```dart
class WeatherProvider extends ChangeNotifier {
  WeatherData? _currentWeather;
  List<ForecastDay> _forecast = [];
  bool _isLoading = false;
  String? _error;
  
  Future<void> fetchWeather() { ... }
  Future<void> setWeatherForLocation() { ... }
  Future<void> refreshWeather() { ... }
}
```

#### LocationProvider
- Manages user's current location
- Handles location permissions
- Provides location name resolution
- Manages location service state

```dart
class LocationProvider extends ChangeNotifier {
  Position? _currentLocation;
  String _currentLocationName = '';
  bool _isLoadingLocation = false;
  
  Future<void> getCurrentLocation() { ... }
  Future<bool> requestLocationPermission() { ... }
}
```

#### SettingsProvider
- Manages user preferences
- Handles unit conversions
- Persists settings to SharedPreferences
- Provides theme management

```dart
class SettingsProvider extends ChangeNotifier {
  String _temperatureUnit = 'C';
  String _windSpeedUnit = 'km/h';
  String _pressureUnit = 'mb';
  ThemeMode _themeMode = ThemeMode.system;
  
  double convertTemperature(double celsius) { ... }
  double convertWindSpeed(double kmh) { ... }
  double convertPressure(int mb) { ... }
}
```

### 3. Business Logic Layer

**Location**: `lib/services/`, `lib/models/`, `lib/utils/`

**Responsibility**: Implement business rules and data transformation

#### Services

**WeatherService**
- Encapsulates all OpenWeatherMap API calls
- Handles HTTP requests and responses
- Manages API errors and retries
- Provides data transformation

```dart
class WeatherService {
  Future<WeatherData?> getCurrentWeather() { ... }
  Future<List<ForecastDay>> getForecast() { ... }
  Future<List<HourlyForecast>> getHourlyForecast() { ... }
  Future<List<LocationData>> searchLocations() { ... }
  Future<int> getUVIndex() { ... }
}
```

**LocationService**
- Handles geolocation requests
- Manages location permissions
- Provides reverse geocoding

```dart
class LocationService {
  Future<bool> requestLocationPermission() { ... }
  Future<Position?> getCurrentLocation() { ... }
  Future<String> getLocationName() { ... }
  Future<bool> isLocationServiceEnabled() { ... }
}
```

#### Models

Type-safe data classes with JSON serialization:

```dart
class WeatherData {
  final double temperature;
  final String condition;
  final int humidity;
  // ... other properties
  
  factory WeatherData.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
}
```

#### Utilities

Helper functions for common operations:

```dart
class WeatherUtils {
  static IconData getWeatherIcon(String condition) { ... }
  static Color getWeatherColor(String condition) { ... }
  static String getUVIndexDescription(int uvIndex) { ... }
  static String formatTemperature(double temp, String unit) { ... }
}
```

### 4. Data Layer

**Location**: API calls, local storage

**Responsibility**: Fetch and persist data

**Data Sources**:
- **Remote**: OpenWeatherMap REST API
- **Local**: SharedPreferences for settings, SQLite for caching (optional)

**Data Flow**:
```
API Response → JSON Parsing → Model Creation → Provider Update → UI Rebuild
```

## 🔄 Data Flow

### Weather Fetching Flow

```
1. User opens app / pulls to refresh
   ↓
2. LocationProvider gets current location
   ↓
3. WeatherProvider receives location update
   ↓
4. WeatherService makes API calls:
   - getCurrentWeather()
   - getForecast()
   - getHourlyForecast()
   ↓
5. API responses parsed into models
   ↓
6. WeatherProvider updates state
   ↓
7. UI widgets rebuild with new data
```

### Location Search Flow

```
1. User enters search query
   ↓
2. WeatherProvider.searchLocations() called
   ↓
3. WeatherService.searchLocations() makes API call
   ↓
4. Results parsed into LocationData models
   ↓
5. Results displayed in bottom sheet
   ↓
6. User selects location
   ↓
7. WeatherProvider.setWeatherForLocation() called
   ↓
8. Weather data fetched for new location
   ↓
9. UI updates with new weather
```

## 🎯 Design Patterns Used

### 1. Provider Pattern
- **Purpose**: State management and dependency injection
- **Implementation**: `ChangeNotifier` with `Provider` widget
- **Benefits**: Clean separation, easy testing, efficient rebuilds

### 2. Repository Pattern
- **Purpose**: Abstract data sources
- **Implementation**: Services (WeatherService, LocationService)
- **Benefits**: Easy to mock, swap implementations

### 3. Model/ViewModel Pattern
- **Purpose**: Data transformation and presentation logic
- **Implementation**: Models with factory constructors
- **Benefits**: Type safety, reusability

### 4. Singleton Pattern
- **Purpose**: Single instance of services
- **Implementation**: Lazy initialization in providers
- **Benefits**: Resource efficiency, consistent state

### 5. Builder Pattern
- **Purpose**: Complex object construction
- **Implementation**: Factory constructors in models
- **Benefits**: Flexible, readable initialization

## 🔌 Dependency Injection

Dependencies are injected through:

1. **Constructor Injection**
   ```dart
   LocationService({required this.weatherService});
   ```

2. **Provider Injection**
   ```dart
   context.read<WeatherProvider>().fetchWeather();
   ```

3. **Service Locator** (optional, using GetIt)
   ```dart
   final weatherService = GetIt.instance<WeatherService>();
   ```

## 🧪 Testability

The architecture supports easy testing:

### Unit Testing Services
```dart
test('getCurrentWeather returns WeatherData', () async {
  final service = WeatherService(apiKey: 'test-key');
  final weather = await service.getCurrentWeather(
    latitude: 0.0,
    longitude: 0.0,
    locationName: 'Test',
  );
  expect(weather, isNotNull);
});
```

### Mocking Services
```dart
class MockWeatherService extends Mock implements WeatherService {}

final mockService = MockWeatherService();
when(mockService.getCurrentWeather(...)).thenAnswer((_) async => mockWeather);
```

### Testing Providers
```dart
testWidgets('WeatherProvider updates on fetchWeather', (WidgetTester tester) async {
  final provider = WeatherProvider();
  await provider.fetchWeather();
  expect(provider.currentWeather, isNotNull);
});
```

## 🔒 Error Handling Strategy

### Error Types

1. **Network Errors**
   - Timeout: Automatic retry with exponential backoff
   - Connection: Offline mode with cached data
   - Invalid response: User-friendly error message

2. **Permission Errors**
   - Location denied: Prompt user to enable in settings
   - Microphone denied: Graceful degradation

3. **API Errors**
   - 401 Unauthorized: Invalid API key error
   - 404 Not Found: Location not found message
   - 5xx Server Error: Retry with backoff

4. **Data Errors**
   - Invalid JSON: Log error, show generic message
   - Missing fields: Validation and defaults

### Error Handling Flow

```
Try API Call
    ↓
Success? → Update State → Notify UI
    ↓
Failure? → Categorize Error
    ↓
├─ Network → Retry or Offline Mode
├─ Permission → Request or Prompt
├─ API → Show User Message
└─ Data → Log & Default Values
```

## 📊 Performance Considerations

### Optimization Strategies

1. **Efficient Rebuilds**
   - Use `Consumer` with specific providers
   - Avoid rebuilding entire tree
   - Memoize expensive computations

2. **Caching**
   - Cache API responses locally
   - Reuse model instances
   - Lazy load images

3. **Async Operations**
   - Debounce search input
   - Timeout API calls (10 seconds)
   - Load data in background

4. **Memory Management**
   - Dispose resources properly
   - Limit list item count
   - Clear old cache periodically

## 🔐 Security Best Practices

1. **API Key Management**
   - Store in `.env` file (not in code)
   - Use environment variables
   - Never commit `.env` to version control

2. **Data Validation**
   - Validate all API responses
   - Sanitize user input
   - Check data types and ranges

3. **HTTPS Only**
   - All API calls use HTTPS
   - Certificate pinning (optional)
   - No sensitive data in logs

4. **Permissions**
   - Request only necessary permissions
   - Handle permission denial gracefully
   - Explain permission usage to user

## 🚀 Scalability

### Adding New Features

1. **New Weather Metric**
   - Add to WeatherData model
   - Update API parsing
   - Create widget component
   - Display in UI

2. **New Location Feature**
   - Extend LocationData model
   - Update LocationService
   - Create UI component
   - Integrate with LocationProvider

3. **New Settings Option**
   - Add to SettingsProvider
   - Persist to SharedPreferences
   - Create settings UI
   - Apply throughout app

## 📚 Code Organization Principles

1. **Single Responsibility**: Each class has one reason to change
2. **Open/Closed**: Open for extension, closed for modification
3. **Liskov Substitution**: Subtypes should be substitutable
4. **Interface Segregation**: Depend on specific interfaces
5. **Dependency Inversion**: Depend on abstractions, not concretions

## 🔄 Future Architecture Improvements

1. **Repository Pattern**: Abstract data sources further
2. **Service Locator**: Use GetIt for dependency management
3. **Event Bus**: Decouple components with events
4. **Offline-First**: SQLite for complete offline support
5. **GraphQL**: Replace REST API with GraphQL
6. **Clean Architecture**: Separate into entities, use cases, repositories

---

**This architecture ensures the app remains maintainable, testable, and scalable as it grows.**
