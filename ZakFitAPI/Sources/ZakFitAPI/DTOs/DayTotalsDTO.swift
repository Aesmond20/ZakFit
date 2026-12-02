//
//  DayTotalsDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// Totaux d'un jour
struct DayTotalsDTO: Content {
    let date: String
    let kcalConsumed: Int
    let activity: ActivityTotalsDTO
}
