import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'helpers.dart';

class LocationService {
  static Future<bool> requestLocationPermission() async {
    try {
      final permission = await Permission.location.request();
      return permission == PermissionStatus.granted;
    } catch (e) {
      Helpers.debugLog('Error requesting location permission: $e');
      return false;
    }
  }

  static Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      Helpers.debugLog('Error checking location service: $e');
      return false;
    }
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      if (!await isLocationServiceEnabled()) {
        Helpers.debugLog('Location services are disabled');
        return null;
      }

      // Check and request permission
      if (!await requestLocationPermission()) {
        Helpers.debugLog('Location permission denied');
        return null;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      Helpers.debugLog('Error getting current position: $e');
      return null;
    }
  }

  static Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        return _formatAddress(placemark);
      }
      return null;
    } catch (e) {
      Helpers.debugLog('Error getting address from coordinates: $e');
      return null;
    }
  }

  static Future<List<Location>> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      return locations;
    } catch (e) {
      Helpers.debugLog('Error getting coordinates from address: $e');
      return [];
    }
  }

  static double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    try {
      return Geolocator.distanceBetween(
        startLatitude,
        startLongitude,
        endLatitude,
        endLongitude,
      ) / 1000; // Convert to kilometers
    } catch (e) {
      Helpers.debugLog('Error calculating distance: $e');
      return 0.0;
    }
  }

  static bool isWithinRadius(
    double centerLat,
    double centerLng,
    double pointLat,
    double pointLng,
    double radiusKm,
  ) {
    final distance = calculateDistance(centerLat, centerLng, pointLat, pointLng);
    return distance <= radiusKm;
  }

  static String _formatAddress(Placemark placemark) {
    final components = <String>[];

    if (placemark.street?.isNotEmpty == true) {
      components.add(placemark.street!);
    }

    if (placemark.subLocality?.isNotEmpty == true) {
      components.add(placemark.subLocality!);
    }

    if (placemark.locality?.isNotEmpty == true) {
      components.add(placemark.locality!);
    }

    if (placemark.administrativeArea?.isNotEmpty == true) {
      components.add(placemark.administrativeArea!);
    }

    if (placemark.country?.isNotEmpty == true) {
      components.add(placemark.country!);
    }

    return components.join(', ');
  }

  static Future<String?> getCurrentAddress() async {
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        return await getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
      }
      return null;
    } catch (e) {
      Helpers.debugLog('Error getting current address: $e');
      return null;
    }
  }

  static Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      Helpers.debugLog('Error opening location settings: $e');
      return false;
    }
  }

  static Future<bool> openAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      Helpers.debugLog('Error opening app settings: $e');
      return false;
    }
  }

  // Helper method to get a formatted location string with distance
  static String formatLocationWithDistance(
    String location,
    double? userLat,
    double? userLng,
    double? jobLat,
    double? jobLng,
  ) {
    if (userLat != null && userLng != null && jobLat != null && jobLng != null) {
      final distance = calculateDistance(userLat, userLng, jobLat, jobLng);
      return '$location • ${Helpers.formatDistance(distance)}';
    }
    return location;
  }

  // Check if location permissions are permanently denied
  static Future<bool> isLocationPermissionPermanentlyDenied() async {
    try {
      final permission = await Permission.location.status;
      return permission == PermissionStatus.permanentlyDenied;
    } catch (e) {
      Helpers.debugLog('Error checking location permission status: $e');
      return false;
    }
  }

  // Get location permission status as string
  static Future<String> getLocationPermissionStatus() async {
    try {
      final permission = await Permission.location.status;
      switch (permission) {
        case PermissionStatus.granted:
          return 'Concedido';
        case PermissionStatus.denied:
          return 'Denegado';
        case PermissionStatus.restricted:
          return 'Restringido';
        case PermissionStatus.limited:
          return 'Limitado';
        case PermissionStatus.permanentlyDenied:
          return 'Permanentemente denegado';
        default:
          return 'Desconocido';
      }
    } catch (e) {
      Helpers.debugLog('Error getting location permission status: $e');
      return 'Error';
    }
  }

  // Filter jobs by location radius
  static List<T> filterByRadius<T>(
    List<T> items,
    double userLat,
    double userLng,
    double radiusKm,
    double? Function(T) getLatitude,
    double? Function(T) getLongitude,
  ) {
    return items.where((item) {
      final lat = getLatitude(item);
      final lng = getLongitude(item);
      if (lat == null || lng == null) return false;
      return isWithinRadius(userLat, userLng, lat, lng, radiusKm);
    }).toList();
  }

  // Sort items by distance from user
  static List<T> sortByDistance<T>(
    List<T> items,
    double userLat,
    double userLng,
    double? Function(T) getLatitude,
    double? Function(T) getLongitude,
  ) {
    items.sort((a, b) {
      final aLat = getLatitude(a);
      final aLng = getLongitude(a);
      final bLat = getLatitude(b);
      final bLng = getLongitude(b);

      if (aLat == null || aLng == null) return 1;
      if (bLat == null || bLng == null) return -1;

      final distanceA = calculateDistance(userLat, userLng, aLat, aLng);
      final distanceB = calculateDistance(userLat, userLng, bLat, bLng);

      return distanceA.compareTo(distanceB);
    });

    return items;
  }
}