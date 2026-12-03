//
//  HealthGoal.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

/// Objectif de santé choisi dans le profil
enum HealthGoal: String, Codable, CaseIterable, Identifiable {
    case loseWeight = "lose_weight"
    case maintain
    case gainMuscle = "gain_muscle"

    var id: Self { self }

    var label: String {
        switch self {
        case .loseWeight: "Perdre du poids"
        case .maintain: "Maintenir mon poids"
        case .gainMuscle: "Prendre du muscle"
        }
    }
}
