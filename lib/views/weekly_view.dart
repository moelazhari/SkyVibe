import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '/models/weather_data.dart';
import '/constants/colors.dart';
import '/views/core.dart';
 
class WeeklyView extends StatelessWidget {
  final WeatherData data;
 
  const WeeklyView({super.key, required this.data});
 
  @override
  Widget build(BuildContext context) {
    final daily = data.daily;
 
    final minSpots = daily.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.tempMin))
        .toList();
    final maxSpots = daily.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.tempMax))
        .toList();
 
    final allTemps =
        daily.expand((d) => [d.tempMin, d.tempMax]).toList();
    final minY = allTemps.reduce((a, b) => a < b ? a : b) - 3;
    final maxY = allTemps.reduce((a, b) => a > b ? a : b) + 3;
 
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
                Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 10),
                  child: Row(children: [
                    const Text(
                      'WEEKLY TEMPERATURES',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(),
                    // Legend
                    _legendDot(const Color(0xFF4FC3F7), 'Min'),
                    const SizedBox(width: 12),
                    _legendDot(const Color(0xFFEF5350), 'Max'),
                    const SizedBox(width: 4),
                  ]),
                ),
                SizedBox(
                  height: 160,
                  child: LineChart(
                    LineChartData(
                      minY: minY,
                      maxY: maxY,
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
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= daily.length)
                                return const SizedBox.shrink();
                              return Text(
                                dayName(daily[idx].date),
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10),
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
                        // Min line — cool blue
                        LineChartBarData(
                          spots: minSpots,
                          isCurved: true,
                          curveSmoothness: 0.3,
                          color: const Color(0xFF4FC3F7),
                          barWidth: 2,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, __, ___, ____) =>
                                FlDotCirclePainter(
                              radius: 3.5,
                              color: const Color(0xFF4FC3F7),
                              strokeColor: AppColors.surface,
                              strokeWidth: 1.5,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFF4FC3F7).withOpacity(0.1),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // Max line — warm red
                        LineChartBarData(
                          spots: maxSpots,
                          isCurved: true,
                          curveSmoothness: 0.3,
                          color: const Color(0xFFEF5350),
                          barWidth: 2,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, __, ___, ____) =>
                                FlDotCirclePainter(
                              radius: 3.5,
                              color: const Color(0xFFEF5350),
                              strokeColor: AppColors.surface,
                              strokeWidth: 1.5,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFFEF5350).withOpacity(0.1),
                                Colors.transparent,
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
            _headerCell('DAY',   flex: 3),
            _headerCell('',      flex: 1),
            _headerCell('MIN',   flex: 2, color: const Color(0xFF4FC3F7)),
            _headerCell('MAX',   flex: 2, color: const Color(0xFFEF5350)),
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
            itemCount: daily.length,
            itemBuilder: (context, i) {
              final d      = daily[i];
              final iColor = weatherIconColor(d.weatherCode);
              final isToday = i == 0;
 
              return Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 2),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.accentWarm.withOpacity(0.07)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday
                      ? Border.all(
                          color: AppColors.accentWarm.withOpacity(0.2))
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 12),
                  child: Row(children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isToday ? 'Today' : dayName(d.date),
                            style: TextStyle(
                              color: isToday
                                  ? AppColors.accentWarm
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            shortDate(d.date),
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    // Icon
                    Expanded(
                      flex: 1,
                      child: Icon(weatherIcon(d.weatherCode),
                          size: 20, color: iColor),
                    ),
                    // Min
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${d.tempMin.toStringAsFixed(1)}°',
                        style: const TextStyle(
                          color: Color(0xFF4FC3F7),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    // Max
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${d.tempMax.toStringAsFixed(1)}°',
                        style: const TextStyle(
                          color: Color(0xFFEF5350),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Condition
                    Expanded(
                      flex: 3,
                      child: Text(
                        weatherDescription(d.weatherCode),
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11),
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
 
  Widget _headerCell(String text,
      {required int flex, Color color = AppColors.textSecondary}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
 
  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(label,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 10)),
    ]);
  }
}
 
