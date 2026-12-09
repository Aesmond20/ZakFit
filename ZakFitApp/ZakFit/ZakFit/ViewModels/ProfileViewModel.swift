//
//  ProfileViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class ProfileViewModel {
    struct Stat: Identifiable {
        let id: String      // libellé (« taille »…)
        let value: String
    }

    private(set) var goal: Goal?
    private let goalService = GoalService()

    func load() async {
        goal = try? await goalService.current()
    }

    func initials(of user: User) -> String {
        "\(user.firstName.prefix(1))\(user.lastName.prefix(1))".uppercased()
    }

    func stats(for user: User) -> [Stat] {
        [
            Stat(id: "taille", value: heightText(of: user)),
            Stat(id: "poids", value: weightText(of: user)),
            Stat(id: "âge", value: ageText(of: user)),
            Stat(id: "sexe", value: user.sex?.label ?? "—")
        ]
    }

    private func heightText(of user: User) -> String {
        guard let heightCm = user.heightCm else {
            return "—"
        }
        return "\(heightCm) cm"
    }

    private func weightText(of user: User) -> String {
        guard let weightKg = user.weightKg else {
            return "—"
        }
        return "\(Formatters.decimal(weightKg)) kg"
    }

    private func ageText(of user: User) -> String {
        guard let years = age(of: user) else {
            return "—"
        }
        return "\(years) ans"
    }

    func preferencesText(for user: User) -> String {
        let labels = user.dietaryPreferences.compactMap { DietaryPreference(rawValue: $0)?.label }
        return labels.isEmpty ? "Aucune" : labels.joined(separator: ", ")
    }

    var goalSummary: String {
        guard let goal else { return "À définir" }
        return "\(Formatters.number(goal.dailyCalories)) kcal · \(goal.weeklySessions) séances / semaine"
    }

    private func age(of user: User) -> Int? {
        guard let birthDate = user.birthDate else { return nil }
        return Calendar.current.dateComponents([.year], from: birthDate, to: .now).year
    }
}
