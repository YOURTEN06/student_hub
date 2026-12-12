/// Représente un cours auquel l'étudiant est inscrit.
class Cours {
  final String id;
  final String nom; // ex. « Réseaux informatiques »
  final String code; // ex. « INF 2010 »
  final String professeur;
  final List<String> documents; // noms des documents du cours
  final List<String> annonces; // annonces publiées pour le cours

  const Cours({
    required this.id,
    required this.nom,
    required this.code,
    required this.professeur,
    this.documents = const [],
    this.annonces = const [],
  });

  /// Retourne une copie du cours avec certains champs modifiés.
  Cours copyWith({
    String? nom,
    String? code,
    String? professeur,
    List<String>? documents,
    List<String>? annonces,
  }) {
    return Cours(
      id: id,
      nom: nom ?? this.nom,
      code: code ?? this.code,
      professeur: professeur ?? this.professeur,
      documents: documents ?? this.documents,
      annonces: annonces ?? this.annonces,
    );
  }

  /// Conversion en Map pour la sauvegarde en JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'code': code,
        'professeur': professeur,
        'documents': documents,
        'annonces': annonces,
      };

  /// Reconstruction d'un cours à partir du JSON sauvegardé.
  factory Cours.fromJson(Map<String, dynamic> json) {
    return Cours(
      id: json['id'] as String,
      nom: json['nom'] as String,
      code: json['code'] as String,
      professeur: json['professeur'] as String? ?? '',
      documents: List<String>.from(json['documents'] as List? ?? const []),
      annonces: List<String>.from(json['annonces'] as List? ?? const []),
    );
  }
}
