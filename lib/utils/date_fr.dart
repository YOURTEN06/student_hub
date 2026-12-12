/// Fonctions de formatage des dates en français
/// (évite d'ajouter une dépendance supplémentaire comme intl).
class DateFr {
  DateFr._();

  static const List<String> mois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];

  /// Initiales des jours, du lundi au dimanche (comme dans le prototype).
  static const List<String> joursCourts = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  /// « 15 avril »
  static String jourMois(DateTime d) => '${d.day} ${mois[d.month - 1]}';

  /// « 20 avril 2026 »
  static String complete(DateTime d) => '${jourMois(d)} ${d.year}';

  /// « 23 h 59 »
  static String heure(DateTime d) =>
      '${d.hour} h ${d.minute.toString().padLeft(2, '0')}';

  /// « Avril 2026 »
  static String moisAnnee(DateTime d) {
    final m = mois[d.month - 1];
    return '${m[0].toUpperCase()}${m.substring(1)} ${d.year}';
  }

  /// Vrai si les deux dates tombent le même jour.
  static bool memeJour(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
