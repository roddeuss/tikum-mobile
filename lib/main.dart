import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/services/fcm_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  try {
    await FcmService().initialize();
  } catch (_) {
    // Firebase belum terkonfigurasi — FCM akan dinonaktifkan.
    // Jalankan: flutterfire configure untuk setup.
  }

  runApp(
    const ProviderScope(
      child: TikumApp(),
    ),
  );
}
