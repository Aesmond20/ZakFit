//
//  ActivityFilters.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

/// Filtres et tri de l'historique des activités
struct ActivityFilters: Hashable {
    static let maxMinDuration = 180
    static let minDurationStep = 5

    var typeID: UUID?
    var minDuration = 0                 // 0 = pas de durée minimale
    var period: ActivityPeriod?         // nil = toutes les dates
    var from = Calendar.current.date(byAdding: .day, value: -30, to: Calendar.current.startOfDay(for: .now)) ?? .now
    var to = Calendar.current.startOfDay(for: .now)
    var sort: ActivitySort = .date
    var order: SortDirection = .desc

    var activeCount: Int {
        [typeID != nil, minDuration > 0, period != nil].filter { $0 }.count
    }

    var dateRange: (from: Date, to: Date)? {
        let today = Calendar.current.startOfDay(for: .now)
        switch period {
        case nil:
            return nil
        case .week:
            return (Calendar.current.date(byAdding: .day, value: -6, to: today) ?? today, today)
        case .month:
            return (Calendar.current.date(byAdding: .day, value: -29, to: today) ?? today, today)
        case .custom:
            return (from, to)
        }
    }

    var queryItems: [URLQueryItem] {
        var items = [
            URLQueryItem(name: "sort", value: sort.rawValue),
            URLQueryItem(name: "order", value: order.rawValue)
        ]
        if let typeID {
            items.append(URLQueryItem(name: "typeID", value: typeID.uuidString))
        }
        if minDuration > 0 {
            items.append(URLQueryItem(name: "minDuration", value: String(minDuration)))
        }
        if let dateRange {
            items.append(URLQueryItem(name: "from", value: Formatters.apiDayString(dateRange.from)))
            items.append(URLQueryItem(name: "to", value: Formatters.apiDayString(dateRange.to)))
        }
        return items
    }
}
