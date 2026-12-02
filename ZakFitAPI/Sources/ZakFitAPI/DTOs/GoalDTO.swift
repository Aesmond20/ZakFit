//
//  GoalDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 01/12/2026.
//

import Vapor

/// Objectifs renvoyés par l'API
struct GoalDTO: Content {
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
    let activityCategories: [ActivityCategoryDTO]
}
