//
//  MealsView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct MealsView: View {
    private struct NewMeal: Identifiable {
        let id = UUID()
        let type: MealType
        let eatenAt: Date
    }

    @State private var viewModel = MealsViewModel()
    @State private var newMeal: NewMeal?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                    Text("Repas")
                        .font(AppFont.largeTitle)
                        .foregroundStyle(Color(.ink))

                    DaySwitcher(title: viewModel.dayTitle, subtitle: viewModel.daySubtitle,
                                canGoForward: viewModel.canGoForward) {
                        Task { await viewModel.showPreviousDay() }
                    } onNext: {
                        Task { await viewModel.showNextDay() }
                    }

                    if let message = viewModel.errorMessage {
                        MessageBanner(kind: .error, text: message)
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color(.brand))
                            .frame(maxWidth: .infinity)
                    } else if viewModel.meals.isEmpty {
                        emptyState
                    } else {
                        summary
                        mealCards
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                BottomActionButton(title: "Ajouter un repas", systemImage: "plus") {
                    newMeal = NewMeal(type: viewModel.suggestedType, eatenAt: viewModel.newMealDate)
                }
                .padding(.bottom, AppToken.stackSpacing)
            }
            .refreshable { await viewModel.load() }
            .onAppear { Task { await viewModel.load() } }
            .sheet(item: $newMeal, onDismiss: { Task { await viewModel.load() } }) { meal in
                MealFormView(type: meal.type, eatenAt: meal.eatenAt)
            }
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            HStack(alignment: .firstTextBaseline, spacing: AppToken.Primitive.spacing2) {
                Text(Formatters.number(viewModel.consumedKcal))
                    .font(AppFont.number)
                    .foregroundStyle(Color(.ink))
                Text(viewModel.targetText)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
            }
            if let progress = viewModel.progress {
                ProgressBar(progress: progress, status: progress > 1 ? .exceeded : .inProgress)
            }
            HStack(spacing: AppToken.cardPadding) {
                ForEach(Macro.allCases) { macro in
                    HStack(spacing: AppToken.Primitive.spacing2) {
                        LegendDot(color: macro.color)
                        Text(viewModel.macroText(macro))
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.textSecondary))
                    }
                }
            }
        }
    }

    private var mealCards: some View {
        VStack(spacing: AppToken.stackSpacing) {
            ForEach(viewModel.meals) { meal in
                NavigationLink {
                    MealDetailView(meal: meal)
                } label: {
                    ListRow(systemImage: "fork.knife", title: meal.type.label,
                            subtitle: viewModel.foodNames(of: meal),
                            value: Formatters.kcal(meal.totals.kcal), style: .card)
                        .cardStyle()
                }
                .buttonStyle(.plain)
            }

            ForEach(viewModel.missingTypes) { type in
                HStack(spacing: AppToken.Primitive.spacing2) {
                    ListRow(systemImage: "fork.knife", title: type.label, subtitle: "Pas encore ajouté",
                            showsChevron: false, style: .card)
                    RoundAddButton(accessibilityLabel: "Ajouter : \(type.label)") {
                        newMeal = NewMeal(type: type, eatenAt: viewModel.newMealDate)
                    }
                }
                .cardStyle()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppToken.stackSpacing) {
            Image(systemName: "fork.knife")
                .font(AppFont.title)
                .foregroundStyle(Color(.ink))
                .frame(width: AppToken.emptyIconSize, height: AppToken.emptyIconSize)
                .background(Color(.brandSoft), in: .rect(cornerRadius: AppToken.Primitive.radiusXl, style: .continuous))
                .accessibilityHidden(true)
            Text(viewModel.emptyTitle)
                .font(AppFont.title)
                .foregroundStyle(Color(.ink))
            Text("Ajoute ton premier repas pour suivre tes calories et tes macros.")
                .font(AppFont.subheadline)
                .foregroundStyle(Color(.textSecondary))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppToken.Primitive.spacing10)
    }
}

#Preview {
    MealsView()
}
