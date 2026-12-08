import 'app_language.dart';

/// Centralized localization strings for Indonesian (id), English (en), and Arabic (ar).
/// Every visible string in the application is sourced from this class.
class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  static AppStrings of(AppLanguage language) => AppStrings._(language);

  String _pick({
    required String id,
    required String en,
    required String ar,
  }) {
    switch (language) {
      case AppLanguage.id:
        return id;
      case AppLanguage.en:
        return en;
      case AppLanguage.ar:
        return ar;
    }
  }

  // Brand
  String get appName => 'Qibla.';
  String get appTagline => _pick(
        id: 'Kiblat, Jadwal Sholat & Tasbih',
        en: 'Qibla, Prayer Times & Tasbih',
        ar: 'القبلة ومواقيت الصلاة والتسبيح',
      );

  // Onboarding / Language Selection
  String get chooseLanguageTitle => _pick(
        id: 'Pilih Bahasa',
        en: 'Choose Language',
        ar: 'اختر اللغة',
      );
  String get chooseLanguageSubtitle => _pick(
        id: 'Anda dapat mengubahnya kapan saja dari bagian atas aplikasi.',
        en: 'You can change this anytime from the top bar.',
        ar: 'يمكنك تغيير اللغة في أي وقت من الشريط العلوي.',
      );
  String get languageIndonesiaSub => 'Indonesia';
  String get languageEnglishSub => 'International';
  String get languageArabicSub => 'العربية (RTL)';

  // Navigation Tabs
  String get tabPrayer => _pick(id: 'Jadwal', en: 'Prayer', ar: 'المواقيت');
  String get tabQibla => _pick(id: 'Kiblat', en: 'Qibla', ar: 'القبلة');
  String get tabTasbih => _pick(id: 'Tasbih', en: 'Tasbih', ar: 'التسبيح');

  // Header & Theme
  String get switchThemeTooltip => _pick(
        id: 'Ganti Tema',
        en: 'Toggle Theme',
        ar: 'تبديل المظهر',
      );
  String get switchLanguageTooltip => _pick(
        id: 'Ganti Bahasa',
        en: 'Change Language',
        ar: 'تغيير اللغة',
      );
  String get refreshLocationTooltip => _pick(
        id: 'Perbarui Lokasi',
        en: 'Refresh Location',
        ar: 'تحديث الموقع',
      );

  // Prayer Times Screen
  String get nextPrayerLabel => _pick(
        id: 'SHOLAT BERIKUTNYA',
        en: 'NEXT PRAYER',
        ar: 'الصلاة القادمة',
      );
  String get remainingTimeLabel => _pick(
        id: 'Menuju waktu sholat',
        en: 'Time remaining',
        ar: 'الوقت المتبقي',
      );
  String get todayScheduleTitle => _pick(
        id: 'Jadwal Hari Ini',
        en: "Today's Schedule",
        ar: 'مواقيت اليوم',
      );
  String get calculationMethodLabel => _pick(
        id: 'Offline • Kemenag RI',
        en: 'Offline • Kemenag / MWL',
        ar: 'دون إنترنت • حساب فلكي',
      );
  String get nowActiveBadge => _pick(
        id: 'Berikutnya',
        en: 'Up Next',
        ar: 'القادمة',
      );
  String get passedLabel => _pick(
        id: 'Selesai',
        en: 'Passed',
        ar: 'مضت',
      );

  // Prayer Names
  String get prayerFajr => _pick(id: 'Subuh', en: 'Fajr', ar: 'الفجر');
  String get prayerSunrise => _pick(id: 'Terbit', en: 'Sunrise', ar: 'الشروق');
  String get prayerDhuhr => _pick(id: 'Dzuhur', en: 'Dhuhr', ar: 'الظهر');
  String get prayerAsr => _pick(id: 'Ashar', en: 'Asr', ar: 'العصر');
  String get prayerMaghrib => _pick(id: 'Maghrib', en: 'Maghrib', ar: 'المغرب');
  String get prayerIsha => _pick(id: 'Isya', en: 'Isha', ar: 'العشاء');

  // Location & Permissions
  String get detectingLocation => _pick(
        id: 'Mendeteksi lokasi...',
        en: 'Detecting location...',
        ar: 'جارٍ تحديد الموقع...',
      );
  String get fallbackLocationBadge => _pick(
        id: 'Lokasi Default',
        en: 'Fallback Location',
        ar: 'موقع افتراضي',
      );
  String get locationPermissionTitle => _pick(
        id: 'Izin Lokasi Diperlukan',
        en: 'Location Access Needed',
        ar: 'يلزم إذن الموقع',
      );
  String get locationPermissionDesc => _pick(
        id: 'Aktifkan GPS agar jadwal sholat dan arah Kiblat dihitung akurat sesuai posisi Anda secara offline. Saat ini menggunakan lokasi cadangan.',
        en: 'Enable GPS to compute accurate offline prayer times and Qibla direction for your position. Currently using a fallback location.',
        ar: 'فعّل الموقع لحساب مواقيت الصلاة واتجاه القبلة بدقة دون إنترنت. يتم حاليًا استخدام موقع افتراضي.',
      );
  String get grantPermissionButton => _pick(
        id: 'Izinkan Lokasi',
        en: 'Allow Location',
        ar: 'السماح بالموقع',
      );
  String get openSettingsButton => _pick(
        id: 'Buka Pengaturan',
        en: 'Open Settings',
        ar: 'فتح الإعدادات',
      );
  String get locationServiceDisabledDesc => _pick(
        id: 'Layanan lokasi (GPS) perangkat sedang nonaktif. Aktifkan GPS untuk akurasi penuh.',
        en: 'Device location services (GPS) are disabled. Enable GPS for full accuracy.',
        ar: 'خدمات الموقع معطلة على الجهاز. فعّل GPS للحصول على دقة كاملة.',
      );

  // Qibla Compass Screen
  String get qiblaTitle => _pick(
        id: 'Kompas Kiblat',
        en: 'Qibla Compass',
        ar: 'بوصلة القبلة',
      );
  String get qiblaAlignedBadge => _pick(
        id: 'Tepat Menghadap Kiblat',
        en: 'Aligned with Qibla',
        ar: 'متجه نحو القبلة تماماً',
      );
  String get qiblaTurnRight => _pick(
        id: 'Putar ke kanan',
        en: 'Rotate right',
        ar: 'استدر يميناً',
      );
  String get qiblaTurnLeft => _pick(
        id: 'Putar ke kiri',
        en: 'Rotate left',
        ar: 'استدر يساراً',
      );
  String get qiblaAngleLabel => _pick(
        id: 'Sudut Kiblat',
        en: 'Qibla Angle',
        ar: 'زاوية القبلة',
      );
  String get distanceToMakkahLabel => _pick(
        id: 'Jarak ke Mekkah',
        en: 'Distance to Makkah',
        ar: 'المسافة إلى مكة',
      );
  String get currentHeadingLabel => _pick(
        id: 'Arah Perangkat',
        en: 'Device Heading',
        ar: 'اتجاه الجهاز',
      );
  String get unitKm => _pick(id: 'km', en: 'km', ar: 'كم');
  String get cardinalN => _pick(id: 'U', en: 'N', ar: 'ش');
  String get cardinalE => _pick(id: 'T', en: 'E', ar: 'شر');
  String get cardinalS => _pick(id: 'S', en: 'S', ar: 'ج');
  String get cardinalW => _pick(id: 'B', en: 'W', ar: 'غ');

  String get calibrationWarningTitle => _pick(
        id: 'Akurasi Sensor Rendah',
        en: 'Low Sensor Accuracy',
        ar: 'دقة المستشعر منخفضة',
      );
  String get calibrationWarningDesc => _pick(
        id: 'Gerakkan ponsel membentuk angka 8 untuk mengkalibrasi kompas dan jauhkan dari benda magnetis.',
        en: 'Move your phone in a figure-8 motion to calibrate the compass and keep away from magnetic objects.',
        ar: 'حرّك هاتفك على شكل رقم 8 لمعايرة البوصلة وأبعده عن الأجسام المغناطيسية.',
      );
  String get noCompassSensorTitle => _pick(
        id: 'Sensor Magnetometer Tidak Tersedia',
        en: 'Compass Sensor Unavailable',
        ar: 'مستشعر البوصلة غير متوفر',
      );
  String get noCompassSensorDesc => _pick(
        id: 'Perangkat atau emulator ini tidak memiliki sensor kompas. Geser kontrol di bawah untuk mensimulasikan arah.',
        en: 'This device or emulator has no magnetometer sensor. Drag the slider below to simulate heading.',
        ar: 'هذا الجهاز لا يحتوي على مستشعر بوصلة. اسحب شريط التمرير أدناه لمحاكاة الاتجاه.',
      );
  String get simulateHeadingLabel => _pick(
        id: 'Simulasi Kompas',
        en: 'Simulate Heading',
        ar: 'محاكاة البوصلة',
      );

  // Tasbih Screen
  String get tasbihTitle => _pick(
        id: 'Tasbih Digital',
        en: 'Digital Tasbih',
        ar: 'المسبحة الرقمية',
      );
  String get tapToCountHint => _pick(
        id: 'Ketuk lingkaran untuk menghitung',
        en: 'Tap the ring to count',
        ar: 'انقر على الدائرة للتسبيح',
      );
  String get targetLabel => _pick(
        id: 'Target',
        en: 'Target',
        ar: 'الهدف',
      );
  String get totalSessionLabel => _pick(
        id: 'Total Dzikir',
        en: 'Total Count',
        ar: 'المجموع الكلي',
      );
  String get targetReachedBadge => _pick(
        id: 'Target Tercapai',
        en: 'Target Reached',
        ar: 'تم إكمال العدد',
      );
  String get resetButton => _pick(
        id: 'Reset',
        en: 'Reset',
        ar: 'إعادة ضبط',
      );
  String get resetDialogTitle => _pick(
        id: 'Reset Hitungan?',
        en: 'Reset Counter?',
        ar: 'إعادة ضبط العداد؟',
      );
  String get resetDialogMessage => _pick(
        id: 'Hitungan tasbih saat ini akan dikembalikan ke 0.',
        en: 'Your current tasbih count will be reset to 0.',
        ar: 'سيتم إرجاع عداد التسبيح الحالي إلى صفر.',
      );
  String get cancelAction => _pick(
        id: 'Batal',
        en: 'Cancel',
        ar: 'إلغاء',
      );
  String get confirmResetAction => _pick(
        id: 'Ya, Reset',
        en: 'Yes, Reset',
        ar: 'نعم، إعادة',
      );
  String get unlimitedLabel => '∞';

  // Dhikr Meanings
  String get subhanallahMeaning => _pick(
        id: 'Maha Suci Allah',
        en: 'Glory be to Allah',
        ar: 'تنزيه الله عن كل نقص',
      );
  String get alhamdulillahMeaning => _pick(
        id: 'Segala puji bagi Allah',
        en: 'All praise is due to Allah',
        ar: 'الثناء على الله وشكره',
      );
  String get allahuAkbarMeaning => _pick(
        id: 'Allah Maha Besar',
        en: 'Allah is the Greatest',
        ar: 'الله أعظم من كل شيء',
      );
  String get astaghfirullahMeaning => _pick(
        id: 'Aku memohon ampun kepada Allah',
        en: 'I seek forgiveness from Allah',
        ar: 'أطلب المغفرة من الله',
      );

  // Cardinal direction helper (e.g., 292.4° NW)
  String cardinalDirection(double degrees) {
    final normalized = (degrees % 360 + 360) % 360;
    if (language == AppLanguage.id) {
      const dirs = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
      return dirs[((normalized + 22.5) ~/ 45) % 8];
    } else if (language == AppLanguage.ar) {
      const dirs = [
        'شمال',
        'ش.شرق',
        'شرق',
        'ج.شرق',
        'جنوب',
        'ج.غرب',
        'غرب',
        'ش.غرب',
      ];
      return dirs[((normalized + 22.5) ~/ 45) % 8];
    } else {
      const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
      return dirs[((normalized + 22.5) ~/ 45) % 8];
    }
  }
}
