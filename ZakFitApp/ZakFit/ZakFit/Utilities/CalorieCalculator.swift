//
//  CalorieCalculator.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import Foundation

enum CalorieCalculator {
    static let proteinKcalPerGram = 4
    static let carbsKcalPerGram = 4
    static let fatKcalPerGram = 9

    static func bmr(for user: User, on date: Date = .now) -> Double? {
        guard let weightKg = user.weightKg,
              let heightCm = user.heightCm,
              let birthDate = user.birthDate,
              let sex = user.sex
        else { return nil }

        let base = 10 * weightKg + 6.25 * Double(heightCm) - 5 * Double(age(birthDate: birthDate, on: date))
        return sex == .male ? base + 5 : base - 161
    }

    /// Objectif = BMR × niveau d'activité, arrondi à la dizaine.
    static func dailyCalories(bmr: Double, activityLevel: ActivityLevel) -> Int {
        Int((bmr * activityLevel.factor / 10).rounded()) * 10
    }

    static func macroKcal(proteinG: Int, carbsG: Int, fatG: Int) -> Int {
        proteinG * proteinKcalPerGram + carbsG * carbsKcalPerGram + fatG * fatKcalPerGram
    }

    static func age(birthDate: Date, on date: Date) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .current
        return calendar.dateComponents([.year], from: birthDate, to: date).year ?? 0
    }
}
