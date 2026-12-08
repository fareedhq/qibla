import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationAccessState {
  loading,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  fallback,
}

class UserLocationData {
  const UserLocationData({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.isFallback,
  });

  final double latitude;
  final double longitude;
  final String cityName;
  final bool isFallback;

  /// Fallback coordinates (Lhokseumawe, Indonesia) for emulators or denied GPS.
  static const fallbackLhokseumawe = UserLocationData(
    latitude: 5.1801,
    longitude: 97.1507,
    cityName: 'Lhokseumawe, Aceh',
    isFallback: true,
  );
}

/// Manages GPS location, reverse geocoding, permissions, and graceful fallback.
class LocationController extends ChangeNotifier {
  UserLocationData _location = UserLocationData.fallbackLhokseumawe;
  LocationAccessState _state = LocationAccessState.loading;

  UserLocationData get location => _location;
  LocationAccessState get state => _state;
  bool get isLoading => _state == LocationAccessState.loading;
  bool get needsPermissionAction =>
      _state == LocationAccessState.denied ||
      _state == LocationAccessState.deniedForever ||
      _state == LocationAccessState.serviceDisabled;

  Future<void> initialize() async {
    await refreshLocation(requestPermission: true);
  }

  Future<void> refreshLocation({bool requestPermission = true}) async {
    _state = LocationAccessState.loading;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _location = UserLocationData.fallbackLhokseumawe;
        _state = LocationAccessState.serviceDisabled;
        notifyListeners();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _location = UserLocationData.fallbackLhokseumawe;
        _state = LocationAccessState.denied;
        notifyListeners();
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _location = UserLocationData.fallbackLhokseumawe;
        _state = LocationAccessState.deniedForever;
        notifyListeners();
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        _location = UserLocationData.fallbackLhokseumawe;
        _state = LocationAccessState.fallback;
        notifyListeners();
        return;
      }

      final cityName = await _resolvePlaceName(
        position.latitude,
        position.longitude,
      );

      _location = UserLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: cityName,
        isFallback: false,
      );
      _state = LocationAccessState.granted;
      notifyListeners();
    } catch (_) {
      _location = UserLocationData.fallbackLhokseumawe;
      _state = LocationAccessState.fallback;
      notifyListeners();
    }
  }

  Future<void> openSettings() async {
    if (_state == LocationAccessState.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  Future<String> _resolvePlaceName(double lat, double lng) async {
    if (kIsWeb) {
      return '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}';
    }
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = <String>[
          if ((place.subLocality ?? '').trim().isNotEmpty)
            place.subLocality!.trim(),
          if ((place.locality ?? '').trim().isNotEmpty) place.locality!.trim(),
          if ((place.subAdministrativeArea ?? '').trim().isNotEmpty &&
              (place.locality ?? '').trim().isEmpty)
            place.subAdministrativeArea!.trim(),
        ];
        if (parts.isNotEmpty) {
          return parts.take(2).join(', ');
        }
        if ((place.administrativeArea ?? '').trim().isNotEmpty) {
          return place.administrativeArea!.trim();
        }
      }
    } catch (_) {
      // Offline mode: geocoding may fail without network; show coordinates cleanly.
    }
    return '${lat.toStringAsFixed(2)}°, ${lng.toStringAsFixed(2)}°';
  }
}

class LocationScope extends InheritedNotifier<LocationController> {
  const LocationScope({
    super.key,
    required LocationController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocationController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocationScope>();
    assert(scope != null, 'No LocationScope found in context');
    return scope!.notifier!;
  }
}
