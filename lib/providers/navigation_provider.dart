import 'package:flutter/foundation.dart';

/// Onglets de la barre de navigation principale.
enum Onglet { accueil, cours, travaux, calendrier, profil }

/// Mémorise l'onglet actif pour que n'importe quel écran
/// (y compris un écran de détail) puisse changer d'onglet.
class NavigationProvider extends ChangeNotifier {
  Onglet _actif = Onglet.accueil;

  Onglet get actif => _actif;

  void aller(Onglet onglet) {
    if (_actif == onglet) return;
    _actif = onglet;
    notifyListeners();
  }
}
