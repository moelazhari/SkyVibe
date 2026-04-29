import 'dart:convert';
import 'package:http/http.dart' as http;
import '/models/weather_data.dart';

class WeatherResult {
  final WeatherData? data;
  final String? error;
 
  WeatherResult._({this.data, this.error});
 
  factory WeatherResult.success(WeatherData data) {
    return WeatherResult._(data: data);
  }
 
  factory WeatherResult.failure(String error) {
    return WeatherResult._(error: error);
  }
 
  bool get isSuccess => error == null;
}

class WeatherService {

  Future<WeatherResult> fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
    required String region,
    required String country,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude&longitude=$longitude'
        '&current=temperature_2m,wind_speed_10m,weather_code'
        '&hourly=temperature_2m,wind_speed_10m,weather_code'
        '&daily=temperature_2m_max,temperature_2m_min,weather_code'
        '&timezone=auto&forecast_days=7',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return WeatherResult.failure(
          'Connection lost. Check your internet connection.',
        );
      }

      final data = jsonDecode(response.body);

      final cur = data['current'];
      final current = CurrentWeather(
        temperature: (cur['temperature_2m'] as num).toDouble(),
        windSpeed: (cur['wind_speed_10m'] as num).toDouble(),
        weatherCode: cur['weather_code'] as int,
      );

      final times = List<String>.from(data['hourly']['time']);
      final temps = List<num>.from(data['hourly']['temperature_2m']);
      final winds = List<num>.from(data['hourly']['wind_speed_10m']);
      final codes = List<int>.from(data['hourly']['weather_code']);

      final todayPrefix = times.first.substring(0, 10);

      final hourly = <HourlyWeather>[];
      for (int i = 0; i < times.length; i++) {
        if (!times[i].startsWith(todayPrefix)) continue;

        hourly.add(HourlyWeather(
          time: times[i].substring(11, 16),
          temperature: temps[i].toDouble(),
          windSpeed: winds[i].toDouble(),
          weatherCode: codes[i],
        ));
      }

      final dates = List<String>.from(data['daily']['time']);
      final maxT = List<num>.from(data['daily']['temperature_2m_max']);
      final minT = List<num>.from(data['daily']['temperature_2m_min']);
      final dCodes = List<int>.from(data['daily']['weather_code']);

      final daily = List.generate(
        dates.length,
        (i) => DailyWeather(
          date: dates[i],
          tempMax: maxT[i].toDouble(),
          tempMin: minT[i].toDouble(),
          weatherCode: dCodes[i],
        ),
      );

      return WeatherResult.success(
        WeatherData(
          cityName: cityName,
          region: region,
          country: country,
          current: current,
          hourly: hourly,
          daily: daily,
        ),
      );
    } catch (_) {
      return WeatherResult.failure(
        'Connection lost. Check your internet connection.',
      );
    }
  }
}