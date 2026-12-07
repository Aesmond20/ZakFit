//
//  NewFoodViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class NewFoodViewModel {
    var name: String
    var kcalText = ""
    var proteinText = ""
    var carbsText = ""
    var fatText = ""
    var portionText = ""

    private(set) var nameError: String?
    private(set) var kcalError: String?
    private(set) var proteinError: String?
    private(set) var carbsError: String?
    private(set) var fatError: String?
    private(set) var portionError: String?
    private(set) var errorMessage: String?
    private(set) var isSaving = false

    private let service = FoodService()

    init(name: String) {
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func save() async -> Food? {
        guard let body = validatedRequest() else { return nil }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            return try await service.create(body)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    // MARK: - Validation 
    private func validatedRequest() -> CreateFoodRequest? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedName.isEmpty {
            nameError = "Entre le nom de l'aliment."
        } else if trimmedName.count > Validator.foodNameMaxLength {
            nameError = "\(Validator.foodNameMaxLength) caractères maximum."
        } else {
            nameError = nil
        }

        let kcal = value(kcalText, in: Validator.foodKcalRange)
        kcalError = kcal == nil ? "Entre 0 et 900 kcal." : nil
        let protein = value(proteinText, in: Validator.macroPer100gRange)
        proteinError = protein == nil ? "Entre 0 et 100 g." : nil
        let carbs = value(carbsText, in: Validator.macroPer100gRange)
        carbsError = carbs == nil ? "Entre 0 et 100 g." : nil
        let fat = value(fatText, in: Validator.macroPer100gRange)
        fatError = fat == nil ? "Entre 0 et 100 g." : nil

        var portion: Double?
        if portionText.trimmingCharacters(in: .whitespaces).isEmpty {
            portionError = nil
        } else if let weight = value(portionText, in: Validator.portionRange) {
            portion = weight
            portionError = nil
        } else {
            portionError = "Entre 0,1 et 2 000 g."
        }

        guard nameError == nil, portionError == nil, let kcal, let protein, let carbs, let fat else {
            return nil
        }
        guard protein + carbs + fat <= 100 else {
            errorMessage = "Protéines, glucides et lipides ne peuvent pas dépasser 100 g pour 100 g."
            return nil
        }
        errorMessage = nil

        return CreateFoodRequest(name: trimmedName, kcalPer100g: kcal, proteinPer100g: protein,
                                 carbsPer100g: carbs, fatPer100g: fat, portionWeightG: portion)
    }

    private func value(_ text: String, in range: ClosedRange<Double>) -> Double? {
        guard let number = Validator.decimal(from: text), range.contains(number) else { return nil }
        return number
    }
}
