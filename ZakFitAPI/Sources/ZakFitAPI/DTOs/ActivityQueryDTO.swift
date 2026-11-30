//
//  ActivityQueryDTO.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Vapor

/// Filtres et tri de GET /activities.
struct ActivityQueryDTO: Content {
    let typeID: UUID?
    let minDuration: Int?
    let from: String?
    let to: String?
    let sort: ActivitySort?
    let order: SortDirection?
}
