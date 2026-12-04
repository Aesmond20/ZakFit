//
//  DietaryPreference.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

enum DietaryPreference: String, CaseIterable, Identifiable {
    case vegetarian
    case vegan
    case glutenFree = "gluten_free"
    case lactoseFree = "lactose_free"

    var id: Self { self }

    var label: String {
        switch self {
        case .vegetarian: "Végétarien"
        case .vegan: "Vegan"
        case .glutenFree: "Sans gluten"
        case .lactoseFree: "Sans lactose"
        }
    }
}
