import 'package:geolocator/geolocator.dart';
class LocationService {
  Future<Position?> determinePosition(
      Function(String title, String content) onError) async {
    bool serviceEnabled;
    LocationPermission permission;


    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      onError('Location Services Disabled', 'Location services are disabled. Please enable them in your device settings.',
      );
      return null;
    }

    // Check for location permissions.
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        onError(
          'Location Permission Denied',
          'Location permissions are required to show your current position.',
        );
        return null;
      }
    }

    // Handle permissions permanently denied.
    if (permission == LocationPermission.deniedForever) {
      onError('Permission Permanently Denied', 'Location permissions are permanently denied. Please enable them in your app settings.',
      );
      return null;
    }

    //  Permissions granted then proceed to get the position.
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      onError(
        'Location Error',
        'Could not fetch current location. Ensure GPS signal is available. Error: $e',
      );
      return null;
    }
  }
}
