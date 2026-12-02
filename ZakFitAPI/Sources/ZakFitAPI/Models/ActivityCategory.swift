//
//  ActivityCategory.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Catégorie d'activité
final class ActivityCategory: Model, @unchecked Sendable {
    static let schema = "activity_categories"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    init() { }
    
    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }
}

extension ActivityCategory {
    func toDTO() throws -> ActivityCategoryDTO {
        ActivityCategoryDTO(
            id: try requireID(),
            name: name
        )
    }
}
