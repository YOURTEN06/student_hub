/// Profil de l'étudiant connecté.
class Utilisateur {
  final String prenom;
  final String nom;
  final String courriel;
  final String motDePasse; // stocké localement (projet scolaire, non chiffré)
  final String programme; // ex. « Étudiant »
  final String etablissement; // ex. « Collège Boréal · Toronto »

  const Utilisateur({
    required this.prenom,
    required this.nom,
    required this.courriel,
    required this.motDePasse,
    this.programme = 'Étudiant',
    this.etablissement = 'Collège Boréal · Toronto',
  });

  String get nomComplet => '$prenom $nom';

  /// Initiales affichées dans l'avatar (ex. « YB »).
  String get initiales {
    final p = prenom.isNotEmpty ? prenom[0] : '';
    final n = nom.isNotEmpty ? nom[0] : '';
    return (p + n).toUpperCase();
  }

  Utilisateur copyWith({
    String? prenom,
    String? nom,
    String? courriel,
    String? motDePasse,
    String? programme,
    String? etablissement,
  }) {
    return Utilisateur(
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      courriel: courriel ?? this.courriel,
      motDePasse: motDePasse ?? this.motDePasse,
      programme: programme ?? this.programme,
      etablissement: etablissement ?? this.etablissement,
    );
  }

  Map<String, dynamic> toJson() => {
        'prenom': prenom,
        'nom': nom,
        'courriel': courriel,
        'motDePasse': motDePasse,
        'programme': programme,
        'etablissement': etablissement,
      };

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      prenom: json['prenom'] as String,
      nom: json['nom'] as String,
      courriel: json['courriel'] as String,
      motDePasse: json['motDePasse'] as String,
      programme: json['programme'] as String? ?? 'Étudiant',
      etablissement:
          json['etablissement'] as String? ?? 'Collège Boréal · Toronto',
    );
  }
}
