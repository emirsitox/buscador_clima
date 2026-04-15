import 'package:flutter/material.dart';
import 'weather_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Examen Clima',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WeatherHome(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final _controller = TextEditingController();
  final _service = WeatherService();
  Map<String, dynamic>? _weatherData;
  String _errorMessage = '';
  bool _isLoading = false;

  void _searchWeather() async {
    final city = _controller.text.trim();
    
    // REQUERIMIENTO DE SEGURIDAD: Validación de entrada (Regex)
    // No permite caracteres especiales para evitar inyecciones [cite: 44]
    if (city.isEmpty || !RegExp(r'^[a-zA-Z\sñáéíóúÁÉÍÓÚ]+$').hasMatch(city)) {
      setState(() {
        _errorMessage = 'Por favor ingresa un nombre de ciudad válido (solo letras).';
        _weatherData = null;
      });
      return;
    }

    setState(() { _isLoading = true; _errorMessage = ''; });

    try {
      final data = await _service.fetchWeather(city); // Llamada asíncrona [cite: 50]
      setState(() {
        _weatherData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _weatherData = null;
        _errorMessage = 'Ciudad no encontrada o error de red.'; // Estado de error [cite: 42]
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscador de clima')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // REQUERIMIENTO FUNCIONAL: Campo de texto y Botón [cite: 35, 36]
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Ingresa una ciudad',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _isLoading ? null : _searchWeather,
              child: _isLoading ? const CircularProgressIndicator() : const Text('Obtener Clima'),
            ),
            const SizedBox(height: 30),
            
            if (_errorMessage.isNotEmpty)
              Text(_errorMessage, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            
            if (_weatherData != null)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text('${_weatherData!['name']}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text('${_weatherData!['main']['temp']}°C', style: const TextStyle(fontSize: 48)), // Temp [cite: 38]
                      Text('${_weatherData!['weather'][0]['description']}'.toUpperCase()), // Condición [cite: 39]
                      const Divider(),
                      Text('Humedad: ${_weatherData!['main']['humidity']}%'), // Humedad [cite: 40]
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}