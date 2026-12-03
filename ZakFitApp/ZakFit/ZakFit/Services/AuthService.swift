//
//  AuthService.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import Foundation

/// Inscription, connexion, chargement du compte et déconnexion.
struct AuthService {
    private let client = APIClient.shared

    var hasToken: Bool {
        KeychainStore.readToken() != nil
    }

    /// POST /auth/login : enregistre le token et renvoie l'utilisateur.
    func login(email: String, password: String) async throws -> User {
        let body = LoginRequest(email: Self.normalized(email), password: password)
        let response: AuthResponse = try await client.post("auth/login", body: body)
        try KeychainStore.saveToken(response.token)
        return response.user
    }

    /// POST /auth/register : crée le compte, enregistre le token et renvoie l'utilisateur.
    func register(
        firstName: String,
        lastName: String,
        email: String,
        password: String,
        confirmPassword: String
    ) async throws -> User {
        let body = RegisterRequest(
            firstName: firstName.trimmingCharacters(in: .whitespaces),
            lastName: lastName.trimmingCharacters(in: .whitespaces),
            email: Self.normalized(email),
            password: password,
            confirmPassword: confirmPassword
        )
        let response: AuthResponse = try await client.post("auth/register", body: body)
        try KeychainStore.saveToken(response.token)
        return response.user
    }

    /// GET /users/me : l'utilisateur du token enregistré.
    func currentUser() async throws -> User {
        try await client.get("users/me")
    }

    func logout() {
        KeychainStore.deleteToken()
    }

    /// Email sans espaces et en minuscules
    private static func normalized(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
