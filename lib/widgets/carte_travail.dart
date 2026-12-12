import 'package:flutter/material.dart';

import '../models/travail.dart';
import '../theme/app_colors.dart';
import '../utils/date_fr.dart';
import 'carte.dart';
import 'statut_style.dart';

/// Composant « Carte travail » : titre, cours, date d'échéance et statut.
class CarteTravail extends StatelessWidget {
  const CarteTravail({
    super.key,
    required this.travail,
    required this.nomCours,
    required this.onTap,
  });

  final Travail travail;
  final String nomCours;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = StatutStyle.de(travail.statut());
    return Carte(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  travail.titre,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texte,
                  ),
                ),
              ),
              const Text('›',
                  style: TextStyle(fontSize: 23, color: AppColors.primaire)),
            ],
          ),
          Text(
            '${DateFr.jourMois(travail.echeance)} • $nomCours',
            style: const TextStyle(
                fontSize: 13, color: AppColors.texteSecondaire),
          ),
          const SizedBox(height: 8),
          Text(
            '● ${style.libelle}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.couleur,
            ),
          ),
        ],
      ),
    );
  }
}
