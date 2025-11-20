import 'dart:convert';

import 'package:weather_app/constants/app_constants.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  Future<WeatherModel> getCurrentWeather({required String city}) async {
    final url = Uri.parse(
      "${AppConstants.baseUrl}/weather?q=$city&appid=${AppConstants.weatherApiKey}&units=metric",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      return WeatherModel.fromJson(jsonBody);
    } else if (response.statusCode == 404) {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      final String errorMessage = errorBody['message'] ?? "City not found.";

      throw Exception(errorMessage);
    } else {
      throw Exception(
        "Failed to fetch weather data. Status code: ${response.statusCode}",
      );
    }
  }

  //For coordinant
  Future<WeatherModel> getWeatherByCoordinates({
    required double lat,
    required double lon,
  }) async {
    final url = Uri.parse(
      "${AppConstants.baseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.weatherApiKey}&units=metric",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      return WeatherModel.fromJson(jsonBody);
    } else {
      throw Exception(
        "Failed to fetch weather data by coordinates. Status code: ${response.statusCode}",
      );
    }
  }
}
