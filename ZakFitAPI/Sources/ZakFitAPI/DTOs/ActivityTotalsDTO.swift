//
//  ActivityTotalsDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// Totaux d'activité sur une période
struct ActivityTotalsDTO: Content, Equatable {
    let sessions: Int
    let activeMinutes: Int
    let caloriesBurned: Int
    
    static let zero = ActivityTotalsDTO(sessions: 0, activeMinutes: 0, caloriesBurned: 0)
    
    static func + (lhs: ActivityTotalsDTO, rhs: ActivityTotalsDTO) -> ActivityTotalsDTO {
        ActivityTotalsDTO(
            sessions: lhs.sessions + rhs.sessions,
            activeMinutes: lhs.activeMinutes + rhs.activeMinutes,
            caloriesBurned: lhs.caloriesBurned + rhs.caloriesBurned
        )
    }
}
