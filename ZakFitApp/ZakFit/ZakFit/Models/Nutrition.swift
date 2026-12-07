//
//  Nutrition.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Calories (kcal) et macronutriments (g)
struct Nutrition: Decodable, Hashable {
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double

    static let zero = Nutrition(kcal: 0, protein: 0, carbs: 0, fat: 0)

    static func + (lhs: Nutrition, rhs: Nutrition) -> Nutrition {
        Nutrition(kcal: lhs.kcal + rhs.kcal, protein: lhs.protein + rhs.protein,
                  carbs: lhs.carbs + rhs.carbs, fat: lhs.fat + rhs.fat)
    }

    func scaled(by factor: Double) -> Nutrition {
        Nutrition(kcal: kcal * factor, protein: protein * factor, carbs: carbs * factor, fat: fat * factor)
    }
}
