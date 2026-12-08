//
//  SummaryService.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

/// Bilans calculés par l'API
struct SummaryService {
    private let client = APIClient.shared
    
    func day() async throws -> DaySummary {
        try await client.get("summary/day")
    }
    
    func week() async throws -> WeekSummary {
        try await client.get("summary/week")
    }
    
    func history(from: Date, to: Date) async throws -> History {
        try await client.get("summary/history", query: [
            URLQueryItem(name: "from", value: Formatters.apiDayString(from)),
            URLQueryItem(name: "to", value: Formatters.apiDayString(to))
        ])
    }
}
