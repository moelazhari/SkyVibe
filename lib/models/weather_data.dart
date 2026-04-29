import 'package:flutter/material.dart';
import '../constants/colors.dart';

class CurrentWeather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  CurrentWeather(
      {required this.temperature,
      required this.windSpeed,
      required this.weatherCode});
}
 
class HourlyWeather {
  final String time;
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  HourlyWeather(
      {required this.time,
      required this.temperature,
      required this.windSpeed,
      required this.weatherCode});
}
 
class DailyWeather {
  final String date;
  final double tempMin;
  final double tempMax;
  final int weatherCode;
  DailyWeather(
      {required this.date,
      required this.tempMin,
      required this.tempMax,
      required this.weatherCode});
}
 
class WeatherData {
  final String cityName;
  final String region;
  final String country;
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;
  WeatherData(
      {required this.cityName,
      required this.region,
      required this.country,
      required this.current,
      required this.hourly,
      required this.daily});
}
 
String weatherDescription(int code) {
  const Map<int, String> d = {
    0: 'Clear sky', 1: 'Mainly clear', 2: 'Partly cloudy', 3: 'Overcast',
    45: 'Fog', 48: 'Icy fog', 51: 'Light drizzle', 53: 'Moderate drizzle',
    55: 'Dense drizzle', 61: 'Slight rain', 63: 'Moderate rain',
    65: 'Heavy rain', 71: 'Slight snow', 73: 'Moderate snow',
    75: 'Heavy snow', 80: 'Slight showers', 81: 'Moderate showers',
    82: 'Violent showers', 95: 'Thunderstorm', 96: 'Thunderstorm + hail',
  };
  return d[code] ?? 'Unknown';
}

IconData weatherIcon(int code) {
  if (code == 0)  return Icons.wb_sunny_rounded;
  if (code <= 2)  return Icons.wb_cloudy_rounded;
  if (code == 3)  return Icons.cloud_rounded;
  if (code <= 48) return Icons.foggy;
  if (code <= 55) return Icons.grain_rounded;
  if (code <= 65) return Icons.umbrella_rounded;
  if (code <= 75) return Icons.ac_unit_rounded;
  if (code <= 82) return Icons.thunderstorm_rounded;
  if (code <= 86) return Icons.snowing;
  return Icons.thunderstorm_rounded;
}
 
Color weatherIconColor(int code) {
  if (code == 0)  return const Color(0xFFFFD54F);
  if (code <= 2)  return const Color(0xFFB0BEC5);
  if (code <= 3)  return const Color(0xFF78909C);
  if (code <= 48) return const Color(0xFF90A4AE);
  if (code <= 65) return AppColors.accent;
  if (code <= 75) return const Color(0xFFB3E5FC);
  return AppColors.accentWarm;
}
 
String dayName(String dateStr) {
  try {
    final p = dateStr.split('-');
    final dt = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dt.weekday - 1];
  } catch (_) {
    return dateStr.substring(5);
  }
}
 
String shortDate(String dateStr) {
  try {
    final p = dateStr.split('-');
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${p[2]} ${months[int.parse(p[1]) - 1]}';
  } catch (_) {
    return dateStr.substring(5);
  }
}
