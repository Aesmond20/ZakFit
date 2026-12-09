# ZakFit

Application iOS de suivi santé : repas et calories, activités physiques, objectifs et historique.
Projet ECF de l'Advanced Apple Foundation Programme (20 novembre → 11 décembre 2026).

## Stack

| Couche | Technologies |
| --- | --- |
| Application iOS | SwiftUI (MVVM, `@Observable`), Swift Charts, Keychain |
| API | Vapor 4, Fluent + driver MySQL, JWT (HMAC-SHA256), bcrypt, CORS |
| Base de données | MySQL (XAMPP), script SQL du modèle physique |

## Structure du dépôt

| Dossier | Contenu |
| --- | --- |
| `database/` | Scripts SQL : création de la base, données fictives, recalage des dates de démo |
| `ZakFitAPI/` | API Vapor, tests (Swift Testing), documentation `openapi.yaml`, collection Postman |
| `ZakFitApp/` | Application iOS (projet Xcode `ZakFit`) |

## Prérequis

- macOS avec **Xcode 27** (simulateur iOS 27.2, par exemple iPhone 17)
- **XAMPP** avec MySQL démarré sur le port **3306** (utilisateur `root`, sans mot de passe)

## Installation

### 1. Base de données

Dans un terminal, depuis le dossier `database/` :

```bash
/Applications/XAMPP/xamppfiles/bin/mysql -u root < 01_zakfit_schema.sql
/Applications/XAMPP/xamppfiles/bin/mysql -u root < 02_zakfit_seed.sql
/Applications/XAMPP/xamppfiles/bin/mysql -u root < 03_zakfit_demo_dates.sql
```

| Script | Rôle |
| --- | --- |
| `01_zakfit_schema.sql` | Crée la base `zakfit` : 14 tables, clés étrangères, contraintes, index (modèle physique de données) |
| `02_zakfit_seed.sql` | Remplit la base : 45 aliments, 4 comptes, 72 repas, 13 séances |
| `03_zakfit_demo_dates.sql` | Recale les données de démo sur **le jour où il est lancé** |

Les données fictives sont écrites autour du lundi 23/11/2026, le jour de la maquette. Le script 03 décale toutes les dates pour que ce jour devienne **aujourd'hui** : quel que soit le jour où la base est installée, le tableau de bord affiche les repas du jour et l'historique des semaines précédentes. Le dernier affichage doit montrer `dernier_repas_ambre` = la date du jour.

> Pour retrouver une démo à jour un autre jour, relancer les trois scripts dans l'ordre (le script 01 recrée la base).

### 2. API

1. Copier le fichier d'environnement et choisir un secret JWT (32 caractères ou plus) :
   ```bash
   cd ZakFitAPI
   cp .env.example .env
   sed -i '' "s|^JWT_SECRET=.*|JWT_SECRET=$(openssl rand -base64 32)|" .env
   ```
2. Ouvrir `ZakFitAPI/Package.swift` dans Xcode.
3. Product → Scheme → Edit Scheme… → Run → Options → **Working Directory** : cocher et choisir le dossier `ZakFitAPI/` (pour que le `.env` soit lu).
4. Lancer (⌘R). L'API répond sur **http://127.0.0.1:8080**.

> Toujours utiliser `127.0.0.1`, pas `localhost` : sur `localhost`, macOS essaie d'abord l'IPv6 et peut tomber sur l'Apache de XAMPP.

### 3. Application iOS

1. L'API doit être lancée.
2. Ouvrir `ZakFitApp/ZakFit/ZakFit.xcodeproj` dans Xcode.
3. Choisir un simulateur (iPhone 17) et lancer (⌘R).

## Comptes de test

Mot de passe de tous les comptes : `ZakFit2026!`

