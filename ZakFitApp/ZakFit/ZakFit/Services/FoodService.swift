//
//  FoodService.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

struct FoodService {
    private let client = APIClient.shared

    func search(_ text: String) async throws -> [Food] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let query = trimmed.isEmpty ? [] : [URLQueryItem(name: "search", value: trimmed)]
        return try await client.get("foods", query: query)
    }

    func create(_ body: CreateFoodRequest) async throws -> Food {
        try await client.post("foods", body: body)
    }
}
