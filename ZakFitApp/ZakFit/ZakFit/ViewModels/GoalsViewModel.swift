//
//  GoalsViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class GoalsViewModel {
    struct Stat: Identifiable {
        let id: String
        let value: String
    }

    struct ActivityProgress: Identifiable {
        let id: String      
        let value: String
        let progress: Double
    }

    private(set) var goal: Goal?
    private(set) var weekActivity: ActivityTotals?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    private let goalService = GoalService()
    private let summaryService = SummaryService()

    func load() async {
        if !hasLoaded { isLoading = true }
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            async let currentGoal = goalService.current()
            async let daySummary = summaryService.day()
            goal = try await currentGoal
            let summary = try await daySummary
            weekActivity = summary.weekActivity
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var calorieModeText: String {
        goal?.calorieMode == .manual ? "Objectif choisi par toi" : "Calcul automatique à partir de ton profil"
    }

    var macros: [Stat] {
        guard let goal else { return [] }
        return [
            Stat(id: "protéines", value: "\(goal.proteinG) g"),
            Stat(id: "glucides", value: "\(goal.carbsG) g"),
            Stat(id: "lipides", value: "\(goal.fatG) g")
        ]
    }

    var activityProgress: [ActivityProgress] {
        guard let goal else { return [] }
        let done = weekActivity ?? ActivityTotals(sessions: 0, activeMinutes: 0, caloriesBurned: 0)
        return [
            ActivityProgress(
                id: "Séances",
                value: "\(done.sessions) / \(goal.weeklySessions)",
                progress: ratio(done.sessions, goal.weeklySessions)
            ),
            ActivityProgress(
                id: "Calories brûlées",
                value: "\(Formatters.number(done.caloriesBurned)) / \(Formatters.number(goal.weeklyCaloriesBurned)) kcal",
                progress: ratio(done.caloriesBurned, goal.weeklyCaloriesBurned)
            ),
            ActivityProgress(
                id: "Temps d'activité",
                value: "\(done.activeMinutes) / \(goal.weeklyActiveMinutes) min",
                progress: ratio(done.activeMinutes, goal.weeklyActiveMinutes)
            )
        ]
    }

    private func ratio(_ done: Int, _ target: Int) -> Double {
        target > 0 ? Double(done) / Double(target) : 0
    }
}
