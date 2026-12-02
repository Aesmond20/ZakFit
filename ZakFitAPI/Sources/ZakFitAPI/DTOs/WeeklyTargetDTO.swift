//
//  WeeklyTargetDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Vapor

/// Objectifs au bilan de la semaine
struct WeeklyTargetDTO: Content {
    let dailyCalories: Int
    let sessions: Int
    let caloriesBurned: Int
    let activeMinutes: Int
}
