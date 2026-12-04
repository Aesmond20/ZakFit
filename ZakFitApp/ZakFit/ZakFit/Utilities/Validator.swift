//
//  Validator.swift
//  ZakFit
//
//  Created by Aesmond on 03/12/2026.
//

import Foundation

enum Validator {
    static let nameMaxLength = 50
    static let passwordLength = 8...72
    
    static func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]{2,}$"#, options: .regularExpression) != nil
    }
}
