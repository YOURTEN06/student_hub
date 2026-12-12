import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/travail.dart';
import '../../providers/app_data.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_fr.dart';
import '../../widgets/carte.dart';
import '../../widgets/champ_formulaire.dart';
import '../../widgets/dialogues.dart';
import '../../widgets/page_ecran.dart';

/// Formulaire d'ajout ou de modification d'un travail.
class FormulaireTravailScreen extends StatefulWidget {
  const FormulaireTravailScreen({
    super.key,
    this.travail,
    this.coursIdInitial,
    this.dateInitiale,
  });

  /// Travail à modifier (null = ajout).
  final Travail? travail;

  /// Cours présélectionné lors d'un ajout depuis le détail d'un cours.
  final String? coursIdInitial;

  /// Jour présélectionné lors d'un ajout depuis le calendrier.
  final DateTime? dateInitiale;

  @override
  State<FormulaireTravailScreen> createState() =>
      _FormulaireTravailScreenState();
}

class _FormulaireTravailScreenState extends State<FormulaireTravailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titre;
  late final TextEditingController _description;
  String? _coursId;
  late DateTime _date; // jour d'échéance
  late TimeOfDay _heure; // heure d'échéance

  bool get _modification => widget.travail != null;

  @override
  void initState() {
    super.initState();
    final t = widget.travail;
    _titre = TextEditingController(text: t?.titre ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _coursId = t?.coursId ?? widget.coursIdInitial;
    final echeance = t?.echeance ??
        widget.dateInitiale ??
        DateTime.now().add(const Duration(days: 7));
    _date = DateTime(echeance.year, echeance.month, echeance.day);
    _heure = t != null
        ? TimeOfDay.fromDateTime(echeance)
        : const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _titre.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final choix = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Date d\'échéance',
    );
    if (choix != null) setState(() => _date = choix);
  }

  Future<void> _choisirHeure() async {
    final choix = await showTimePicker(context: context, initialTime: _heure);
    if (choix != null) setState(() => _heure = choix);
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppData>();
    final echeance = DateTime(
        _date.year, _date.month, _date.day, _heure.hour, _heure.minute);
    final existant = widget.travail;

    if (existant != null) {
      await data.modifierTravail(existant.copyWith(
        titre: _titre.text.trim(),
        coursId: _coursId,
        echeance: echeance,
        description: _description.text.trim(),
      ));
    } else {
      await data.ajouterTravail(
        titre: _titre.text.trim(),
        coursId: _coursId!,
        echeance: echeance,
        description: _description.text.trim(),
      );
    }
    if (!mounted) return;
    afficherMessage(
        context, _modification ? 'Travail modifié.' : 'Travail ajouté.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cours = context.watch<AppData>().cours;
    // Si le cours sélectionné n'existe plus, on vide la sélection.
    if (_coursId != null && !cours.any((c) => c.id == _coursId)) {
      _coursId = null;
    }

    return PageEcran(
      titre: _modification ? 'Modifier le travail' : 'Nouveau travail',
      onRetour: () => Navigator.of(context).pop(),
      enfants: [
        if (cours.isEmpty)
          const Text(
            'Ajoute d\'abord un cours avant de créer un travail.',
            style: TextStyle(color: AppColors.rouge),
          ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChampFormulaire(
                libelle: 'Titre',
                controller: _titre,
                indice: 'ex. TP Réseaux',
                validator: Valider.requis,
              ),
              const Text('Cours',
                  style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                // Clé liée à la sélection pour réinitialiser le champ si besoin.
                key: ValueKey(_coursId),
                value: _coursId,
                hint: const Text('Choisir un cours'),
                items: [
                  for (final c in cours)
                    DropdownMenuItem(
                        value: c.id, child: Text('${c.nom} (${c.code})')),
                ],
                onChanged: (v) => setState(() => _coursId = v),
                validator: (v) => v == null ? 'Choisis un cours.' : null,
              ),
              const SizedBox(height: 16),
              const Text('Échéance',
                  style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _Selecteur(
                      icone: Icons.event_outlined,
                      texte: DateFr.complete(_date),
                      onTap: _choisirDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _Selecteur(
                    icone: Icons.schedule,
                    texte: DateFr.heure(DateTime(
                        0, 1, 1, _heure.hour, _heure.minute)),
                    onTap: _choisirHeure,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ChampFormulaire(
                libelle: 'Description',
                controller: _description,
                indice: 'Consignes, objectifs…',
                lignes: 4,
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cours.isEmpty ? null : _enregistrer,
                  child: Text(
                      _modification ? 'Enregistrer' : 'Ajouter le travail'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bouton blanc affichant la date ou l'heure choisie.
class _Selecteur extends StatelessWidget {
  const _Selecteur(
      {required this.icone, required this.texte, required this.onTap});

  final IconData icone;
  final String texte;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Carte(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 18, color: AppColors.primaire),
          const SizedBox(width: 8),
          Text(texte),
        ],
      ),
    );
  }
}
