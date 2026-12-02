//
//  CalorieCalculator.swift
//  ZakFitAPI
//
//  Created by Aesmond on 30/11/2026.
//

import Foundation

/// Calcul de l'objectif calorique (formule de Mifflin-St Jeor)
enum CalorieCalculator {
    /// BMR exact en kcal par jour
    static func bmr(weightKg: Double, heightCm: Int, age: Int, sex: Sex) -> Double {
        let base = 10 * weightKg + 6.25 * Double(heightCm) - 5 * Double(age)
        return sex == .male ? base + 5 : base - 161
    }
    
    /// BMR de l'utilisateur, nil si le profil est incomplet
    static func bmr(for user: User, on date: Date = Date()) -> Double? {
        guard let weightKg = user.weightKg,
              let heightCm = user.heightCm,
              let birthDate = user.birthDate,
              let sex = user.sex
        else { return nil }
        return bmr(weightKg: weightKg, heightCm: heightCm, age: age(birthDate: birthDate, on: date), sex: sex)
    }
    
    /// Objectif = BMR × niveau d'activité
    static func dailyCalories(bmr: Double, activityLevel: ActivityLevel) -> Int {
        Int((bmr * activityLevel.factor / 10).rounded()) * 10
    }

    static func age(birthDate: Date, on date: Date) -> Int {
        ParisCalendar.calendar.dateComponents([.year], from: birthDate, to: date).year ?? 0
    }
}
