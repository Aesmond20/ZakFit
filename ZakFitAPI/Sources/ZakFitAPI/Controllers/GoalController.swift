//
//  GoalController.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Fluent
import Vapor

/// Routes des objectifs de l'utilisateur connecté
struct GoalController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let goals = routes.grouped("goals")
        
        goals.group("me") { goal in
            goal.get(use: me)
            goal.put(use: save)
        }
    }
    
    /// GET /goals/me
    @Sendable
    func me(req: Request) async throws -> GoalDTO {
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let goal = try await loadGoal(userID: user.requireID(), on: req.db)
        
        return try goal.toDTO(bmr: CalorieCalculator.bmr(for: user))
    }
    
    /// PUT /goals/me 
    @Sendable
    func save(req: Request) async throws -> GoalDTO {
        try SaveGoalDTO.validate(content: req)
        let dto = try req.content.decode(SaveGoalDTO.self)
        
        let user = try await req.auth.require(UserPayload.self).findUser(on: req.db)
        let userID = try user.requireID()
        let dailyCalories = try dailyCalories(for: dto, user: user)

        let categoryIDs = Set(dto.activityCategoryIDs)
        // Constante (et pas var) : elle est lue dans la transaction plus bas
        let categories: [ActivityCategory]
        if categoryIDs.isEmpty {
            categories = []
        } else {
            categories = try await ActivityCategory.query(on: req.db)
                .filter(\.$id ~~ Array(categoryIDs))
                .all()
        }
        guard categories.count == categoryIDs.count else {
            throw Abort(.badRequest, reason: "Unknown activity category")
        }
        
        let existing = try await Goal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .first()
        let goal = existing ?? Goal()
        goal.$user.id = userID
        goal.calorieMode = dto.calorieMode
        goal.activityLevel = dto.activityLevel
        goal.dailyCalories = dailyCalories
        goal.proteinG = dto.proteinG
        goal.carbsG = dto.carbsG
        goal.fatG = dto.fatG
        goal.weeklySessions = dto.weeklySessions
        goal.weeklyCaloriesBurned = dto.weeklyCaloriesBurned
        goal.weeklyActiveMinutes = dto.weeklyActiveMinutes

        try await req.db.transaction { db in
            try await goal.save(on: db)
            try await goal.$activityCategories.detachAll(on: db)
            try await goal.$activityCategories.attach(categories, on: db)
        }
        
        let saved = try await loadGoal(userID: userID, on: req.db)
        return try saved.toDTO(bmr: CalorieCalculator.bmr(for: user))
    }

    private func dailyCalories(for dto: SaveGoalDTO, user: User) throws -> Int {
        switch dto.calorieMode {
        case .manual:
            guard let dailyCalories = dto.dailyCalories else {
                throw Abort(.badRequest, reason: "dailyCalories is required in manual mode")
            }
            return dailyCalories
        case .automatic:
            guard let activityLevel = dto.activityLevel else {
                throw Abort(.badRequest, reason: "activityLevel is required in automatic mode")
            }
            guard let bmr = CalorieCalculator.bmr(for: user) else {
                throw Abort(.badRequest, reason: "Complete your profile (birth date, sex, height, weight) to compute calories automatically")
            }
            let dailyCalories = CalorieCalculator.dailyCalories(bmr: bmr, activityLevel: activityLevel)
            guard (1000...6000).contains(dailyCalories) else {
                throw Abort(.badRequest, reason: "Computed daily calories must be between 1000 and 6000: use manual mode")
            }
            return dailyCalories
        }
    }
    
    private func loadGoal(userID: UUID, on db: any Database) async throws -> Goal {
        let goal = try await Goal.query(on: db)
            .filter(\.$user.$id == userID)
            .with(\.$activityCategories)
            .first()
        
        guard let goal else {
            throw Abort(.notFound, reason: "Goal not found")
        }
        return goal
    }
}
