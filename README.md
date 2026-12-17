# CGMA — Portail de mécanisation agricole

Application Flutter (Material 3) du **Centre Gabonais de Machines Agricoles** :
portails Public, Producteur, Agent d'antenne, Responsable d'antenne, Terrain,
Direction Générale, Tutelle / Auditeurs et Administrateur SI, en français,
avec une identité visuelle institutionnelle (vert CGMA, or, surfaces claires).

## Fonctionnalités

- **40 écrans natifs** (aucune WebView) : 33 écrans importés du projet Stitch
  « Portail Public CGMA » + 7 extensions des parcours Direction Générale et
  Tutelle.
- Portail public de transparence : disponibilité du parc dans les 9 provinces,
  grille tarifaire subventionnée, catalogue des machines, parcours de location.
- Portails métier authentifiés : demandes de devis, réservations, parcelles,
  formations, planning, caisse, habilitations, achats/stocks, missions terrain,
  vue mobile des ordres de travail, supervision DG, audit Tutelle, administration.
- Écran d'accès démo multi-rôles avec navigation directe vers chaque portail.
- Répertoire global des écrans (barre institutionnelle, tiroir ou bouton sur les
  pages d'accès).
- Design responsive : mobile (< 640 px), tablette, desktop (nav complète ≥ 1024 px),
  contenu centré sur 1280 px.

## Structure

```
lib/
  main.dart                 # MaterialApp + table des routes
  routes.dart               # constantes de routes nommées
  screen_directory.dart     # index des écrans (dialogue global)
  theme/                    # tokens du design system + thème Material 3
  widgets/                  # chrome portail, composants UI partagés, logo
  screens/                  # un fichier par écran
assets/
  fonts/                    # Mulish, Instrument Sans, Source Code Pro
  images/                   # visuels extraits des écrans Stitch
scripts/vercel-build.sh     # build Flutter web pour Vercel
vercel.json                 # configuration de déploiement
```

## Lancer le projet

```bash
flutter pub get
flutter run -d windows   # ou -d chrome
```

L'application s'ouvre sur le portail d'accès démo (`/acces`).

## Qualité

```bash
flutter analyze
flutter test
```

## Déployer sur Vercel

`vercel.json` configure un déploiement statique : Vercel exécute
`scripts/vercel-build.sh` (installation d'un SDK Flutter épinglé puis
`flutter build web --release`) et publie `build/web`.

1. Importer le dépôt GitHub dans Vercel (framework « Other »).
2. Laisser la racine du projet comme « Root Directory ».
3. Déployer : aucune variable d'environnement n'est requise.
   `FLUTTER_VERSION` peut être surchargée si besoin.

Alternative en local :

```bash
npm i -g vercel
vercel --prod
```
