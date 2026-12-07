//
//  SaveGoalRequest.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// PUT /goals/me
struct SaveGoalRequest: Encodable {
    var calorieMode: CalorieMode
    var activityLevel: ActivityLevel?
    var dailyCalories: Int?
    var proteinG: Int
    var carbsG: Int
    var fatG: Int
    var weeklySessions: Int
    var weeklyCaloriesBurned: Int
    var weeklyActiveMinutes: Int
    var activityCategoryIDs: [UUID]

    init(goal: Goal?) {
        calorieMode = goal?.calorieMode ?? .automatic
        activityLevel = goal?.activityLevel
        dailyCalories = goal?.dailyCalories
        proteinG = goal?.proteinG ?? 0
        carbsG = goal?.carbsG ?? 0
        fatG = goal?.fatG ?? 0
        weeklySessions = goal?.weeklySessions ?? 3
        weeklyCaloriesBurned = goal?.weeklyCaloriesBurned ?? 1500
        weeklyActiveMinutes = goal?.weeklyActiveMinutes ?? 150
        activityCategoryIDs = goal?.activityCategories.map(\.id) ?? []
    }
}
