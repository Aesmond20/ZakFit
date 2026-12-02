//
//  GoalActivityCategory.swift
//  ZakFitAPI
//
//  Created by Aesmond on 01/12/2026.
//

import Fluent
import Vapor

final class GoalActivityCategory: Model, @unchecked Sendable {
    static let schema = "goal_activity_categories"
    
    @ID(key: .id)
    var id: UUID?
    
    @Parent(key: "goal_id")
    var goal: Goal
    
    @Parent(key: "activity_category_id")
    var activityCategory: ActivityCategory
    
    init() { }
    
    init(id: UUID? = nil, goalID: UUID, activityCategoryID: UUID) {
        self.id = id
        self.$goal.id = goalID
        self.$activityCategory.id = activityCategoryID
    }
}
