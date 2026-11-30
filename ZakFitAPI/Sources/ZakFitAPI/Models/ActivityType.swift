//
//  ActivityType.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Type d'activité
final class ActivityType: Model, @unchecked Sendable {
    static let schema = "activity_types"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Parent(key: "activity_category_id")
    var activityCategory: ActivityCategory
    
    init() { }
    
    init(id: UUID? = nil, name: String, activityCategoryID: UUID) {
        self.id = id
        self.name = name
        self.$activityCategory.id = activityCategoryID
    }
}

// MARK: - Conversion
extension ActivityType {
    func toDTO() throws -> ActivityTypeDTO {
        ActivityTypeDTO(
            id: try requireID(),
            name: name,
            categoryID: try activityCategory.requireID(),
            category: activityCategory.name
        )
    }
}
