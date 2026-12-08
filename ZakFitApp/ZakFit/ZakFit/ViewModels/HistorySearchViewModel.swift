//
//  HistorySearchViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

@Observable
final class HistorySearchViewModel {
    var from: Date
    var to: Date

    init(from: Date, to: Date) {
        self.from = from
        self.to = to
    }

    private var dayCount: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: from),
                                           to: calendar.startOfDay(for: to)).day ?? 0
        return days + 1
    }

    var dayCountText: String? {
        dayCount >= 1 ? "\(dayCount) jour\(dayCount > 1 ? "s" : "")" : nil
    }

    var errorMessage: String? {
        if dayCount < 1 { return "La date de fin doit être après la date de début." }
        if dayCount > Validator.historyMaxDays { return "Choisis une période de \(Validator.historyMaxDays) jours maximum." }
        return nil
    }

    var isValid: Bool { errorMessage == nil }
}
