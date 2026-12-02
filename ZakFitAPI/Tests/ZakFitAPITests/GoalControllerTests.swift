//
//  GoalControllerTests.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

@testable import ZakFitAPI
import Foundation
import Testing
import Fluent
import VaporTesting

/// Tests de GET et PUT /goals/me
@Suite("Objectifs", .serialized)
struct GoalControllerTests {

    private let cardioID = UUID(uuidString: "ac000000-0000-4000-8000-000000000001")!
    private let strengthID = UUID(uuidString: "ac000000-0000-4000-8000-000000000002")!
    private let yogaID = UUID(uuidString: "ac000000-0000-4000-8000-000000000003")!
    
    private func goalBody(mode: CalorieMode, level: ActivityLevel? = nil, calories: Int? = nil,
                          categories: [UUID] = []) -> SaveGoalDTO {
        SaveGoalDTO(calorieMode: mode, activityLevel: level, dailyCalories: calories,
                    proteinG: 120, carbsG: 250, fatG: 73,
                    weeklySessions: 4, weeklyCaloriesBurned: 2000, weeklyActiveMinutes: 180,
                    activityCategoryIDs: categories)
    }
    
    private func putGoal(_ body: SaveGoalDTO, token: String, app: Application) async throws -> GoalDTO {
        var goal: GoalDTO?
        try await app.testing().test(.PUT, "goals/me", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
            try req.content.encode(body)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            goal = try res.content.decode(GoalDTO.self)
        })
        return try #require(goal)
    }
    
    private func expectPutBadRequest(_ body: SaveGoalDTO, reason: String, token: String, app: Application) async throws {
        try await app.testing().test(.PUT, "goals/me", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
            try req.content.encode(body)
        }, afterResponse: { res async in
            #expect(res.status == .badRequest)
            #expect(res.body.string.contains(reason))
        })
    }
    
    private func completeProfile(email: String, token: String, app: Application, weightKg: Double = 62) async throws {
        let birthDate = try #require(ISO8601DateFormatter().date(from: "1999-03-14T00:00:00Z"))
        let profile = UpdateUserDTO(firstName: "Camille", lastName: "Durand", email: email,
                                    password: nil, confirmPassword: nil, birthDate: birthDate,
                                    sex: .female, heightCm: 169, weightKg: weightKg, healthGoal: .maintain,
                                    dietaryPreferences: [])
        try await app.testing().test(.PUT, "users/me", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
            try req.content.encode(profile)
        }, afterResponse: { res async in
            #expect(res.status == .ok)
        })
    }
    
    // MARK: - Calcul
    @Test("BMR et objectif automatique des données de démo (Ambre et Hugo)")
    func calculatorMatchesDemoData() {
        let ambre = CalorieCalculator.bmr(weightKg: 62, heightCm: 169, age: 27, sex: .female)
        #expect(ambre == 1380.25)
        #expect(CalorieCalculator.dailyCalories(bmr: ambre, activityLevel: .moderate) == 2140)
        #expect(CalorieCalculator.dailyCalories(bmr: 1772.5, activityLevel: .veryActive) == 3060)
    }
    
    // MARK: - GET /goals/me
    @Test("200 : objectif d'Ambre (démo) avec son BMR")
    func meReturnsDemoGoal() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "ambre@email.fr", app: app)
            
            try await app.testing().test(.GET, "goals/me", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let goal = try res.content.decode(GoalDTO.self)
                #expect(goal.calorieMode == .automatic)
                #expect(goal.activityLevel == .moderate)
                #expect(goal.dailyCalories == 2140)
                #expect(goal.bmr == 1380)   // 27 ans jusqu'au 14/03/2027
                #expect(goal.weeklySessions == 4)
            })
        }
    }
    
    @Test("404 : pas encore d'objectif")
    func meReturnsNotFoundWithoutGoal() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            try await app.testing().test(.GET, "goals/me", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .notFound)
                #expect(res.body.string.contains("Goal not found"))
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    // MARK: - PUT /goals/me
    @Test("200 : mode manuel, puis remplacement (un seul objectif, activités remplacées)")
    func saveManualThenReplace() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            let first = try await putGoal(goalBody(mode: .manual, calories: 1800, categories: [yogaID, cardioID]),
                                          token: token, app: app)
            #expect(first.dailyCalories == 1800)
            #expect(first.bmr == nil)   // profil pas encore complété
            #expect(first.activityCategories.map(\.name) == ["Cardio", "Yoga"])
            
            let second = try await putGoal(goalBody(mode: .manual, calories: 2000, categories: [strengthID]),
                                           token: token, app: app)
            #expect(second.id == first.id)
            #expect(second.dailyCalories == 2000)
            #expect(second.activityCategories.map(\.name) == ["Musculation"])
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("200 : mode automatique calculé depuis le profil")
    func saveAutomaticComputesCalories() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            try await completeProfile(email: email, token: token, app: app)

            let goal = try await putGoal(goalBody(mode: .automatic, level: .moderate, calories: 5000),
                                         token: token, app: app)
            #expect(goal.dailyCalories == 2140)
            #expect(goal.bmr == 1380)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("200 : l'objectif automatique suit le profil (62 → 70 kg)")
    func profileChangeRefreshesAutomaticGoal() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            try await completeProfile(email: email, token: token, app: app)
            let goal = try await putGoal(goalBody(mode: .automatic, level: .moderate),
                                         token: token, app: app)
            #expect(goal.dailyCalories == 2140)

            try await completeProfile(email: email, token: token, app: app, weightKg: 70)

            // BMR = 700 + 1 056,25 − 135 − 161 = 1 460,25 → × 1,55 = 2 263 → 2 260
            try await app.testing().test(.GET, "goals/me", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let goal = try res.content.decode(GoalDTO.self)
                #expect(goal.dailyCalories == 2260)
                #expect(goal.bmr == 1460)
            })

            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : mode automatique avec un profil incomplet")
    func saveAutomaticRequiresProfile() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            try await expectPutBadRequest(goalBody(mode: .automatic, level: .light),
                                          reason: "Complete your profile", token: token, app: app)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : champ obligatoire selon le mode (niveau d'activité, calories)")
    func saveRequiresModeFields() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            try await expectPutBadRequest(goalBody(mode: .automatic),
                                          reason: "activityLevel is required", token: token, app: app)
            try await expectPutBadRequest(goalBody(mode: .manual),
                                          reason: "dailyCalories is required", token: token, app: app)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : catégorie d'activité inconnue")
    func saveRejectsUnknownCategory() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let unknownID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
            
            try await expectPutBadRequest(goalBody(mode: .manual, calories: 1800, categories: [cardioID, unknownID]),
                                          reason: "Unknown activity category", token: token, app: app)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : plus de 14 séances par semaine")
    func saveRejectsTooManySessions() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let body = SaveGoalDTO(calorieMode: .manual, activityLevel: nil, dailyCalories: 1800,
                                   proteinG: 100, carbsG: 200, fatG: 60,
                                   weeklySessions: 15, weeklyCaloriesBurned: 2000, weeklyActiveMinutes: 180,
                                   activityCategoryIDs: [])
            
            try await expectPutBadRequest(body, reason: "weeklySessions", token: token, app: app)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("401 : sans token")
    func meRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.GET, "goals/me", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
}
