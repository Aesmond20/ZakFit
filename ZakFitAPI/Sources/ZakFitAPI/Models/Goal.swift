//
//  Goal.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Objectifs de l'utilisateur
final class Goal: Model, @unchecked Sendable {
    static let schema = "goals"
    
    @ID(key: .id)
    var id: UUID?

    @Enum(key: "calorie_mode")
    var calorieMode: CalorieMode

    @OptionalEnum(key: "activity_level")
    var activityLevel: ActivityLevel?
    
    @Field(key: "daily_calories")
    var dailyCalories: Int
    
    @Field(key: "protein_g")
    var proteinG: Int
    
    @Field(key: "carbs_g")
    var carbsG: Int
    
    @Field(key: "fat_g")
    var fatG: Int

    @Field(key: "weekly_sessions")
    var weeklySessions: Int
    
    @Field(key: "weekly_calories_burned")
    var weeklyCaloriesBurned: Int
    
    @Field(key: "weekly_active_minutes")
    var weeklyActiveMinutes: Int
    
    @Siblings(through: GoalActivityCategory.self, from: \.$goal, to: \.$activityCategory)
    var activityCategories: [ActivityCategory]
    
    @Parent(key: "user_id")
    var user: User
    
    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?
    
    @Timestamp(key: "updated_at", on: .update)
    var updatedAt: Date?
    
    init() { }
}

// MARK: - Conversion
extension Goal {
    func toDTO(bmr: Double?) throws -> GoalDTO {
        let categories = try ($activityCategories.value ?? [])
            .map { try $0.toDTO() }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        var roundedBMR: Int?
        if let bmr {
            roundedBMR = Int(bmr.rounded())
        }
        
        return GoalDTO(
            id: try requireID(),
            calorieMode: calorieMode,
            activityLevel: activityLevel,
            dailyCalories: dailyCalories,
            bmr: roundedBMR,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            weeklySessions: weeklySessions,
            weeklyCaloriesBurned: weeklyCaloriesBurned,
            weeklyActiveMinutes: weeklyActiveMinutes,
            activityCategories: categories
        )
    }
}
