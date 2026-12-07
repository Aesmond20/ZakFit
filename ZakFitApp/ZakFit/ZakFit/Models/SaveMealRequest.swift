//
//  SaveMealRequest.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// POST /meals et PUT /meals/:mealID
struct SaveMealRequest: Encodable {
    struct Item: Encodable {
        let foodID: UUID
        let quantity: Double
        let quantityUnit: QuantityUnit
    }

    let type: MealType
    let eatenAt: Date
    let foods: [Item]
}
