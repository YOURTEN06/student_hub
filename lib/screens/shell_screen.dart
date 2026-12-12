import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../widgets/navigation_principale.dart';
import 'accueil_screen.dart';
import 'calendrier_screen.dart';
import 'cours/mes_cours_screen.dart';
import 'profil/profil_screen.dart';
import 'travaux/mes_travaux_screen.dart';

/// Écran conteneur : affiche l'onglet actif et la barre de navigation.
///
/// IndexedStack garde l'état de chaque onglet (ex. le texte de recherche)
/// lorsqu'on passe d'un onglet à l'autre.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();

    return PopScope(
      // Le bouton « retour » d'Android ramène d'abord à l'accueil.
      canPop: nav.actif == Onglet.accueil,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) nav.aller(Onglet.accueil);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: nav.actif.index,
            // L'ordre doit correspondre à l'enum Onglet.
            children: const [
              AccueilScreen(),
              MesCoursScreen(),
              MesTravauxScreen(),
              CalendrierScreen(),
              ProfilScreen(),
            ],
          ),
        ),
        bottomNavigationBar: const NavigationPrincipale(),
      ),
    );
  }
}

