import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';
import 'dart:io';

class WeatherViewModel extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;

  WeatherModel? get weatherData => _weatherData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchWeather(String city) async {
    _setLoading(true);
    _setError(null);

    try {
      final WeatherModel data = await _weatherService.getCurrentWeather(
        city: city,
      );

      _weatherData = data;
      _errorMessage = null;
    } catch (e) {
      _setError(e.toString().replaceFirst("Exception: ", ""));
      _weatherData = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchCurrentLocationWeather() async {
    _setLoading(true);
    _setError(null);

    try {
      //check permission
      LocationPermission permission = await Geolocator.checkPermission();
      // permission denied
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setError("Location permission denied");
          _setLoading(false);
          return;
        }
      }
      //permission always  denied
      if (permission == LocationPermission.deniedForever) {
        _setError("Location permission denied forever");
        _setLoading(false);
        return;
      }
      //permission accept
      LocationSettings locationSettings;

      if (Platform.isIOS || Platform.isMacOS) {
        locationSettings = AppleSettings(
          accuracy: LocationAccuracy.best,
          activityType: ActivityType.other,
          distanceFilter: 100,
        );
      } else if (Platform.isAndroid) {
        locationSettings = AndroidSettings(
          accuracy: LocationAccuracy.best,
          forceLocationManager: true,
          intervalDuration: const Duration(seconds: 10),
        );
      } else {
        locationSettings = const LocationSettings(
          accuracy: LocationAccuracy.best,
        );
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      final data = await _weatherService.getWeatherByCoordinates(
        lat: position.latitude,
        lon: position.longitude,
      );
      _weatherData = data;
    } catch (e) {
      _setError("Failed to fetch weather data by coordinates");
      _weatherData = null;
      print("Error: $e");
    } finally {
      _setLoading(false);
    }
  }
}
