//
//  MealDetailViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class MealDetailViewModel {
    private(set) var meal: Meal
    private(set) var isDeleting = false
    private(set) var errorMessage: String?

    private let service = MealService()

    init(meal: Meal) {
        self.meal = meal
    }

    func update(_ meal: Meal) {
        self.meal = meal
    }

    func delete() async -> Bool {
        isDeleting = true
        errorMessage = nil
        defer { isDeleting = false }

        do {
            try await service.delete(id: meal.id)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    var dateText: String {
        "\(Formatters.longDay(meal.eatenAt)) · \(Formatters.time(meal.eatenAt))"
    }

    func quantityText(of line: MealFood) -> String {
        MealItem(line: line).quantityText
    }

    var deleteMessage: String {
        let subject = meal.type.withArticle
        let foods = meal.foods.count > 1 ? "ses \(meal.foods.count) aliments" : "son aliment"
        return "\(subject.prefix(1).uppercased() + subject.dropFirst()) et \(foods) seront supprimés. Tu ne pourras pas revenir en arrière."
    }
}
