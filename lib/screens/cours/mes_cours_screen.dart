import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_data.dart';
import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/barre_recherche.dart';
import '../../widgets/carte_cours.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';
import 'detail_cours_screen.dart';
import 'formulaire_cours_screen.dart';

/// Interface 2 — « Mes cours » : liste, recherche, ajout et suppression.
class MesCoursScreen extends StatefulWidget {
  const MesCoursScreen({super.key});

  @override
  State<MesCoursScreen> createState() => _MesCoursScreenState();
}

class _MesCoursScreenState extends State<MesCoursScreen> {
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final liste = data.rechercherCours(_recherche);

    return PageEcran(
      titre: 'Mes cours',
      onRetour: () => context.read<NavigationProvider>().aller(Onglet.accueil),
      boutonFlottant: FloatingActionButton(
        heroTag: 'fab_cours',
        tooltip: 'Ajouter un cours',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FormulaireCoursScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      enfants: [
        BarreRecherche(
          indice: 'Rechercher mes cours',
          onChanged: (v) => setState(() => _recherche = v),
        ),
        const SizedBox(height: 18),
        TitreSection('Cours inscrits (${liste.length})', taille: 17),
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Aucun cours trouvé.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.texteSecondaire),
            ),
          ),
        for (final cours in liste) ...[
          // Glisser vers la gauche pour supprimer le cours.
          Dismissible(
            key: ValueKey(cours.id),
            direction: DismissDirection.endToStart,
            background: const _FondSuppression(),
            confirmDismiss: (_) => confirmerSuppression(context, cours.nom),
            onDismissed: (_) {
              context.read<AppData>().supprimerCours(cours.id);
              afficherMessage(context, 'Cours « ${cours.nom} » supprimé.');
            },
            child: CarteCours(
              cours: cours,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailCoursScreen(coursId: cours.id),
                ),
              ),
            ),
          ),
          espace,
        ],
        if (liste.isNotEmpty)
          const Text(
            'Astuce : glisse une carte vers la gauche pour la supprimer.',
            style: TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
          ),
      ],
    );
  }
}

/// Fond rouge affiché pendant le glissement de suppression.
class _FondSuppression extends StatelessWidget {
  const _FondSuppression();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: AppColors.rougeClair,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete_outline, color: AppColors.rouge),
    );
  }
}
