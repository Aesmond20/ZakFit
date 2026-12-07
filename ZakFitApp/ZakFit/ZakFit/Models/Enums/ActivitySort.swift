//
//  ActivitySort.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum ActivitySort: String, CaseIterable, Identifiable {
    case date
    case type
    case duration

    var id: Self { self }

    var label: String {
        switch self {
        case .date: "Date"
        case .type: "Type"
        case .duration: "Durée"
        }
    }

    var defaultDirection: SortDirection {
        self == .type ? .asc : .desc
    }
}
