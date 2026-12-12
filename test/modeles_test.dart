import 'package:flutter_test/flutter_test.dart';
import 'package:student_hub/models/cours.dart';
import 'package:student_hub/models/travail.dart';
import 'package:student_hub/models/utilisateur.dart';
import 'package:student_hub/utils/date_fr.dart';

void main() {
  group('Travail', () {
    final base = Travail(
      id: 't1',
      titre: 'TP Réseaux',
      coursId: 'c1',
      echeance: DateTime(2026, 4, 15, 23, 59),
    );

    test('statut : à faire, en retard, terminé', () {
      expect(base.statut(DateTime(2026, 4, 1)), StatutTravail.aFaire);
      expect(base.statut(DateTime(2026, 4, 20)), StatutTravail.enRetard);
      expect(base.copyWith(termine: true).statut(DateTime(2026, 4, 20)),
          StatutTravail.termine);
    });

    test('aller-retour JSON', () {
      final copie = Travail.fromJson(base.toJson());
      expect(copie.titre, base.titre);
      expect(copie.echeance, base.echeance);
      expect(copie.termine, isFalse);
    });
  });

  test('Cours : aller-retour JSON', () {
    const c = Cours(
        id: 'c1', nom: 'Réseaux', code: 'INF 2010', professeur: 'Y. B.',
        documents: ['OSI.pdf']);
    final copie = Cours.fromJson(c.toJson());
    expect(copie.code, 'INF 2010');
    expect(copie.documents, ['OSI.pdf']);
  });

  test('Utilisateur : initiales', () {
    const u = Utilisateur(
        prenom: 'Yourten', nom: 'Bouchetit', courriel: 'a@b.ca', motDePasse: 'x');
    expect(u.initiales, 'YB');
  });

  test('DateFr : formats français', () {
    final d = DateTime(2026, 4, 20, 23, 59);
    expect(DateFr.jourMois(d), '20 avril');
    expect(DateFr.complete(d), '20 avril 2026');
    expect(DateFr.heure(d), '23 h 59');
    expect(DateFr.moisAnnee(d), 'Avril 2026');
  });
}
