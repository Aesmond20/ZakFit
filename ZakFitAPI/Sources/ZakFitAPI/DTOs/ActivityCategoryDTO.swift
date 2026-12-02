//
//  ActivityCategoryDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 01/12/2026.
//

import Vapor

/// Catégorie d'activité (Cardio, Musculation…)
struct ActivityCategoryDTO: Content {
    let id: UUID
    let name: String
}
