//
//  MealItem.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct MealItem: Identifiable, Hashable {
    let foodID: UUID
    let name: String
    let per100g: Nutrition
    let portionWeightG: Double?
    var quantity: Double
    var unit: QuantityUnit

    var id: UUID { foodID }

    init(food: Food) {
        foodID = food.id
        name = food.name
        per100g = food.per100g
        portionWeightG = food.portionWeightG
        quantity = 100
        unit = .gram
    }

    init(line: MealFood) {
        foodID = line.foodID
        name = line.name
        per100g = line.grams > 0 ? line.nutrition.scaled(by: 100 / line.grams) : .zero
        portionWeightG = line.quantityUnit == .unit && line.quantity > 0 ? line.grams / line.quantity : nil
        quantity = line.quantity
        unit = line.quantityUnit
    }

    var grams: Double {
        unit == .unit ? quantity * (portionWeightG ?? 0) : quantity
    }

    var nutrition: Nutrition {
        per100g.scaled(by: grams / 100)
    }

    var quantityText: String {
        guard unit == .unit else { return Formatters.grams(grams) }
        let portions = quantity > 1 ? "portions" : "portion"
        return "\(Formatters.decimal(quantity)) \(portions) · \(Formatters.grams(grams))"
    }
}
