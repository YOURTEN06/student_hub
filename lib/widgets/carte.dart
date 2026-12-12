import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Conteneur blanc arrondi utilisé partout dans le prototype.
class Carte extends StatelessWidget {
  const Carte({
    super.key,
    required this.child,
    this.couleur = AppColors.surface,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final Color couleur;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rayon = BorderRadius.circular(AppTheme.rayonCarte);
    return Material(
      color: couleur,
      borderRadius: rayon,
      child: InkWell(
        borderRadius: rayon,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
