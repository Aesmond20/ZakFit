//
//  QuantityUnit.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

enum QuantityUnit: String, Codable, CaseIterable, Identifiable {
    case gram
    case unit

    var id: Self { self }

    var label: String {
        switch self {
        case .gram: "Grammes"
        case .unit: "Unités"
        }
    }
}
