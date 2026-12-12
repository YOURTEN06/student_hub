import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_data.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_fr.dart';
import '../widgets/badge_pastille.dart';
import '../widgets/barre_recherche.dart';
import '../widgets/carte.dart';
import '../widgets/carte_cours.dart';
import '../widgets/carte_travail.dart';
import '../widgets/page_ecran.dart';
import 'cours/detail_cours_screen.dart';
import 'travaux/detail_travail_screen.dart';

/// Interface 1 — « Student Hub » (accueil) : bienvenue, recherche globale,
/// vue rapide, prochain travail et conseil.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final _controller = TextEditingController();
  String _recherche = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ouvrirTravail(String id) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailTravailScreen(travailId: id)));

  void _ouvrirCours(String id) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailCoursScreen(coursId: id)));

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final nav = context.read<NavigationProvider>();
    final prenom = data.utilisateur?.prenom ?? 'étudiant';

    return PageEcran(
      titre: 'Student Hub',
      enfants: [
        Text('Bonjour $prenom !',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Organise tes études en un seul endroit.',
            style: TextStyle(fontSize: 14, color: AppColors.texteSecondaire)),
        const SizedBox(height: 20),
        BarreRecherche(
          controller: _controller,
          indice: 'Rechercher',
          onChanged: (v) => setState(() => _recherche = v),
        ),
        const SizedBox(height: 16),
        // Pendant une recherche, on affiche les résultats à la place du tableau de bord.
        if (_recherche.trim().isNotEmpty)
          ..._resultats(data)
        else
          ..._tableauDeBord(data, nav),
      ],
    );
  }

  List<Widget> _tableauDeBord(AppData data, NavigationProvider nav) {
    final prochain = data.prochainTravail;
    return [
      Row(
        children: [
          Expanded(
            child: _CarteStat(
              nombre: data.cours.length,
              titre: 'Cours',
              sousTitre: 'Inscrits',
              fond: AppColors.primaireClair,
              couleurNombre: AppColors.primaire,
              onTap: () => nav.aller(Onglet.cours),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: _CarteStat(
              nombre: data.travauxASuivre.length,
              titre: 'Travaux',
              sousTitre: 'À suivre',
              fond: AppColors.vertClair,
              couleurNombre: AppColors.vert,
              onTap: () => nav.aller(Onglet.travaux),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      const TitreSection('Prochain travail', taille: 19),
      if (prochain == null)
        const Carte(
          child: Text('Aucun travail à venir. Profites-en !',
              style: TextStyle(color: AppColors.texteSecondaire)),
        )
      else
        Carte(
          onTap: () => _ouvrirTravail(prochain.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BadgePastille(
                texte: 'ÉCHÉANCE',
                couleurTexte: AppColors.ambre,
                couleurFond: AppColors.ambreClair,
              ),
              const SizedBox(height: 10),
              Text(prochain.titre,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                '${DateFr.jourMois(prochain.echeance)} • ${DateFr.heure(prochain.echeance)}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.texteSecondaire),
              ),
              const SizedBox(height: 10),
              const Text('Voir le travail  ›',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaire)),
            ],
          ),
        ),
      espace,
      Carte(
        couleur: AppColors.conseil,
        onTap: () => nav.aller(Onglet.calendrier),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Une journée à la fois.',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            SizedBox(height: 4),
            Text('Consulte ton calendrier pour ne rien manquer.',
                style:
                    TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
          ],
        ),
      ),
    ];
  }

  /// Résultats de la recherche globale (cours + travaux).
  List<Widget> _resultats(AppData data) {
    final cours = data.rechercherCours(_recherche);
    final travaux = data.rechercherTravaux(_recherche);
    if (cours.isEmpty && travaux.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text('Aucun résultat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.texteSecondaire)),
        ),
      ];
    }
    return [
      if (cours.isNotEmpty) TitreSection('Cours (${cours.length})', taille: 17),
      for (final c in cours) ...[
        CarteCours(cours: c, onTap: () => _ouvrirCours(c.id)),
        espace,
      ],
      if (travaux.isNotEmpty)
        TitreSection('Travaux (${travaux.length})', taille: 17),
      for (final t in travaux) ...[
        CarteTravail(
          travail: t,
          nomCours: data.coursParId(t.coursId)?.code ?? '—',
          onTap: () => _ouvrirTravail(t.id),
        ),
        espace,
      ],
    ];
  }
}

/// Carte de la « Vue rapide » (nombre de cours / de travaux).
class _CarteStat extends StatelessWidget {
  const _CarteStat({
    required this.nombre,
    required this.titre,
    required this.sousTitre,
    required this.fond,
    required this.couleurNombre,
    required this.onTap,
  });

  final int nombre;
  final String titre;
  final String sousTitre;
  final Color fond;
  final Color couleurNombre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Carte(
      couleur: fond,
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // padLeft : « 4 » devient « 04 » comme dans le prototype.
          Text(nombre.toString().padLeft(2, '0'),
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: couleurNombre)),
          Text(titre,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(sousTitre,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.texteSecondaire)),
        ],
      ),
    );
  }
}
