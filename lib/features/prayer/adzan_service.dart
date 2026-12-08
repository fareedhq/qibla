import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../core/localization/app_strings.dart';
import 'prayer_service.dart';

/// Manages Makkah Adzan audio playback, per-prayer toggle persistence,
/// and offline scheduled local notifications via `flutter_local_notifications`.
class AdzanController extends ChangeNotifier {
  static const _channelId = 'qibla_adzan_makkah_v1';
  static const _prefsPrefix = 'qibla_adzan_enabled_';

  static const List<PrayerType> adzanPrayers = [
    PrayerType.fajr,
    PrayerType.dhuhr,
    PrayerType.asr,
    PrayerType.maghrib,
    PrayerType.isha,
  ];

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<PrayerType, bool> _enabled = {
    for (final p in adzanPrayers) p: true,
  };

  bool _initialized = false;
  bool _isPlaying = false;
  String? _lastTriggeredKey;

  bool get isPlaying => _isPlaying;

  bool isEnabled(PrayerType type) => _enabled[type] ?? false;

  int get enabledCount =>
      adzanPrayers.where((p) => _enabled[p] == true).length;

  Future<void> initialize() async {
    if (_initialized) return;

    // 1. Load saved per-prayer toggles
    final prefs = await SharedPreferences.getInstance();
    for (final prayer in adzanPrayers) {
      _enabled[prayer] = prefs.getBool('$_prefsPrefix${prayer.name}') ?? true;
    }

    // 2. Listen to audio player completion state
    _audioPlayer.onPlayerStateChanged.listen((state) {
      final playing = state == PlayerState.playing;
      if (playing != _isPlaying) {
        _isPlaying = playing;
        notifyListeners();
      }
    });

    // 3. Initialize timezone & local notifications (skip on Web/Windows desktop)
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      try {
        tz_data.initializeTimeZones();
        final offsetMinutes = DateTime.now().timeZoneOffset.inMinutes;
        tz.setLocalLocation(_resolveLocationForOffset(offsetMinutes));

        const androidInit =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosInit = DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

        await _notifications.initialize(
          const InitializationSettings(android: androidInit, iOS: iosInit),
        );

        final androidPlugin =
            _notifications.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
        await androidPlugin?.requestExactAlarmsPermission();
      } catch (e) {
        debugPrint('AdzanController notification init skipped: $e');
      }
    }

