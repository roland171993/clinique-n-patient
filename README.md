# Clinique N — Application Patient (Flutter)

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter) ![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart) ![License](https://img.shields.io/badge/License-MIT-yellow)

Application mobile Flutter dédiée aux **patients** de la plateforme Clinique N.
Permet la prise de rendez-vous, le suivi médical, la gestion du portefeuille électronique et les notifications en temps réel.

---

## Fonctionnalités

- **Prise de RDV** — Recherche de médecins, cliniques et services ; réservation de créneaux
- **Suivi médical** — Historique des consultations (encounters), ordonnances, signes vitaux
- **Portefeuille** — Recharge, paiement de soins, historique des transactions
- **Notifications push** — Rappels de RDV, résultats, alertes
- **Profil patient** — Données personnelles, documents médicaux
- **Carte & localisation** — Trouver les cliniques à proximité

---

## Prérequis

- Flutter 3.x+
- Dart 3.x+
- Android Studio ou Xcode (pour les émulateurs)
- Backend Clinique N démarré (`http://localhost:8000`)

---

## Installation

```bash
# Cloner le dépôt
git clone https://github.com/roland171993/clinique-n-mobile.git
cd clinique-n-mobile/patient

# Installer les dépendances
flutter pub get

# Configurer l'URL de l'API dans lib/configs.dart
# const BASE_URL = 'https://api.clinique-n.com';

# Lancer sur émulateur ou appareil
flutter run
```

---

## Build

```bash
# APK Android (debug)
flutter build apk --debug

# APK Android (release)
flutter build apk --release

# iOS (release)
flutter build ios --release
```

---

## Tests

```bash
flutter test
```

---

## Structure du projet

```
lib/
├── api/           # Appels API REST
├── components/    # Widgets réutilisables
├── configs.dart   # Configuration (URL API, constantes)
├── main.dart      # Point d'entrée
├── screens/       # Écrans de l'application
│   ├── auth/      # Connexion, profil
│   ├── booking/   # Rendez-vous
│   ├── clinic/    # Cliniques
│   ├── doctor/    # Médecins
│   ├── home/      # Accueil
│   ├── payment/   # Paiements
│   └── service/   # Services médicaux
└── utils/         # Utilitaires, helpers
```

---

## License

MIT © 2024 Clinique N
