import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/travail.dart';
import '../../providers/app_data.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_fr.dart';
import '../../widgets/badge_pastille.dart';
import '../../widgets/bouton_lien.dart';
import '../../widgets/carte.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';
import '../../widgets/statut_style.dart';
import 'formulaire_travail_screen.dart';

/// Interface 5 — « Détail du travail » : informations, description,
/// fichiers joints, ajout de fichier et soumission.
class DetailTravailScreen extends StatelessWidget {
  const DetailTravailScreen({super.key, required this.travailId});

  final String travailId;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final travail = data.travailParId(travailId);

    if (travail == null) {
      // Écran vide pendant l'animation de fermeture après une suppression.
      return const Scaffold();
    }

    final cours = data.coursParId(travail.coursId);
    final style = StatutStyle.de(travail.statut());

    return PageEcran(
      titre: 'Détail du travail',
      onRetour: () => Navigator.of(context).pop(),
      avecNavigation: true,
      actions: [
        IconButton(
          tooltip: 'Modifier',
          icon: const Icon(Icons.edit_outlined, color: AppColors.primaire),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => FormulaireTravailScreen(travail: travail),
          )),
        ),
        IconButton(
          tooltip: 'Supprimer',
          icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
          onPressed: () => _supprimer(context, travail),
        ),
      ],
      enfants: [
        Carte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BadgePastille(
                texte: style.libelle.toUpperCase(),
                couleurTexte: style.couleur,
                couleurFond: style.fond,
              ),
              const SizedBox(height: 10),
              Text(travail.titre,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                cours == null ? 'Cours supprimé' : '${cours.nom} • ${cours.code}',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.texteSecondaire),
              ),
              const SizedBox(height: 10),
              Text(
                '${DateFr.complete(travail.echeance)}  •  ${DateFr.heure(travail.echeance)}',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaire),
              ),
            ],
          ),
        ),
        espace,
        Carte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Description',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                travail.description.isEmpty
                    ? 'Aucune description.'
                    : travail.description,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.texteSecondaire),
              ),
            ],
          ),
        ),
        espace,
        Carte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Fichiers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (travail.fichiers.isEmpty)
                const Text('Aucun fichier joint.',
                    style: TextStyle(color: AppColors.texteSecondaire)),
              for (final f in travail.fichiers)
                Row(
                  children: [
                    Text(_extension(f),
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaire)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(f,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                    ),
                    IconButton(
                      tooltip: 'Retirer',
                      icon: const Icon(Icons.close,
                          size: 18, color: AppColors.texteSecondaire),
                      onPressed: () => data.retirerFichier(travail.id, f),
                    ),
                  ],
                ),
            ],
          ),
        ),
        espace,
        BoutonLien(
          texte: 'Ajouter un fichier',
          fleche: false,
          icone: Icons.attach_file,
          onTap: () async {
            final nom = await demanderTexte(context,
                titre: 'Ajouter un fichier', indice: 'ex. Rapport.pdf');
            if (nom != null) await data.ajouterFichier(travail.id, nom);
          },
        ),
        espace,
        // « Soumettre » marque le travail comme terminé (ou l'annule).
        ElevatedButton(
          style: travail.termine
              ? ElevatedButton.styleFrom(
                  backgroundColor: AppColors.vertClair,
                  foregroundColor: AppColors.vert)
              : null,
          onPressed: () async {
            await data.basculerTermine(travail.id);
            if (!context.mounted) return;
            afficherMessage(
                context,
                travail.termine
                    ? 'Soumission annulée.'
                    : 'Travail soumis. Bravo !');
          },
          child: Text(travail.termine ? 'Soumis ✓  (annuler)' : 'Soumettre'),
        ),
      ],
    );
  }

  /// « Instructions.pdf » -> « PDF »
  String _extension(String fichier) {
    final i = fichier.lastIndexOf('.');
    if (i == -1 || i == fichier.length - 1) return 'FICHIER';
    return fichier.substring(i + 1).toUpperCase();
  }

  Future<void> _supprimer(BuildContext context, Travail travail) async {
    final ok = await confirmerSuppression(context, travail.titre);
    if (!ok || !context.mounted) return;
    final data = context.read<AppData>();
    Navigator.of(context).pop();
    await data.supprimerTravail(travail.id);
  }
}
