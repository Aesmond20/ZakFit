//
//  Nutrition.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Calories (kcal) et macronutriments (g)
struct Nutrition: Decodable, Equatable {
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
}
