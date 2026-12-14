# BusWatch Campus 

Application mobile développée avec **Flutter et Dart** permettant aux étudiants de suivre les bus universitaires, de signaler leur passage, leur état et leur niveau d'affluence, et de consulter les heures d'arrivée estimées (ETA) aux arrêts suivants.

**Module :** Développement Mobile  
**Filière :** Ingénierie Logicielle et Cybersécurité (ILCS) — Semestre 3  
**Établissement :** EST Nador — Université Mohammed Premier  
**Groupe :** 3 étudiants  
**Stockage :** SQLite (base de données locale, sans Firebase)

## 1. Fonctionnalités principales

- **Accueil :** affichage des lignes de bus, recherche par ligne ou arrêt et consultation des derniers signalements.
- **Détail d'une ligne :** affichage des arrêts dans l'ordre, du dernier signalement et des heures d'arrivée estimées (ETA).
- **Signalement rapide :** sélection de la ligne, de l'arrêt, de l'état du bus et du niveau d'affluence.
- **États du bus :** PASSAGE, COMPLET, RETARD et PANNE.
- **Niveau d'affluence :** de 1 (faible) à 3 (élevé).
- **Contrôle anti-spam :** blocage d'un nouveau signalement sur la même ligne pendant 2 minutes après le dernier signalement.

## 2. Technologies et packages utilisés

| Technologie / Package | Rôle |
|---|---|
| Flutter | Développement de l'interface mobile |
| Dart | Langage de programmation |
| SQLite | Stockage local des données |
| sqflite | Gestion de la base de données SQLite |
| path | Gestion du chemin de la base de données |
| intl | Formatage des dates et des heures |

## 3. Structure du projet

```text
lib/
├── main.dart
│
├── models/
│   ├── bus_line.dart
│   ├── bus_stop.dart
│   └── report.dart
│
├── services/
│   └── eta_calculator.dart
│
├── data/
│   ├── db_helper.dart
│   ├── demo_seeder.dart
│   └── bus_repository.dart
│
├── screens/
│   ├── home_screen.dart
│   ├── line_detail_screen.dart
│   └── add_report_screen.dart
│
└── widgets/
    └── bus_widgets.dart
```

## 4. Installation et lancement

### Prérequis

- Flutter SDK (version stable).
- Dart SDK.
- Visual Studio Code ou Android Studio.
- Un téléphone Android ou un émulateur Android.

### Installation des dépendances

```bash
flutter pub get
```

### Vérification de l'environnement

```bash
flutter doctor
```

### Lancement de l'application

```bash
flutter run
```

### Génération de l'APK

Pour générer la version Android :

```bash
flutter build apk --release
```

Le fichier APK sera disponible dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 5. Base de données

L'application utilise une base de données locale SQLite composée de trois tables principales :

- **bus_lines :** informations sur les lignes de bus.
- **bus_stops :** informations sur les arrêts et leurs durées inter-arrêts.
- **reports :** enregistrement des signalements effectués par les étudiants.

Les données de démonstration comprennent 4 lignes de bus avec 5 arrêts par ligne et sont chargées automatiquement au premier lancement.

## 6. Règles métier

### Calcul de l'ETA

L'heure d'arrivée estimée est calculée à partir de l'heure du signalement et des durées inter-arrêts (`mins_from_prev`).

Chaque arrêt suivant reçoit une heure estimée en ajoutant la durée nécessaire à partir de l'arrêt précédent.

Les arrêts situés avant l'arrêt signalé sont indiqués comme « Déjà passé ».

Un signalement datant de plus de 60 minutes n'est plus utilisé pour calculer les ETA.

### Contrôle anti-spam

Afin d'éviter les signalements répétitifs, l'application bloque temporairement les nouveaux signalements sur une même ligne pendant une durée de **2 minutes** après le dernier signalement.

Un nouveau signalement reste possible sur une autre ligne.

## 7. Travail collaboratif avec Git et GitHub

Le développement du projet est organisé autour d'un dépôt GitHub partagé.

Les branches utilisées sont :

- `main` : version principale et finale du projet.
- `feat/data-sqlite` : gestion de la base de données.
- `feat/eta-antispam` : calcul ETA et contrôle anti-spam.
- `feat/ui-screens` : développement des interfaces.

Chaque membre travaille sur sa branche avant de fusionner ses modifications vers la branche principale.

## 8. Répartition des tâches de l'équipe

| Membre | Responsabilité | Fichiers principaux |
|---|---|---|
| **Maroua Essabry (E1)** | Données et SQLite | `db_helper.dart`, `demo_seeder.dart`, `bus_repository.dart`, `models/` |
| **Naoual Aouissi (E2)** | Logique ETA et anti-spam | `eta_calculator.dart`, `line_detail_screen.dart`, `eta_calculator_test.dart` |
| **Omayma Boutarfa (E3)** | Interfaces et intégration | `screens/`, `widgets/`, `main.dart` |

## 9. Tests et validation

Les tests portent principalement sur :

- Le chargement des lignes et des arrêts.
- La recherche d'une ligne ou d'un arrêt.
- L'enregistrement des signalements.
- Le calcul des heures d'arrivée estimées (ETA).
- Le contrôle anti-spam de 2 minutes.
- Le bon fonctionnement de la navigation entre les écrans.

## 10. Conclusion

**BusWatch Campus** est une application mobile collaborative conçue pour faciliter le suivi des bus universitaires et améliorer l'expérience quotidienne des étudiants.

Ce projet met en pratique les compétences acquises dans le module Développement Mobile, notamment Flutter, Dart, SQLite, la gestion des données, les règles métier et le travail collaboratif avec Git et GitHub.

---

**Projet réalisé dans le cadre du module Développement Mobile — ILCS S3, EST Nador.**