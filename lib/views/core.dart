import 'package:flutter/material.dart';
import '/constants/colors.dart';


class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
 
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withOpacity(0.55),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
 
class LocationHeader extends StatelessWidget {
  final String cityName;
  final String region;
  final String country;
 
  const LocationHeader({
    super.key,
    required this.cityName,
    required this.region,
    required this.country,
  });
 
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(
        cityName,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        '$region, $country',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textSecondary.withOpacity(0.8),
          fontSize: 13,
          letterSpacing: 0.2,
        ),
      ),
    ]);
  }
}
