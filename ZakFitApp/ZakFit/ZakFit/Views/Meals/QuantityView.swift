//
//  QuantityView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct QuantityView: View {
    @State private var viewModel: QuantityViewModel
    private let isInMeal: Bool
    private let onConfirm: (MealItem) -> Void
    private let onRemove: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = AppToken.displaySize

    init(item: MealItem, isInMeal: Bool, onConfirm: @escaping (MealItem) -> Void, onRemove: @escaping () -> Void) {
        _viewModel = State(initialValue: QuantityViewModel(item: item))
        self.isInMeal = isInMeal
        self.onConfirm = onConfirm
        self.onRemove = onRemove
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                VStack(alignment: .leading, spacing: AppToken.Primitive.spacing2) {
                    Text(viewModel.name)
                        .font(AppFont.largeTitle)
                        .foregroundStyle(Color(.ink))
                    Text(viewModel.per100Text)
                        .font(AppFont.body)
                        .foregroundStyle(Color(.textSecondary))
                }

                if viewModel.canUseUnits {
                    VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
                        Text("Quantité en")
                            .font(AppFont.subheadline)
                            .foregroundStyle(Color(.ink))
                        SegmentedPicker(options: QuantityUnit.allCases, selection: unitBinding) { $0.label }
                    }
                }

                VStack(alignment: .leading, spacing: AppToken.fieldLabelSpacing) {
                    quantityEditor
                    if let error = viewModel.quantityError {
                        Text(error)
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.danger))
                    }
                }

                TitledSection(title: viewModel.nutritionTitle) {
                    VStack(spacing: 0) {
                        ForEach(viewModel.rows) { row in
                            ListRow(title: row.id, value: row.value, showsChevron: false)
                            if row.id != viewModel.rows.last?.id {
                                Divider().overlay(Color(.divider))
                            }
                        }
                    }
                    .listCardStyle()
                }

                if isInMeal {
                    Button("Retirer du repas", action: onRemove)
                        .buttonStyle(SecondaryButtonStyle(isDestructive: true))
                }
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: isInMeal ? "Mettre à jour" : "Ajouter au repas") {
                if let item = viewModel.result() {
                    onConfirm(item)
                }
            }
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }

    private var unitBinding: Binding<QuantityUnit?> {
        Binding {
            viewModel.unit
        } set: { newUnit in
            if let newUnit { viewModel.changeUnit(to: newUnit) }
        }
    }

    private var quantityEditor: some View {
        HStack {
            stepButton("minus", label: "Moins") { viewModel.decrement() }
            Spacer()
            HStack(alignment: .firstTextBaseline, spacing: AppToken.Primitive.spacing2) {
                TextField("0", text: $viewModel.quantityText)
                    .font(.system(size: displaySize, weight: .black).width(.expanded))
                    .foregroundStyle(Color(.ink))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .fixedSize()
                    .accessibilityLabel("Quantité")
                Text(viewModel.unitSymbol)
                    .font(AppFont.title)
                    .foregroundStyle(Color(.textSecondary))
            }
            Spacer()
            stepButton("plus", label: "Plus") { viewModel.increment() }
        }
        .cardStyle()
    }

    private func stepButton(_ systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppFont.headline)
                .foregroundStyle(Color(.ink))
                .frame(width: AppToken.quantityButtonSize, height: AppToken.quantityButtonSize)
                .background(Color(.brandSoft), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

#Preview {
    NavigationStack {
        QuantityView(
            item: MealItem(food: Food(id: UUID(), name: "Riz basmati cuit", kcalPer100g: 130, proteinPer100g: 2.7,
                                      carbsPer100g: 28, fatPer100g: 0.3, portionWeightG: nil, isCustom: false)),
            isInMeal: false
        ) { _ in } onRemove: {}
    }
}
