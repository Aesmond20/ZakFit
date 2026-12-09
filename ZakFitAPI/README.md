# ZakFitAPI

API Vapor de ZakFit. L'installation complète (base de données, `.env`, lancement, tests, comptes) est décrite dans le [README à la racine du dépôt](../README.md).

## En bref

- Adresse : `http://127.0.0.1:8080`
- Lancement : ouvrir `Package.swift` dans Xcode, Working Directory du schéma = ce dossier, puis ⌘R
- Tests : ⌘U (base `zakfit_test`)
- Documentation des routes : [`openapi.yaml`](openapi.yaml)
- Collection Postman : `ZakFit.postman_collection.json`

## Organisation

| Dossier | Contenu |
| --- | --- |
| `Sources/ZakFitAPI/Controllers/` | Routes, une `RouteCollection` par ressource |
| `Sources/ZakFitAPI/DTOs/` | Données reçues et renvoyées, un DTO par fichier |
| `Sources/ZakFitAPI/Models/` | Modèles Fluent et leurs enums |
| `Sources/ZakFitAPI/Utilities/` | Jours en heure de Paris, calcul de l'objectif calorique, messages de motivation |
| `Tests/ZakFitAPITests/` | Tests des routes et des calculs |
