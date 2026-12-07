//
//  ActivityGoalView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct ActivityGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ActivityGoalViewModel

    init(goal: Goal) {
        _viewModel = State(initialValue: ActivityGoalViewModel(goal: goal))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                HStack {
                    VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                        Text("Séances par semaine")
                            .font(AppFont.headline)
                            .foregroundStyle(Color(.ink))
                        Text("Fréquence d'entraînement")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.textSecondary))
                    }
                    Spacer()
                    CountStepper(accessibilityLabel: "Séances par semaine", value: $viewModel.sessions,
                                 range: Validator.weeklySessionsRange)
                }
                .cardStyle()

                FormField(label: "Calories à brûler (kcal / semaine)", placeholder: "2000",
                          text: $viewModel.caloriesText, error: viewModel.caloriesError, keyboard: .numberPad)
                FormField(label: "Temps d'activité (min / semaine)", placeholder: "180",
                          text: $viewModel.minutesText, error: viewModel.minutesError, keyboard: .numberPad)

                TitledSection(title: "Activités privilégiées") {
                    FlowLayout {
                        ForEach(viewModel.categories) { category in
                            Chip(title: category.name, isSelected: viewModel.selectedCategoryIDs.contains(category.id)) {
                                viewModel.toggle(category)
                            }
                        }
                    }
                }

                Text("Ces objectifs s'affichent sur ton tableau de bord et dans tes messages de motivation.")
                    .font(AppFont.footnote)
                    .foregroundStyle(Color(.textSecondary))
            }
            .padding(AppToken.screenPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            BottomActionButton(title: "Enregistrer", isLoading: viewModel.isSaving) {
                if await viewModel.save() {
                    dismiss()
                }
            }
        }
        .screenBackground()
        .navigationTitle("Objectifs d'activité")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .task { await viewModel.loadCategories() }
    }
}

#Preview {
    NavigationStack {
        ActivityGoalView(
            goal: Goal(id: UUID(), calorieMode: .automatic, activityLevel: .moderate, dailyCalories: 2140,
                       bmr: 1380, proteinG: 120, carbsG: 250, fatG: 73, weeklySessions: 4,
                       weeklyCaloriesBurned: 2000, weeklyActiveMinutes: 180, activityCategories: [])
        )
    }
}
