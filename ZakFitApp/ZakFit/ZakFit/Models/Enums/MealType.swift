//
//  MealType.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast
    case lunch
    case dinner
    case snack

    var id: Self { self }

    var label: String {
        switch self {
        case .breakfast: "Petit-déjeuner"
        case .lunch: "Déjeuner"
        case .dinner: "Dîner"
        case .snack: "Collation"
        }
    }

    var shortLabel: String {
        switch self {
        case .breakfast: "Matin"
        case .lunch: "Midi"
        case .dinner: "Soir"
        case .snack: "Collation"
        }
    }

    var withArticle: String {
        switch self {
        case .breakfast: "le petit-déjeuner"
        case .lunch: "le déjeuner"
        case .dinner: "le dîner"
        case .snack: "la collation"
        }
    }

    /// Repas proposé selon l'heure
    static func suggested(at date: Date) -> MealType {
        switch Calendar.current.component(.hour, from: date) {
        case ..<11: .breakfast
        case ..<15: .lunch
        case ..<18: .snack
        default: .dinner
        }
    }
}
