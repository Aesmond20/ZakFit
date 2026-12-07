//
//  Activity.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Séance renvoyée par l'API
struct Activity: Decodable, Identifiable {
    let id: UUID
    let type: ActivityType
    let durationMin: Int
    let caloriesBurned: Int?
    let performedAt: Date
}
