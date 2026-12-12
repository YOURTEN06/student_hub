import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// En-tête des écrans : flèche « ‹ » de retour + titre + actions optionnelles.
class EnTete extends StatelessWidget {
  const EnTete({
    super.key,
    required this.titre,
    this.onRetour,
    this.actions = const [],
  });

  final String titre;

  /// Si null, la flèche de retour n'est pas affichée.
  final VoidCallback? onRetour;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onRetour != null)
          InkWell(
            onTap: onRetour,
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.only(right: 12, top: 2, bottom: 2),
              child: Text(
                '‹',
                style: TextStyle(
                  fontSize: 30,
                  height: 1,
                  color: AppColors.primaire,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        Expanded(
          child: Text(
            titre,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.texte,
            ),
          ),
        ),
        ...actions,
      ],
    );
  }
}
