//
//  DayMeals.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

/// Repas d'un jour (GET /meals?date=)
struct DayMeals: Decodable {
    let date: String
    let meals: [Meal]
    let totals: Nutrition
}
