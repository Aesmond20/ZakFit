//
//  ActivityTypeControllerTests.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

@testable import ZakFitAPI
import Foundation
import Testing
import VaporTesting

/// Tests de GET /activity-types
@Suite("Types d'activité", .serialized)
struct ActivityTypeControllerTests {
    
    @Test("200 : les 7 types des données fictives, triés par nom, avec leur catégorie")
    func listReturnsAllTypes() async throws {
        try await withTestApp { app in
            let token = try await loginToken(email: "hugo.bernard@email.fr", app: app)
            
            try await app.testing().test(.GET, "activity-types", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res async throws in
                #expect(res.status == .ok)
                let types = try res.content.decode([ActivityTypeDTO].self)
                #expect(types.count == 7)
                #expect(types.map(\.name) == types.map(\.name).sorted())
                
                let running = try #require(types.first { $0.name == "Course à pied" })
                #expect(running.category == "Cardio")
                #expect(running.categoryID == UUID(uuidString: "ac000000-0000-4000-8000-000000000001"))
            })
        }
    }
    
    @Test("401 : sans token")
    func listRejectsMissingToken() async throws {
        try await withTestApp { app in
            try await app.testing().test(.GET, "activity-types", beforeRequest: { _ in
            }, afterResponse: { res async in
                #expect(res.status == .unauthorized)
            })
        }
    }
}
