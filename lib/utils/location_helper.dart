import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';

class GeoCoords {
  final double latitude;
  final double longitude;

  const GeoCoords({required this.latitude, required this.longitude});
}

class LocationResult {
  final GeoCoords? coords;
  final bool isLoading;

  const LocationResult({this.coords, required this.isLoading});
}

Future<GeoCoords?> getCurrentLatLng({
  bool openSettingsIfDisabled = true,
}) async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    if (openSettingsIfDisabled) {
      await Geolocator.openLocationSettings();
    }
    return null;
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return null;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    if (openSettingsIfDisabled) {
      await Geolocator.openAppSettings();
    }
    return null;
  }

  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );

  return GeoCoords(latitude: position.latitude, longitude: position.longitude);
}

Future<LocationResult> getCurrentLatLngWithLoading({
  bool openSettingsIfDisabled = true,
}) async {
  try {
    final coords = await getCurrentLatLng(
      openSettingsIfDisabled: openSettingsIfDisabled,
    );
    return LocationResult(coords: coords, isLoading: false);
  } catch (_) {
    return const LocationResult(coords: null, isLoading: false);
  }
}

// DEVICE ID GENERATION IF NOT FOUND IN STORAGE
Future<String> getOrCreateDeviceId() async {
  final box = GetStorage();
  final existing = box.read('deviceId')?.toString();
  if (existing != null && existing.trim().isNotEmpty) {
    return existing.trim();
  }

  final generated = 'dev_${DateTime.now().millisecondsSinceEpoch}';
  await box.write('deviceId', generated);
  return generated;
}
