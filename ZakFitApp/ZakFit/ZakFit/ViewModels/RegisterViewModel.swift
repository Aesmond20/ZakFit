//
//  RegisterViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class RegisterViewModel {
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    var confirmPassword = ""

    private(set) var firstNameError: String?
    private(set) var lastNameError: String?
    private(set) var emailError: String?
    private(set) var passwordError: String?
    private(set) var confirmPasswordError: String?
    private(set) var errorMessage: String?
    private(set) var isLoading = false

    private let auth = AuthService()

    func register() async -> User? {
        guard validate() else { return nil }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            return try await auth.register(
                firstName: firstName,
                lastName: lastName,
                email: email,
                password: password,
                confirmPassword: confirmPassword
            )
        } catch let error as APIError where error.status == 409 {
            emailError = "Cet email est déjà utilisé. Connecte-toi plutôt."
            return nil
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func validate() -> Bool {
        firstNameError = nameError(firstName, label: "ton prénom")
        lastNameError = nameError(lastName, label: "ton nom")
        emailError = Validator.isValidEmail(email) ? nil : "Entre une adresse email valide."
        passwordError = passwordMessage()
        confirmPasswordError = confirmPassword == password ? nil : "Les deux mots de passe ne correspondent pas."

        return [firstNameError, lastNameError, emailError, passwordError, confirmPasswordError]
            .allSatisfy { $0 == nil }
    }

    private func nameError(_ value: String, label: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return "Entre \(label)." }
        if trimmed.count > Validator.nameMaxLength { return "\(Validator.nameMaxLength) caractères maximum." }
        return nil
    }

    private func passwordMessage() -> String? {
        let range = Validator.passwordLength
        if password.count < range.lowerBound {
            return "\(range.lowerBound) caractères minimum (il en manque \(range.lowerBound - password.count))."
        }
        if password.count > range.upperBound {
            return "\(range.upperBound) caractères maximum."
        }
        return nil
    }
}
