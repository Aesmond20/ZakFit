//
//  WeekSummaryDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// GET /summary/week : bilan des 7 jours
struct WeekSummaryDTO: Content {
    let from: String
    let to: String
    let days: [DayTotalsDTO]
    let activity: ActivityTotalsDTO
    let target: WeeklyTargetDTO?
}
