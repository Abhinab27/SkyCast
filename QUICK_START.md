# Quick Start Guide - WeatherPro Forecast

## 🚀 5-Minute Setup

### Step 1: Clone & Install
```bash
git clone https://github.com/yourusername/weather-forecast-flutter.git
cd weather-forecast-flutter
flutter pub get
```

### Step 2: Configure API Key
```bash
cp .env.example .env
# Edit .env and add your OpenWeatherMap API key
```

Get your free API key: https://openweathermap.org/api

### Step 3: Run the App
```bash
flutter run
```

## 📱 What You'll See

1. **Home Screen**: Current weather with temperature and conditions
2. **Metrics**: Humidity, wind speed, UV index, visibility, pressure
3. **Hourly Forecast**: Next 24 hours weather
4. **5-Day Forecast**: Daily predictions
5. **Location Search**: Add new locations

## 🎮 How to Use

### View Current Weather
- App loads with your current location automatically
- See large temperature display and weather icon
- Scroll down for hourly and 5-day forecasts

### Search for a Location
- Tap the "+" button or location icon
- Type a city name
- Select from results
- Weather updates automatically

### Change Units
- Tap settings icon (coming soon)
- Toggle between °C/°F, km/h/mph, mb/inHg

### Refresh Weather
- Pull down to refresh
- Or tap the refresh icon

## 📁 Project Structure

```
lib/
├── main.dart              ← Start here
├── screens/               ← UI screens
├── widgets/               ← Reusable components
├── providers/             ← State management
├── services/              ← API & location
├── models/                ← Data classes
├── utils/                 ← Helper functions
└── config/                ← Theme & config
```

## 🔧 Common Tasks

### Add a New Feature

1. **Create a new widget** in `lib/widgets/`
2. **Add state** to appropriate provider in `lib/providers/`
3. **Import and use** in screen

### Modify API Calls

1. Edit `lib/services/weather_service.dart`
2. Update models in `lib/models/weather_model.dart`
3. Update provider in `lib/providers/weather_provider.dart`

### Change Theme Colors

1. Edit `lib/config/theme/app_theme.dart`
2. Update color constants
3. App rebuilds automatically

### Add Error Handling

1. Wrap API calls in try-catch
2. Update provider error state
3. Show error in UI with `ErrorWidget`

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/services/weather_service_test.dart

# Run with coverage
flutter test --coverage
```

## 📊 Debugging

### View Logs
```bash
flutter run -v
```

### Debug Mode
```bash
flutter run --debug
```

### Release Mode
```bash
flutter run --release
```

### Hot Reload
- Press `r` in terminal during `flutter run`
- Changes appear instantly

## 🐛 Common Issues

### API Key Not Working
- Check `.env` file has correct key
- Verify key is from OpenWeatherMap
- Ensure key is active in your account

### Location Permission Denied
- Grant location permission in app settings
- Restart the app
- Check device location services are enabled

### App Won't Build
```bash
flutter clean
flutter pub get
flutter run
```

### Slow Performance
- Check network connection
- Clear app cache
- Restart device
- Check for background processes

## 📚 Documentation

- **README.md** - Full feature list and setup
- **ARCHITECTURE.md** - Technical architecture
- **API_INTEGRATION.md** - API details
- **PROJECT_SUMMARY.md** - Project overview

## 🎯 Next Steps

1. **Run the app** and explore features
2. **Read ARCHITECTURE.md** to understand design
3. **Check API_INTEGRATION.md** for API details
4. **Modify and experiment** with the code
5. **Add new features** to practice

## 💡 Pro Tips

1. **Use Provider DevTools** to debug state
2. **Check Flutter DevTools** for performance
3. **Use `flutter analyze`** for code quality
4. **Format code** with `flutter format .`
5. **Keep `.env` private** - never commit it

## 🚀 Deployment

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📞 Need Help?

1. Check the documentation files
2. Review inline code comments
3. Check Flutter docs: https://flutter.dev
4. Check OpenWeatherMap docs: https://openweathermap.org/api

## 🎉 You're Ready!

Your Flutter weather app is ready to run. Start with `flutter run` and explore!

---

**Happy coding! 🚀**
