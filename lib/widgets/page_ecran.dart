import 'package:flutter/material.dart';

import 'en_tete.dart';
import 'navigation_principale.dart';

/// Mise en page commune à tous les écrans : en-tête + contenu défilant.
///
/// [avecNavigation] ajoute la barre du bas (écrans de détail ouverts
/// par-dessus l'écran conteneur, qui a déjà sa propre barre).
class PageEcran extends StatelessWidget {
  const PageEcran({
    super.key,
    required this.titre,
    required this.enfants,
    this.onRetour,
    this.actions = const [],
    this.boutonFlottant,
    this.avecNavigation = false,
  });

  final String titre;
  final List<Widget> enfants;
  final VoidCallback? onRetour;
  final List<Widget> actions;
  final Widget? boutonFlottant;
  final bool avecNavigation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: boutonFlottant,
      bottomNavigationBar: avecNavigation ? const NavigationPrincipale() : null,
      body: SafeArea(
        bottom: false,
        child: Center(
          // Largeur limitée pour un bon rendu sur Web et Windows.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                EnTete(titre: titre, onRetour: onRetour, actions: actions),
                const SizedBox(height: 18),
                ...enfants,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Titre de section (« Cours inscrits », « Ressources du cours »…).
class TitreSection extends StatelessWidget {
  const TitreSection(this.texte, {super.key, this.taille = 18});

  final String texte;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        texte,
        style: TextStyle(fontSize: taille, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Espacement vertical standard entre les cartes (12 px).
const espace = SizedBox(height: 12);
