import 'package:flutter/material.dart';

/// Palette de couleurs reprise du prototype Figma (Atelier 03).
class AppColors {
  AppColors._(); // classe utilitaire : pas d'instance

  static const Color fond = Color(0xFFF4F7FB); // arrière-plan des écrans
  static const Color surface = Color(0xFFFFFFFF); // cartes
  static const Color texte = Color(0xFF14243B); // titres et texte principal
  static const Color texteSecondaire = Color(0xFF64748B); // sous-titres
  static const Color primaire = Color(0xFF154D77); // bleu principal (liens, boutons)
  static const Color primaireClair = Color(0xFFE3F0F7); // fond bleu pâle
  static const Color vert = Color(0xFF127C74); // progression, statut terminé
  static const Color vertClair = Color(0xFFE4F5EE);
  static const Color ambre = Color(0xFF9A6519); // badge échéance / à faire
  static const Color ambreClair = Color(0xFFFFF2D9);
  static const Color rouge = Color(0xFFB42318); // en retard / suppression
  static const Color rougeClair = Color(0xFFFDE8E7);
  static const Color conseil = Color(0xFFE8EEF7); // carte « conseil étudiant »
  static const Color piste = Color(0xFFDCE5EE); // fond de la barre de progression
}
