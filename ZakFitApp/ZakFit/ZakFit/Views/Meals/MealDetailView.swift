//
//  MealDetailView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct MealDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: MealDetailViewModel
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    init(meal: Meal) {
        _viewModel = State(initialValue: MealDetailViewModel(meal: meal))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                VStack(alignment: .leading, spacing: AppToken.Primitive.spacing1) {
                    Text(viewModel.dateText)
                        .font(AppFont.subheadline)
                        .foregroundStyle(Color(.textSecondary))
                    DisplayValue(value: Formatters.number(Int(viewModel.meal.totals.kcal.rounded())), unit: "kcal")
                }

                HStack(alignment: .top) {
                    ForEach(Macro.allCases) { macro in
                        if macro != Macro.allCases.first { Spacer() }
                        VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                            HStack(spacing: AppToken.Primitive.spacing2) {
                                LegendDot(color: macro.color)
                                Text(macro.label)
                                    .font(AppFont.footnote)
                                    .foregroundStyle(Color(.textSecondary))
                            }
                            Text(Formatters.grams(macro.value(in: viewModel.meal.totals)))
                                .font(AppFont.headline)
                                .foregroundStyle(Color(.ink))
                        }
                    }
                }
                .cardStyle()

                TitledSection(title: "Aliments", trailing: "\(viewModel.meal.foods.count)") {
                    VStack(spacing: 0) {
                        ForEach(viewModel.meal.foods) { line in
                            ListRow(title: line.name, subtitle: viewModel.quantityText(of: line),
                                    value: Formatters.kcal(line.nutrition.kcal), showsChevron: false)
                            if line.id != viewModel.meal.foods.last?.id {
                                Divider().overlay(Color(.divider))
                            }
                        }
                    }
                    .listCardStyle()
                }
            }
            .padding(AppToken.screenPadding)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Supprimer le repas") {
                isConfirmingDelete = true
            }
            .buttonStyle(SecondaryButtonStyle(isDestructive: true))
            .disabled(viewModel.isDeleting)
            .padding(.horizontal, AppToken.screenPadding)
            .padding(.top, AppToken.Primitive.spacing2)
            .background(Color(.surface))
        }
        .screenBackground()
        .navigationTitle(viewModel.meal.type.label)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Modifier") { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing) {
            MealFormView(meal: viewModel.meal) { updated in
                viewModel.update(updated)
            }
        }
        .alert("Supprimer ce repas ?", isPresented: $isConfirmingDelete) {
            Button("Supprimer", role: .destructive) {
                Task {
                    if await viewModel.delete() {
                        dismiss()
                    }
                }
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text(viewModel.deleteMessage)
        }
    }
}
