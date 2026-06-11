import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:skycast/config/theme/app_theme.dart';
import 'package:skycast/providers/weather_provider.dart';
import 'package:skycast/providers/location_provider.dart';
import 'package:skycast/providers/settings_provider.dart';
import 'package:skycast/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  runApp(const SkyCastApp());
}

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProxyProvider<LocationProvider, WeatherProvider>(
          create: (_) => WeatherProvider(),
          update: (_, locationProvider, weatherProvider) {
            weatherProvider?.updateLocation(
              locationProvider.currentLocation,
              locationProvider.currentLocationName,
            );
            return weatherProvider ?? WeatherProvider();
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return MaterialApp(
            title: 'SkyCast',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.themeMode,
            home: const SplashScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
