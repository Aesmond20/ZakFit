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
    
    static let heightRange = 100...250
    static let weightRange = 30.0...300.0
    static let dailyCaloriesRange = 1000...6000
    static let macroRange = 0...1000
    static let weeklySessionsRange = 0...14
    static let weeklyCaloriesRange = 0...20000
    static let weeklyMinutesRange = 0...5000

    static let quantityRange = 0.1...5000.0
    static let mealFoodsMax = 30
    static let foodNameMaxLength = 100
    static let foodKcalRange = 0.0...900.0
    static let macroPer100gRange = 0.0...100.0
    static let portionRange = 0.1...2000.0

    static func decimal(from text: String) -> Double? {
        Double(text.filter { !$0.isWhitespace }.replacingOccurrences(of: ",", with: "."))
    }
    
    static let activityDurationRange = 1...600
    static let activityCaloriesRange = 0...5000
    
    static let historyMaxDays = 92
    
    
    static func integer(from text: String) -> Int? {
        Int(text.filter { !$0.isWhitespace })
    }
    
    static func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]{2,}$"#, options: .regularExpression) != nil
    }
}
