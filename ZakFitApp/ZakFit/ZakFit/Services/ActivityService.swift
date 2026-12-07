//
//  ActivityService.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Types d'activité et séances
struct ActivityService {
    private let client = APIClient.shared

    func types() async throws -> [ActivityType] {
        try await client.get("activity-types")
    }
    
    /// Séances filtrées et triées par l'API
    func list(_ filters: ActivityFilters) async throws -> [Activity] {
        try await client.get("activities", query: filters.queryItems)
    }

    func create(_ body: SaveActivityRequest) async throws -> Activity {
        try await client.post("activities", body: body)
    }

    func update(id: UUID, _ body: SaveActivityRequest) async throws -> Activity {
        try await client.put("activities/\(id.uuidString)", body: body)
    }

    func delete(id: UUID) async throws {
        try await client.delete("activities/\(id.uuidString)")
    }
}
