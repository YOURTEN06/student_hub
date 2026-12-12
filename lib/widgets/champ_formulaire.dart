import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Champ de saisie avec libellé au-dessus, utilisé dans tous les formulaires.
class ChampFormulaire extends StatelessWidget {
  const ChampFormulaire({
    super.key,
    required this.libelle,
    required this.controller,
    this.indice,
    this.validator,
    this.motDePasse = false,
    this.clavier,
    this.lignes = 1,
  });

  final String libelle;
  final TextEditingController controller;
  final String? indice;
  final FormFieldValidator<String>? validator;
  final bool motDePasse;
  final TextInputType? clavier;
  final int lignes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            libelle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.texte,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            validator: validator,
            obscureText: motDePasse,
            keyboardType: clavier,
            maxLines: motDePasse ? 1 : lignes,
            decoration: InputDecoration(hintText: indice),
          ),
        ],
      ),
    );
  }
}

/// Validateurs réutilisables.
class Valider {
  Valider._();

  static String? requis(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Ce champ est obligatoire.' : null;

  static String? courriel(String? v) {
    if (requis(v) != null) return requis(v);
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim());
    return ok ? null : 'Adresse courriel invalide.';
  }

  static String? motDePasse(String? v) {
    if (requis(v) != null) return requis(v);
    return v!.length < 6 ? 'Au moins 6 caractères.' : null;
  }
}
