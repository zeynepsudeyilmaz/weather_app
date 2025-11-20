import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/services/weather_service.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

const String _cachedWeatherKey = 'last_weather_data';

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

  Future<void> _saveWeatherCache(WeatherModel data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data.toJson());
    await prefs.setString(_cachedWeatherKey, jsonString);
  }

  Future<WeatherModel?> _loadWeatherCache() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cachedWeatherKey);

    if (jsonString != null) {
      final Map<String, dynamic> jsonBody = jsonDecode(jsonString);

      return WeatherModel.fromJson(jsonBody);
    }
    return null;
  }

  Future<void> fetchWeather(String city) async {
    _setLoading(true);
    _setError(null);

    try {
      final WeatherModel data = await _weatherService.getCurrentWeather(
        city: city,
      );

      _weatherData = data;
      await _saveWeatherCache(data);
      _errorMessage = null;
    } catch (e) {
      final cachedData = await _loadWeatherCache();
      if (cachedData != null) {
        _weatherData = cachedData;
        _setError("No internet connection. Using cached data.");
      } else {
        _setError(e.toString().replaceFirst("Exception: ", ""));
        _weatherData = null;
      }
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
      await _saveWeatherCache(data);
    } catch (e) {
      final cachedData = await _loadWeatherCache();
      if (cachedData != null) {
        _weatherData = cachedData;
        _setError("Failed to fetch weather. Using cached data.");
      } else {
        _setError("Failed to fetch weather.");
        _weatherData = null;
      }
      print("Error: $e");
    } finally {
      _setLoading(false);
    }
  }
}
