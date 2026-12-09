//
//  ActivityGoalViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

@Observable
final class ActivityGoalViewModel {
    var sessions: Int
    var caloriesText: String
    var minutesText: String
    var selectedCategoryIDs: Set<UUID>

    private(set) var categories: [ActivityCategory] = []
    private(set) var caloriesError: String?
    private(set) var minutesError: String?
    private(set) var errorMessage: String?
    private(set) var isSaving = false

    private let goal: Goal
    private let goalService = GoalService()
    private let activityService = ActivityService()

    init(goal: Goal) {
        self.goal = goal
        sessions = goal.weeklySessions
        caloriesText = String(goal.weeklyCaloriesBurned)
        minutesText = String(goal.weeklyActiveMinutes)
        selectedCategoryIDs = Set(goal.activityCategories.map(\.id))
    }

    func loadCategories() async {
        do {
            let types = try await activityService.types()
            // Une catégorie par type d'activité : on garde chaque catégorie une seule fois.
            var uniqueCategories: [ActivityCategory] = []
            for type in types {
                let alreadyAdded = uniqueCategories.contains { $0.id == type.categoryID }
                if !alreadyAdded {
                    uniqueCategories.append(ActivityCategory(id: type.categoryID, name: type.category))
                }
            }
            categories = uniqueCategories.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggle(_ category: ActivityCategory) {
        if selectedCategoryIDs.contains(category.id) {
            selectedCategoryIDs.remove(category.id)
        } else {
            selectedCategoryIDs.insert(category.id)
        }
    }

    func save() async -> Bool {
        guard validate() else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        var body = SaveGoalRequest(goal: goal)
        body.weeklySessions = sessions
        body.weeklyCaloriesBurned = Validator.integer(from: caloriesText) ?? 0
        body.weeklyActiveMinutes = Validator.integer(from: minutesText) ?? 0
        body.activityCategoryIDs = Array(selectedCategoryIDs)

        do {
            _ = try await goalService.save(body)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func validate() -> Bool {
        let kcalRange = Validator.weeklyCaloriesRange
        let minutesRange = Validator.weeklyMinutesRange

        if let kcal = Validator.integer(from: caloriesText), kcalRange.contains(kcal) {
            caloriesError = nil
        } else {
            caloriesError = "Entre 0 et \(Formatters.number(kcalRange.upperBound)) kcal."
        }

        if let minutes = Validator.integer(from: minutesText), minutesRange.contains(minutes) {
            minutesError = nil
        } else {
            minutesError = "Entre 0 et \(Formatters.number(minutesRange.upperBound)) min."
        }

        return caloriesError == nil && minutesError == nil
    }
}
