import 'package:flutter/material.dart';

/// Petite étiquette arrondie (ex. « ÉCHÉANCE », « INF 2010 », « À FAIRE »).
class BadgePastille extends StatelessWidget {
  const BadgePastille({
    super.key,
    required this.texte,
    required this.couleurTexte,
    required this.couleurFond,
  });

  final String texte;
  final Color couleurTexte;
  final Color couleurFond;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleurFond,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texte,
        style: TextStyle(
          color: couleurTexte,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
