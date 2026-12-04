//
//  ActivityTotals.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Totaux d'activité sur une période
struct ActivityTotals: Decodable, Equatable {
    let sessions: Int
    let activeMinutes: Int
    let caloriesBurned: Int
}
