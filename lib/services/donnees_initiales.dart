import '../models/cours.dart';
import '../models/travail.dart';

/// Données de démonstration chargées au premier lancement
/// (reprises du prototype Figma). Les échéances sont calculées
/// par rapport à la date du jour pour que la démo reste réaliste.
class DonneesInitiales {
  DonneesInitiales._();

  static List<Cours> cours() => const [
        Cours(
          id: 'c-prog',
          nom: 'Programmation',
          code: 'INF 1042',
          professeur: 'Marie Tremblay',
          documents: ['Plan de cours.pdf', 'Notes — Chapitre 1.pdf'],
          annonces: ['Le laboratoire 3 est reporté à la semaine prochaine.'],
        ),
        Cours(
          id: 'c-reseaux',
          nom: 'Réseaux informatiques',
          code: 'INF 2010',
          professeur: 'Youness Boukouchi',
          documents: ['Modèle OSI.pdf', 'Laboratoire VLAN.pdf'],
          annonces: ['Révision avant l\'examen final jeudi.'],
        ),
        Cours(
          id: 'c-bd',
          nom: 'Base de données',
          code: 'INF 2030',
          professeur: 'Karim Haddad',
          documents: ['Normalisation.pdf'],
        ),
        Cours(
          id: 'c-sys',
          nom: 'Systèmes informatiques',
          code: 'INF 1050',
          professeur: 'Julie Gagnon',
        ),
      ];

  static List<Travail> travaux() {
    final now = DateTime.now();
    // Échéance à 23 h 59, « dans N jours ».
    DateTime dans(int jours) =>
        DateTime(now.year, now.month, now.day + jours, 23, 59);

    return [
      Travail(
        id: 't-tp-reseaux',
        titre: 'TP Réseaux',
        coursId: 'c-reseaux',
        echeance: dans(3),
        description: 'Configurer les VLAN et le routage inter-VLAN.',
        fichiers: const ['Instructions.pdf'],
      ),
      Travail(
        id: 't-projet-python',
        titre: 'Projet Python',
        coursId: 'c-prog',
        echeance: dans(8),
        description: 'Créer une application Python fonctionnelle.',
        fichiers: const ['Instructions.pdf'],
      ),
      Travail(
        id: 't-rapport-bd',
        titre: 'Rapport BD',
        coursId: 'c-bd',
        echeance: dans(16),
        description: 'Rédiger le rapport de modélisation de la base de données.',
      ),
      Travail(
        id: 't-quiz-sys',
        titre: 'Quiz Systèmes',
        coursId: 'c-sys',
        echeance: dans(-2),
        description: 'Quiz en ligne sur la gestion des processus.',
      ),
      Travail(
        id: 't-lab-prog',
        titre: 'Laboratoire 2',
        coursId: 'c-prog',
        echeance: dans(-6),
        description: 'Boucles et fonctions.',
        termine: true,
      ),
      Travail(
        id: 't-lab-reseaux',
        titre: 'Laboratoire OSI',
        coursId: 'c-reseaux',
        echeance: dans(-9),
        description: 'Identifier les couches du modèle OSI.',
        termine: true,
      ),
    ];
  }
}
