//
//  QuantityViewModel.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//


import SwiftUI

@Observable
final class QuantityViewModel {
    struct Row: Identifiable {
        let id: String
        let value: String
    }

    var quantityText: String
    private(set) var unit: QuantityUnit?
    private(set) var quantityError: String?

    private let item: MealItem
    private static let gramStep = 10.0
    private static let unitStep = 0.5

    init(item: MealItem) {
        self.item = item
        unit = item.unit
        quantityText = Formatters.decimal(item.quantity)
    }

    var name: String { item.name }
    var canUseUnits: Bool { item.portionWeightG != nil }

    var per100Text: String {
        let base = "\(Formatters.kcal(item.per100g.kcal)) pour 100 g"
        guard let portion = item.portionWeightG else { return base }
        return "\(base) · portion de \(Formatters.grams(portion))"
    }

    var unitSymbol: String {
        guard unit == .unit else { return "g" }
        return (quantity ?? 0) > 1 ? "portions" : "portion"
    }

    private var quantity: Double? { Validator.decimal(from: quantityText) }
    private var step: Double { unit == .unit ? Self.unitStep : Self.gramStep }

    private var draft: MealItem {
        var draft = item
        draft.quantity = quantity ?? 0
        draft.unit = unit ?? .gram
        return draft
    }

    var nutritionTitle: String { "Pour \(draft.quantityText)" }

    var rows: [Row] {
        let nutrition = draft.nutrition
        return [Row(id: "Énergie", value: Formatters.kcal(nutrition.kcal))]
            + Macro.allCases.map { Row(id: $0.label, value: Formatters.grams($0.value(in: nutrition))) }
    }

    func increment() {
        setQuantity((quantity ?? 0) + step)
    }

    func decrement() {
        setQuantity(max(step, (quantity ?? step) - step))
    }

    /// Passe des grammes aux portions (ou l'inverse) en gardant le même poids.
    func changeUnit(to newUnit: QuantityUnit) {
        guard newUnit != unit, let portion = item.portionWeightG, portion > 0 else { return }
        let grams = draft.grams
        unit = newUnit
        if newUnit == .unit {
            setQuantity(max(Self.unitStep, (grams / portion / Self.unitStep).rounded() * Self.unitStep))
        } else {
            setQuantity(grams.rounded())
        }
    }

    /// L'aliment à ajouter au repas
    func result() -> MealItem? {
        guard let quantity, Validator.quantityRange.contains(quantity) else {
            quantityError = "Entre une quantité entre 0,1 et \(Formatters.number(Int(Validator.quantityRange.upperBound)))."
            return nil
        }
        quantityError = nil
        return draft
    }

    private func setQuantity(_ value: Double) {
        quantityText = Formatters.decimal(min(value, Validator.quantityRange.upperBound))
    }
}
