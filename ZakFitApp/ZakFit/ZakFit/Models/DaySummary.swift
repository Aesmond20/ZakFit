//
//  DaySummary.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Bilan d'une journée (GET /summary/day)
struct DaySummary: Decodable {
    let date: String
    let mealCount: Int
    let consumed: Nutrition
    let target: Nutrition?
    let remainingKcal: Int?
    let activity: ActivityTotals
    let weekActivity: ActivityTotals
    let messages: [DashboardMessage]
}
