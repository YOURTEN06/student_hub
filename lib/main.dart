import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/app_data.dart';
import 'providers/navigation_provider.dart';
import 'services/storage_service.dart';

/// Point d'entrée : charge les données locales puis lance l'application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final data = AppData(StorageService());
  await data.charger();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: data),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: const StudentHubApp(),
    ),
  );
}