| Compte | Contenu |
| --- | --- |
| `ambre@email.fr` | **Compte de démo** : profil complet, objectif automatique (2 140 kcal / jour), repas et séances sur plusieurs semaines |
| `hugo.bernard@email.fr` | Profil très actif, objectif automatique (3 060 kcal / jour) |
| `lea.martin@email.fr` | Objectif manuel (1 700 kcal / jour), préférences végétarien et sans lactose |
| `admin@zakfit.fr` | Rôle administrateur (l'espace d'administration est une option non réalisée) |

Il est aussi possible de créer son propre compte depuis l'écran d'inscription.

## Fonctionnalités

- **Connexion / Inscription** : validation des champs, token JWT gardé dans le Keychain, complétion du profil (date de naissance, sexe, taille, poids) après l'inscription, déconnexion.
- **Tableau de bord** : calories restantes ou dépassées, calories brûlées, graphique des 7 derniers jours, progression des séances, messages de rappel et de motivation.
- **Repas** : repas du jour et des jours passés, ajout avec recherche d'aliments (insensible aux accents, à la casse et aux ligatures), quantité en grammes ou en portions, aliment personnalisé, calories et macros calculées en temps réel, modification et suppression.
- **Activités** : bilan des 7 derniers jours, historique filtrable (type, durée minimale, période) et triable (date, type, durée), ajout, modification, suppression.
- **Historique** : vue semaine (graphique et jour par jour) et vue mois (calendrier, objectif respecté ou dépassé), recherche d'un jour ou d'une période, détail d'une journée.
- **Objectifs et profil** : objectif calorique automatique (métabolisme de base Mifflin-St Jeor × niveau d'activité) ou manuel, répartition des macros, objectifs d'activité hebdomadaires (séances, calories, minutes), modification du profil et des préférences alimentaires.

Options du cahier des charges non réalisées : estimation automatique des calories d'une séance, graphiques de performance, suggestions, objectif de poids, rapports et export PDF / CSV, administration.

## API

- Documentation des routes : [`ZakFitAPI/openapi.yaml`](ZakFitAPI/openapi.yaml) (OpenAPI 3.0, à ouvrir dans Swagger Editor par exemple).
- Collection Postman : `ZakFitAPI/ZakFit.postman_collection.json` (à importer dans Postman). Chaque dossier décrit dans sa description l'ordre dans lequel lancer ses requêtes. Les requêtes qui modifient le profil se lancent après `Create Auth Register`, pour ne pas modifier le compte de démo.
- Toutes les routes sauf `/auth/register` et `/auth/login` demandent l'en-tête `Authorization: Bearer <token>`.

## Tests de l'API

Les tests (Swift Testing + VaporTesting) utilisent une base séparée `zakfit_test`, pour ne jamais toucher aux données de démo. Pour la créer, depuis `database/` (scripts 01 et 02 seulement, sans recalage des dates) :

```bash
cat 01_zakfit_schema.sql 02_zakfit_seed.sql \
  | sed -e 's/DATABASE IF EXISTS zakfit;/DATABASE IF EXISTS zakfit_test;/' \
        -e 's/CREATE DATABASE zakfit /CREATE DATABASE zakfit_test /' \
        -e 's/^USE zakfit;/USE zakfit_test;/' \
  | /Applications/XAMPP/xamppfiles/bin/mysql -u root
```

Puis, dans Xcode, Product → Test (⌘U).

## Choix techniques

- **Pas de migrations Fluent** : le script `01_zakfit_schema.sql` (modèle physique de données) est la seule source des tables ; les modèles Fluent s'y branchent directement.
- **Requêtes SQL en dur** pour les bilans (`SummaryController` : jour, semaine glissante, historique), le reste passe par Fluent.
- **Dates** enregistrées en UTC ; l'API regroupe repas et séances par jour en heure de Paris.
- **Calculs** : les valeurs nutritionnelles d'un repas sont recalculées à chaque lecture à partir des aliments (jamais copiées) ; l'objectif calorique automatique est recalculé quand le profil change.
- **Sécurité** : mots de passe hachés avec bcrypt (coût 12), token JWT valable 7 jours, secret dans le `.env` (jamais commité), un utilisateur n'accède jamais aux données d'un autre (404).
