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
    /// Dernier objectif calorique valide : sert de référence quand il change
    private var lastCalories: Int?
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

        if let goal {
            manualCaloriesText = String(goal.dailyCalories)
            proteinText = String(goal.proteinG)
            carbsText = String(goal.carbsG)
            fatText = String(goal.fatG)
        } else {
            manualCaloriesText = ""
            var kcal = Double(Self.defaultCalories)
            if let bmr {
                kcal = Double(CalorieCalculator.dailyCalories(bmr: bmr, activityLevel: level))
            }
            proteinText = String(Int((kcal * Self.defaultSplit.protein / Double(CalorieCalculator.proteinKcalPerGram)).rounded()))
            carbsText = String(Int((kcal * Self.defaultSplit.carbs / Double(CalorieCalculator.carbsKcalPerGram)).rounded()))
            fatText = String(Int((kcal * Self.defaultSplit.fat / Double(CalorieCalculator.fatKcalPerGram)).rounded()))
        }
        if let calories = targetCalories, Validator.dailyCaloriesRange.contains(calories) {
            lastCalories = calories
        }
    }

    // MARK: - Macros qui suivent l'objectif calorique
    /// Objectif calorique affiché : calculé (automatique) ou saisi (manuel)
    var targetCalories: Int? {
        if mode == .manual {
            return Validator.integer(from: manualCaloriesText)
        }
        return automaticCalories
    }

    /// L'objectif calorique a changé : les macros gardent leur répartition (ex. 20 / 50 / 30 %).
    func caloriesChanged() {
        guard let newCalories = targetCalories, Validator.dailyCaloriesRange.contains(newCalories) else {
            return
        }
        if let oldCalories = lastCalories, oldCalories > 0 {
            let ratio = Double(newCalories) / Double(oldCalories)
            proteinText = scaledGrams(proteinText, by: ratio)
            carbsText = scaledGrams(carbsText, by: ratio)
            fatText = scaledGrams(fatText, by: ratio)
        }
        lastCalories = newCalories
    }

    private func scaledGrams(_ text: String, by ratio: Double) -> String {
        guard let grams = Validator.integer(from: text) else {
            return text
        }
        return String(Int((Double(grams) * ratio).rounded()))
    }

    // MARK: - Affichage en temps réel
    var automaticCalories: Int? {
        guard let bmr else {
            return nil
        }
        return CalorieCalculator.dailyCalories(bmr: bmr, activityLevel: activityLevel)
    }

    var automaticCaloriesText: String {
        guard let automaticCalories else {
            return "—"
        }
        return Formatters.number(automaticCalories)
    }

    var automaticExplanation: String {
        guard let bmr else {
            return "Complète ton profil (date de naissance, sexe, taille et poids) pour utiliser le calcul automatique."
        }
        let exact = Int((bmr * activityLevel.factor).rounded())
        return "Métabolisme de base \(Formatters.number(Int(bmr.rounded()))) kcal \(activityLevel.factorText) = \(Formatters.number(exact)) kcal, arrondi à la dizaine. Formule de Mifflin-St Jeor, calculée avec ton sexe, ton âge, ta taille et ton poids."
    }

    var macrosSummary: String {
        let protein = (Validator.integer(from: proteinText) ?? 0) * CalorieCalculator.proteinKcalPerGram
        let carbs = (Validator.integer(from: carbsText) ?? 0) * CalorieCalculator.carbsKcalPerGram
        let fat = (Validator.integer(from: fatText) ?? 0) * CalorieCalculator.fatKcalPerGram
        let total = protein + carbs + fat
        var text = "Total : \(Formatters.number(total)) kcal"
        if total > 0 {
            let percents = [protein, carbs, fat].map { "\(Int((Double($0) * 100 / Double(total)).rounded())) %" }
            text += " (\(percents.joined(separator: " / ")))"
        }
        return text + ". Les macros suivent ton objectif calorique en gardant cette répartition ; tu peux les ajuster."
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
