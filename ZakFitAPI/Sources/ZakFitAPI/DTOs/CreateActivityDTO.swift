//
//  CreateActivityDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Vapor

/// POST /activities.
struct CreateActivityDTO: Content, Validatable {
    let activityTypeID: UUID
    let durationMin: Int
    let caloriesBurned: Int?
    let performedAt: Date
    
    static func validations(_ validations: inout Validations) {
        validations.add("durationMin", as: Int.self, is: .range(1...600))
        validations.add("caloriesBurned", as: Int.self, is: .range(0...5000), required: false)
    }
}
