//
//  ActivityDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Vapor

/// Séance renvoyée par l'API, avec son type et sa catégorie
struct ActivityDTO: Content {
    let id: UUID
    let type: ActivityTypeDTO
    let durationMin: Int
    let caloriesBurned: Int?
    let performedAt: Date
}