    _initialized = true;
    notifyListeners();
  }

  /// Resolves a matching TZ location for the device's local UTC offset cleanly offline.
  static tz.Location _resolveLocationForOffset(int offsetMinutes) {
    final targetMs = offsetMinutes * 60 * 1000;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    // Prefer Indonesia/Asia zones when offset matches WIB/WITA/WIT
    const preferred = [
      'Asia/Jakarta',
      'Asia/Makassar',
      'Asia/Jayapura',
      'Asia/Singapore',
      'Asia/Riyadh',
    ];
    for (final name in preferred) {
      try {
        final loc = tz.getLocation(name);
        if (loc.timeZone(nowMs).offset == targetMs) return loc;
      } catch (_) {}
    }
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.timeZone(nowMs).offset == targetMs) return loc;
    }
    return tz.UTC;
  }

  Future<void> togglePrayerAdzan(
    PrayerType type, {
    required double latitude,
    required double longitude,
    required String cityName,
    required AppStrings strings,
    PrayerCalculationMethod method = PrayerCalculationMethod.kemenag,
  }) async {
    if (!adzanPrayers.contains(type)) return;
    final next = !(_enabled[type] ?? true);
    _enabled[type] = next;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_prefsPrefix${type.name}', next);

    await scheduleUpcomingPrayers(
      latitude: latitude,
      longitude: longitude,
      cityName: cityName,
      strings: strings,
      method: method,
    );
  }

  /// Schedules exact local notifications with custom Makkah Adzan sound
  /// for today's remaining prayers and tomorrow's 5 prayers.
  Future<void> scheduleUpcomingPrayers({
    required double latitude,
    required double longitude,
    required String cityName,
    required AppStrings strings,
    PrayerCalculationMethod method = PrayerCalculationMethod.kemenag,
  }) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    if (!_initialized) {
      await initialize();
    }

    try {
      await _notifications.cancelAll();

      final now = DateTime.now();
      final coordinates = Coordinates(latitude, longitude);
      final params = PrayerService.parametersFor(method);

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          strings.adzanChannelName,
          channelDescription: strings.adzanChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          sound: const RawResourceAndroidNotificationSound('adzan'),
          playSound: true,
          enableVibration: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      int notificationId = 100;
      for (int dayOffset = 0; dayOffset <= 1; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        final times = PrayerTimes(
          coordinates,
          DateComponents.from(targetDate),
          params,
        );

        final map = <PrayerType, DateTime>{
          PrayerType.fajr: times.fajr.toLocal(),
          PrayerType.dhuhr: times.dhuhr.toLocal(),
          PrayerType.asr: times.asr.toLocal(),
          PrayerType.maghrib: times.maghrib.toLocal(),
          PrayerType.isha: times.isha.toLocal(),
        };

        for (final prayer in adzanPrayers) {
          notificationId++;
          if (!isEnabled(prayer)) continue;
          final scheduledLocal = map[prayer]!;
          if (!scheduledLocal.isAfter(now)) continue;

          final tzTime = tz.TZDateTime.from(scheduledLocal, tz.local);
          final prayerName = _prayerName(prayer, strings);

          try {
            await _notifications.zonedSchedule(
              notificationId,
              strings.adzanNotificationTitle(prayerName),
              strings.adzanNotificationBody(cityName),
              tzTime,
              details,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          } catch (_) {
            // Graceful fallback if exact alarm permission is not granted yet
            await _notifications.zonedSchedule(
              notificationId,
              strings.adzanNotificationTitle(prayerName),
              strings.adzanNotificationBody(cityName),
              tzTime,
              details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('AdzanController scheduling error: $e');
    }
  }

  /// Checks every second while app is open: if an enabled prayer time hits right now,
  /// plays the Makkah Adzan automatically in-app.
  void checkForegroundPrayerTrigger({
    required PrayerScheduleSnapshot snapshot,
    required DateTime now,
  }) {
    for (final entry in snapshot.entries) {
      if (!adzanPrayers.contains(entry.type) || !isEnabled(entry.type)) {
        continue;
      }
      final diffSec = now.difference(entry.time).inSeconds;
      if (diffSec >= 0 && diffSec <= 2) {
        final key =
            '${entry.type.name}_${entry.time.year}_${entry.time.month}_${entry.time.day}';
        if (_lastTriggeredKey != key) {
          _lastTriggeredKey = key;
          playAdzan();
        }
      }
    }
  }

  Future<void> playAdzan() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setReleaseMode(ReleaseMode.stop);
      await _audioPlayer.play(AssetSource('audio/adzan.mp3'));
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Adzan audio playback error: $e');
    }
  }

  Future<void> stopAdzan() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> toggleTestAdzan({
    required String cityName,
    required AppStrings strings,
  }) async {
    if (_isPlaying) {
      await stopAdzan();
      return;
    }
    await playAdzan();

    // Also show an immediate notification preview on mobile
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      try {
        await _notifications.show(
          999,
          strings.adzanPlayingStatus,
          strings.adzanNotificationBody(cityName),
          NotificationDetails(
            android: AndroidNotificationDetails(
              'qibla_adzan_preview_v1',
              strings.adzanChannelName,
              channelDescription: strings.adzanChannelDesc,
              importance: Importance.high,
              priority: Priority.high,
              playSound: false, // Audio already playing smoothly via AudioPlayer
            ),
          ),
        );
      } catch (_) {}
    }
  }

  String _prayerName(PrayerType type, AppStrings strings) {
    switch (type) {
      case PrayerType.fajr:
        return strings.prayerFajr;
      case PrayerType.sunrise:
        return strings.prayerSunrise;
      case PrayerType.dhuhr:
        return strings.prayerDhuhr;
      case PrayerType.asr:
        return strings.prayerAsr;
      case PrayerType.maghrib:
        return strings.prayerMaghrib;
      case PrayerType.isha:
        return strings.prayerIsha;
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

class AdzanScope extends InheritedNotifier<AdzanController> {
  const AdzanScope({
    super.key,
    required AdzanController controller,
    required super.child,
  }) : super(notifier: controller);

  static AdzanController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AdzanScope>();
    assert(scope != null, 'No AdzanScope found in context');
    return scope!.notifier!;
  }
}
