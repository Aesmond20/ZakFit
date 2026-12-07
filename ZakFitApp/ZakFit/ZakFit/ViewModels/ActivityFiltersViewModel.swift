//
//  ActivityFiltersViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class ActivityFiltersViewModel {
    var filters: ActivityFilters
    let types: [ActivityType]
    private(set) var resultCount: Int?

    private let service = ActivityService()
    private static let debounce: Duration = .milliseconds(250)

    init(filters: ActivityFilters, types: [ActivityType]) {
        self.filters = filters
        self.types = types
    }

    func countResults() async {
        try? await Task.sleep(for: Self.debounce)
        guard !Task.isCancelled else { return }
        do {
            resultCount = try await service.list(filters).count
        } catch {
            if !Task.isCancelled { resultCount = nil }
        }
    }

    var applyTitle: String {
        switch resultCount {
        case nil: "Afficher les activités"
        case 0: "Aucune activité"
        case 1: "Afficher 1 activité"
        case let count?: "Afficher \(count) activités"
        }
    }

    var minDurationText: String {
        filters.minDuration == 0 ? "Toutes" : Formatters.minutes(filters.minDuration)
    }

    var orderOptions: [SortDirection] {
        filters.sort == .type ? [.asc, .desc] : [.desc, .asc]
    }

    func selectSort(_ sort: ActivitySort) {
        filters.sort = sort
        filters.order = sort.defaultDirection
    }

    func reset() {
        filters = ActivityFilters()
    }
}
