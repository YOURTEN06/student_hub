import 'package:flutter/material.dart';

import '../models/travail.dart';
import '../theme/app_colors.dart';

/// Associe chaque statut de travail à un libellé et des couleurs.
class StatutStyle {
  const StatutStyle(this.libelle, this.couleur, this.fond);

  final String libelle;
  final Color couleur;
  final Color fond;

  static StatutStyle de(StatutTravail statut) {
    switch (statut) {
      case StatutTravail.aFaire:
        return const StatutStyle('À faire', AppColors.ambre, AppColors.ambreClair);
      case StatutTravail.enRetard:
        return const StatutStyle('En retard', AppColors.rouge, AppColors.rougeClair);
      case StatutTravail.termine:
        return const StatutStyle('Terminé', AppColors.vert, AppColors.vertClair);
    }
  }
}
