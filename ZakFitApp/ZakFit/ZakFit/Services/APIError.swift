//
//  APIError.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import Foundation

/// Erreur Vapor
struct APIErrorResponse: Decodable {
    let error: Bool
    let reason: String
}

/// Erreurs remontées par APIClient
enum APIError: LocalizedError {
    case invalidURL
    case network
    case decoding
    case server(status: Int, reason: String)
    
    var status: Int? {
        if case .server(let status, _) = self { status } else { nil }
    }
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "L'adresse du serveur est invalide."
        case .network:
            "Impossible de joindre le serveur. Vérifie ta connexion."
        case .decoding:
            "Le serveur a renvoyé une réponse inattendue."
        case .server(let status, let reason):
            Self.knownReasons[reason] ?? Self.message(for: status)
        }
    }
    
    private static let knownReasons: [String: String] = [
        "Invalid email or password": "Email ou mot de passe incorrect.",
        "Email already used": "Un compte existe déjà avec cet email.",
        "Passwords do not match": "Les mots de passe ne correspondent pas.",
        "Authentication required": "Ta session a expiré. Reconnecte-toi.",
        "Unknown food": "Cet aliment n'existe plus.",
        "Each food can only appear once in a meal": "Chaque aliment ne peut apparaître qu'une fois dans un repas.",
        "This food has no portion weight: use grams": "Cet aliment n'a pas de poids de portion : saisis la quantité en grammes.",
        "Protein, carbs and fat cannot exceed 100 g per 100 g": "Protéines, glucides et lipides ne peuvent pas dépasser 100 g pour 100 g.",
        "Meal not found": "Ce repas n'existe plus.",
        "Unknown activity type": "Ce type d'activité n'existe plus.",
        "Activity not found": "Cette séance n'existe plus.",
        "from must be on or before to": "La date de début doit être avant la date de fin.",
        "The period cannot exceed 92 days": "La période ne peut pas dépasser 92 jours.",
        "from and to are required (YYYY-MM-DD)": "Choisis une date de début et une date de fin."
    ]
    
    private static func message(for status: Int) -> String {
        switch status {
        case 400: "Certaines informations sont invalides."
        case 401: "Ta session a expiré. Reconnecte-toi."
        case 404: "Élément introuvable."
        case 409: "Cette information est déjà utilisée."
        default: "Une erreur est survenue (code \(status))."
        }
    }
}
