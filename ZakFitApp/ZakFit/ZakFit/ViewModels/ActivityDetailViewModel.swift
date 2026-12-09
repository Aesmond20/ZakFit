//
//  ActivityDetailViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class ActivityDetailViewModel {
    struct Row: Identifiable {
        let id: String
        let value: String
    }

    private(set) var activity: Activity
    private(set) var isDeleting = false
    private(set) var errorMessage: String?

    private let service = ActivityService()

    init(activity: Activity) {
        self.activity = activity
    }

    func update(_ activity: Activity) {
        self.activity = activity
    }

    func delete() async -> Bool {
        isDeleting = true
        errorMessage = nil
        defer { isDeleting = false }

        do {
            try await service.delete(id: activity.id)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    var dateText: String {
        "\(Formatters.longDay(activity.performedAt)) · \(Formatters.time(activity.performedAt))"
    }

    var caloriesValue: String {
        guard let caloriesBurned = activity.caloriesBurned else {
            return "—"
        }
        return Formatters.number(caloriesBurned)
    }

    private var caloriesRowValue: String {
        guard let caloriesBurned = activity.caloriesBurned else {
            return "Non renseignées"
        }
        return Formatters.kcal(Double(caloriesBurned))
    }

    var rows: [Row] {
        [
            Row(id: "Type", value: activity.type.name),
            Row(id: "Catégorie", value: activity.type.category),
            Row(id: "Durée", value: Formatters.minutes(activity.durationMin)),
            Row(id: "Calories brûlées", value: caloriesRowValue),
            Row(id: "Date", value: Formatters.shortDateTime(activity.performedAt))
        ]
    }

    var deleteMessage: String {
        "La séance de \(activity.type.name.lowercased()) du \(Formatters.shortDateTime(activity.performedAt)) sera supprimée. Tu ne pourras pas revenir en arrière."
    }
}
