import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prayer_service.dart';

/// Tracks daily 5-prayer completion and consecutive-day streak offline in SharedPreferences.
class PrayerTrackerController extends ChangeNotifier {
  static const _keyPrefix = 'qibla_tracker_';

  static const List<PrayerType> trackablePrayers = [
    PrayerType.fajr,
    PrayerType.dhuhr,
    PrayerType.asr,
    PrayerType.maghrib,
    PrayerType.isha,
  ];

  final Set<PrayerType> _completedToday = {};
  int _streakDays = 0;
  String _loadedDayKey = '';

  int get completedCount => _completedToday.length;
  int get totalCount => trackablePrayers.length;
  int get streakDays => _streakDays;
  bool get isAllCompleted => completedCount == totalCount;

  bool isCompleted(PrayerType type) => _completedToday.contains(type);

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    _loadedDayKey = _dayKey(today);

    _completedToday.clear();
    final saved = prefs.getStringList('$_keyPrefix$_loadedDayKey') ?? const [];
    for (final name in saved) {
      for (final p in trackablePrayers) {
        if (p.name == name) {
          _completedToday.add(p);
        }
      }
    }

    _streakDays = _computeStreak(prefs, today);
    notifyListeners();
  }

  Future<void> toggle(PrayerType type) async {
    if (!trackablePrayers.contains(type)) return;
    final today = DateTime.now();
    final key = _dayKey(today);
    if (key != _loadedDayKey) {
      _completedToday.clear();
      _loadedDayKey = key;
    }

    if (_completedToday.contains(type)) {
      _completedToday.remove(type);
    } else {
      _completedToday.add(type);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      '$_keyPrefix$key',
      _completedToday.map((e) => e.name).toList(),
    );

    _streakDays = _computeStreak(prefs, today);
    notifyListeners();
  }

  int _computeStreak(SharedPreferences prefs, DateTime today) {
    int streak = 0;
    for (int i = 0; i < 365; i++) {
      final date = today.subtract(Duration(days: i));
      final list = prefs.getStringList('$_keyPrefix${_dayKey(date)}') ?? const [];
      if (list.length >= totalCount) {
        streak++;
      } else if (i == 0) {
        // Today isn't finished yet; still count streak up through yesterday
        continue;
      } else {
        break;
      }
    }
    return streak;
  }
}

class PrayerTrackerScope extends InheritedNotifier<PrayerTrackerController> {
  const PrayerTrackerScope({
    super.key,
    required PrayerTrackerController controller,
    required super.child,
  }) : super(notifier: controller);

  static PrayerTrackerController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<PrayerTrackerScope>();
    assert(scope != null, 'No PrayerTrackerScope found in context');
    return scope!.notifier!;
  }
}
