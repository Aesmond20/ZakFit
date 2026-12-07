//
//  MealService.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct MealService {
    private let client = APIClient.shared

    func day(_ date: Date) async throws -> DayMeals {
        try await client.get("meals", query: [URLQueryItem(name: "date", value: Formatters.apiDayString(date))])
    }

    func create(_ body: SaveMealRequest) async throws -> Meal {
        try await client.post("meals", body: body)
    }

    func update(id: UUID, _ body: SaveMealRequest) async throws -> Meal {
        try await client.put("meals/\(id.uuidString)", body: body)
    }

    func delete(id: UUID) async throws {
        try await client.delete("meals/\(id.uuidString)")
    }
}
