//
//  ActivityFormViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

@Observable
final class ActivityFormViewModel {
    var typeID: UUID?
    var durationText: String
    var caloriesText: String
    var performedAt: Date
    private(set) var types: [ActivityType]

    private(set) var typeError: String?
    private(set) var durationError: String?
    private(set) var caloriesError: String?
    private(set) var errorMessage: String?
    private(set) var isSaving = false

    private let activityID: UUID?
    private let service = ActivityService()

    /// Nouvelle séance
    init(types: [ActivityType]) {
        self.types = types
        typeID = nil
        durationText = ""
        caloriesText = ""
        performedAt = .now
        activityID = nil
    }

    /// Modification d'une séance
    init(activity: Activity, types: [ActivityType]) {
        self.types = types
        typeID = activity.type.id
        durationText = String(activity.durationMin)
        if let caloriesBurned = activity.caloriesBurned {
            caloriesText = String(caloriesBurned)
        } else {
            caloriesText = ""
        }
        performedAt = activity.performedAt
        activityID = activity.id
    }

    var title: String { activityID == nil ? "Nouvelle activité" : "Modifier l'activité" }
    var saveTitle: String { activityID == nil ? "Enregistrer l'activité" : "Enregistrer les modifications" }

    func loadTypesIfNeeded() async {
        guard types.isEmpty else { return }
        do {
            types = try await service.types()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func save() async -> Activity? {
        guard let body = validatedRequest() else { return nil }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            if let activityID {
                return try await service.update(id: activityID, body)
            }
            return try await service.create(body)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    // MARK: - Validation
    private func validatedRequest() -> SaveActivityRequest? {
        typeError = typeID == nil ? "Choisis une activité." : nil

        let durationRange = Validator.activityDurationRange
        let duration = Validator.integer(from: durationText)
        if let duration, durationRange.contains(duration) {
            durationError = nil
        } else {
            durationError = "Entre une durée entre \(durationRange.lowerBound) et \(durationRange.upperBound) min."
        }

        var calories: Int?
        if caloriesText.trimmingCharacters(in: .whitespaces).isEmpty {
            caloriesError = nil
        } else if let value = Validator.integer(from: caloriesText), Validator.activityCaloriesRange.contains(value) {
            calories = value
            caloriesError = nil
        } else {
            caloriesError = "Entre 0 et \(Formatters.number(Validator.activityCaloriesRange.upperBound)) kcal, ou laisse vide."
        }

        guard let typeID, let duration, durationError == nil, caloriesError == nil else { return nil }
        return SaveActivityRequest(activityTypeID: typeID, durationMin: duration,
                                   caloriesBurned: calories, performedAt: performedAt)
    }
}
