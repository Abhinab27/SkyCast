import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/providers/weather_provider.dart';
import 'package:skycast/providers/settings_provider.dart';
import 'package:skycast/providers/location_provider.dart';
import 'package:skycast/widgets/current_weather_widget.dart';
import 'package:skycast/widgets/forecast_widget.dart';
import 'package:skycast/widgets/hourly_forecast_widget.dart';
import 'package:skycast/widgets/metrics_widget.dart';
import 'package:skycast/widgets/error_widget.dart' as custom_error;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkyCast', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(settings.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              settings.setThemeMode(
                settings.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<WeatherProvider>().refreshWeather(),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 48),
                    SizedBox(height: 10),
                    Text(
                      'SkyCast',
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'v1.0.1',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings_suggest_outlined),
              title: const Text('Display Settings'),
              onTap: () {
                Navigator.pop(context);
                _showSettingsDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.my_location),
              title: const Text('Current Location'),
              onTap: () {
                Navigator.pop(context);
                context.read<LocationProvider>().getCurrentLocation();
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Developer Info'),
              onTap: () {
                Navigator.pop(context);
                _showDevInfo(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<WeatherProvider>().refreshWeather(),
        child: Consumer3<WeatherProvider, SettingsProvider, LocationProvider>(
          builder: (context, weatherProvider, settingsProvider, locationProvider, _) {
            if (weatherProvider.isLoading && weatherProvider.currentWeather == null) {
              return _buildLoadingShimmer();
            }

            if (weatherProvider.error != null && weatherProvider.currentWeather == null) {
              return custom_error.ErrorWidget(
                error: weatherProvider.error ?? 'Unknown error',
                onRetry: () => weatherProvider.refreshWeather(),
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  if (weatherProvider.currentWeather != null) ...[
                    CurrentWeatherWidget(
                      weather: weatherProvider.currentWeather!,
                      settingsProvider: settingsProvider,
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
                    
                    const SizedBox(height: 10),
                    
                    MetricsWidget(
                      weather: weatherProvider.currentWeather!,
                      settingsProvider: settingsProvider,
                    ).animate().fadeIn(delay: 200.ms),
                    
                    const SizedBox(height: 10),
                    
                    if (weatherProvider.hourlyForecast.isNotEmpty)
                      HourlyForecastWidget(
                        hourlyForecasts: weatherProvider.hourlyForecast,
                        settingsProvider: settingsProvider,
                      ).animate().fadeIn(delay: 400.ms),
                      
                    const SizedBox(height: 10),
                    
                    if (weatherProvider.forecast.isNotEmpty)
                      ForecastWidget(
                        forecast: weatherProvider.forecast,
                        settingsProvider: settingsProvider,
                      ).animate().fadeIn(delay: 600.ms),
                  ] else
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 100),
                        child: Column(
                          children: [
                            const Icon(Icons.location_off, size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text('Select a location to see weather', style: TextStyle(fontSize: 18)),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _showLocationMenu(context),
                              child: const Text('Search Now'),
                            )
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 50),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLocationMenu(context),
        label: const Text('Change Location'),
        icon: const Icon(Icons.map_outlined),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(height: 30, width: 200, color: Colors.white),
            const SizedBox(height: 20),
            Container(height: 100, width: 100, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            const SizedBox(height: 20),
            Container(height: 60, width: 120, color: Colors.white),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.5,
                children: List.generate(4, (_) => Container(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) => LocationBottomSheet(
            onLocationSelected: (location) {
              context.read<WeatherProvider>().setWeatherForLocation(location: location);
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Consumer<SettingsProvider>(
        builder: (context, settings, _) => AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.settings, color: Colors.blue),
              SizedBox(width: 10),
              Text('Settings'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Temperature Unit', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Celsius (°C)'),
                    selected: settings.temperatureUnit == 'C',
                    onSelected: (val) { if (val) settings.setTemperatureUnit('C'); },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Fahrenheit (°F)'),
                    selected: settings.temperatureUnit == 'F',
                    onSelected: (val) { if (val) settings.setTemperatureUnit('F'); },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.bold)),
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (val) {
                  settings.setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                },
                secondary: Icon(settings.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDevInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About SkyCast'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.wb_sunny_rounded, size: 50, color: Colors.white),
            ),
            SizedBox(height: 16),
            Text('SkyCast v1.0.1', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Developed with Flutter & Provider', textAlign: TextAlign.center),
            SizedBox(height: 8),
            Text('A modern weather application with real-time updates, local storage, and custom animations.',
              textAlign: TextAlign.center, 
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class LocationBottomSheet extends StatefulWidget {
  final Function(dynamic) onLocationSelected;

  const LocationBottomSheet({
    Key? key,
    required this.onLocationSelected,
  }) : super(key: key);

  @override
  State<LocationBottomSheet> createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<LocationBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isSearching = false;

  void _searchLocations(String query) async {
    if (query.length < 3) return;

    setState(() => _isSearching = true);
    try {
      final results = await context.read<WeatherProvider>().searchLocations(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            height: 5,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search for a city (e.g. New York)',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _searchLocations(_searchController.text),
              ),
            ),
            onSubmitted: _searchLocations,
          ),
          const SizedBox(height: 20),
          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_searchResults.isEmpty && _searchController.text.length >= 3)
            const Text('No cities found. Try another name.')
          else
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final location = _searchResults[index];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: ListTile(
                      title: Text(location.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${location.state}, ${location.country}'),
                      leading: const Icon(Icons.location_city, color: Colors.blueAccent),
                      trailing: const Icon(Icons.add, size: 20),
                      onTap: () => widget.onLocationSelected(location),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
