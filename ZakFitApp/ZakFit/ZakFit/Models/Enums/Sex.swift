//
//  Sex.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

/// Sexe de l'utilisateur
enum Sex: String, Codable, CaseIterable, Identifiable {
    case female
    case male

    var id: Self { self }

    var label: String {
        switch self {
        case .female: "Femme"
        case .male: "Homme"
        }
    }
}
