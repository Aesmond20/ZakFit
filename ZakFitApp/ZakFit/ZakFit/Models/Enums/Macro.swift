//
//  Macro.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum Macro: CaseIterable, Identifiable {
    case protein
    case carbs
    case fat

    var id: Self { self }

    var label: String {
        switch self {
        case .protein: "Protéines"
        case .carbs: "Glucides"
        case .fat: "Lipides"
        }
    }

    var color: Color {
        switch self {
        case .protein: Color(.protein)
        case .carbs: Color(.carbs)
        case .fat: Color(.fat)
        }
    }

    func value(in nutrition: Nutrition) -> Double {
        switch self {
        case .protein: nutrition.protein
        case .carbs: nutrition.carbs
        case .fat: nutrition.fat
        }
    }
}
