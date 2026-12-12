import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../models/utilisateur.dart';

/// Service de persistance locale.
///
/// Les listes sont converties en JSON puis enregistrées avec
/// SharedPreferences (fichier local sur Android/Windows, localStorage sur Web).
class StorageService {
  static const _cleCours = 'cours';
  static const _cleTravaux = 'travaux';
  static const _cleUtilisateur = 'utilisateur';
  static const _cleSession = 'session_active';
  static const _cleNotifications = 'notifications';

  SharedPreferences? _prefs;

  /// Doit être appelé une fois au démarrage.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('StorageService.init() doit être appelé en premier.');
    }
    return prefs;
  }

  // ---------- Cours ----------

  /// Retourne null si aucune donnée n'a encore été enregistrée.
  List<Cours>? chargerCours() {
    final brut = _p.getString(_cleCours);
    if (brut == null) return null;
    final liste = jsonDecode(brut) as List;
    return liste
        .map((e) => Cours.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> sauvegarderCours(List<Cours> cours) =>
      _p.setString(_cleCours, jsonEncode(cours.map((c) => c.toJson()).toList()));

  // ---------- Travaux ----------

  List<Travail>? chargerTravaux() {
    final brut = _p.getString(_cleTravaux);
    if (brut == null) return null;
    final liste = jsonDecode(brut) as List;
    return liste
        .map((e) => Travail.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> sauvegarderTravaux(List<Travail> travaux) => _p.setString(
      _cleTravaux, jsonEncode(travaux.map((t) => t.toJson()).toList()));

  // ---------- Utilisateur et session ----------

  Utilisateur? chargerUtilisateur() {
    final brut = _p.getString(_cleUtilisateur);
    if (brut == null) return null;
    return Utilisateur.fromJson(jsonDecode(brut) as Map<String, dynamic>);
  }

  Future<void> sauvegarderUtilisateur(Utilisateur u) =>
      _p.setString(_cleUtilisateur, jsonEncode(u.toJson()));

  bool sessionActive() => _p.getBool(_cleSession) ?? false;

  Future<void> definirSession(bool active) => _p.setBool(_cleSession, active);

  // ---------- Préférences ----------

  bool notificationsActives() => _p.getBool(_cleNotifications) ?? true;

  Future<void> definirNotifications(bool actives) =>
      _p.setBool(_cleNotifications, actives);
}
