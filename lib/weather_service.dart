import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  final String _apiKey = 'f6edff56a6d37771475149ff43fd6fe0';  
  final String _url = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    
    final response = await http.get(Uri.parse('$_url?q=$city&appid=$_apiKey&units=metric&lang=es'));
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al obtener el clima');
    }
  }
}