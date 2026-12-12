import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cours.dart';
import '../../providers/app_data.dart';
import '../../widgets/champ_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';

/// Formulaire d'ajout ou de modification d'un cours.
/// Si [cours] est fourni, le formulaire est en mode « modification ».
class FormulaireCoursScreen extends StatefulWidget {
  const FormulaireCoursScreen({super.key, this.cours});

  final Cours? cours;

  @override
  State<FormulaireCoursScreen> createState() => _FormulaireCoursScreenState();
}

class _FormulaireCoursScreenState extends State<FormulaireCoursScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _code;
  late final TextEditingController _professeur;

  bool get _modification => widget.cours != null;

  @override
  void initState() {
    super.initState();
    // Pré-remplit les champs en mode modification.
    _nom = TextEditingController(text: widget.cours?.nom ?? '');
    _code = TextEditingController(text: widget.cours?.code ?? '');
    _professeur = TextEditingController(text: widget.cours?.professeur ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _code.dispose();
    _professeur.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    final existant = widget.cours;

    if (existant != null) {
      await data.modifierCours(existant.copyWith(
        nom: _nom.text.trim(),
        code: _code.text.trim().toUpperCase(),
        professeur: _professeur.text.trim(),
      ));
    } else {
      await data.ajouterCours(
        nom: _nom.text.trim(),
        code: _code.text.trim().toUpperCase(),
        professeur: _professeur.text.trim(),
      );
    }
    if (!mounted) return;
    afficherMessage(context, _modification ? 'Cours modifié.' : 'Cours ajouté.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PageEcran(
      titre: _modification ? 'Modifier le cours' : 'Nouveau cours',
      onRetour: () => Navigator.of(context).pop(),
      enfants: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ChampFormulaire(
                libelle: 'Nom du cours',
                controller: _nom,
                indice: 'ex. Réseaux informatiques',
                validator: Valider.requis,
              ),
              ChampFormulaire(
                libelle: 'Code',
                controller: _code,
                indice: 'ex. INF 2010',
                validator: Valider.requis,
              ),
              ChampFormulaire(
                libelle: 'Professeur',
                controller: _professeur,
                indice: 'ex. Youness Boukouchi',
                validator: Valider.requis,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _enregistrer,
                child: Text(_modification ? 'Enregistrer' : 'Ajouter le cours'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
