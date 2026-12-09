//
//  DashboardViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

@Observable
final class DashboardViewModel {
    /// Une barre du graphique des 7 jours.
    struct DayBar: Identifiable {
        enum Style { case inTarget, over, today }

        let id: String
        let letter: String
        let kcal: Int
        let style: Style
    }

    private(set) var day: DaySummary?
    private(set) var week: WeekSummary?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let service = SummaryService()

    /// Charge les deux bilans en parallèle.
    func load() async {
        if day == nil { isLoading = true }
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let daySummary = service.day()
            async let weekSummary = service.week()
            day = try await daySummary
            week = try await weekSummary
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var messages: [DashboardMessage] {
        day?.messages ?? []
    }

    // MARK: - Carte des calories
    var consumedKcal: Int { Int(day?.consumed.kcal ?? 0) }
    var targetKcal: Int? {
        guard let target = day?.target else {
            return nil
        }
        return Int(target.kcal)
    }
    var burnedKcal: Int { day?.activity.caloriesBurned ?? 0 }
    var isOverTarget: Bool { (day?.remainingKcal ?? 0) < 0 }

    var ringProgress: Double {
        guard let targetKcal, targetKcal > 0 else { return 0 }
        return min(Double(consumedKcal) / Double(targetKcal), 1)
    }

    var ringValue: String {
        guard let remaining = day?.remainingKcal else { return Formatters.number(consumedKcal) }
        return remaining < 0 ? "+\(Formatters.number(-remaining))" : Formatters.number(remaining)
    }

    var ringCaption: String {
        guard let remaining = day?.remainingKcal else { return "kcal mangées" }
        return remaining < 0 ? "kcal en trop" : "kcal restantes"
    }

    // MARK: - Aujourd'hui
    var mealsSubtitle: String {
        let count = day?.mealCount ?? 0
        return count == 0 ? "Aucun repas" : "\(count) repas"
    }

    var activitySubtitle: String {
        guard let activity = day?.activity, activity.sessions > 0 else { return "Aucune séance" }
        let sessions = activity.sessions > 1 ? "\(activity.sessions) séances" : "1 séance"
        return "\(sessions) · \(activity.activeMinutes) min"
    }

    // MARK: - Cette semaine
    var weekTargetKcal: Int? { week?.target?.dailyCalories }

    /// Moyenne des jours où au moins un repas a été saisi.
    var averageKcal: Int {
        let days = week?.days.filter { $0.mealCount > 0 } ?? []
        guard !days.isEmpty else { return 0 }
        return days.map(\.kcalConsumed).reduce(0, +) / days.count
    }

    var weekBars: [DayBar] {
        guard let week else { return [] }
        return week.days.map { totals in
            var style = DayBar.Style.inTarget
            if totals.date == day?.date {
                style = .today
            } else if let target = weekTargetKcal, totals.kcalConsumed > target {
                style = .over
            }
            var letter = ""
            if let date = Formatters.apiDay(totals.date) {
                letter = Formatters.weekdayLetter(date)
            }
            return DayBar(id: totals.date, letter: letter, kcal: totals.kcalConsumed, style: style)
        }
    }

    // MARK: - Objectifs
    private var sessionsDone: Int { day?.weekActivity.sessions ?? 0 }
    private var sessionsTarget: Int? { week?.target?.sessions }

    var sessionsTitle: String {
        guard let target = sessionsTarget else { return "Définis tes objectifs" }
        return "\(sessionsDone) séance\(sessionsDone > 1 ? "s" : "") sur \(target)"
    }

    var sessionsSubtitle: String {
        guard let target = sessionsTarget else { return "Calories, macros et séances par semaine" }
        let missing = target - sessionsDone
        return missing > 0
            ? "7 derniers jours · encore \(missing) séance\(missing > 1 ? "s" : "")"
            : "7 derniers jours · objectif atteint"
    }

    /// Progression de la jauge 
    var sessionsProgress: Double? {
        guard let target = sessionsTarget, target > 0 else { return nil }
        return Double(sessionsDone) / Double(target)
    }
}
