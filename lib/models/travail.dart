/// Statut affiché pour un travail.
enum StatutTravail { aFaire, enRetard, termine }

/// Représente un travail (TP, projet, rapport…) lié à un cours.
class Travail {
  final String id;
  final String titre;
  final String coursId; // identifiant du cours associé
  final DateTime echeance; // date et heure de remise
  final String description;
  final List<String> fichiers; // noms des fichiers joints
  final bool termine; // vrai lorsque le travail a été soumis

  const Travail({
    required this.id,
    required this.titre,
    required this.coursId,
    required this.echeance,
    this.description = '',
    this.fichiers = const [],
    this.termine = false,
  });

  /// Calcule le statut à partir de la date du jour.
  StatutTravail statut([DateTime? maintenant]) {
    if (termine) return StatutTravail.termine;
    final now = maintenant ?? DateTime.now();
    return echeance.isBefore(now) ? StatutTravail.enRetard : StatutTravail.aFaire;
  }

  Travail copyWith({
    String? titre,
    String? coursId,
    DateTime? echeance,
    String? description,
    List<String>? fichiers,
    bool? termine,
  }) {
    return Travail(
      id: id,
      titre: titre ?? this.titre,
      coursId: coursId ?? this.coursId,
      echeance: echeance ?? this.echeance,
      description: description ?? this.description,
      fichiers: fichiers ?? this.fichiers,
      termine: termine ?? this.termine,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titre': titre,
        'coursId': coursId,
        'echeance': echeance.toIso8601String(),
        'description': description,
        'fichiers': fichiers,
        'termine': termine,
      };

  factory Travail.fromJson(Map<String, dynamic> json) {
    return Travail(
      id: json['id'] as String,
      titre: json['titre'] as String,
      coursId: json['coursId'] as String,
      echeance: DateTime.parse(json['echeance'] as String),
      description: json['description'] as String? ?? '',
      fichiers: List<String>.from(json['fichiers'] as List? ?? const []),
      termine: json['termine'] as bool? ?? false,
    );
  }
}
