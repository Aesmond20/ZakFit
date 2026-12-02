//
//  SaveGoalDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Vapor

/// PUT /goals/me
struct SaveGoalDTO: Content, Validatable {
    let calorieMode: CalorieMode
    let activityLevel: ActivityLevel?
    let dailyCalories: Int?
    let proteinG: Int
    let carbsG: Int
    let fatG: Int
    let weeklySessions: Int
    let weeklyCaloriesBurned: Int
    let weeklyActiveMinutes: Int
    let activityCategoryIDs: [UUID]
    
    static func validations(_ validations: inout Validations) {
        validations.add("dailyCalories", as: Int?.self, is: .nil || .range(1000...6000), required: false)
        validations.add("proteinG", as: Int.self, is: .range(0...1000))
        validations.add("carbsG", as: Int.self, is: .range(0...1000))
        validations.add("fatG", as: Int.self, is: .range(0...1000))
        validations.add("weeklySessions", as: Int.self, is: .range(0...14))
        validations.add("weeklyCaloriesBurned", as: Int.self, is: .range(0...20000))
        validations.add("weeklyActiveMinutes", as: Int.self, is: .range(0...5000))
    }
}
