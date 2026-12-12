import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';

/// Barre de navigation du bas (composant « Onglet navigation » du prototype).
///
/// Elle est aussi affichée sur les écrans de détail : un appui ramène
/// à l'écran racine puis sélectionne l'onglet choisi.
class NavigationPrincipale extends StatelessWidget {
  const NavigationPrincipale({super.key});

  static const _elements = [
    (Onglet.accueil, Icons.home_outlined, 'Accueil'),
    (Onglet.cours, Icons.menu_book_outlined, 'Cours'),
    (Onglet.travaux, Icons.description_outlined, 'Travaux'),
    (Onglet.calendrier, Icons.calendar_today_outlined, 'Calendrier'),
    (Onglet.profil, Icons.person_outline, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(color: Color(0x1414243B), blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final (onglet, icone, libelle) in _elements)
                Expanded(
                  child: _Element(
                    icone: icone,
                    libelle: libelle,
                    actif: nav.actif == onglet,
                    onTap: () {
                      // Revient à l'écran racine si un détail est ouvert.
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      nav.aller(onglet);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un onglet : état « Actif » (bleu, gras) ou « Inactif » (gris).
class _Element extends StatelessWidget {
  const _Element({
    required this.icone,
    required this.libelle,
    required this.actif,
    required this.onTap,
  });

  final IconData icone;
  final String libelle;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final couleur = actif ? AppColors.primaire : AppColors.texteSecondaire;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, color: couleur, size: 24),
          const SizedBox(height: 4),
          Text(
            libelle,
            style: TextStyle(
              fontSize: 10,
              color: couleur,
              fontWeight: actif ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
