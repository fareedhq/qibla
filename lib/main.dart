import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait for accurate compass ergonomics
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize localized date formatting offline for id, en, ar
  await Future.wait([
    initializeDateFormatting('id_ID'),
    initializeDateFormatting('en_US'),
    initializeDateFormatting('ar_SA'),
  ]);

  final controller = AppController();
  await controller.load();

  runApp(QiblaApp(controller: controller));
}
