//
//  MessageBuilder.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

import Foundation

/// Rappels et messages motivants du tableau de bord
enum MessageBuilder {
    static func messages(consumedKcal: Int, mealCount: Int, todayActivity: ActivityTotalsDTO,
                         weekActivity: ActivityTotalsDTO, target: WeeklyTargetDTO?) -> [MessageDTO] {
        guard let target else {
            return [MessageDTO(kind: .reminder, text: "Définis tes objectifs pour suivre ta progression.")]
        }
        let nutrition = nutritionMessage(consumedKcal: consumedKcal, mealCount: mealCount,
                                         dailyCalories: target.dailyCalories)
        let activity = activityMessage(today: todayActivity, week: weekActivity, target: target)
        return [nutrition, activity].compactMap { $0 }
    }

    /// Calories du jour comparées à l'objectif
    private static func nutritionMessage(consumedKcal: Int, mealCount: Int, dailyCalories: Int) -> MessageDTO {
        guard mealCount > 0 else {
            return MessageDTO(kind: .reminder, text: "Tu n'as encore rien noté aujourd'hui : pense à ajouter tes repas.")
        }
        let percent = percentage(consumedKcal, of: dailyCalories)
        if percent > 110 {
            return MessageDTO(kind: .encouragement,
                              text: "Un petit écart ne fait pas un échec. Reprends demain avec encore plus d'énergie !")
        }
        if percent >= 90 {
            return MessageDTO(kind: .motivation,
                              text: "Bravo ! Tu as atteint \(percent) % de ton objectif calorique du jour.")
        }
        return MessageDTO(kind: .reminder,
                          text: "Il te reste \(dailyCalories - consumedKcal) kcal pour atteindre ton objectif du jour.")
    }

    /// Activité des 7 derniers jours comparée aux objectifs hebdomadaires
    private static func activityMessage(today: ActivityTotalsDTO, week: ActivityTotalsDTO,
                                        target: WeeklyTargetDTO) -> MessageDTO? {
        if target.sessions > 0, week.sessions >= target.sessions {
            return MessageDTO(kind: .motivation,
                              text: "Bravo ! Objectif de la semaine atteint : \(week.sessions) séances sur \(target.sessions).")
        }
        guard target.activeMinutes > 0 else {
            return nil
        }
        let percent = percentage(week.activeMinutes, of: target.activeMinutes)
        if percent >= 100 {
            return MessageDTO(kind: .motivation,
                              text: "Bravo ! Tu as atteint ton objectif de \(target.activeMinutes) minutes d'activité cette semaine.")
        }
        if percent >= 80 {
            return MessageDTO(kind: .motivation,
                              text: "Tu es à \(percent) % de ton objectif d'activité de la semaine, encore un effort !")
        }
        if today.sessions == 0 {
            return MessageDTO(kind: .reminder,
                              text: "N'oublie pas ta séance aujourd'hui ! Tu es à \(percent) % de ton objectif d'activité de la semaine.")
        }
        return nil
    }

    private static func percentage(_ value: Int, of total: Int) -> Int {
        guard total > 0 else {
            return 0
        }
        return value * 100 / total
    }
}
