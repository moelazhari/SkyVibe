import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_suggestion.dart';

class GeocodingService {
  Future<List<CitySuggestion>?> searchCity(String query) async {

    try {
      final uri = Uri.parse(
        'https://geocoding-api.open-meteo.com/v1/search'
        '?name=${Uri.encodeComponent(query)}&count=10&language=en&format=json',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Connection lost. Check your internet connection');
      }

      final data = jsonDecode(response.body);
      final results = data['results'];

      if (results == null) return [];

      return (results as List)
          .map((e) => CitySuggestion.fromJson(e))
          .toList();
    }
    catch(_){
      return null;
    }
  }

  Future<CitySuggestion?> reverseGeocode(double lat, double lon) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=$lat&lon=$lon&format=json&accept-language=en',
      );
 
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'medium_weather_app/1.0'},
      ).timeout(const Duration(seconds: 10));
 
      if (response.statusCode != 200) throw Exception('Connection lost. Check your internet connection');
 
      final data = jsonDecode(response.body);
      final address = data['address'] as Map<String, dynamic>? ?? {};
 
      return CitySuggestion(
        name: address['city'] ??
            address['town'] ??
            address['village'] ??
            'Unknown',
        region: address['state'] ?? '',
        country: address['country'] ?? '',
        latitude: lat,
        longitude: lon,
      );
    } catch (_) {
      return null;
    }
  }
}