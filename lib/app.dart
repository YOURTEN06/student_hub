import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_data.dart';
import 'screens/auth/connexion_screen.dart';
import 'screens/auth/inscription_screen.dart';
import 'screens/shell_screen.dart';
import 'theme/app_theme.dart';

/// Widget racine : applique le thème et choisit le premier écran
/// selon l'état de la session.
class StudentHubApp extends StatelessWidget {
  const StudentHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // select : ne reconstruit MaterialApp que si l'état de session change
    // (et non à chaque ajout ou modification de données).
    final (connecte, compteExiste) = context.select<AppData, (bool, bool)>(
        (d) => (d.connecte, d.compteExiste));

    final Widget accueil;
    if (connecte) {
      accueil = const ShellScreen();
    } else if (compteExiste) {
      accueil = const ConnexionScreen();
    } else {
      accueil = const InscriptionScreen();
    }

    return MaterialApp(
      title: 'Student Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair(),
      home: accueil,
    );
  }
}
