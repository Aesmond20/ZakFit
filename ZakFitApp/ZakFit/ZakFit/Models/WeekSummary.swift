//
//  WeekSummary.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Bilan des 7 derniers jours (GET /summary/week)
struct WeekSummary: Decodable {
    let from: String
    let to: String
    let days: [DayTotals]
    let activity: ActivityTotals
    let target: WeeklyTarget?
}
