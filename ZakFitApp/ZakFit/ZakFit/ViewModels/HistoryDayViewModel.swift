//
//  HistoryDayViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

@Observable
final class HistoryDayViewModel {
    let day: Date
    private(set) var dayMeals: DayMeals?
    private(set) var activities: [Activity] = []
    private(set) var types: [ActivityType] = []
    private(set) var targetKcal: Int?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    private let mealService = MealService()
    private let activityService = ActivityService()
    private let goalService = GoalService()

    init(day: Date) {
        self.day = day
    }

    func load() async {
        if !hasLoaded { isLoading = true }
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            async let meals = mealService.day(day)
            async let list = activityService.list(dayFilters)
            async let goal = goalService.current()
            dayMeals = try await meals
            activities = try await list
            let currentGoal = try await goal
            targetKcal = currentGoal?.dailyCalories
            if types.isEmpty {
                types = try await activityService.types()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var dayFilters: ActivityFilters {
        var filters = ActivityFilters()
        filters.period = .custom
        filters.from = day
        filters.to = day
        filters.order = .asc
        return filters
    }

    // MARK: - Bilan du jour
    var title: String { Formatters.longDay(day) }
    var meals: [Meal] { dayMeals?.meals ?? [] }
    private var consumedKcal: Int { Int((dayMeals?.totals.kcal ?? 0).rounded()) }
    private var burnedKcal: Int { activities.compactMap(\.caloriesBurned).reduce(0, +) }
    private var activeMinutes: Int { activities.map(\.durationMin).reduce(0, +) }

    var stats: [StatsRow.Item] {
        [
            StatsRow.Item(value: Formatters.number(consumedKcal), label: "kcal mangées"),
            StatsRow.Item(value: Formatters.number(burnedKcal), label: "kcal brûlées"),
            StatsRow.Item(value: Formatters.minutes(activeMinutes), label: "d'activité")
        ]
    }

    var progress: Double? {
        guard let targetKcal, targetKcal > 0 else { return nil }
        return Double(consumedKcal) / Double(targetKcal)
    }

    var isOver: Bool {
        guard let targetKcal else {
            return false
        }
        return consumedKcal > targetKcal
    }

    var goalText: String? {
        guard let targetKcal else { return nil }
        let target = Formatters.kcal(Double(targetKcal))
        let gap = consumedKcal - targetKcal
        if gap > 0 { return "\(Formatters.number(gap)) kcal au-dessus de ton objectif de \(target)" }
        if gap == 0 { return "Pile ton objectif de \(target)" }
        return "\(Formatters.number(-gap)) kcal sous ton objectif de \(target)"
    }

    // MARK: - Lignes
    func foodNames(of meal: Meal) -> String {
        meal.foods.map(\.name).joined(separator: ", ")
    }

    func subtitle(for activity: Activity) -> String {
        "\(Formatters.minutes(activity.durationMin)) · \(Formatters.time(activity.performedAt))"
    }

    func caloriesText(for activity: Activity) -> String? {
        guard let caloriesBurned = activity.caloriesBurned else {
            return nil
        }
        return Formatters.kcal(Double(caloriesBurned))
    }
}
