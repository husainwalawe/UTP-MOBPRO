import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/home_page.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum menjalankan kode async di main()
  WidgetsFlutterBinding.ensureInitialized();

  // Siapkan format tanggal Indonesia
  await initializeDateFormatting('id_ID');

  // Buka database Hive sebelum aplikasi tampil
  await StorageService.init();

  runApp(const TasklyApp());
}

class TasklyApp extends StatelessWidget {
  const TasklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}
