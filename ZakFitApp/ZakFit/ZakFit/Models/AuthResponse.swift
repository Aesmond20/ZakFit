//
//  AuthResponse.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

/// Réponse de l'inscription et de la connexion
struct AuthResponse: Decodable {
    let token: String
    let user: User
}
