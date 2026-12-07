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
}
