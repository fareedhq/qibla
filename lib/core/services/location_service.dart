import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LocationAccessState {
  loading,
  granted,
  manual,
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
    this.isManual = false,
  });

  final double latitude;
  final double longitude;
  final String cityName;
  final bool isFallback;
  final bool isManual;

  /// Fallback coordinates (Lhokseumawe, Indonesia) for emulators or denied GPS.
  static const fallbackLhokseumawe = UserLocationData(
    latitude: 5.1801,
    longitude: 97.1507,
    cityName: 'Lhokseumawe, Aceh',
    isFallback: true,
  );

  /// Curated offline city presets for quick manual selection.
  static const List<UserLocationData> presetCities = [
    UserLocationData(
      latitude: 5.1801,
      longitude: 97.1507,
      cityName: 'Lhokseumawe, Aceh',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: 5.5483,
      longitude: 95.3238,
      cityName: 'Banda Aceh',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: -6.2088,
      longitude: 106.8456,
      cityName: 'Jakarta',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: -6.9175,
      longitude: 107.6191,
      cityName: 'Bandung',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: -7.7956,
      longitude: 110.3695,
      cityName: 'Yogyakarta',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: -7.2575,
      longitude: 112.7521,
      cityName: 'Surabaya',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: 3.5952,
      longitude: 98.6722,
      cityName: 'Medan',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: -5.1477,
      longitude: 119.4327,
      cityName: 'Makassar',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: 21.4225,
      longitude: 39.8262,
      cityName: 'Makkah',
      isFallback: false,
      isManual: true,
    ),
    UserLocationData(
      latitude: 24.4672,
      longitude: 39.6112,
      cityName: 'Madinah',
      isFallback: false,
      isManual: true,
    ),
  ];
}

/// Manages GPS location, reverse geocoding, manual city overrides, permissions, and graceful fallback.
class LocationController extends ChangeNotifier {
  static const _keyManualCity = 'qibla_manual_city_name';

  UserLocationData _location = UserLocationData.fallbackLhokseumawe;
  LocationAccessState _state = LocationAccessState.loading;

  UserLocationData get location => _location;
  LocationAccessState get state => _state;
  bool get isLoading => _state == LocationAccessState.loading;
  bool get isManual => _state == LocationAccessState.manual;
  bool get needsPermissionAction =>
      _state == LocationAccessState.denied ||
      _state == LocationAccessState.deniedForever ||
      _state == LocationAccessState.serviceDisabled;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCity = prefs.getString(_keyManualCity);
    if (savedCity != null) {
      final match = UserLocationData.presetCities
          .where((c) => c.cityName == savedCity)
          .firstOrNull;
      if (match != null) {
        _location = match;
        _state = LocationAccessState.manual;
        notifyListeners();
        return;
      }
    }
    await refreshLocation(requestPermission: true);
  }

  Future<void> setManualCity(UserLocationData city) async {
    _location = city;
    _state = LocationAccessState.manual;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyManualCity, city.cityName);
  }

  Future<void> useAutomaticGps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyManualCity);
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
