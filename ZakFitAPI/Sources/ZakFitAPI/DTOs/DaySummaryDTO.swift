//
//  DaySummaryDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// GET /summary/day : bilan d'une journée
struct DaySummaryDTO: Content {
    let date: String
    let mealCount: Int
    let consumed: NutritionDTO
    let target: NutritionDTO?
    let remainingKcal: Int?
    let activity: ActivityTotalsDTO
    let weekActivity: ActivityTotalsDTO
    let messages: [MessageDTO]
}
