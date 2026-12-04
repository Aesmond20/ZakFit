//
//  UpdateUserRequest.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct UpdateUserRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
    let password: String?
    let confirmPassword: String?
    let birthDate: Date?
    let sex: Sex?
    let heightCm: Int?
    let weightKg: Double?
    let healthGoal: HealthGoal?
    let dietaryPreferences: [String]
}
