//
//  ActivityControllerTests.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

@testable import ZakFitAPI
import Foundation
import Testing
import Fluent
import VaporTesting

/// Tests de POST /activities et GET /activities
@Suite("Activités", .serialized)
struct ActivityControllerTests {
    
    private let runningID = UUID(uuidString: "a7000000-0000-4000-8000-000000000001")!
    private let strengthID = UUID(uuidString: "a7000000-0000-4000-8000-000000000004")!
    private let yogaID = UUID(uuidString: "a7000000-0000-4000-8000-000000000005")!
    
    private func date(_ iso: String) throws -> Date {
        try #require(ISO8601DateFormatter().date(from: iso))
    }
    
    private func createActivity(_ body: CreateActivityDTO, token: String, app: Application) async throws -> ActivityDTO {
        var activity: ActivityDTO?
        try await app.testing().test(.POST, "activities", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
            try req.content.encode(body)
        }, afterResponse: { res async throws in
            #expect(res.status == .created)
            activity = try res.content.decode(ActivityDTO.self)
        })
        return try #require(activity)
    }
    
    private func list(_ query: String, token: String, app: Application) async throws -> [ActivityDTO] {
        var activities: [ActivityDTO] = []
        try await app.testing().test(.GET, "activities\(query)", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            activities = try res.content.decode([ActivityDTO].self)
        })
        return activities
    }
    
    /// Trois séances : course 30 min le 24/11, muscu 60 min le 25/11, yoga 45 min le 27/11 à 0 h 30
    private func createThreeActivities(token: String, app: Application) async throws {
        _ = try await createActivity(CreateActivityDTO(activityTypeID: runningID, durationMin: 30, caloriesBurned: 250,
            performedAt: try date("2026-11-24T17:00:00Z")), token: token, app: app)
        _ = try await createActivity(CreateActivityDTO(activityTypeID: strengthID, durationMin: 60, caloriesBurned: 220,
            performedAt: try date("2026-11-25T18:00:00Z")), token: token, app: app)
        _ = try await createActivity(CreateActivityDTO(activityTypeID: yogaID, durationMin: 45, caloriesBurned: nil,
            performedAt: try date("2026-11-26T23:30:00Z")), token: token, app: app)
    }
    
    private func expectCreateBadRequest(_ body: CreateActivityDTO, reason: String, app: Application) async throws {
        let (token, email) = try await registerTestUser(app: app)
        try await app.testing().test(.POST, "activities", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
            try req.content.encode(body)
        }, afterResponse: { res async in
            #expect(res.status == .badRequest)
            #expect(res.body.string.contains(reason))
        })
        try await deleteTestUser(email: email, on: app.db)
    }
    
    private func expectListBadRequest(_ query: String, reason: String, app: Application) async throws {
        let token = try await loginToken(email: "hugo.bernard@email.fr", app: app)
        try await app.testing().test(.GET, "activities\(query)", beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
        }, afterResponse: { res async in
            #expect(res.status == .badRequest)
            #expect(res.body.string.contains(reason))
        })
    }
    
    // MARK: - POST /activities
    @Test("201 : crée la séance avec son type et sa catégorie")
    func createReturnsActivity() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            let body = CreateActivityDTO(activityTypeID: runningID, durationMin: 30, caloriesBurned: 250,
                                         performedAt: try date("2026-11-30T17:00:00Z"))
            let activity = try await createActivity(body, token: token, app: app)
            #expect(activity.type.name == "Course à pied")
            #expect(activity.type.category == "Cardio")
            #expect(activity.durationMin == 30)
            #expect(activity.caloriesBurned == 250)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("201 : les calories sont facultatives")
    func createWithoutCalories() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            
            let body = CreateActivityDTO(activityTypeID: yogaID, durationMin: 45, caloriesBurned: nil, performedAt: Date())
            let activity = try await createActivity(body, token: token, app: app)
            #expect(activity.caloriesBurned == nil)
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : type d'activité inconnu")
    func createRejectsUnknownType() async throws {
        try await withTestApp { app in
            let unknownID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
            let body = CreateActivityDTO(activityTypeID: unknownID, durationMin: 30, caloriesBurned: nil, performedAt: Date())
            try await expectCreateBadRequest(body, reason: "Unknown activity type", app: app)
        }
    }
    
    @Test("400 : durée hors bornes (0 et 601 min)")
    func createRejectsInvalidDuration() async throws {
        try await withTestApp { app in
            for minutes in [0, 601] {
                let body = CreateActivityDTO(activityTypeID: runningID, durationMin: minutes, caloriesBurned: nil, performedAt: Date())
                try await expectCreateBadRequest(body, reason: "durationMin", app: app)
            }
        }
    }
    
    @Test("400 : calories au-delà de 5 000")
    func createRejectsTooManyCalories() async throws {
        try await withTestApp { app in
            let body = CreateActivityDTO(activityTypeID: runningID, durationMin: 30, caloriesBurned: 6000, performedAt: Date())
            try await expectCreateBadRequest(body, reason: "caloriesBurned", app: app)
        }
    }
    
    @Test("401 : sans token")
    func createRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.POST, "activities", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
    
    // MARK: - GET /activities
    @Test("200 : par défaut, les plus récentes d'abord, seulement celles de l'utilisateur")
    func listDefaultSort() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            try await createThreeActivities(token: token, app: app)
            
            let activities = try await list("", token: token, app: app)
            #expect(activities.map(\.type.name) == ["Yoga", "Musculation", "Course à pied"])
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("200 : tri par durée croissante, puis par type de A à Z")
    func listSortsByDurationAndType() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            try await createThreeActivities(token: token, app: app)
            
            let byDuration = try await list("?sort=duration&order=asc", token: token, app: app)
            #expect(byDuration.map(\.durationMin) == [30, 45, 60])
            
            let byType = try await list("?sort=type", token: token, app: app)
            #expect(byType.map(\.type.name) == ["Course à pied", "Musculation", "Yoga"])
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("200 : filtres par type, durée minimale et période (jours de Paris)")
    func listFilters() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            try await createThreeActivities(token: token, app: app)
            
            let strength = try await list("?typeID=\(strengthID)", token: token, app: app)
            #expect(strength.map(\.type.name) == ["Musculation"])
            
            let long = try await list("?minDuration=45", token: token, app: app)
            #expect(long.map(\.durationMin) == [45, 60])
            
            let onThe27th = try await list("?from=2026-11-27&to=2026-11-27", token: token, app: app)
            #expect(onThe27th.map(\.type.name) == ["Yoga"])
            
            let combined = try await list("?from=2026-11-24&to=2026-11-26&minDuration=31", token: token, app: app)
            #expect(combined.map(\.type.name) == ["Musculation"])
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : tri inconnu, durée minimale hors bornes, période inversée, date mal écrite")
    func listRejectsInvalidFilters() async throws {
        try await withTestApp { app in
            try await expectListBadRequest("?sort=name", reason: "Invalid filters", app: app)
            try await expectListBadRequest("?minDuration=0", reason: "minDuration", app: app)
            try await expectListBadRequest("?from=2026-11-27&to=2026-11-20", reason: "from must be on or before to", app: app)
            try await expectListBadRequest("?from=27-11-2026", reason: "YYYY-MM-DD", app: app)
        }
    }
    
    @Test("401 : liste sans token")
    func listRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.GET, "activities", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
    
    // MARK: - GET /activities/:activityID
    private func runBody() throws -> CreateActivityDTO {
        CreateActivityDTO(activityTypeID: runningID, durationMin: 30, caloriesBurned: 250,
                          performedAt: try date("2026-11-30T17:00:00Z"))
    }
    
    @Test("200 puis 404 : une séance n'est visible que par son propriétaire")
    func findIsLimitedToOwner() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            try await app.testing().test(.GET, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let found = try res.content.decode(ActivityDTO.self)
                #expect(found.id == activity.id)
                #expect(found.type.name == "Course à pied")
            })
            
            let hugoToken = try await loginToken(email: "hugo.bernard@email.fr", app: app)
            try await app.testing().test(.GET, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: hugoToken)
            }, afterResponse: { res async in
                #expect(res.status == .notFound)
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : id qui n'est pas un UUID")
    func findRejectsInvalidID() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "hugo.bernard@email.fr", app: app)
            
            try await app.testing().test(.GET, "activities/abc", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .badRequest)
                #expect(res.body.string.contains("Invalid activity ID"))
            })
        }
    }
    
    // MARK: - PUT /activities/:activityID
    private func yogaBody() throws -> UpdateActivityDTO {
        UpdateActivityDTO(activityTypeID: yogaID, durationMin: 50, caloriesBurned: nil,
                          performedAt: try date("2026-11-30T19:00:00Z"))
    }
    
    @Test("200 : remplace le type, la durée, les calories et l'heure")
    func updateReplacesActivity() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            try await app.testing().test(.PUT, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
                try req.content.encode(try yogaBody())
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let updated = try res.content.decode(ActivityDTO.self)
                #expect(updated.id == activity.id)
                #expect(updated.type.name == "Yoga")
                #expect(updated.type.category == "Yoga")
                #expect(updated.durationMin == 50)
                #expect(updated.caloriesBurned == nil)
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("400 : modification avec un type inconnu")
    func updateRejectsUnknownType() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            let unknownID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
            let body = UpdateActivityDTO(activityTypeID: unknownID, durationMin: 30, caloriesBurned: nil, performedAt: Date())
            try await app.testing().test(.PUT, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
                try req.content.encode(body)
            }, afterResponse: { res async in
                #expect(res.status == .badRequest)
                #expect(res.body.string.contains("Unknown activity type"))
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("404 : impossible de modifier la séance d'un autre utilisateur")
    func updateIsLimitedToOwner() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            let hugoToken = try await loginToken(email: "hugo.bernard@email.fr", app: app)
            try await app.testing().test(.PUT, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: hugoToken)
                try req.content.encode(try yogaBody())
            }, afterResponse: { res async in
                #expect(res.status == .notFound)
            })
            
            try await app.testing().test(.GET, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async throws in
                let found = try res.content.decode(ActivityDTO.self)
                #expect(found.type.name == "Course à pied")
                #expect(found.caloriesBurned == 250)
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    // MARK: - DELETE /activities/:activityID
    @Test("204 puis 404 : la séance supprimée n'existe plus")
    func deleteRemovesActivity() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            try await app.testing().test(.DELETE, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .noContent)
            })
            
            try await app.testing().test(.GET, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .notFound)
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("404 : impossible de supprimer la séance d'un autre utilisateur")
    func deleteIsLimitedToOwner() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let activity = try await createActivity(try runBody(), token: token, app: app)
            
            let hugoToken = try await loginToken(email: "hugo.bernard@email.fr", app: app)
            try await app.testing().test(.DELETE, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: hugoToken)
            }, afterResponse: { res async in
                #expect(res.status == .notFound)
            })
            
            try await app.testing().test(.GET, "activities/\(activity.id)", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .ok)
            })
            
            try await deleteTestUser(email: email, on: app.db)
        }
    }
    
    @Test("401 : suppression sans token")
    func deleteRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.DELETE, "activities/11111111-1111-1111-1111-111111111111", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
}
