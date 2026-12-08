import 'package:adhan/adhan.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';

enum PrayerType { fajr, sunrise, dhuhr, asr, maghrib, isha }

enum PrayerCalculationMethod {
  kemenag('kemenag'),
  mwl('mwl'),
  ummAlQura('umm_al_qura'),
  isna('isna');

  const PrayerCalculationMethod(this.code);
  final String code;

  static PrayerCalculationMethod fromCode(String? code) {
    return PrayerCalculationMethod.values.firstWhere(
      (m) => m.code == code,
      orElse: () => PrayerCalculationMethod.kemenag,
    );
  }

  String label(AppStrings strings) {
    switch (this) {
      case PrayerCalculationMethod.kemenag:
        return strings.methodKemenag;
      case PrayerCalculationMethod.mwl:
        return strings.methodMwl;
      case PrayerCalculationMethod.ummAlQura:
        return strings.methodUmmAlQura;
      case PrayerCalculationMethod.isna:
        return strings.methodIsna;
    }
  }
}

class PrayerEntry {
  const PrayerEntry({
    required this.type,
    required this.time,
    required this.isNext,
    required this.isPassed,
  });

  final PrayerType type;
  final DateTime time;
  final bool isNext;
  final bool isPassed;

  String label(AppStrings strings) {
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
}

class PrayerScheduleSnapshot {
  const PrayerScheduleSnapshot({
    required this.entries,
    required this.nextPrayerType,
    required this.nextPrayerTime,
    required this.skyPhase,
  });

  final List<PrayerEntry> entries;
  final PrayerType nextPrayerType;
  final DateTime nextPrayerTime;
  final SkyPhase skyPhase;

  Duration remainingFrom(DateTime now) {
    final diff = nextPrayerTime.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }
}

/// Offline-first prayer time calculation using `adhan` with selectable calculation methods.
class PrayerService {
  const PrayerService._();

  static CalculationParameters parametersFor(PrayerCalculationMethod method) {
    switch (method) {
      case PrayerCalculationMethod.kemenag:
        final params = CalculationMethod.singapore.getParameters();
        params.madhab = Madhab.shafi;
        return params;
      case PrayerCalculationMethod.mwl:
        final params = CalculationMethod.muslim_world_league.getParameters();
        params.madhab = Madhab.shafi;
        return params;
      case PrayerCalculationMethod.ummAlQura:
        final params = CalculationMethod.umm_al_qura.getParameters();
        params.madhab = Madhab.shafi;
        return params;
      case PrayerCalculationMethod.isna:
        final params = CalculationMethod.north_america.getParameters();
        params.madhab = Madhab.shafi;
        return params;
    }
  }

  static PrayerScheduleSnapshot compute({
    required double latitude,
    required double longitude,
    required DateTime now,
    PrayerCalculationMethod method = PrayerCalculationMethod.kemenag,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = parametersFor(method);
    final today = DateComponents.from(now);
    final todayTimes = PrayerTimes(coordinates, today, params);

    final tomorrowDate = now.add(const Duration(days: 1));
    final tomorrowTimes = PrayerTimes(
      coordinates,
      DateComponents.from(tomorrowDate),
      params,
    );

    final ordered = <(PrayerType, DateTime)>[
      (PrayerType.fajr, todayTimes.fajr.toLocal()),
      (PrayerType.sunrise, todayTimes.sunrise.toLocal()),
      (PrayerType.dhuhr, todayTimes.dhuhr.toLocal()),
      (PrayerType.asr, todayTimes.asr.toLocal()),
      (PrayerType.maghrib, todayTimes.maghrib.toLocal()),
      (PrayerType.isha, todayTimes.isha.toLocal()),
    ];

    PrayerType nextType = PrayerType.fajr;
    DateTime nextTime = tomorrowTimes.fajr.toLocal();

    for (final item in ordered) {
      if (item.$2.isAfter(now)) {
        nextType = item.$1;
        nextTime = item.$2;
        break;
      }
    }

    final entries = ordered.map((item) {
      final isNext = item.$1 == nextType && item.$2.day == nextTime.day;
      final isPassed = !isNext && item.$2.isBefore(now);
      return PrayerEntry(
        type: item.$1,
        time: item.$2,
        isNext: isNext,
        isPassed: isPassed,
      );
    }).toList();

    final skyPhase = _resolveSkyPhase(
      now: now,
      fajr: todayTimes.fajr.toLocal(),
      sunrise: todayTimes.sunrise.toLocal(),
      asr: todayTimes.asr.toLocal(),
      maghrib: todayTimes.maghrib.toLocal(),
      isha: todayTimes.isha.toLocal(),
    );

    return PrayerScheduleSnapshot(
      entries: entries,
      nextPrayerType: nextType,
      nextPrayerTime: nextTime,
      skyPhase: skyPhase,
    );
  }

  static SkyPhase _resolveSkyPhase({
    required DateTime now,
    required DateTime fajr,
    required DateTime sunrise,
    required DateTime asr,
    required DateTime maghrib,
    required DateTime isha,
  }) {
    if (now.isAfter(fajr) && now.isBefore(sunrise)) {
      return SkyPhase.fajr;
    }
    if (now.isAfter(sunrise) &&
        now.isBefore(maghrib.subtract(const Duration(minutes: 45)))) {
      return SkyPhase.day;
    }
    if (now.isAfter(asr) && now.isBefore(isha)) {
      return SkyPhase.maghrib;
    }
    return SkyPhase.night;
  }

  static String formatCountdown(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 2);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}
