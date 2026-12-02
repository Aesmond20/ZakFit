//
//  SummaryControllerTests.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

@testable import ZakFitAPI
import Testing
import Fluent
import VaporTesting

/// Tests de GET /summary/day et GET /summary/week
@Suite("Résumés", .serialized)
struct SummaryControllerTests {

    private func getSummary<T: Decodable>(_ path: String, as type: T.Type,
                                          token: String, app: Application) async throws -> T {
        var result: T?
        try await app.testing().test(.GET, path, beforeRequest: { req in
            req.headers.bearerAuthorization = BearerAuthorization(token: token)
        }, afterResponse: { res async throws in
            #expect(res.status == .ok)
            result = try res.content.decode(T.self)
        })
        return try #require(result)
    }

    @Test("200 : journée d'Ambre du 23/11 comparée à son objectif")
    func dayReturnsDemoSummary() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "ambre@email.fr", app: app)
            let summary = try await getSummary("summary/day?date=2026-11-23", as: DaySummaryDTO.self,
                                               token: token, app: app)
            #expect(summary.mealCount == 3)
            #expect(summary.consumed.kcal == 1480)
            #expect(summary.consumed.carbs == 158.1)
            #expect(summary.consumed.fat == 49.6)
            #expect(summary.target?.kcal == 2140)
            #expect(summary.remainingKcal == 660)
            #expect(summary.activity == ActivityTotalsDTO(sessions: 1, activeMinutes: 45, caloriesBurned: 312))
        }
    }

    @Test("200 : compte neuf, tout à zéro et pas d'objectif")
    func dayWithoutGoal() async throws {
        try await withTestApp { app in
            let (token, email) = try await registerTestUser(app: app)
            let summary = try await getSummary("summary/day", as: DaySummaryDTO.self, token: token, app: app)
            #expect(summary.mealCount == 0)
            #expect(summary.consumed == .zero)
            #expect(summary.activity == .zero)
            #expect(summary.target == nil)
            #expect(summary.remainingKcal == nil)

            try await deleteTestUser(email: email, on: app.db)
        }
    }

    @Test("200 : 7 jours d'Ambre du 17 au 23/11")
    func weekReturnsDemoSummary() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "ambre@email.fr", app: app)
            let week = try await getSummary("summary/week?date=2026-11-23", as: WeekSummaryDTO.self,
                                            token: token, app: app)
            #expect(week.from == "2026-11-17")
            #expect(week.to == "2026-11-23")
            #expect(week.days.map(\.date).first == "2026-11-17")
            #expect(week.days.map(\.kcalConsumed) == [1820, 2050, 1870, 2120, 2210, 1980, 1480])
            #expect(week.activity == ActivityTotalsDTO(sessions: 3, activeMinutes: 145, caloriesBurned: 860))
            #expect(week.target?.sessions == 4)
        }
    }

    @Test("200 : une séance sans calories compte dans les minutes, pas dans les kcal")
    func weekIgnoresMissingCalories() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "ambre@email.fr", app: app)
            let week = try await getSummary("summary/week?date=2026-11-21", as: WeekSummaryDTO.self,
                                            token: token, app: app)
            #expect(week.activity == ActivityTotalsDTO(sessions: 4, activeMinutes: 190, caloriesBurned: 643))
        }
    }

    @Test("400 : date au mauvais format")
    func dayRejectsWrongDate() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "ambre@email.fr", app: app)
            try await app.testing().test(.GET, "summary/day?date=23-11-2026", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async in
                #expect(res.status == .badRequest)
                #expect(res.body.string.contains("YYYY-MM-DD"))
            })
        }
    }

    @Test("401 : sans token")
    func dayRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.GET, "summary/day", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
}
