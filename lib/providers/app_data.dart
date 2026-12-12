import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../models/utilisateur.dart';
import '../services/donnees_initiales.dart';
import '../services/storage_service.dart';

/// État global de l'application.
///
/// Contient les listes en mémoire (cours, travaux), l'utilisateur connecté,
/// et expose les opérations d'ajout, de modification et de suppression.
/// Chaque modification est sauvegardée puis notifiée aux écrans
/// (notifyListeners) pour qu'ils se reconstruisent.
class AppData extends ChangeNotifier {
  AppData(this._storage);

  final StorageService _storage;
  final _uuid = const Uuid();

  List<Cours> _cours = [];
  List<Travail> _travaux = [];
  Utilisateur? _utilisateur;
  bool _connecte = false;
  bool _notifications = true;

  // ---------- Lecture ----------

  List<Cours> get cours => List.unmodifiable(_cours);
  List<Travail> get travaux => List.unmodifiable(_travaux);
  Utilisateur? get utilisateur => _utilisateur;
  bool get connecte => _connecte;
  bool get compteExiste => _utilisateur != null;
  bool get notifications => _notifications;

  /// Charge les données sauvegardées, ou les données de démonstration
  /// lors du tout premier lancement.
  Future<void> charger() async {
    await _storage.init();
    // List.of(...) crée une liste modifiable (les données initiales sont const).
    _cours = List.of(_storage.chargerCours() ?? DonneesInitiales.cours());
    _travaux = List.of(_storage.chargerTravaux() ?? DonneesInitiales.travaux());
    _utilisateur = _storage.chargerUtilisateur();
    _connecte = _utilisateur != null && _storage.sessionActive();
    _notifications = _storage.notificationsActives();
    await _storage.sauvegarderCours(_cours);
    await _storage.sauvegarderTravaux(_travaux);
    notifyListeners();
  }

  Cours? coursParId(String id) {
    for (final c in _cours) {
      if (c.id == id) return c;
    }
    return null;
  }

  Travail? travailParId(String id) {
    for (final t in _travaux) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Travaux d'un cours, triés par échéance.
  List<Travail> travauxDuCours(String coursId) =>
      _trier(_travaux.where((t) => t.coursId == coursId).toList());

  /// Travaux non terminés (« à suivre »).
  List<Travail> get travauxASuivre =>
      _trier(_travaux.where((t) => !t.termine).toList());

  /// Prochain travail à remettre (non terminé, échéance future la plus proche).
  Travail? get prochainTravail {
    final now = DateTime.now();
    final aVenir = _trier(_travaux
        .where((t) => !t.termine && t.echeance.isAfter(now))
        .toList());
    return aVenir.isEmpty ? null : aVenir.first;
  }

  /// Progression d'un cours = travaux terminés / travaux du cours (0.0 à 1.0).
  double progressionCours(String coursId) {
    final liste = travauxDuCours(coursId);
    if (liste.isEmpty) return 0;
    return liste.where((t) => t.termine).length / liste.length;
  }

  List<Travail> _trier(List<Travail> liste) =>
      liste..sort((a, b) => a.echeance.compareTo(b.echeance));

  // ---------- Recherche ----------

  List<Cours> rechercherCours(String requete) {
    final q = requete.trim().toLowerCase();
    if (q.isEmpty) return cours;
    return _cours
        .where((c) =>
            c.nom.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q) ||
            c.professeur.toLowerCase().contains(q))
        .toList();
  }

