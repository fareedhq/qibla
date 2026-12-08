import 'package:flutter/material.dart';

enum AppLanguage {
  id('id', 'Bahasa Indonesia', 'Selamat Datang', Locale('id', 'ID')),
  en('en', 'English', 'Welcome', Locale('en', 'US')),
  ar('ar', 'العربية', 'أهلاً بك', Locale('ar', 'SA'));

  const AppLanguage(
    this.code,
    this.nativeName,
    this.greeting,
    this.locale,
  );

  final String code;
  final String nativeName;
  final String greeting;
  final Locale locale;

  bool get isRtl => this == AppLanguage.ar;

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.id,
    );
  }
}
