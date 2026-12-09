//
//  ActivitiesViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class ActivitiesViewModel {
    struct Section: Identifiable {
        let id: String
        let title: String
        var activities: [Activity]
    }

    private(set) var activities: [Activity] = []
    private(set) var types: [ActivityType] = []
    private(set) var weekActivity: ActivityTotals?
    private(set) var weeklySessionsTarget: Int?
    private(set) var filters = ActivityFilters()
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    private let activityService = ActivityService()
    private let summaryService = SummaryService()
    private let goalService = GoalService()

    func load() async {
        if !hasLoaded { isLoading = true }
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            async let list = activityService.list(filters)
            async let daySummary = summaryService.day()
            async let goal = goalService.current()
            activities = try await list
            let summary = try await daySummary
            weekActivity = summary.weekActivity
            let currentGoal = try await goal
            weeklySessionsTarget = currentGoal?.weeklySessions
            if types.isEmpty {
                types = try await activityService.types()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func apply(_ newFilters: ActivityFilters) async {
        filters = newFilters
        await load()
    }

    func resetFilters() async {
        await apply(ActivityFilters())
    }

    // MARK: - 7 derniers jours
    private var sessionsDone: Int { weekActivity?.sessions ?? 0 }

    var sessionsTitle: String {
        "\(sessionsDone) séance\(sessionsDone > 1 ? "s" : "")"
    }

    var sessionsSubtitle: String {
        guard let weeklySessionsTarget else {
            return "7 derniers jours"
        }
        return "sur \(weeklySessionsTarget) · 7 derniers jours"
    }

    var sessionsProgress: Double? {
        guard let target = weeklySessionsTarget, target > 0 else { return nil }
        return Double(sessionsDone) / Double(target)
    }

    var weekDetail: String {
        let minutes = weekActivity?.activeMinutes ?? 0
        let kcal = weekActivity?.caloriesBurned ?? 0
        return "\(Formatters.minutes(minutes)) d'activité · \(Formatters.number(kcal)) kcal brûlées"
    }

    // MARK: - Filtres
    var hasFilters: Bool { filters.activeCount > 0 }
    var filterLabel: String { hasFilters ? "Filtrer · \(filters.activeCount)" : "Filtrer" }

    // MARK: - Liste
    var sections: [Section] {
        guard filters.sort == .date else {
            return [Section(id: "results", title: "Résultats", activities: activities)]
        }
        var result: [Section] = []
        for activity in activities {
            let day = Calendar.current.startOfDay(for: activity.performedAt)
            let id = Formatters.apiDayString(day)
            if result.last?.id == id {
                result[result.count - 1].activities.append(activity)
            } else {
                result.append(Section(id: id, title: dayTitle(day), activities: [activity]))
            }
        }
        return result
    }

    func subtitle(for activity: Activity) -> String {
        let when = filters.sort == .date
            ? Formatters.time(activity.performedAt)
            : Formatters.shortDateTime(activity.performedAt)
        return "\(Formatters.minutes(activity.durationMin)) · \(when)"
    }

    func caloriesText(for activity: Activity) -> String? {
        guard let caloriesBurned = activity.caloriesBurned else {
            return nil
        }
        return Formatters.kcal(Double(caloriesBurned))
    }

    private func dayTitle(_ day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return "Aujourd'hui" }
        if calendar.isDateInYesterday(day) { return "Hier" }
        return Formatters.longDay(day)
    }
}
