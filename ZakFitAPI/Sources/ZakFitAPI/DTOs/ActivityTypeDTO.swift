//
//  ActivityTypeDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Vapor

/// Type d'activité renvoyé par l'API, avec sa catégorie
struct ActivityTypeDTO: Content {
    let id: UUID
    let name: String
    let categoryID: UUID
    let category: String
}
