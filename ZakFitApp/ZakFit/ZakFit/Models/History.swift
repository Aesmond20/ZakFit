//
//  History.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

/// Totaux d'une période, jour par jour (GET /summary/history)
struct History: Decodable {
    let from: String
    let to: String
    let days: [DayTotals]
    let mealCount: Int
    let kcalConsumed: Int
    let activity: ActivityTotals
}
