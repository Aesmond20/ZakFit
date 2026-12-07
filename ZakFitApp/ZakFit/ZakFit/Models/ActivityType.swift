//
//  ActivityType.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Type d'activité (GET /activity-types)
struct ActivityType: Decodable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let categoryID: UUID
    let category: String
}
