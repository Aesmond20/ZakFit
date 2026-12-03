//
//  User.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import Foundation

/// Utilisateur renvoyé par l'API
struct User: Codable, Identifiable, Hashable {
    let id: UUID
    let firstName: String
    let lastName: String
    let email: String
    let birthDate: Date?
    let sex: Sex?
    let heightCm: Int?
    let weightKg: Double?
    let healthGoal: HealthGoal?
    let dietaryPreferences: [String]

    var isProfileComplete: Bool {
        birthDate != nil && sex != nil && heightCm != nil && weightKg != nil
    }
}
