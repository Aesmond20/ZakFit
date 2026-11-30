//
//  ActivityTypeController.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Routes des types d'activité
struct ActivityTypeController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("activity-types", use: list)
    }
    
    /// GET /activity-types
    @Sendable
    func list(req: Request) async throws -> [ActivityTypeDTO] {
        let types = try await ActivityType.query(on: req.db)
            .with(\.$activityCategory)
            .sort(\.$name)
            .all()
        return try types.map { try $0.toDTO() }
    }
}
