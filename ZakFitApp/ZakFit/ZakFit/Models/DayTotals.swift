//
//  DayTotals.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Totaux d'un jour
struct DayTotals: Decodable {
    let date: String
    let mealCount: Int
    let kcalConsumed: Int
    let activity: ActivityTotals
}
