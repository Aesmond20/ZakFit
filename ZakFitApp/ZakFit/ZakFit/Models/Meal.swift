//
//  Meal.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Repas renvoyé par l'API
struct Meal: Decodable, Identifiable {
    let id: UUID
    let type: MealType
    let eatenAt: Date
    let foods: [MealFood]
    let totals: Nutrition
}
