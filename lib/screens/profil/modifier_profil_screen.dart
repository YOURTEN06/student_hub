import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_data.dart';
import '../../widgets/champ_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';

/// Formulaire de modification du profil de l'étudiant.
class ModifierProfilScreen extends StatefulWidget {
  const ModifierProfilScreen({super.key});

  @override
  State<ModifierProfilScreen> createState() => _ModifierProfilScreenState();
}

class _ModifierProfilScreenState extends State<ModifierProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _prenom;
  late final TextEditingController _nom;
  late final TextEditingController _courriel;
  late final TextEditingController _programme;
  late final TextEditingController _etablissement;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppData>().utilisateur!;
    _prenom = TextEditingController(text: u.prenom);
    _nom = TextEditingController(text: u.nom);
    _courriel = TextEditingController(text: u.courriel);
    _programme = TextEditingController(text: u.programme);
    _etablissement = TextEditingController(text: u.etablissement);
  }

  @override
  void dispose() {
    for (final c in [_prenom, _nom, _courriel, _programme, _etablissement]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    await data.modifierProfil(data.utilisateur!.copyWith(
      prenom: _prenom.text.trim(),
      nom: _nom.text.trim(),
      courriel: _courriel.text.trim(),
      programme: _programme.text.trim(),
      etablissement: _etablissement.text.trim(),
    ));
    if (!mounted) return;
    afficherMessage(context, 'Profil mis à jour.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PageEcran(
      titre: 'Modifier le profil',
      onRetour: () => Navigator.of(context).pop(),
      enfants: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ChampFormulaire(
                  libelle: 'Prénom', controller: _prenom, validator: Valider.requis),
              ChampFormulaire(
                  libelle: 'Nom', controller: _nom, validator: Valider.requis),
              ChampFormulaire(
                libelle: 'Courriel',
                controller: _courriel,
                clavier: TextInputType.emailAddress,
                validator: Valider.courriel,
              ),
              ChampFormulaire(
                  libelle: 'Statut / programme',
                  controller: _programme,
                  validator: Valider.requis),
              ChampFormulaire(
                  libelle: 'Établissement',
                  controller: _etablissement,
                  validator: Valider.requis),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _enregistrer,
                  child: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
