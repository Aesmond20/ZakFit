//
//  WeeklyTarget.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct WeeklyTarget: Decodable {
    let dailyCalories: Int
    let sessions: Int
    let caloriesBurned: Int
    let activeMinutes: Int
}
