import 'package:flutter/material.dart';
import 'package:skycast/models/weather_model.dart';
import 'package:skycast/providers/settings_provider.dart';
import 'package:skycast/config/theme/app_theme.dart';

class MetricsWidget extends StatelessWidget {
  final WeatherData weather;
  final SettingsProvider settingsProvider;

  const MetricsWidget({
    Key? key,
    required this.weather,
    required this.settingsProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.5,
        children: [
          _buildMetricCard(
            context,
            'Humidity',
            '${weather.humidity}%',
            Icons.water_drop_outlined,
          ),
          _buildMetricCard(
            context,
            'Wind',
            '${settingsProvider.convertWindSpeed(weather.windSpeed).toStringAsFixed(1)} ${settingsProvider.getWindSpeedSymbol()}',
            Icons.air,
          ),
          _buildMetricCard(
            context,
            'Pressure',
            '${settingsProvider.convertPressure(weather.pressure).toStringAsFixed(0)} ${settingsProvider.getPressureSymbol()}',
            Icons.speed,
          ),
          _buildMetricCard(
            context,
            'Visibility',
            '${weather.visibility.toStringAsFixed(1)} km',
            Icons.visibility_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String label, String value, IconData icon) {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardColor.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryColor, size: 24),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
