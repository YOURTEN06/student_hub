# Student Hub

Application Flutter qui aide un étudiant à organiser ses cours, ses travaux et ses échéances.
Projet final du cours *Développement d'applications* (Techniques des systèmes informatiques, Collège Boréal),
réalisé à partir du prototype Figma de l'atelier 3.

## Fonctionnalités

- Connexion et inscription (compte local)
- Accueil : vue rapide (nombre de cours et de travaux à suivre), prochain travail, recherche globale
- Cours : liste, recherche, ajout, modification, suppression, détail avec progression, documents et annonces
- Travaux : liste filtrable (Tous / À faire / Finis), ajout, modification, suppression, fichiers joints, soumission
- Calendrier : grille mensuelle, jours avec échéances, filtre par jour
- Profil : informations, modification, paramètres, déconnexion
- Données sauvegardées localement (SharedPreferences + JSON)

## Lancer le projet

Prérequis : Flutter 3.24 ou plus récent.

```bash
# 1. Générer les dossiers de plateformes (une seule fois)
flutter create --platforms=android,web,windows --project-name student_hub .

# 2. Installer les dépendances
flutter pub get

# 3. Lancer (Web, Windows ou Android)
flutter run -d chrome
flutter run -d windows
flutter run            # appareil ou émulateur Android

# Tests unitaires
flutter test
```

> La police Inter est téléchargée par `google_fonts` au premier lancement.
> Pour une version Android *release*, ajouter `<uses-permission android:name="android.permission.INTERNET"/>`
> dans `android/app/src/main/AndroidManifest.xml`.

## Architecture

```
lib/
├── main.dart                 # point d'entrée, chargement des données, providers
├── app.dart                  # MaterialApp, thème, choix connexion / accueil
├── models/                   # Cours, Travail, Utilisateur (+ JSON)
├── services/                 # StorageService (persistance), données de démonstration
├── providers/                # AppData (état + CRUD), NavigationProvider (onglet actif)
├── theme/                    # couleurs et thème du prototype
├── utils/                    # formatage des dates en français
├── widgets/                  # composants réutilisables (cartes, en-tête, navigation…)
└── screens/                  # écrans (auth, accueil, cours, travaux, calendrier, profil)
```
