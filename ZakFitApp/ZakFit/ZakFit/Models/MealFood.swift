//
//  MealFood.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

/// Ligne d'un repas renvoyée par l'API
struct MealFood: Decodable, Identifiable {
    let id: UUID
    let foodID: UUID
    let name: String
    let quantity: Double
    let quantityUnit: QuantityUnit
    let grams: Double
    let nutrition: Nutrition
}
