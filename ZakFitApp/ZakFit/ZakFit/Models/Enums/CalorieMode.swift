//
//  CalorieMode.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

enum CalorieMode: String, Codable, CaseIterable, Identifiable {
    case automatic
    case manual

    var id: Self { self }

    var label: String {
        switch self {
        case .automatic: "Calcul automatique"
        case .manual: "Je le choisis"
        }
    }
}
