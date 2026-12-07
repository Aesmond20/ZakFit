//
//  CreateFoodRequest.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// POST /foods
struct CreateFoodRequest: Encodable {
    let name: String
    let kcalPer100g: Double
    let proteinPer100g: Double
    let carbsPer100g: Double
    let fatPer100g: Double
    let portionWeightG: Double?
}
