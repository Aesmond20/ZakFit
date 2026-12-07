//
//  Food.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Aliment (GET /foods) : de base, ou personnalisé
struct Food: Decodable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let kcalPer100g: Double
    let proteinPer100g: Double
    let carbsPer100g: Double
    let fatPer100g: Double
    let portionWeightG: Double?
    let isCustom: Bool

    var per100g: Nutrition {
        Nutrition(kcal: kcalPer100g, protein: proteinPer100g, carbs: carbsPer100g, fat: fatPer100g)
    }
}
