//
//  LoginViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class LoginViewModel {
    var email = ""
    var password = ""

    private(set) var emailError: String?
    private(set) var passwordError: String?
    private(set) var errorMessage: String?
    private(set) var isLoading = false

    private let auth = AuthService()

    func login() async -> User? {
        guard validate() else { return nil }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            return try await auth.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func validate() -> Bool {
        emailError = Validator.isValidEmail(email) ? nil : "Entre une adresse email valide."
        passwordError = password.isEmpty ? "Entre ton mot de passe." : nil
        return emailError == nil && passwordError == nil
    }
}
