//
//  ActivityLevel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary
    case light
    case moderate
    case veryActive = "very_active"

    var id: Self { self }

    var label: String {
        switch self {
        case .sedentary: "Sédentaire"
        case .light: "Légèrement actif"
        case .moderate: "Modérément actif"
        case .veryActive: "Très actif"
        }
    }

    var detail: String {
        switch self {
        case .sedentary: "Peu ou pas de sport"
        case .light: "1 à 3 séances / semaine"
        case .moderate: "3 à 5 séances / semaine"
        case .veryActive: "6 à 7 séances / semaine"
        }
    }

    var factorText: String {
        switch self {
        case .sedentary: "× 1,2"
        case .light: "× 1,375"
        case .moderate: "× 1,55"
        case .veryActive: "× 1,725"
        }
    }

    var factor: Double {
        switch self {
        case .sedentary: 1.2
        case .light: 1.375
        case .moderate: 1.55
        case .veryActive: 1.725
        }
    }
}
