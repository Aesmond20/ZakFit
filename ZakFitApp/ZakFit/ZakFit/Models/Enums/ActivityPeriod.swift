//
//  ActivityPeriod.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum ActivityPeriod: CaseIterable, Identifiable {
    case week
    case month
    case custom

    var id: Self { self }

    var label: String {
        switch self {
        case .week: "7 jours"
        case .month: "30 jours"
        case .custom: "Dates"
        }
    }
}
