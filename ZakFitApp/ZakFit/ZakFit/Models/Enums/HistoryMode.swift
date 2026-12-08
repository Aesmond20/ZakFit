//
//  HistoryMode.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

enum HistoryMode: Hashable, CaseIterable {
    case week, month

    var label: String {
        switch self {
        case .week: "Semaine"
        case .month: "Mois"
        }
    }
}
