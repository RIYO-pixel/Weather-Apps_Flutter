import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  // Use the 'key' argument for constructors and remove 'super.key'
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const WeatherScreen(), // Adding 'const' here for optimization
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  _WeatherScreenState createState() =>
      _WeatherScreenState(); // Use private class convention
}

class _WeatherScreenState extends State<WeatherScreen> {
  String _city = '';
  String _temperature = '';
  String _description = '';
  String _iconUrl = '';

  // Using Future<void> for async function to fetch weather
  Future<void> _fetchWeather() async {
    if (_city.isEmpty) return; // Check if city input is empty

    // Communicate with your local Flask API running on port 5000
    final response = await http.get(Uri.parse(
        'http://127.0.0.1:5000/weather?city=$_city')); // Replace with your actual Flask backend URL

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _temperature = '${data['temperature']}°C';
        _description = data['description'];
        _iconUrl = 'http://openweathermap.org/img/w/${data['icon']}.png';
      });
    } else {
      setState(() {
        _temperature = 'Error fetching weather';
        _description = '';
        _iconUrl = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Enter city'),
              onChanged: (value) {
                _city = value;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchWeather, // Ensure correct method call here
              child: const Text('Get Weather'),
            ),
            const SizedBox(height: 20),
            if (_temperature.isNotEmpty)
              Column(
                children: [
                  Text(
                    _temperature,
                    style: const TextStyle(fontSize: 40),
                  ),
                  Text(
                    _description,
                    style: const TextStyle(fontSize: 20),
                  ),
                  if (_iconUrl.isNotEmpty)
                    Image.network(
                        _iconUrl), // Display weather icon if available
                ],
              ),
          ],
        ),
      ),
    );
  }
}
