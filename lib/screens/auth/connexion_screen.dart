import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_data.dart';
import '../../theme/app_colors.dart';
import '../../widgets/champ_formulaire.dart';
import 'inscription_screen.dart';

/// Écran de connexion (non comptabilisé dans les 7 interfaces principales).
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courriel = TextEditingController();
  final _motDePasse = TextEditingController();
  String? _erreur;
  bool _enCours = false;

  @override
  void dispose() {
    _courriel.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final erreur = await context
        .read<AppData>()
        .connecter(_courriel.text, _motDePasse.text);
    // Si la connexion réussit, app.dart affiche automatiquement l'accueil.
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    const _Logo(),
                    const SizedBox(height: 24),
                    const Text('Connexion',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('Content de te revoir !',
                        style: TextStyle(color: AppColors.texteSecondaire)),
                    const SizedBox(height: 24),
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
                      validator: Valider.requis,
                    ),
                    if (_erreur != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(_erreur!,
                            style: const TextStyle(color: AppColors.rouge)),
                      ),
                    ElevatedButton(
                      onPressed: _enCours ? null : _seConnecter,
                      child: Text(_enCours ? 'Connexion…' : 'Se connecter'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const InscriptionScreen()),
                      ),
                      child: const Text('Pas de compte ? Créer un compte'),
                    ),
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

/// Logo simple de l'application.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaire,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.school_outlined, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Text('Student Hub',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
