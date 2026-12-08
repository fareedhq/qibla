import '../localization/app_language.dart';

/// Pure-Dart offline Hijri (Islamic) calendar converter using the Kuwaiti algorithm.
/// Works 100% offline with localized month names for Indonesian, English, and Arabic.
class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  final int year;
  final int month; // 1..12
  final int day;

  static HijriDate fromGregorian(DateTime date) {
    final gYear = date.year;
    final gMonth = date.month;
    final gDay = date.day;

    // Julian Day Number (Gregorian)
    final a = (14 - gMonth) ~/ 12;
    final y = gYear + 4800 - a;
    final m = gMonth + 12 * a - 3;
    final jd = gDay +
        ((153 * m + 2) ~/ 5) +
        365 * y +
        (y ~/ 4) -
        (y ~/ 100) +
        (y ~/ 400) -
        32045;

    // Kuwaiti civil Islamic calendar conversion
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final hMonth = (24 * l) ~/ 709;
    final hDay = l - (709 * hMonth) ~/ 24;
    final hYear = 30 * n + j - 30;

    return HijriDate(
      year: hYear,
      month: hMonth.clamp(1, 12),
      day: hDay.clamp(1, 30),
    );
  }

  static const _monthsId = [
    'Muharram',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    'Syaban',
    'Ramadhan',
    'Syawal',
    'Dzulqadah',
    'Dzulhijjah',
  ];

  static const _monthsEn = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Thani',
    'Rajab',
    'Shaban',
    'Ramadan',
    'Shawwal',
    'Dhul Qadah',
    'Dhul Hijjah',
  ];

  static const _monthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  String format(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.id:
        return '$day ${_monthsId[month - 1]} $year H';
      case AppLanguage.en:
        return '$day ${_monthsEn[month - 1]} $year AH';
      case AppLanguage.ar:
        return '$day ${_monthsAr[month - 1]} $year هـ';
    }
  }
}
