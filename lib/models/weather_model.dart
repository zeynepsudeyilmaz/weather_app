class WeatherModel {
  final String cityName;
  final double temperature;
  final double windSpeed;
  final int humidity;
  final String description;
  final String iconCode;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
    required this.description,
    required this.iconCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final mainData = json["main"] as Map<String, dynamic>;
    final windData = json["wind"] as Map<String, dynamic>;
    final weatherList = json["weather"] as List<dynamic>?;
    final weatherElement = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList.first as Map<String, dynamic>?
        : null;

    return WeatherModel(
      cityName: json["name"] ?? "Unknown",
      temperature: mainData?['temp']?.toDouble() ?? 0.0,
      windSpeed: windData?['speed']?.toDouble() ?? 0.0,
      humidity: mainData?['humidity'] ?? 0,
      description: weatherElement?['description'] ?? 'Unknown',
      iconCode: weatherElement?['icon'] ?? '01d',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'main': {'temp': temperature, 'humidity': humidity},
      'weather': [
        {'description': description, 'icon': iconCode},
      ],
      'wind': {'speed': windSpeed},
    };
  }
}
