import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Demande une confirmation avant une suppression.
/// Retourne true si l'utilisateur confirme.
Future<bool> confirmerSuppression(BuildContext context, String element) async {
  final reponse = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Supprimer ?'),
      content: Text('Voulez-vous vraiment supprimer « $element » ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
  return reponse ?? false;
}

/// Demande un texte court (ex. nom d'un fichier ou d'un document).
Future<String?> demanderTexte(
  BuildContext context, {
  required String titre,
  required String indice,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: indice,
          fillColor: AppColors.fond,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () {
            final texte = controller.text.trim();
            Navigator.pop(ctx, texte.isEmpty ? null : texte);
          },
          child: const Text('Ajouter'),
        ),
      ],
    ),
  );
}

/// Affiche un court message en bas de l'écran.
void afficherMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
