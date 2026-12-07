//
//  GoalService.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct GoalService {
    private let client = APIClient.shared

    func current() async throws -> Goal? {
        do {
            let goal: Goal = try await client.get("goals/me")
            return goal
        } catch let error as APIError where error.status == 404 {
            return nil
        }
    }
    
    func save(_ body: SaveGoalRequest) async throws -> Goal {
        try await client.put("goals/me", body: body)
    }
}
