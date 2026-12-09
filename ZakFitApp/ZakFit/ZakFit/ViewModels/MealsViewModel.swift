//
//  MealsViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class MealsViewModel {
    private(set) var day = Calendar.current.startOfDay(for: .now)
    private(set) var dayMeals: DayMeals?
    private(set) var targetKcal: Int?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    private let mealService = MealService()
    private let goalService = GoalService()

    func load() async {
        if !hasLoaded { isLoading = true }
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            async let meals = mealService.day(day)
            async let goal = goalService.current()
            dayMeals = try await meals
            let currentGoal = try await goal
            targetKcal = currentGoal?.dailyCalories
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func showPreviousDay() async {
        move(by: -1)
        await load()
    }

    func showNextDay() async {
        guard canGoForward else { return }
        move(by: 1)
        await load()
    }

    private func move(by days: Int) {
        day = Calendar.current.date(byAdding: .day, value: days, to: day) ?? day
    }

    // MARK: - Jour
    private var isToday: Bool { Calendar.current.isDateInToday(day) }
    var canGoForward: Bool { !isToday }
    var dayTitle: String { Formatters.relativeDay(day) }
    var daySubtitle: String { Formatters.longDay(day) }
    var emptyTitle: String { isToday ? "Aucun repas aujourd'hui" : "Aucun repas ce jour-là" }

    // MARK: - Résumé
    var meals: [Meal] { dayMeals?.meals ?? [] }
    private var consumed: Nutrition { dayMeals?.totals ?? .zero }
    var consumedKcal: Int { Int(consumed.kcal.rounded()) }
    var targetText: String {
        guard let targetKcal else {
            return "kcal"
        }
        return "sur \(Formatters.number(targetKcal)) kcal"
    }

    var progress: Double? {
        guard let targetKcal, targetKcal > 0 else { return nil }
        return Double(consumedKcal) / Double(targetKcal)
    }

    func macroText(_ macro: Macro) -> String {
        "\(macro.label) \(Formatters.number(Int(macro.value(in: consumed).rounded()))) g"
    }

    // MARK: - Cartes
    var missingTypes: [MealType] {
        MealType.allCases.filter { type in !meals.contains { $0.type == type } }
    }

    func foodNames(of meal: Meal) -> String {
        meal.foods.map(\.name).joined(separator: ", ")
    }

    // MARK: - Nouveau repas
    var suggestedType: MealType { isToday ? MealType.suggested(at: .now) : .lunch }

    var newMealDate: Date {
        isToday ? .now : Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
    }
}
