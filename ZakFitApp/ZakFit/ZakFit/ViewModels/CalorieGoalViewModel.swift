//
//  CalorieGoalViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class CalorieGoalViewModel {
    var mode: CalorieMode?
    var activityLevel: ActivityLevel
    var manualCaloriesText: String
    var proteinText: String
    var carbsText: String
    var fatText: String

    private(set) var caloriesError: String?
    private(set) var proteinError: String?
    private(set) var carbsError: String?
    private(set) var fatError: String?
    private(set) var errorMessage: String?
    private(set) var isSaving = false

    let bmr: Double?
    private let goal: Goal?
    private let service = GoalService()

    private static let defaultSplit = (protein: 0.2, carbs: 0.5, fat: 0.3)
    private static let defaultCalories = 2000

    init(goal: Goal?, user: User) {
        let bmr = CalorieCalculator.bmr(for: user)
        let level = goal?.activityLevel ?? .moderate
        self.goal = goal
        self.bmr = bmr
        mode = goal?.calorieMode ?? (bmr == nil ? .manual : .automatic)
        activityLevel = level
        manualCaloriesText = goal.map { String($0.dailyCalories) } ?? ""

        if let goal {
            proteinText = String(goal.proteinG)
            carbsText = String(goal.carbsG)
            fatText = String(goal.fatG)
        } else {
            let kcal = Double(bmr.map { CalorieCalculator.dailyCalories(bmr: $0, activityLevel: level) }
                ?? Self.defaultCalories)
            proteinText = String(Int((kcal * Self.defaultSplit.protein / Double(CalorieCalculator.proteinKcalPerGram)).rounded()))
            carbsText = String(Int((kcal * Self.defaultSplit.carbs / Double(CalorieCalculator.carbsKcalPerGram)).rounded()))
            fatText = String(Int((kcal * Self.defaultSplit.fat / Double(CalorieCalculator.fatKcalPerGram)).rounded()))
        }
    }

    // MARK: - Affichage en temps réel
    var automaticCalories: Int? {
        bmr.map { CalorieCalculator.dailyCalories(bmr: $0, activityLevel: activityLevel) }
    }

    var automaticExplanation: String {
        guard let bmr else {
            return "Complète ton profil (date de naissance, sexe, taille et poids) pour utiliser le calcul automatique."
        }
        let exact = Int((bmr * activityLevel.factor).rounded())
        return "Métabolisme de base \(Formatters.number(Int(bmr.rounded()))) kcal \(activityLevel.factorText) = \(Formatters.number(exact)) kcal, arrondi à la dizaine."
    }

    var macrosSummary: String {
        let total = CalorieCalculator.macroKcal(
            proteinG: Validator.integer(from: proteinText) ?? 0,
            carbsG: Validator.integer(from: carbsText) ?? 0,
            fatG: Validator.integer(from: fatText) ?? 0
        )
        let formula = mode == .automatic
            ? " Formule de Mifflin-St Jeor, calculée avec ton sexe, ton âge, ta taille et ton poids."
            : ""
        return "Total : \(Formatters.number(total)) kcal.\(formula)"
    }

    // MARK: - Enregistrement
    func save() async -> Bool {
        guard validate() else { return false }
        isSaving = true
        defer { isSaving = false }

        var body = SaveGoalRequest(goal: goal)
        body.calorieMode = mode ?? .automatic
        body.activityLevel = activityLevel
        body.dailyCalories = mode == .manual ? Validator.integer(from: manualCaloriesText) : nil
        body.proteinG = Validator.integer(from: proteinText) ?? 0
        body.carbsG = Validator.integer(from: carbsText) ?? 0
        body.fatG = Validator.integer(from: fatText) ?? 0

        do {
            _ = try await service.save(body)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func validate() -> Bool {
        errorMessage = nil
        caloriesError = nil
        let range = Validator.dailyCaloriesRange

        if mode == .manual {
            if let kcal = Validator.integer(from: manualCaloriesText), range.contains(kcal) {
                caloriesError = nil
            } else {
                caloriesError = "Entre un objectif entre \(Formatters.number(range.lowerBound)) et \(Formatters.number(range.upperBound)) kcal."
            }
        } else if let kcal = automaticCalories {
            if !range.contains(kcal) {
                errorMessage = "Le calcul donne \(Formatters.number(kcal)) kcal, hors de \(Formatters.number(range.lowerBound)) à \(Formatters.number(range.upperBound)) : choisis ton objectif toi-même."
            }
        } else {
            errorMessage = "Complète ton profil pour le calcul automatique, ou choisis ton objectif toi-même."
        }

        proteinError = macroError(proteinText)
        carbsError = macroError(carbsText)
        fatError = macroError(fatText)

        return [caloriesError, proteinError, carbsError, fatError, errorMessage].allSatisfy { $0 == nil }
    }

    private func macroError(_ text: String) -> String? {
        if let grams = Validator.integer(from: text), Validator.macroRange.contains(grams) {
            return nil
        }
        return "Entre 0 et \(Formatters.number(Validator.macroRange.upperBound)) g."
    }
}