  List<Travail> rechercherTravaux(String requete) {
    final q = requete.trim().toLowerCase();
    if (q.isEmpty) return travaux;
    return _travaux.where((t) {
      final c = coursParId(t.coursId);
      return t.titre.toLowerCase().contains(q) ||
          (c?.nom.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  // ---------- CRUD Cours ----------
  // Les écrans sont notifiés AVANT l'écriture sur disque : l'interface
  // se met à jour immédiatement (important pour le glisser-supprimer).

  Future<void> ajouterCours({
    required String nom,
    required String code,
    required String professeur,
  }) async {
    _cours.add(Cours(id: _uuid.v4(), nom: nom, code: code, professeur: professeur));
    notifyListeners();
    await _storage.sauvegarderCours(_cours);
  }

  Future<void> modifierCours(Cours modifie) async {
    final i = _cours.indexWhere((c) => c.id == modifie.id);
    if (i == -1) return;
    _cours[i] = modifie;
    notifyListeners();
    await _storage.sauvegarderCours(_cours);
  }

  /// Supprime le cours ET les travaux qui lui sont associés.
  Future<void> supprimerCours(String id) async {
    _cours.removeWhere((c) => c.id == id);
    _travaux.removeWhere((t) => t.coursId == id);
    notifyListeners();
    await _storage.sauvegarderCours(_cours);
    await _storage.sauvegarderTravaux(_travaux);
  }

  // ---------- CRUD Travaux ----------

  Future<void> ajouterTravail({
    required String titre,
    required String coursId,
    required DateTime echeance,
    String description = '',
  }) async {
    _travaux.add(Travail(
      id: _uuid.v4(),
      titre: titre,
      coursId: coursId,
      echeance: echeance,
      description: description,
    ));
    notifyListeners();
    await _storage.sauvegarderTravaux(_travaux);
  }

  Future<void> modifierTravail(Travail modifie) async {
    final i = _travaux.indexWhere((t) => t.id == modifie.id);
    if (i == -1) return;
    _travaux[i] = modifie;
    notifyListeners();
    await _storage.sauvegarderTravaux(_travaux);
  }

  Future<void> supprimerTravail(String id) async {
    _travaux.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storage.sauvegarderTravaux(_travaux);
  }

  /// Ajoute un nom de fichier à la liste des fichiers d'un travail.
  Future<void> ajouterFichier(String travailId, String nomFichier) async {
    final t = travailParId(travailId);
    if (t == null) return;
    await modifierTravail(t.copyWith(fichiers: [...t.fichiers, nomFichier]));
  }

  Future<void> retirerFichier(String travailId, String nomFichier) async {
    final t = travailParId(travailId);
    if (t == null) return;
    await modifierTravail(t.copyWith(
        fichiers: t.fichiers.where((f) => f != nomFichier).toList()));
  }

  /// Marque le travail comme soumis (ou l'annule).
  Future<void> basculerTermine(String travailId) async {
    final t = travailParId(travailId);
    if (t == null) return;
    await modifierTravail(t.copyWith(termine: !t.termine));
  }

  // ---------- Authentification ----------

  /// Crée le compte local et ouvre la session.
  Future<void> inscrire(Utilisateur u) async {
    _utilisateur = u;
    _connecte = true;
    await _storage.sauvegarderUtilisateur(u);
    await _storage.definirSession(true);
    notifyListeners();
  }

  /// Retourne un message d'erreur, ou null si la connexion réussit.
  Future<String?> connecter(String courriel, String motDePasse) async {
    final u = _utilisateur;
    if (u == null) return 'Aucun compte trouvé. Crée un compte.';
    if (u.courriel.toLowerCase() != courriel.trim().toLowerCase() ||
        u.motDePasse != motDePasse) {
      return 'Courriel ou mot de passe incorrect.';
    }
    _connecte = true;
    await _storage.definirSession(true);
    notifyListeners();
    return null;
  }

  Future<void> deconnecter() async {
    _connecte = false;
    await _storage.definirSession(false);
    notifyListeners();
  }

  Future<void> modifierProfil(Utilisateur u) async {
    _utilisateur = u;
    await _storage.sauvegarderUtilisateur(u);
    notifyListeners();
  }

  Future<void> definirNotifications(bool actives) async {
    _notifications = actives;
    await _storage.definirNotifications(actives);
    notifyListeners();
  }
}
