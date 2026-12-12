import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cours.dart';
import '../../providers/app_data.dart';
import '../../theme/app_colors.dart';
import '../../widgets/badge_pastille.dart';
import '../../widgets/bouton_lien.dart';
import '../../widgets/carte.dart';
import '../../widgets/carte_travail.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';
import '../travaux/detail_travail_screen.dart';
import '../travaux/formulaire_travail_screen.dart';
import 'formulaire_cours_screen.dart';

/// Interface 3 — « Détail du cours » : informations, progression et ressources.
class DetailCoursScreen extends StatelessWidget {
  const DetailCoursScreen({super.key, required this.coursId});

  final String coursId;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final cours = data.coursParId(coursId);

    // Le cours a pu être supprimé pendant que l'écran était ouvert.
    if (cours == null) {
      // Écran vide pendant l'animation de fermeture après une suppression.
      return const Scaffold();
    }

    final progression = data.progressionCours(cours.id);
    final pourcentage = (progression * 100).round();

    return PageEcran(
      titre: 'Détail du cours',
      onRetour: () => Navigator.of(context).pop(),
      avecNavigation: true,
      actions: [
        IconButton(
          tooltip: 'Modifier',
          icon: const Icon(Icons.edit_outlined, color: AppColors.primaire),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => FormulaireCoursScreen(cours: cours),
          )),
        ),
        IconButton(
          tooltip: 'Supprimer',
          icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
          onPressed: () => _supprimer(context, cours),
        ),
      ],
      enfants: [
        // Carte « Informations du cours »
        Carte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BadgePastille(
                texte: cours.code,
                couleurTexte: AppColors.primaire,
                couleurFond: AppColors.primaireClair,
              ),
              const SizedBox(height: 10),
              Text(cours.nom,
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('Professeur',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.texteSecondaire)),
              Text(cours.professeur,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        espace,
        // Carte « Progression » (calculée à partir des travaux terminés)
        Carte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Progression',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  Text('$pourcentage %',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.vert)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progression,
                  minHeight: 8,
                  backgroundColor: AppColors.piste,
                  color: AppColors.vert,
                ),
              ),
              const SizedBox(height: 10),
              Text(_messageProgression(pourcentage),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.texteSecondaire)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const TitreSection('Ressources du cours'),
        BoutonLien(
          texte: 'Documents (${cours.documents.length})',
          onTap: () => _ouvrirListe(context, cours, documents: true),
        ),
        espace,
        BoutonLien(
          texte: 'Travaux (${data.travauxDuCours(cours.id).length})',
          onTap: () => _ouvrirTravaux(context, cours),
        ),
        espace,
        BoutonLien(
          texte: 'Annonces (${cours.annonces.length})',
          onTap: () => _ouvrirListe(context, cours, documents: false),
        ),
      ],
    );
  }

  String _messageProgression(int p) {
    if (p >= 100) return 'Bravo, tous les travaux sont terminés !';
    if (p >= 50) return 'Tu es sur la bonne voie !';
    if (p > 0) return 'Continue comme ça !';
    return 'Aucun travail terminé pour le moment.';
  }

  Future<void> _supprimer(BuildContext context, Cours cours) async {
    final ok = await confirmerSuppression(context, cours.nom);
    if (!ok || !context.mounted) return;
    final data = context.read<AppData>();
    Navigator.of(context).pop();
    await data.supprimerCours(cours.id);
  }

  /// Feuille du bas listant les travaux du cours, avec ajout rapide.
  void _ouvrirTravaux(BuildContext context, Cours cours) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fond,
      builder: (ctx) {
        final data = ctx.watch<AppData>();
        final liste = data.travauxDuCours(cours.id);
        return _FeuilleBas(
          titre: 'Travaux — ${cours.nom}',
          onAjouter: () => Navigator.of(ctx).push(MaterialPageRoute(
            builder: (_) => FormulaireTravailScreen(coursIdInitial: cours.id),
          )),
          vide: 'Aucun travail pour ce cours.',
          enfants: [
            for (final t in liste) ...[
              CarteTravail(
                travail: t,
                nomCours: cours.code,
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DetailTravailScreen(travailId: t.id),
                  ));
                },
              ),
              espace,
            ],
          ],
        );
      },
    );
  }

  /// Feuille du bas pour les documents ou les annonces
  /// (ajout et suppression d'éléments).
  void _ouvrirListe(BuildContext context, Cours cours,
      {required bool documents}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fond,
      builder: (ctx) {
        final data = ctx.watch<AppData>();
        final c = data.coursParId(cours.id) ?? cours;
        final elements = documents ? c.documents : c.annonces;

        Future<void> enregistrer(List<String> nouvelle) => data.modifierCours(
            documents
                ? c.copyWith(documents: nouvelle)
                : c.copyWith(annonces: nouvelle));

        return _FeuilleBas(
          titre: documents ? 'Documents' : 'Annonces',
          vide: documents ? 'Aucun document.' : 'Aucune annonce.',
          onAjouter: () async {
            final texte = await demanderTexte(
              ctx,
              titre: documents ? 'Ajouter un document' : 'Nouvelle annonce',
              indice: documents ? 'ex. Notes chapitre 2.pdf' : 'Texte de l\'annonce',
            );
            if (texte != null) await enregistrer([...elements, texte]);
          },
          enfants: [
            for (final e in elements) ...[
              Carte(
                padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                child: Row(
                  children: [
                    Icon(
                      documents
                          ? Icons.picture_as_pdf_outlined
                          : Icons.campaign_outlined,
                      color: AppColors.primaire,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(e)),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.close,
                          size: 20, color: AppColors.texteSecondaire),
                      onPressed: () => enregistrer(
                          elements.where((x) => x != e).toList()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

/// Contenu commun des feuilles du bas.
class _FeuilleBas extends StatelessWidget {
  const _FeuilleBas({
    required this.titre,
    required this.enfants,
    required this.onAjouter,
    required this.vide,
  });

  final String titre;
  final List<Widget> enfants;
  final VoidCallback onAjouter;
  final String vide;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(titre,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: 'Ajouter',
                  onPressed: onAjouter,
                  icon: const Icon(Icons.add_circle,
                      color: AppColors.primaire, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (enfants.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(vide,
                    style: const TextStyle(color: AppColors.texteSecondaire)),
              ),
            ...enfants,
          ],
        ),
      ),
    );
  }
}
