import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/travail.dart';
import '../../providers/app_data.dart';
import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/carte.dart';
import '../../widgets/carte_travail.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';
import 'detail_travail_screen.dart';
import 'formulaire_travail_screen.dart';

/// Filtres affichés en haut de la liste (comme dans le prototype).
enum FiltreTravaux { tous, aFaire, finis }

/// Interface 4 — « Mes travaux » : liste filtrable des échéances.
class MesTravauxScreen extends StatefulWidget {
  const MesTravauxScreen({super.key});

  @override
  State<MesTravauxScreen> createState() => _MesTravauxScreenState();
}

class _MesTravauxScreenState extends State<MesTravauxScreen> {
  FiltreTravaux _filtre = FiltreTravaux.tous;

  /// Applique le filtre choisi puis trie par date d'échéance.
  List<Travail> _filtrer(List<Travail> tous) {
    final liste = switch (_filtre) {
      FiltreTravaux.tous => tous.toList(),
      FiltreTravaux.aFaire => tous.where((t) => !t.termine).toList(),
      FiltreTravaux.finis => tous.where((t) => t.termine).toList(),
    };
    liste.sort((a, b) => a.echeance.compareTo(b.echeance));
    return liste;
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final liste = _filtrer(data.travaux);

    return PageEcran(
      titre: 'Mes travaux',
      onRetour: () => context.read<NavigationProvider>().aller(Onglet.accueil),
      boutonFlottant: FloatingActionButton(
        heroTag: 'fab_travaux',
        tooltip: 'Ajouter un travail',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FormulaireTravailScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      enfants: [
        Wrap(
          spacing: 8,
          children: [
            _Puce('Tous', FiltreTravaux.tous),
            _Puce('À faire', FiltreTravaux.aFaire),
            _Puce('Finis', FiltreTravaux.finis),
          ]
              .map((p) => _PuceFiltre(
                    libelle: p.libelle,
                    active: _filtre == p.filtre,
                    onTap: () => setState(() => _filtre = p.filtre),
                  ))
              .toList(),
        ),
        const SizedBox(height: 14),
        TitreSection('Mes échéances (${liste.length})'),
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('Aucun travail dans cette catégorie.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.texteSecondaire)),
          ),
        for (final t in liste) ...[
          Dismissible(
            key: ValueKey(t.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: AppColors.rougeClair,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.rouge),
            ),
            confirmDismiss: (_) => confirmerSuppression(context, t.titre),
            onDismissed: (_) {
              context.read<AppData>().supprimerTravail(t.id);
              afficherMessage(context, 'Travail « ${t.titre} » supprimé.');
            },
            child: CarteTravail(
              travail: t,
              nomCours: data.coursParId(t.coursId)?.code ?? '—',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => DetailTravailScreen(travailId: t.id),
              )),
            ),
          ),
          espace,
        ],
        const Carte(
          couleur: AppColors.primaireClair,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Garde le rythme !',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 4),
              Text('Vérifie régulièrement les échéances.',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Association libellé / filtre.
class _Puce {
  const _Puce(this.libelle, this.filtre);
  final String libelle;
  final FiltreTravaux filtre;
}

/// Puce de filtre arrondie (active = fond bleu foncé).
class _PuceFiltre extends StatelessWidget {
  const _PuceFiltre(
      {required this.libelle, required this.active, required this.onTap});

  final String libelle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.primaire : AppColors.primaireClair,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          libelle,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.primaire,
          ),
        ),
      ),
    );
  }
}
