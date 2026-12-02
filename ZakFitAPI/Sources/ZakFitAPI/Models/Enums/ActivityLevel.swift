//
//  ActivityLevel.swift
//  ZakFitAPI
//
//  Created by Aesmond on 01/12/2026.
//

enum ActivityLevel: String, Codable, CaseIterable {
    case sedentary
    case light
    case moderate
    case veryActive = "very_active"
    
    var factor: Double {
        switch self {
        case .sedentary:
            1.2
        case .light:
            1.375
        case .moderate:
            1.55
        case .veryActive:
            1.725
        }
    }
}
