import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Bouton bleu pâle pleine largeur (« Documents ›», « Modifier le profil »…).
class BoutonLien extends StatelessWidget {
  const BoutonLien({
    super.key,
    required this.texte,
    required this.onTap,
    this.fleche = true,
    this.icone,
  });

  final String texte;
  final VoidCallback onTap;
  final bool fleche; // affiche « › » après le texte
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final rayon = BorderRadius.circular(AppTheme.rayonBouton);
    return Material(
      color: AppColors.primaireClair,
      borderRadius: rayon,
      child: InkWell(
        borderRadius: rayon,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 18, color: AppColors.primaire),
                const SizedBox(width: 8),
              ],
              Text(
                fleche ? '$texte  ›' : texte,
                style: const TextStyle(
                  color: AppColors.primaire,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
