//
//  Activity.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Séance d'activité physique.
final class Activity: Model, @unchecked Sendable {
    static let schema = "activities"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "duration_min")
    var durationMin: Int
    
    /// Les totaux ignorent les séances sans calories
    @OptionalField(key: "calories_burned")
    var caloriesBurned: Int?
    
    @Field(key: "performed_at")
    var performedAt: Date
    
    @Parent(key: "user_id")
    var user: User
    
    @Parent(key: "activity_type_id")
    var activityType: ActivityType
    
    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?
    
    @Timestamp(key: "updated_at", on: .update)
    var updatedAt: Date?
    
    init() { }
    
    init(id: UUID? = nil, durationMin: Int, caloriesBurned: Int? = nil, performedAt: Date, userID: UUID, activityTypeID: UUID) {
        self.id = id
        self.durationMin = durationMin
        self.caloriesBurned = caloriesBurned
        self.performedAt = performedAt
        self.$user.id = userID
        self.$activityType.id = activityTypeID
    }
}

// MARK: - Conversion
extension Activity {
    func toDTO() throws -> ActivityDTO {
        ActivityDTO(
            id: try requireID(),
            type: try activityType.toDTO(),
            durationMin: durationMin,
            caloriesBurned: caloriesBurned,
            performedAt: performedAt
        )
    }
}
