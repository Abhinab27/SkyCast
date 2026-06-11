# 🌤️ SkyCast - Modern Weather Application

SkyCast is a high-performance, feature-rich weather forecasting application built using **Flutter** and **Dart**. It leverages the OpenWeatherMap API to provide real-time weather updates, 24-hour hourly forecasts, and 5-day predictive data with a focus on clean UI/UX and robust state management.

---

## 🚀 Key Features

- **Real-time Weather**: Current temperature, conditions, humidity, wind speed, and pressure.
- **Hourly & Daily Forecasts**: Visual 24-hour timeline and 5-day extended outlook.
- **Smart Search**: Location-based weather search with auto-complete suggestions.
- **Dynamic UI**: 
  - **Dark/Light Mode**: Seamless theme switching for better accessibility.
  - **Animations**: Fluid transitions using `flutter_animate`.
  - **Shimmer Effects**: Professional loading states via `shimmer` package.
- **Unit Conversion**: Switch between Metric (Celsius) and Imperial (Fahrenheit) systems.
- **Responsive Design**: Optimized for both mobile and desktop (Windows/macOS/Linux).

---

## 🛠️ Tech Stack & Architecture

- **Framework**: [Flutter](https://flutter.dev) (v3.0.0+)
- **Language**: [Dart](https://dart.dev)
- **State Management**: [Provider](https://pub.dev/packages/provider) - Implements a clean separation of concerns using the MVVM (Model-View-ViewModel) pattern.
- **Networking**: [Dio](https://pub.dev/packages/dio) & [HTTP](https://pub.dev/packages/http) for REST API consumption.
- **Local Storage**: [Shared Preferences](https://pub.dev/packages/shared_preferences) for persisting user settings (theme, units).
- **Environment Management**: [Flutter Dotenv](https://pub.dev/packages/flutter_dotenv) for secure API key handling.

---

## 📦 Project Structure

```text
lib/
├── config/         # Application themes and constants
├── models/         # Data models and JSON serialization
├── providers/      # State management (Weather, Location, Settings)
├── screens/        # Primary UI views (Home, Splash)
├── services/       # API services and Location wrappers
├── utils/          # Helper functions and weather logic
└── widgets/        # Reusable UI components
```

---

## ⚙️ Setup & Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/skycast.git
   cd skycast
   ```

2. **Configure API Key**:
   - Rename `.env.example` to `.env`.
   - Add your [OpenWeatherMap API Key](https://openweathermap.org/api) to `OPENWEATHER_API_KEY`.

3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the App**:
   ```bash
   flutter run
   ```

---

## 👨‍💻 Developer Notes

This project was developed to demonstrate:
1. **API Integration**: Handling asynchronous data and complex JSON parsing.
2. **Advanced UI**: Implementing custom widgets, shimmers, and complex layouts without overflow issues.
3. **Clean Code**: Adhering to SOLID principles and effective state management patterns.
4. **Platform Support**: Deploying across multiple platforms (Mobile & Windows).

---
*Created by [Your Name]*
