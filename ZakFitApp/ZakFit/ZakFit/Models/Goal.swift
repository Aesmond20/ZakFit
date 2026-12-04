//
//  Goal.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct Goal: Decodable {
    let id: UUID
    let calorieMode: CalorieMode
    let activityLevel: ActivityLevel?
    let dailyCalories: Int
    let bmr: Int?
    let proteinG: Int
    let carbsG: Int
    let fatG: Int
    let weeklySessions: Int
    let weeklyCaloriesBurned: Int
    let weeklyActiveMinutes: Int
    let activityCategories: [ActivityCategory]
}
