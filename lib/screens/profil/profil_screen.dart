import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_data.dart';
import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/bouton_lien.dart';
import '../../widgets/carte.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';
import 'modifier_profil_screen.dart';

/// Interface 7 — « Profil » : informations de l'étudiant et paramètres.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final u = data.utilisateur;
    if (u == null) return const SizedBox.shrink();

    return PageEcran(
      titre: 'Profil',
      onRetour: () => context.read<NavigationProvider>().aller(Onglet.accueil),
      enfants: [
        Carte(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primaire,
                child: Text(u.initiales,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(u.nomComplet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(u.programme,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.texteSecondaire)),
              const SizedBox(height: 4),
              Text(u.etablissement,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 2),
              Text(u.courriel,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.texteSecondaire)),
            ],
          ),
        ),
        espace,
        BoutonLien(
          texte: 'Modifier le profil',
          fleche: false,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const ModifierProfilScreen(),
          )),
        ),
        const SizedBox(height: 8),
        const TitreSection('Paramètres', taille: 17),
        Carte(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notifications',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                value: data.notifications,
                activeTrackColor: AppColors.primaire,
                onChanged: (v) {
                  data.definirNotifications(v);
                  afficherMessage(context,
                      v ? 'Notifications activées.' : 'Notifications désactivées.');
                },
              ),
              _LigneParametre(
                'Langue',
                valeur: 'Français',
                onTap: () => afficherMessage(
                    context, 'L\'application est disponible en français.'),
              ),
              _LigneParametre(
                'Apparence',
                valeur: 'Clair',
                onTap: () => afficherMessage(
                    context, 'Le thème sombre arrivera dans une prochaine version.'),
              ),
              _LigneParametre(
                'Aide',
                onTap: () => _afficherAide(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _LigneParametre(
          'À propos de Student Hub',
          petit: true,
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Student Hub',
            applicationVersion: '1.0.0',
            applicationLegalese:
                'Projet final — Développement d\'applications\nCollège Boréal',
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.rouge,
            side: const BorderSide(color: AppColors.rouge),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            context.read<NavigationProvider>().aller(Onglet.accueil);
            data.deconnecter();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }

  void _afficherAide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aide'),
        content: const Text(
          '• Appuie sur « + » pour ajouter un cours ou un travail.\n'
          '• Glisse une carte vers la gauche pour la supprimer.\n'
          '• Ouvre un détail puis le crayon pour modifier.\n'
          '• « Soumettre » marque un travail comme terminé.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Compris')),
        ],
      ),
    );
  }
}

/// Ligne de paramètre : libellé, valeur optionnelle et flèche « › ».
class _LigneParametre extends StatelessWidget {
  const _LigneParametre(this.libelle,
      {required this.onTap, this.valeur, this.petit = false});

  final String libelle;
  final String? valeur;
  final VoidCallback onTap;
  final bool petit;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                libelle,
                style: TextStyle(
                  fontSize: petit ? 13 : 15,
                  fontWeight: FontWeight.w500,
                  color: petit ? AppColors.texteSecondaire : AppColors.texte,
                ),
              ),
            ),
            if (valeur != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(valeur!,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.texteSecondaire)),
              ),
            const Text('›',
                style: TextStyle(fontSize: 22, color: AppColors.primaire)),
          ],
        ),
      ),
    );
  }
}
