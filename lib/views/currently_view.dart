import 'package:flutter/material.dart';
import '/models/weather_data.dart';
import '/constants/colors.dart';
import '/views/core.dart';
 
class CurrentlyView extends StatelessWidget {
  final WeatherData data;
 
  const CurrentlyView({super.key, required this.data});
 
  @override
  Widget build(BuildContext context) {
    final c         = data.current;
    final iconData  = weatherIcon(c.weatherCode);
    final iconColor = weatherIconColor(c.weatherCode);
    final desc      = weatherDescription(c.weatherCode);
 
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          children: [
            
            LocationHeader(
              cityName: data.cityName,
              region:   data.region,
              country:  data.country,
            ),
 
            const SizedBox(height: 36),
 
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
              child: Column(children: [
 
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        iconColor.withOpacity(0.25),
                        iconColor.withOpacity(0.05),
                      ],
                    ),
                    border: Border.all(
                      color: iconColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withOpacity(0.3),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(iconData, size: 48, color: iconColor),
                ),
 
                const SizedBox(height: 28),
 
                Text(
                  '${c.temperature.toStringAsFixed(1)}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 80,
                    fontWeight: FontWeight.w100,
                    letterSpacing: -4,
                    height: 1,
                  ),
                ),

                Text(
                  'Celsius',
                  style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.6),
                    fontSize: 13,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w300,
                  ),
                ),
 
                const SizedBox(height: 16),
 
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: iconColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    desc,
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ]),
            ),
 
            const SizedBox(height: 16),

            Row(children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.air_rounded,
                  iconColor: AppColors.accent,
                  label: 'Wind',
                  value: c.windSpeed.toStringAsFixed(1),
                  unit: 'km/h',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.thermostat_rounded,
                  iconColor: AppColors.accentWarm,
                  label: 'Feels like',
                  value: (c.temperature - (c.windSpeed * 0.07)).toStringAsFixed(1),
                  unit: '°C',
                ),
              ),
            ]),
 
            const SizedBox(height: 12),

            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.info_outline_rounded,
                      color: AppColors.accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Condition',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text(desc,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Icon(iconData, color: iconColor, size: 28),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
 
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;
 
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
  });
 
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8)),
          ]),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -1,
                    height: 1,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
