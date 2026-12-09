//
//  ProfileFormViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class ProfileFormViewModel {
    enum Mode {
        case edit
        case completion
    }

    var firstName: String
    var lastName: String
    var email: String
    var heightText: String
    var weightText: String
    var birthDate: Date
    var sex: Sex?
    var healthGoal: HealthGoal?
    var preferences: Set<DietaryPreference>
    var password = ""
    var confirmPassword = ""

    private(set) var firstNameError: String?
    private(set) var lastNameError: String?
    private(set) var emailError: String?
    private(set) var heightError: String?
    private(set) var weightError: String?
    private(set) var sexError: String?
    private(set) var passwordError: String?
    private(set) var confirmPasswordError: String?
    private(set) var errorMessage: String?
    private(set) var isSaving = false

    private let user: User
    private let mode: Mode
    private let service = UserService()

    init(user: User, mode: Mode) {
        self.user = user
        self.mode = mode
        firstName = user.firstName
        lastName = user.lastName
        email = user.email
        if let heightCm = user.heightCm {
            heightText = String(heightCm)
        } else {
            heightText = ""
        }
        if let weightKg = user.weightKg {
            weightText = Formatters.decimal(weightKg)
        } else {
            weightText = ""
        }
        birthDate = user.birthDate ?? Calendar.current.date(byAdding: .year, value: -25, to: .now) ?? .now
        sex = user.sex
        healthGoal = user.healthGoal
        preferences = Set(user.dietaryPreferences.compactMap { DietaryPreference(rawValue: $0) })
    }

    func toggle(_ preference: DietaryPreference) {
        if preferences.contains(preference) {
            preferences.remove(preference)
        } else {
            preferences.insert(preference)
        }
    }

    func save() async -> User? {
        guard validate() else { return nil }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let body = UpdateUserRequest(
            firstName: firstName.trimmingCharacters(in: .whitespaces),
            lastName: lastName.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            password: password.isEmpty ? nil : password,
            confirmPassword: password.isEmpty ? nil : confirmPassword,
            birthDate: mode == .completion ? apiBirthDate(birthDate) : user.birthDate,
            sex: sex,
            heightCm: Int(heightText),
            weightKg: parsedWeight,
            healthGoal: healthGoal,
            dietaryPreferences: preferences.map(\.rawValue).sorted()
        )

        do {
            return try await service.updateMe(body)
        } catch let error as APIError where error.status == 409 {
            emailError = "Cet email est déjà utilisé."
            return nil
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    // MARK: - Validation
    private var parsedWeight: Double? {
        Double(weightText.replacingOccurrences(of: ",", with: "."))
    }

    private func validate() -> Bool {
        let isCompletion = mode == .completion

        firstNameError = firstName.trimmingCharacters(in: .whitespaces).isEmpty ? "Entre ton prénom." : nil
        lastNameError = lastName.trimmingCharacters(in: .whitespaces).isEmpty ? "Entre ton nom." : nil
        emailError = Validator.isValidEmail(email) ? nil : "Entre une adresse email valide."
        sexError = isCompletion && sex == nil ? "Choisis une réponse." : nil

        if heightText.isEmpty {
            heightError = isCompletion ? "Entre ta taille." : nil
        } else if let height = Int(heightText), Validator.heightRange.contains(height) {
            heightError = nil
        } else {
            heightError = "Entre une taille entre \(Validator.heightRange.lowerBound) et \(Validator.heightRange.upperBound) cm."
        }

        if weightText.isEmpty {
            weightError = isCompletion ? "Entre ton poids." : nil
        } else if let weight = parsedWeight, Validator.weightRange.contains(weight) {
            weightError = nil
        } else {
            weightError = "Entre un poids entre 30 et 300 kg."
        }

        if password.isEmpty {
            passwordError = nil
            confirmPasswordError = nil
        } else {
            passwordError = Validator.passwordLength.contains(password.count)
                ? nil : "\(Validator.passwordLength.lowerBound) caractères minimum."
            confirmPasswordError = confirmPassword == password ? nil : "Les deux mots de passe ne correspondent pas."
        }

        return [firstNameError, lastNameError, emailError, sexError, heightError, weightError,
                passwordError, confirmPasswordError].allSatisfy { $0 == nil }
    }

    private func apiBirthDate(_ date: Date) -> Date? {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC") ?? .current
        return utc.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day, hour: 12))
    }
}
