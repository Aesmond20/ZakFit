//
//  HistoryDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// GET /summary/history
struct HistoryDTO: Content {
    let from: String
    let to: String
    let days: [DayTotalsDTO]
    let mealCount: Int
    let kcalConsumed: Int
    let activity: ActivityTotalsDTO
}
