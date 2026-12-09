//
//  ActivityController.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Routes des séances d'activité de l'utilisateur connecté
struct ActivityController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activities = routes.grouped("activities")
        
        activities.get(use: list)
        activities.post(use: create)
        
        activities.group(":activityID") { activity in
            activity.get(use: find)
            activity.put(use: update)
            activity.delete(use: delete)
        }
    }
    
    /// GET /activities?typeID=&minDuration=&from=&to=&sort=&order=
    @Sendable
    func list(req: Request) async throws -> [ActivityDTO] {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        
        let params: ActivityQueryDTO
        do {
            params = try req.query.decode(ActivityQueryDTO.self)
        } catch {
            throw Abort(.badRequest, reason: "Invalid filters: typeID must be a UUID, minDuration a number, sort date|type|duration, order asc|desc")
        }
        
        let userID = try user.requireID()
        let query = Activity.query(on: req.db)
            .filter(\.$user.$id == userID)
        
        if let typeID = params.typeID {
            query.filter(\.$activityType.$id == typeID)
        }
        
        if let minDuration = params.minDuration {
            guard (1...600).contains(minDuration) else {
                throw Abort(.badRequest, reason: "minDuration must be between 1 and 600")
            }
            query.filter(\.$durationMin >= minDuration)
        }

        var start: Date?
        if let from = params.from {
            start = try ParisCalendar.dayRange(for: from).start
        }
        var end: Date?
        if let to = params.to {
            end = try ParisCalendar.dayRange(for: to).end
        }
        if let start, let end, start >= end {
            throw Abort(.badRequest, reason: "from must be on or before to")
        }
        if let start {
            query.filter(\.$performedAt >= start)
        }
        if let end {
            query.filter(\.$performedAt < end)
        }

        let sort = params.sort ?? .date
        let direction: DatabaseQuery.Sort.Direction = (params.order ?? sort.defaultDirection) == .asc ? .ascending : .descending
        switch sort {
        case .date:
            query.sort(\.$performedAt, direction)
        case .duration:
            query.sort(\.$durationMin, direction)
                .sort(\.$performedAt, .descending)
        case .type:
            query.join(ActivityType.self, on: \Activity.$activityType.$id == \ActivityType.$id)
                .sort(ActivityType.self, \.$name, direction)
                .sort(\.$performedAt, .descending)
        }
        
        let activities = try await query
            .with(\.$activityType) { type in type.with(\.$activityCategory) }
            .all()
        return try activities.map { try $0.toDTO() }
    }
    
    /// POST /activities
    @Sendable
    func create(req: Request) async throws -> Response {
        try CreateActivityDTO.validate(content: req)
        let dto = try req.content.decode(CreateActivityDTO.self)
        
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        try await checkActivityType(dto.activityTypeID, on: req.db)
        
        let activity = Activity(
            durationMin: dto.durationMin,
            caloriesBurned: dto.caloriesBurned,
            performedAt: dto.performedAt,
            userID: userID,
            activityTypeID: dto.activityTypeID
        )
        try await activity.save(on: req.db)
        
        let created = try await loadActivity(id: activity.requireID(), userID: userID, on: req.db)
        return try await created.toDTO().encodeResponse(status: .created, for: req)
    }
    
    /// GET /activities/:activityID
    @Sendable
    func find(req: Request) async throws -> ActivityDTO {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let activity = try await loadActivity(id: activityID(from: req), userID: user.requireID(), on: req.db)
        
        return try activity.toDTO()
    }
    
    /// PUT /activities/:activityID
    @Sendable
    func update(req: Request) async throws -> ActivityDTO {
        try UpdateActivityDTO.validate(content: req)
        let dto = try req.content.decode(UpdateActivityDTO.self)
        
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        let activity = try await loadActivity(id: activityID(from: req), userID: userID, on: req.db)
        try await checkActivityType(dto.activityTypeID, on: req.db)
        
        activity.$activityType.id = dto.activityTypeID
        activity.durationMin = dto.durationMin
        activity.caloriesBurned = dto.caloriesBurned
        activity.performedAt = dto.performedAt
        try await activity.save(on: req.db)

        let updated = try await loadActivity(id: activity.requireID(), userID: userID, on: req.db)
        return try updated.toDTO()
    }
    
    /// DELETE /activities/:activityID
    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let activity = try await loadActivity(id: activityID(from: req), userID: user.requireID(), on: req.db)
        
        try await activity.delete(on: req.db)
        return .noContent
    }
    
    /// Séance de l'utilisateur avec son type et sa catégorie
    private func loadActivity(id: UUID, userID: UUID, on db: any Database) async throws -> Activity {
        let activity = try await Activity.query(on: db)
            .filter(\.$id == id)
            .filter(\.$user.$id == userID)
            .with(\.$activityType) { type in type.with(\.$activityCategory) }
            .first()
        
        guard let activity else {
            throw Abort(.notFound, reason: "Activity not found")
        }
        return activity
    }
    
    private func checkActivityType(_ id: UUID, on db: any Database) async throws {
        guard try await ActivityType.find(id, on: db) != nil else {
            throw Abort(.badRequest, reason: "Unknown activity type")
        }
    }
    
    private func activityID(from req: Request) throws -> UUID {
        guard let id = req.parameters.get("activityID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "Invalid activity ID")
        }
        return id
    }
}
