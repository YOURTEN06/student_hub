import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Champ de recherche blanc arrondi du prototype.
class BarreRecherche extends StatelessWidget {
  const BarreRecherche({
    super.key,
    required this.indice,
    required this.onChanged,
    this.controller,
  });

  final String indice; // texte d'aide (« Rechercher », « Rechercher mes cours »)
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: indice,
        prefixIcon: const Icon(Icons.search, color: AppColors.texteSecondaire),
      ),
    );
  }
}
