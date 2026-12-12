import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/utilisateur.dart';
import '../../providers/app_data.dart';
import '../../theme/app_colors.dart';
import '../../widgets/champ_formulaire.dart';

/// Écran d'inscription : crée le compte local de l'étudiant.
class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _courriel = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final c in [_prenom, _nom, _courriel, _motDePasse, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _creerCompte() async {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    final navigator = Navigator.of(context);
    await data.inscrire(Utilisateur(
      prenom: _prenom.text.trim(),
      nom: _nom.text.trim(),
      courriel: _courriel.text.trim(),
      motDePasse: _motDePasse.text,
    ));
    // Ferme l'écran d'inscription s'il a été ouvert depuis la connexion.
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final peutRevenir = Navigator.of(context).canPop();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Créer un compte',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('Organise tes études en un seul endroit.',
                        style: TextStyle(color: AppColors.texteSecondaire)),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ChampFormulaire(
                            libelle: 'Prénom',
                            controller: _prenom,
                            validator: Valider.requis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChampFormulaire(
                            libelle: 'Nom',
                            controller: _nom,
                            validator: Valider.requis,
                          ),
                        ),
                      ],
                    ),
                    ChampFormulaire(
                      libelle: 'Courriel',
                      controller: _courriel,
                      indice: 'exemple@college.ca',
                      clavier: TextInputType.emailAddress,
                      validator: Valider.courriel,
                    ),
                    ChampFormulaire(
                      libelle: 'Mot de passe',
                      controller: _motDePasse,
                      motDePasse: true,
                      validator: Valider.motDePasse,
                    ),
                    ChampFormulaire(
                      libelle: 'Confirmer le mot de passe',
                      controller: _confirmation,
                      motDePasse: true,
                      validator: (v) => v != _motDePasse.text
                          ? 'Les mots de passe ne correspondent pas.'
                          : null,
                    ),
                    ElevatedButton(
                      onPressed: _creerCompte,
                      child: const Text('Créer mon compte'),
                    ),
                    if (peutRevenir) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Déjà un compte ? Se connecter'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
