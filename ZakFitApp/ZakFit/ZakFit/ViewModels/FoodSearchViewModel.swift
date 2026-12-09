//
//  FoodSearchViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class FoodSearchViewModel {
    var query = ""
    private(set) var results: [Food] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let service = FoodService()
    private static let debounce: Duration = .milliseconds(300)

    func search() async {
        try? await Task.sleep(for: Self.debounce)
        guard !Task.isCancelled else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            results = try await service.search(query)
            errorMessage = nil
        } catch {
            if !Task.isCancelled {
                errorMessage = error.localizedDescription
            }
        }
    }

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    var createTitle: String {
        trimmedQuery.isEmpty ? "Créer un aliment personnalisé" : "Créer « \(trimmedQuery) »"
    }

    var emptyText: String {
        trimmedQuery.isEmpty
            ? "Aucun aliment pour l'instant."
            : "Aucun aliment ne correspond à « \(trimmedQuery) ». Tu peux le créer juste au-dessus."
    }

    func subtitle(for food: Food) -> String {
        food.isCustom ? "Mon aliment · pour 100 g" : "pour 100 g"
    }
}
