import 'package:flutter_test/flutter_test.dart';
import 'package:qibla/core/localization/app_language.dart';
import 'package:qibla/core/localization/app_strings.dart';
import 'package:qibla/core/utils/hijri_date.dart';
import 'package:qibla/features/prayer/prayer_service.dart';

void main() {
  test('PrayerService computes 6 ordered prayer entries offline', () {
    final snapshot = PrayerService.compute(
      latitude: 5.1801,
      longitude: 97.1507,
      now: DateTime(2026, 12, 1, 10, 0),
    );

    expect(snapshot.entries.length, 6);
    for (int i = 0; i < snapshot.entries.length - 1; i++) {
      expect(
        snapshot.entries[i].time.isBefore(snapshot.entries[i + 1].time),
        isTrue,
      );
    }
    expect(
      PrayerService.formatCountdown(const Duration(hours: 1, minutes: 5, seconds: 9)),
      '01:05:09',
    );
  });

  test('AppStrings provides complete localized labels for id, en, ar', () {
    for (final lang in AppLanguage.values) {
      final strings = AppStrings.of(lang);
      expect(strings.appName, 'Qibla.');
      expect(strings.tabPrayer.isNotEmpty, isTrue);
      expect(strings.tabQibla.isNotEmpty, isTrue);
      expect(strings.tabTasbih.isNotEmpty, isTrue);
      expect(strings.qiblaAlignedBadge.isNotEmpty, isTrue);
    }
    expect(AppLanguage.ar.isRtl, isTrue);
    expect(AppLanguage.id.isRtl, isFalse);
  });

  test('HijriDate converts Gregorian dates offline into localized strings', () {
    final hijri = HijriDate.fromGregorian(DateTime(2026, 12, 8));
    expect(hijri.year, greaterThanOrEqualTo(1448));
    expect(hijri.format(AppLanguage.id), endsWith('H'));
    expect(hijri.format(AppLanguage.en), endsWith('AH'));
    expect(hijri.format(AppLanguage.ar), endsWith('هـ'));
  });
}
