import 'package:flutter/material.dart';
import 'package:skycast/models/weather_model.dart';
import 'package:skycast/providers/settings_provider.dart';
import 'package:skycast/utils/weather_utils.dart';

class ForecastWidget extends StatelessWidget {
  final List<ForecastDay> forecast;
  final SettingsProvider settingsProvider;

  const ForecastWidget({
    Key? key,
    required this.forecast,
    required this.settingsProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '5-Day Forecast',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: forecast.length,
            itemBuilder: (context, index) {
              final day = forecast[index];
              final highTemp = settingsProvider.convertTemperature(day.highTemp);
              final lowTemp = settingsProvider.convertTemperature(day.lowTemp);
              final tempUnit = settingsProvider.getTemperatureSymbol();

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    WeatherUtils.getWeatherIcon(day.condition),
                    color: Theme.of(context).primaryColor,
                  ),
                  title: Text(day.getFormattedDate()),
                  subtitle: Text(day.condition),
                  trailing: Text(
                    '${highTemp.toStringAsFixed(0)}° / ${lowTemp.toStringAsFixed(0)}°$tempUnit',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
