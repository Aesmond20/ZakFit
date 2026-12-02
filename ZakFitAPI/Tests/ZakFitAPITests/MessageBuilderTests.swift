//
//  MessageBuilderTests.swift
//  ZakFitAPI
//
//  Created by Aesmond on 02/12/2026.
//

@testable import ZakFitAPI
import Testing

/// Tests des rappels et messages motivants
@Suite("Messages du tableau de bord")
struct MessageBuilderTests {

    private let target = WeeklyTargetDTO(dailyCalories: 2140, sessions: 4, caloriesBurned: 2000, activeMinutes: 180)

    private func texts(kcal: Int, meals: Int = 3, today: ActivityTotalsDTO = .zero,
                       week: ActivityTotalsDTO = .zero) -> [String] {
        MessageBuilder.messages(consumedKcal: kcal, mealCount: meals, todayActivity: today,
                                weekActivity: week, target: target).map(\.text)
    }

    @Test("Sans repas ni séance : deux rappels")
    func remindersWhenNothingLogged() {
        let messages = texts(kcal: 0, meals: 0)
        #expect(messages.count == 2)
        #expect(messages[0].contains("rien noté"))
        #expect(messages[1].contains("N'oublie pas ta séance"))
    }

    @Test("Calories : bravo entre 90 et 110 %, encouragement au-delà")
    func nutritionMessages() {
        #expect(texts(kcal: 2000)[0] == "Bravo ! Tu as atteint 93 % de ton objectif calorique du jour.")
        #expect(texts(kcal: 2500)[0].contains("Un petit écart"))
    }

    @Test("Activité : séances atteintes, puis minutes atteintes")
    func activityGoalsReached() {
        let sessionsDone = texts(kcal: 2000, week: ActivityTotalsDTO(sessions: 4, activeMinutes: 120, caloriesBurned: 900))
        #expect(sessionsDone[1].contains("Objectif de la semaine atteint"))

        let minutesDone = texts(kcal: 2000, week: ActivityTotalsDTO(sessions: 3, activeMinutes: 200, caloriesBurned: 900))
        #expect(minutesDone[1].contains("objectif de 180 minutes"))
    }

    @Test("Activité : pas de rappel si une séance a déjà eu lieu aujourd'hui")
    func noReminderAfterTodaySession() {
        let today = ActivityTotalsDTO(sessions: 1, activeMinutes: 30, caloriesBurned: 200)
        let messages = texts(kcal: 2000, today: today, week: today)
        #expect(messages.count == 1)
    }
}
