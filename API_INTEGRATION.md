# API Integration Guide - OpenWeatherMap

## 📋 Overview

This guide explains how the Weather Forecast app integrates with the **OpenWeatherMap API** to fetch real-time weather data, forecasts, and location information.

## 🔑 Getting Started

### Step 1: Get Your API Key

1. Visit [OpenWeatherMap](https://openweathermap.org/api)
2. Click "Sign Up" and create a free account
3. Go to your API keys page
4. Copy your default API key (or create a new one)
5. Add it to your `.env` file:

```
OPENWEATHER_API_KEY=your_api_key_here
```

### Step 2: API Tier Selection

**Free Tier Includes**:
- Current weather data
- 5-day forecast (3-hour intervals)
- UV Index
- Geocoding (location search)
- 60 calls/minute limit

**Paid Tiers** (optional):
- Historical data
- Minute-by-minute forecast
- Higher rate limits
- Priority support

## 🌐 API Endpoints Used

### 1. Current Weather

**Endpoint**: `/data/2.5/weather`

**Purpose**: Get current weather for a location

**Request**:
```
GET https://api.openweathermap.org/data/2.5/weather
?lat=40.7128
&lon=-74.0060
&units=metric
&appid=YOUR_API_KEY
```

**Parameters**:
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `lat` | float | Yes | Latitude of location |
| `lon` | float | Yes | Longitude of location |
| `units` | string | No | Unit system (metric, imperial) |
| `appid` | string | Yes | Your API key |

**Response Example**:
```json
{
  "coord": {
    "lon": -74.006,
    "lat": 40.7128
  },
  "weather": [
    {
      "id": 800,
      "main": "Clear",
      "description": "clear sky",
      "icon": "01d"
    }
  ],
  "main": {
    "temp": 22.5,
    "feels_like": 21.2,
    "temp_min": 20.1,
    "temp_max": 24.8,
    "pressure": 1013,
    "humidity": 65
  },
  "wind": {
    "speed": 3.5,
    "deg": 180
  },
  "visibility": 10000,
  "clouds": {
    "all": 10
  }
}
```

**Implementation**:
```dart
Future<WeatherData?> getCurrentWeather({
  required double latitude,
  required double longitude,
  required String locationName,
  String units = 'metric',
}) async {
  final url = Uri.parse(
    '$baseUrl/weather?lat=$latitude&lon=$longitude&units=$units&appid=$apiKey',
  );
  
  final response = await http.get(url).timeout(const Duration(seconds: 10));
  
  if (response.statusCode == 200) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherData.fromJson(json, locationName);
  }
  throw Exception('Failed to fetch weather');
}
```

### 2. 5-Day Forecast

**Endpoint**: `/data/2.5/forecast`

**Purpose**: Get 5-day forecast with 3-hour intervals

**Request**:
```
GET https://api.openweathermap.org/data/2.5/forecast
?lat=40.7128
&lon=-74.0060
&units=metric
&appid=YOUR_API_KEY
```

**Response Structure**:
```json
{
  "list": [
    {
      "dt": 1234567890,
      "dt_txt": "2024-01-15 12:00:00",
      "main": {
        "temp": 22.5,
        "temp_max": 24.8,
        "temp_min": 20.1,
        "humidity": 65
      },
      "weather": [
        {
          "main": "Clouds",
          "description": "overcast clouds",
          "icon": "04d"
        }
      ],
      "wind": {
        "speed": 3.5,
        "deg": 180
      },
      "pop": 0.1  // Probability of precipitation
    }
  ]
}
```

**Implementation**:
```dart
Future<List<ForecastDay>> getForecast({
  required double latitude,
  required double longitude,
  String units = 'metric',
}) async {
  final url = Uri.parse(
    '$baseUrl/forecast?lat=$latitude&lon=$longitude&units=$units&appid=$apiKey',
  );
  
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final list = json['list'] as List<dynamic>;
    
    // Group by day and aggregate data
    final forecasts = list
        .map((item) => ForecastDay.fromJson(item))
        .toList();
    
    return forecasts;
  }
  throw Exception('Failed to fetch forecast');
}
```

### 3. UV Index

**Endpoint**: `/data/2.5/uvi`

**Purpose**: Get UV Index for a location

**Request**:
```
GET https://api.openweathermap.org/data/2.5/uvi
?lat=40.7128
&lon=-74.0060
&appid=YOUR_API_KEY
```

**Response**:
```json
{
  "lat": 40.7128,
  "lon": -74.006,
  "date_iso": "2024-01-15T12:00:00Z",
  "date": 1705329600,
  "value": 6
}
```

**UV Index Scale**:
| Value | Description | Risk |
|-------|-------------|------|
| 0-2 | Low | Minimal |
| 3-5 | Moderate | Moderate |
| 6-7 | High | High |
| 8-10 | Very High | Very High |
| 11+ | Extreme | Extreme |

### 4. Geocoding (Location Search)

**Endpoint**: `/geo/1.0/direct`

**Purpose**: Search for locations by name

**Request**:
```
GET https://api.openweathermap.org/geo/1.0/direct
?q=New York
&limit=5
&appid=YOUR_API_KEY
```

**Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `q` | string | Location name |
| `limit` | int | Max results (1-5) |
| `appid` | string | Your API key |

**Response**:
```json
[
  {
    "name": "New York",
    "lat": 40.7128,
    "lon": -74.006,
    "country": "US",
    "state": "NY"
  }
]
```

**Implementation**:
```dart
Future<List<LocationData>> searchLocations(String query) async {
  final url = Uri.parse(
    '$geoBaseUrl/direct?q=$query&limit=5&appid=$apiKey',
  );
  
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => LocationData.fromJson(item))
        .toList();
  }
  throw Exception('Failed to search locations');
}
```

### 5. Reverse Geocoding

**Endpoint**: `/geo/1.0/reverse`

**Purpose**: Get location name from coordinates

**Request**:
```
GET https://api.openweathermap.org/geo/1.0/reverse
?lat=40.7128
&lon=-74.0060
&limit=1
&appid=YOUR_API_KEY
```

**Response**:
```json
[
  {
    "name": "New York",
    "lat": 40.7128,
    "lon": -74.006,
    "country": "US",
    "state": "NY"
  }
]
```

## 🔄 Data Transformation

### Weather Data Parsing

```dart
class WeatherData {
  factory WeatherData.fromJson(Map<String, dynamic> json, String locationName) {
    return WeatherData(
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      condition: json['weather'][0]['main'] as String,
      icon: json['weather'][0]['icon'] as String,
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      windDegree: json['wind']['deg'] as int? ?? 0,
      visibility: ((json['visibility'] as int) / 1000).toDouble(),
      pressure: json['main']['pressure'] as int,
      location: locationName,
      lastUpdated: DateTime.now(),
      latitude: (json['coord']['lat'] as num).toDouble(),
      longitude: (json['coord']['lon'] as num).toDouble(),
    );
  }
}
```

## ⚠️ Error Handling

### HTTP Status Codes

| Code | Meaning | Action |
|------|---------|--------|
| 200 | Success | Process response |
| 400 | Bad Request | Check parameters |
| 401 | Unauthorized | Verify API key |
| 404 | Not Found | Location doesn't exist |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Server Error | Retry with backoff |

### Implementation

```dart
if (response.statusCode == 200) {
  // Success
  return WeatherData.fromJson(json, locationName);
} else if (response.statusCode == 401) {
  throw Exception('Invalid API key');
} else if (response.statusCode == 404) {
  throw Exception('Location not found');
} else if (response.statusCode == 429) {
  throw Exception('Rate limit exceeded. Please try again later.');
} else {
  throw Exception('Failed to fetch data: ${response.statusCode}');
}
```

## 🔒 Rate Limiting

**Free Tier Limits**:
- 60 calls per minute
- 1,000,000 calls per month

**Strategies to Stay Within Limits**:
1. Cache responses for 10-15 minutes
2. Implement request debouncing
3. Use background refresh (optional)
4. Combine multiple calls when possible

## 🧪 Testing API Integration

### Mock API Responses

```dart
class MockWeatherService extends Mock implements WeatherService {}

void main() {
  test('getCurrentWeather returns WeatherData', () async {
    final mockService = MockWeatherService();
    final mockWeather = WeatherData(...);
    
    when(mockService.getCurrentWeather(...))
        .thenAnswer((_) async => mockWeather);
    
    final result = await mockService.getCurrentWeather(...);
    expect(result, equals(mockWeather));
  });
}
```

### Testing with Real API

```dart
void main() {
  test('getCurrentWeather with real API', () async {
    final service = WeatherService(apiKey: 'your-test-key');
    final weather = await service.getCurrentWeather(
      latitude: 40.7128,
      longitude: -74.006,
      locationName: 'New York',
    );
    
    expect(weather, isNotNull);
    expect(weather!.temperature, isA<double>());
    expect(weather.condition, isNotEmpty);
  });
}
```

## 📊 API Response Caching

### Caching Strategy

```dart
class CachedWeatherService {
  final Map<String, CachedData> _cache = {};
  static const Duration _cacheDuration = Duration(minutes: 15);
  
  Future<WeatherData?> getCurrentWeather({...}) async {
    final cacheKey = 'weather_$latitude_$longitude';
    
    // Check cache
    if (_cache.containsKey(cacheKey)) {
      final cached = _cache[cacheKey]!;
      if (DateTime.now().difference(cached.timestamp) < _cacheDuration) {
        return cached.data;
      }
    }
    
    // Fetch from API
    final weather = await _fetchFromAPI(...);
    
    // Cache result
    _cache[cacheKey] = CachedData(
      data: weather,
      timestamp: DateTime.now(),
    );
    
    return weather;
  }
}
```

## 🚀 Best Practices

1. **Always Use HTTPS**: All API calls must use HTTPS
2. **Handle Timeouts**: Set 10-second timeout for all requests
3. **Validate Data**: Check for null values and valid ranges
4. **Log Errors**: Use logger for debugging
5. **Rate Limit**: Implement backoff for retries
6. **Cache Responses**: Reduce API calls and improve performance
7. **Secure API Key**: Never hardcode, use environment variables
8. **Error Messages**: Show user-friendly messages, not raw API errors

## 📚 Additional Resources

- [OpenWeatherMap API Docs](https://openweathermap.org/api)
- [OpenWeatherMap FAQ](https://openweathermap.org/faq)
- [Weather Codes Reference](https://openweathermap.org/weather-conditions)
- [API Response Examples](https://openweathermap.org/api/one-call-3)

---

**For more information, visit the [OpenWeatherMap API Documentation](https://openweathermap.org/api)**
