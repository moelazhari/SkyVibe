import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '/models/weather_data.dart';
import '/constants/colors.dart';
import '/views/core.dart';

class TodayView extends StatelessWidget {
  final WeatherData data;
 
  const TodayView({super.key, required this.data});
 
  @override
  Widget build(BuildContext context) {
    final hourly = data.hourly;
 
    final spots = hourly.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.temperature))
        .toList();
 
    final temps = hourly.map((h) => h.temperature).toList();
    final minT  = temps.reduce((a, b) => a < b ? a : b) - 3;
    final maxT  = temps.reduce((a, b) => a > b ? a : b) + 3;
 
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: LocationHeader(
            cityName: data.cityName,
            region:   data.region,
            country:  data.country,
          ),
        ),
 
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassCard(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12, bottom: 12),
                  child: Text(
                    'TODAY\'S TEMPERATURES',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      minY: minT,
                      maxY: maxT,
                      clipData: const FlClipData.all(),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: Colors.white.withOpacity(0.06),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            getTitlesWidget: (val, _) => Text(
                              '${val.toInt()}°',
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: 4,
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= hourly.length ||
                                  idx % 4 != 0)
                                return const SizedBox.shrink();
                              return Text(
                                hourly[idx].time,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 9),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          curveSmoothness: 0.35,
                          color: AppColors.accentWarm,
                          barWidth: 2.5,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, _, __, ___) =>
                                FlDotCirclePainter(
                              radius: 3,
                              color: AppColors.accentWarm,
                              strokeColor: Colors.transparent,
                              strokeWidth: 0,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.accentWarm.withOpacity(0.2),
                                AppColors.accentWarm.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
 
        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            _headerCell('TIME',  flex: 2),
            _headerCell('',      flex: 1), // icon
            _headerCell('TEMP',  flex: 2),
            _headerCell('WIND',  flex: 3),
            _headerCell('COND.', flex: 3),
          ]),
        ),
 
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          color: Colors.white.withOpacity(0.06),
        ),
 
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: hourly.length,
            itemBuilder: (context, i) {
              final h      = hourly[i];
              final iColor = weatherIconColor(h.weatherCode);
              // Highlight current hour
              final now    = TimeOfDay.now();
              final hHour  = int.tryParse(h.time.split(':')[0]) ?? -1;
              final isCurrent = hHour == now.hour;
 
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppColors.accent.withOpacity(0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isCurrent
                      ? Border.all(color: AppColors.accent.withOpacity(0.2))
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 10),
                  child: Row(children: [
                    // Time
                    Expanded(
                      flex: 2,
                      child: Text(
                        h.time,
                        style: TextStyle(
                          color: isCurrent
                              ? AppColors.accent
                              : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    // Icon
                    Expanded(
                      flex: 1,
                      child: Icon(weatherIcon(h.weatherCode),
                          size: 18, color: iColor),
                    ),
                    // Temp
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${h.temperature.toStringAsFixed(1)}°',
                        style: const TextStyle(
                          color: AppColors.accentWarm,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Wind
                    Expanded(
                      flex: 3,
                      child: Row(children: [
                        Icon(Icons.air_rounded,
                            size: 12, color: AppColors.accent.withOpacity(0.7)),
                        const SizedBox(width: 3),
                        Text(
                          '${h.windSpeed.toStringAsFixed(1)} km/h',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ]),
                    ),
                    // Condition text
                    Expanded(
                      flex: 3,
                      child: Text(
                        weatherDescription(h.weatherCode),
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
 
  Widget _headerCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
 