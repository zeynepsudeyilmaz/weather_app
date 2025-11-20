import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/constants/app_colors.dart';
import 'package:weather_app/constants/app_dimens.dart';
import 'package:weather_app/constants/app_styles.dart';
import 'package:weather_app/screens/search_screen.dart';
import 'package:weather_app/view_models/weather_view_model.dart';
import 'package:weather_icons/weather_icons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherViewModel>(
        context,
        listen: false,
      ).fetchCurrentLocationWeather();
    });
  }

  IconData _getWeatherIcon(String iconCode) {
    if (iconCode.contains('01')) return WeatherIcons.day_sunny;
    if (iconCode.contains('02')) return WeatherIcons.cloudy;
    if (iconCode.contains('03') || iconCode.contains('04')) {
      return WeatherIcons.cloud;
    }
    if (iconCode.contains('09')) return WeatherIcons.showers;
    if (iconCode.contains('10')) return WeatherIcons.rain;
    if (iconCode.contains('11')) return WeatherIcons.thunderstorm;
    if (iconCode.contains('13')) return WeatherIcons.snow;
    if (iconCode.contains('50')) return WeatherIcons.fog;

    return WeatherIcons.na;
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    try {
      final formattedDate = DateFormat('MMMM d').format(now);
      return "Today, $formattedDate";
    } catch (e) {
      return "Today, ${now.day} ${now.month}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.bgGradiant),
          child: Consumer<WeatherViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.largeSpace),
                    child: Text(
                      "Error: ${viewModel.errorMessage}",
                      style: AppStyles.tempLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (viewModel.isLoading || viewModel.weatherData == null) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.textLight),
                );
              }

              final weather = viewModel.weatherData!;
              return Padding(
                padding: const EdgeInsets.all(AppDimens.mediumSpace),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.white, size: 24),
                        const SizedBox(width: AppDimens.mediumSpace),
                        Text(weather.cityName, style: AppStyles.heading),
                        IconButton(
                          onPressed: () async {
                            final selectedCity = await showDialog<String>(
                              context: context,
                              builder: (context) => SearchScreen(),
                            );
                            if (selectedCity != null &&
                                selectedCity.isNotEmpty) {
                              Provider.of<WeatherViewModel>(
                                context,
                                listen: false,
                              ).fetchWeather(selectedCity);
                            }
                          },
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.mediumSpace),
                    Icon(
                      weather.iconCode.isNotEmpty
                          ? _getWeatherIcon(weather.iconCode)
                          : Icons.cloud,
                      color: Colors.white,
                      size: 150,
                    ),
                    const SizedBox(height: AppDimens.extraLargeSpace),
                    Card(
                      color: Colors.white.withValues(alpha: 0.6),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(color: Colors.white, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimens.mediumSpace),
                        child: Column(
                          children: [
                            Text(
                              _getFormattedDate(),
                              style: AppStyles.dateStyle,
                            ),
                            const SizedBox(height: AppDimens.smallSpace),
                            Text(
                              "${weather.temperature.round()}°",
                              style: AppStyles.tempLarge,
                            ),
                            const SizedBox(height: AppDimens.smallSpace),
                            Text(weather.description, style: AppStyles.heading),
                            const SizedBox(height: AppDimens.mediumSpace),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.wind_power,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text("Wind", style: AppStyles.statText),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text("|", style: AppStyles.statText),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text(
                                  "${weather.windSpeed.round()} km/s",
                                  style: AppStyles.statText,
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.water_drop,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text("Hum", style: AppStyles.statText),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text("|", style: AppStyles.statText),
                                const SizedBox(width: AppDimens.mediumSpace),
                                Text(
                                  "${weather.humidity} %",
                                  style: AppStyles.statText,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
