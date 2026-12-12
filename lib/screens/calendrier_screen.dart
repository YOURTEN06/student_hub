import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/travail.dart';
import '../providers/app_data.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_fr.dart';
import '../widgets/badge_pastille.dart';
import '../widgets/carte.dart';
import '../widgets/page_ecran.dart';
import '../widgets/statut_style.dart';
import 'travaux/detail_travail_screen.dart';
import 'travaux/formulaire_travail_screen.dart';

/// Interface 6 — « Calendrier » : grille mensuelle et échéances du mois.
class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  /// Premier jour du mois affiché.
  DateTime _mois = DateTime(DateTime.now().year, DateTime.now().month);

  /// Jour sélectionné (null = toutes les échéances du mois).
  DateTime? _jourChoisi;

  void _changerMois(int delta) {
    setState(() {
      _mois = DateTime(_mois.year, _mois.month + delta);
      _jourChoisi = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();

    // Travaux dont l'échéance tombe dans le mois affiché.
    final duMois = data.travaux
        .where((t) =>
            t.echeance.year == _mois.year && t.echeance.month == _mois.month)
        .toList()
      ..sort((a, b) => a.echeance.compareTo(b.echeance));

    final choisi = _jourChoisi;
    final affiches = choisi == null
        ? duMois
        : duMois.where((t) => DateFr.memeJour(t.echeance, choisi)).toList();

    return PageEcran(
      titre: 'Calendrier',
      onRetour: () => context.read<NavigationProvider>().aller(Onglet.accueil),
      enfants: [
        Carte(
          child: Column(
            children: [
              Row(
                children: [
                  _Fleche('‹', () => _changerMois(-1)),
                  Expanded(
                    child: Text(DateFr.moisAnnee(_mois),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  _Fleche('›', () => _changerMois(1)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final j in DateFr.joursCourts)
                    Expanded(
                      child: Text(j,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.texteSecondaire)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _GrilleMois(
                mois: _mois,
                echeances: duMois,
                jourChoisi: _jourChoisi,
                onJour: (jour) => setState(() {
                  // Un 2e appui sur le même jour annule la sélection.
                  final deja = _jourChoisi;
                  _jourChoisi =
                      (deja != null && DateFr.memeJour(deja, jour)) ? null : jour;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TitreSection(
                choisi == null ? 'Échéances' : 'Le ${DateFr.jourMois(choisi)}',
                taille: 19,
              ),
            ),
            if (choisi != null)
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => FormulaireTravailScreen(dateInitiale: choisi),
                )),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
              ),
          ],
        ),
        if (affiches.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Aucune échéance.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.texteSecondaire)),
          ),
        for (final t in affiches) ...[
          _LigneEcheance(travail: t),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Flèche de changement de mois.
class _Fleche extends StatelessWidget {
  const _Fleche(this.symbole, this.onTap);

  final String symbole;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Text(symbole,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primaire)),
      ),
    );
  }
}

/// Grille des jours (lundi → dimanche), composant « Jour calendrier ».
class _GrilleMois extends StatelessWidget {
  const _GrilleMois({
    required this.mois,
    required this.echeances,
    required this.jourChoisi,
    required this.onJour,
  });

  final DateTime mois;
  final List<Travail> echeances;
  final DateTime? jourChoisi;
  final ValueChanged<DateTime> onJour;

  @override
  Widget build(BuildContext context) {
    final nbJours = DateTime(mois.year, mois.month + 1, 0).day;
    // weekday : lundi = 1 … dimanche = 7 → nombre de cases vides avant le 1er.
    final decalage = DateTime(mois.year, mois.month, 1).weekday - 1;
    final nbCases = ((decalage + nbJours) / 7).ceil() * 7;
    final aujourdhui = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: nbCases,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 4,
        childAspectRatio: 42 / 36,
      ),
      itemBuilder: (context, index) {
        final numero = index - decalage + 1;
        if (numero < 1 || numero > nbJours) return const SizedBox.shrink();

        final jour = DateTime(mois.year, mois.month, numero);
        final aEcheance =
            echeances.any((t) => DateFr.memeJour(t.echeance, jour));
        final choisi = jourChoisi != null && DateFr.memeJour(jourChoisi!, jour);
        final estAujourdhui = DateFr.memeJour(aujourdhui, jour);

        final Color fond;
        if (choisi) {
          fond = AppColors.primaire;
        } else if (aEcheance) {
          fond = AppColors.primaireClair;
        } else {
          fond = AppColors.fond;
        }

        return Material(
          color: fond,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onJour(jour),
            child: Container(
              decoration: estAujourdhui
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaire, width: 1.5),
                    )
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$numero',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: choisi ? Colors.white : AppColors.texte)),
                  if (aEcheance)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: choisi ? Colors.white : AppColors.primaire,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Ligne « Échéance » : pastille du jour + titre + statut.
class _LigneEcheance extends StatelessWidget {
  const _LigneEcheance({required this.travail});

  final Travail travail;

  @override
  Widget build(BuildContext context) {
    final style = StatutStyle.de(travail.statut());
    return Carte(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => DetailTravailScreen(travailId: travail.id),
      )),
      child: Row(
        children: [
          BadgePastille(
            texte: '${travail.echeance.day}',
            couleurTexte: AppColors.primaire,
            couleurFond: AppColors.primaireClair,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(travail.titre,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                Text(style.libelle,
                    style: TextStyle(fontSize: 11, color: style.couleur)),
              ],
            ),
          ),
          const Text('›',
              style: TextStyle(fontSize: 21, color: AppColors.primaire)),
        ],
      ),
    );
  }
}
