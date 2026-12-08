import 'package:flutter/material.dart';
import '../../core/localization/app_language.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class DailyDuaItem {
  const DailyDuaItem({
    required this.titleId,
    required this.titleEn,
    required this.titleAr,
    required this.arabic,
    required this.transliteration,
    required this.meaningId,
    required this.meaningEn,
    required this.meaningAr,
  });

  final String titleId;
  final String titleEn;
  final String titleAr;
  final String arabic;
  final String transliteration;
  final String meaningId;
  final String meaningEn;
  final String meaningAr;

  String title(AppLanguage lang) => switch (lang) {
        AppLanguage.id => titleId,
        AppLanguage.en => titleEn,
        AppLanguage.ar => titleAr,
      };

  String meaning(AppLanguage lang) => switch (lang) {
        AppLanguage.id => meaningId,
        AppLanguage.en => meaningEn,
        AppLanguage.ar => meaningAr,
      };

  static const List<DailyDuaItem> items = [
    DailyDuaItem(
      titleId: 'Dzikir Pagi & Petang',
      titleEn: 'Morning & Evening Protection',
      titleAr: 'أذكار الصباح والمساء',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration:
          'Bismillahilladzi la yadhurru ma\'asmihi syai\'un fil ardhi wa la fis sama\'i wa huwas sami\'ul \'alim',
      meaningId:
          'Dengan menyebut nama Allah yang bersama nama-Nya tidak ada sesuatu pun di bumi dan di langit yang dapat membahayakan, dan Dia Maha Mendengar lagi Maha Mengetahui.',
      meaningEn:
          'In the Name of Allah, with Whose Name nothing on earth or in heaven can cause harm, and He is the All-Hearing, All-Knowing.',
      meaningAr: 'تُقال ثلاث مرات صباحاً ومساءً للحفظ والوقاية بإذن الله.',
    ),
    DailyDuaItem(
      titleId: 'Doa Keluar Rumah',
      titleEn: 'Leaving the Home',
      titleAr: 'دعاء الخروج من المنزل',
      arabic:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      transliteration:
          'Bismillahi tawakkaltu \'alallahi la hawla wa la quwwata illa billah',
      meaningId:
          'Dengan nama Allah, aku bertawakkal kepada Allah, tiada daya dan kekuatan melainkan dengan pertolongan Allah.',
      meaningEn:
          'In the Name of Allah, I place my trust in Allah; there is no might nor power except through Allah.',
      meaningAr: 'دعاء التوكل على الله عند الخروج من البيت.',
    ),
    DailyDuaItem(
      titleId: 'Doa Masuk Masjid',
      titleEn: 'Entering the Mosque',
      titleAr: 'دعاء دخول المسجد',
      arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      transliteration: 'Allahummaf-tah li abwaba rahmatik',
      meaningId: 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu.',
      meaningEn: 'O Allah, open for me the gates of Your mercy.',
      meaningAr: 'يُقال عند دخول المسجد بالقدم اليمنى.',
    ),
    DailyDuaItem(
      titleId: 'Doa Sebelum Tidur',
      titleEn: 'Before Sleeping',
      titleAr: 'دعاء قبل النوم',
      arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      transliteration: 'Bismika Allahumma amutu wa ahya',
      meaningId: 'Dengan nama-Mu ya Allah aku mati dan aku hidup.',
      meaningEn: 'In Your Name, O Allah, I die and I live.',
      meaningAr: 'يُقال عند النوم استحضاراً لمعية الله.',
    ),
    DailyDuaItem(
      titleId: 'Doa Kebaikan Dunia & Akhirat',
      titleEn: 'Good in This World & Hereafter',
      titleAr: 'دعاء خيري الدنيا والآخرة',
      arabic:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      transliteration:
          'Rabbana atina fid-dunya hasanatan wa fil akhirati hasanatan wa qina \'adzaban-nar',
      meaningId:
          'Ya Tuhan kami, berilah kami kebaikan di dunia dan kebaikan di akhirat, serta peliharalah kami dari siksa api neraka.',
      meaningEn:
          'Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
      meaningAr: 'من أجمع الأدعية القرآنية المأثورة عن النبي ﷺ.',
    ),
  ];
}

/// Minimalist bottom sheet for Daily Duas & Morning/Evening Adhkar.
class DailyDuaSheet extends StatelessWidget {
  const DailyDuaSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DailyDuaSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final strings = app.strings;
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusLg),
            ),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.dailyDuaTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.dailyDuaSubtitle,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      color: colors.textSecondary,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  itemCount: DailyDuaItem.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = DailyDuaItem.items[index];
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.title(app.language),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: colors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.arabic,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: AppTheme.arabicText(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              height: 1.75,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.transliteration,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: colors.textPrimary,
                                  fontSize: 13,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.meaning(app.language),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: colors.textSecondary,
                                  fontSize: 13,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
