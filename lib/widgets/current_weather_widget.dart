import 'package:flutter/material.dart';
import 'package:skycast/models/weather_model.dart';
import 'package:skycast/providers/settings_provider.dart';
import 'package:skycast/utils/weather_utils.dart';

class CurrentWeatherWidget extends StatelessWidget {
  final WeatherData weather;
  final SettingsProvider settingsProvider;

  const CurrentWeatherWidget({
    Key? key,
    required this.weather,
    required this.settingsProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final temp = settingsProvider.convertTemperature(weather.temperature);
    final feelsLike = settingsProvider.convertTemperature(weather.feelsLike);
    final tempUnit = settingsProvider.getTemperatureSymbol();

    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          weather.location,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Updated: ${weather.getFormattedTime()}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 30),
        Icon(
          WeatherUtils.getWeatherIcon(weather.condition),
          size: 100,
          color: Theme.of(context).primaryColor,
        ),
        const SizedBox(height: 20),
        Text(
          '${temp.toStringAsFixed(0)}°$tempUnit',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 80,
            fontWeight: FontWeight.w300,
          ),
        ),
        Text(
          weather.condition,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.secondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Feels like ${feelsLike.toStringAsFixed(0)}°$tempUnit',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
