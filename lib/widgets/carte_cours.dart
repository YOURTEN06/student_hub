import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../theme/app_colors.dart';
import 'carte.dart';

/// Composant « Carte cours » du prototype : nom, code et lien « Consulter ».
class CarteCours extends StatelessWidget {
  const CarteCours({super.key, required this.cours, required this.onTap});

  final Cours cours;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                  cours.nom,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.texte,
                  ),
                ),
              ),
              const Text('›',
                  style: TextStyle(fontSize: 24, color: AppColors.primaire)),
            ],
          ),
          Text(
            cours.code,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.texteSecondaire,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Consulter le cours',
            style: TextStyle(fontSize: 12, color: AppColors.primaire),
          ),
        ],
      ),
    );
  }
}
