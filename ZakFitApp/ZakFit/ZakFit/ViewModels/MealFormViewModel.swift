//
//  MealFormViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

@Observable
final class MealFormViewModel {
    var type: MealType?
    var eatenAt: Date
    private(set) var items: [MealItem]
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    private let mealID: UUID?
    private let service = MealService()

    /// Nouveau repas
    init(type: MealType, eatenAt: Date) {
        self.type = type
        self.eatenAt = eatenAt
        items = []
        mealID = nil
    }

    /// Modification d'un repas existant
    init(meal: Meal) {
        type = meal.type
        eatenAt = meal.eatenAt
        items = meal.foods.map { MealItem(line: $0) }
        mealID = meal.id
    }

    var title: String { mealID == nil ? "Nouveau repas" : "Modifier le repas" }
    var saveTitle: String { mealID == nil ? "Enregistrer le repas" : "Enregistrer les modifications" }
    var totalKcal: Int { Int(items.reduce(Nutrition.zero) { $0 + $1.nutrition }.kcal.rounded()) }

    func item(for food: Food) -> MealItem {
        items.first { $0.foodID == food.id } ?? MealItem(food: food)
    }

    func contains(_ item: MealItem) -> Bool {
        items.contains { $0.foodID == item.foodID }
    }

    func upsert(_ item: MealItem) {
        if let index = items.firstIndex(where: { $0.foodID == item.foodID }) {
            items[index] = item
        } else {
            items.append(item)
        }
    }

    func remove(_ item: MealItem) {
        items.removeAll { $0.foodID == item.foodID }
    }

    func save() async -> Meal? {
        guard !items.isEmpty else {
            errorMessage = "Ajoute au moins un aliment."
            return nil
        }
        guard items.count <= Validator.mealFoodsMax else {
            errorMessage = "\(Validator.mealFoodsMax) aliments maximum par repas."
            return nil
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let body = SaveMealRequest(
            type: type ?? .lunch,
            eatenAt: eatenAt,
            foods: items.map { SaveMealRequest.Item(foodID: $0.foodID, quantity: $0.quantity, quantityUnit: $0.unit) }
        )

        do {
            if let mealID {
                return try await service.update(id: mealID, body)
            }
            return try await service.create(body)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
