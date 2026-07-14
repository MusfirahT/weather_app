import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherProvider extends ChangeNotifier {
  static const String _apiKey = '6e621cde97d167118171ce54b90acf91';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  final String cityName = 'Tallinn'; // hardcoded
  double temperature = 0.0;
  String mainCondition = 'Clear';
  bool isLoading = true;
  String? errorMessage;

  Future<void> fetchWeather() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('$_baseUrl?q=$cityName&appid=$_apiKey&units=metric');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        temperature = (data['main']['temp'] as num).toDouble();
        mainCondition = data['weather'][0]['main'] as String;
      } else {
        errorMessage = 'Failed to load weather data (${response.statusCode})';
      }
    } catch (e) {
      errorMessage = 'Could not load weather data.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String get imagePath {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return 'assets/sunny.png';
      case 'rain':
      case 'drizzle':
        return 'assets/rain.png';
      case 'snow':
        return 'assets/snow.png';
      case 'thunderstorm':
        return 'assets/thunderstorm.png';
      case 'clouds':
        return 'assets/cloudy.png';
      default:
        return 'assets/cloudy.png';
    }
  }
}