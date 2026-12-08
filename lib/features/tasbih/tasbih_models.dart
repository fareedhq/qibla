import '../../core/localization/app_strings.dart';

enum DhikrId { subhanallah, alhamdulillah, allahuAkbar, astaghfirullah }

class DhikrPreset {
  const DhikrPreset({
    required this.id,
    required this.arabic,
    required this.transliteration,
  });

  final DhikrId id;
  final String arabic;
  final String transliteration;

  String meaning(AppStrings strings) {
    switch (id) {
      case DhikrId.subhanallah:
        return strings.subhanallahMeaning;
      case DhikrId.alhamdulillah:
        return strings.alhamdulillahMeaning;
      case DhikrId.allahuAkbar:
        return strings.allahuAkbarMeaning;
      case DhikrId.astaghfirullah:
        return strings.astaghfirullahMeaning;
    }
  }

  static const List<DhikrPreset> presets = [
    DhikrPreset(
      id: DhikrId.subhanallah,
      arabic: 'سُبْحَانَ اللَّهِ',
      transliteration: 'Subhanallah',
    ),
    DhikrPreset(
      id: DhikrId.alhamdulillah,
      arabic: 'الْحَمْدُ لِلَّهِ',
      transliteration: 'Alhamdulillah',
    ),
    DhikrPreset(
      id: DhikrId.allahuAkbar,
      arabic: 'اللَّهُ أَكْبَرُ',
      transliteration: 'Allahu Akbar',
    ),
    DhikrPreset(
      id: DhikrId.astaghfirullah,
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      transliteration: 'Astaghfirullah',
    ),
  ];
}
