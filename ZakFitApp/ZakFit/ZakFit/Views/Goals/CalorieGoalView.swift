//
//  CalorieGoalView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct CalorieGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CalorieGoalViewModel

    init(goal: Goal?, user: User) {
        _viewModel = State(initialValue: CalorieGoalViewModel(goal: goal, user: user))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                SegmentedPicker(options: CalorieMode.allCases, selection: $viewModel.mode) { $0.label }

                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                if viewModel.mode == .manual {
                    FormField(label: "Calories par jour (kcal)", placeholder: "2000",
                              text: $viewModel.manualCaloriesText, error: viewModel.caloriesError,
                              hint: "Entre 1 000 et 6 000 kcal.", keyboard: .numberPad)
                } else {
                    resultCard
                    activityLevels
                }

                macros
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
        .navigationTitle("Objectif calorique")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .animation(.snappy, value: viewModel.mode)
        .onChange(of: viewModel.targetCalories) { viewModel.caloriesChanged() }
    }

    /// Une macro tapée par l'utilisateur devient la nouvelle référence de la répartition.
    private func macroBinding(_ keyPath: ReferenceWritableKeyPath<CalorieGoalViewModel, String>) -> Binding<String> {
        Binding(
            get: { viewModel[keyPath: keyPath] },
            set: { text in
                viewModel[keyPath: keyPath] = text
                viewModel.macrosEdited()
            }
        )
    }

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: AppToken.Primitive.spacing2) {
            DisplayValue(value: viewModel.automaticCalories.map { Formatters.number($0) } ?? "—",
                         unit: "kcal / jour")
            Text(viewModel.automaticExplanation)
                .font(AppFont.footnote)
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var activityLevels: some View {
        TitledSection(title: "Ton niveau d'activité") {
            VStack(spacing: 0) {
                ForEach(ActivityLevel.allCases) { level in
                    Button {
                        viewModel.activityLevel = level
                    } label: {
                        levelRow(level)
                    }
                    if level != ActivityLevel.allCases.last {
                        Divider().overlay(Color(.divider))
                    }
                }
            }
            .buttonStyle(.plain)
            .listCardStyle()
        }
    }

    private func levelRow(_ level: ActivityLevel) -> some View {
        let isSelected = viewModel.activityLevel == level
        return HStack(spacing: AppToken.Primitive.spacing2) {
            VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                Text(level.label)
                    .font(AppFont.body)
                    .foregroundStyle(Color(.ink))
                Text(level.detail)
                    .font(AppFont.footnote)
                    .foregroundStyle(Color(.textSecondary))
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .font(AppFont.footnote.weight(.semibold))
            }
            Text(level.factorText)
                .font(AppFont.subheadline)
        }
        .foregroundStyle(isSelected ? Color(.brand) : Color(.textSecondary))
        .padding(.vertical, AppToken.listRowVerticalPadding)
        .frame(minHeight: AppToken.minimumTapSize)
        .contentShape(.rect)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var macros: some View {
        TitledSection(title: "Répartition des macros") {
            HStack(alignment: .top, spacing: AppToken.stackSpacing) {
                FormField(label: "Protéines (g)", placeholder: "120", text: macroBinding(\.proteinText),
                          error: viewModel.proteinError, keyboard: .numberPad)
                FormField(label: "Glucides (g)", placeholder: "250", text: macroBinding(\.carbsText),
                          error: viewModel.carbsError, keyboard: .numberPad)
                FormField(label: "Lipides (g)", placeholder: "73", text: macroBinding(\.fatText),
                          error: viewModel.fatError, keyboard: .numberPad)
            }
            Text(viewModel.macrosSummary)
                .font(AppFont.footnote)
                .foregroundStyle(Color(.textSecondary))
        }
    }
}

#Preview {
    NavigationStack {
        CalorieGoalView(
            goal: Goal(id: UUID(), calorieMode: .automatic, activityLevel: .moderate, dailyCalories: 2140,
                       bmr: 1380, proteinG: 120, carbsG: 250, fatG: 73, weeklySessions: 4,
                       weeklyCaloriesBurned: 2000, weeklyActiveMinutes: 180, activityCategories: []),
            user: User(id: UUID(), firstName: "Ambre", lastName: "Brisson", email: "ambre@email.fr",
                       birthDate: Calendar.current.date(from: DateComponents(year: 1999, month: 3, day: 14)),
                       sex: .female, heightCm: 169, weightKg: 62, healthGoal: .gainMuscle, dietaryPreferences: [])
        )
    }
}
