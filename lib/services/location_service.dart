import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double? latitude;
  final double? longitude;
  final String? error;

  LocationResult._({this.latitude, this.longitude, this.error});

  factory LocationResult.success(double lat, double lon) {
    return LocationResult._(latitude: lat, longitude: lon);
  }

  factory LocationResult.failure(String error) {
    return LocationResult._(error: error);
  }

  bool get isSuccess => error == null;
}

class LocationService {

  Future<LocationResult> getCurrentLocation() async {
    try {

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationResult.failure(
          'Location services are disabled. Please enable GPS.'
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return LocationResult.failure(
          'Geolocation is not available, please enable it in your App settings.'
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      return LocationResult.success(position.latitude, position.longitude);

    } catch (e) {
      return LocationResult.failure('Failed to get location. Please try again.');
    }
  }

}