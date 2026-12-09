//
//  HistoryDayView.swift
//  ZakFit
//
//  Created by Aesmond on 08/12/2026.
//

import SwiftUI

struct HistoryDayView: View {
    @State private var viewModel: HistoryDayViewModel

    init(day: Date) {
        _viewModel = State(initialValue: HistoryDayViewModel(day: day))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                if let message = viewModel.errorMessage {
                    MessageBanner(kind: .error, text: message)
                }

                if viewModel.isLoading {
                    ProgressView()
                        .tint(Color(.brand))
                        .frame(maxWidth: .infinity)
                } else {
                    summaryCard
                    mealsSection
                    activitiesSection
                }
            }
            .padding(AppToken.screenPadding)
        }
        .screenBackground()
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .refreshable { await viewModel.load() }
        .onAppear { Task { await viewModel.load() } }
    }

    // MARK: - Bilan du jour (non cliquable)
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            StatsRow(items: viewModel.stats)
            if let progress = viewModel.progress {
                ProgressBar(progress: progress, status: viewModel.isOver ? .exceeded : .inProgress)
            }
            if let goalText = viewModel.goalText {
                Text(goalText)
                    .font(AppFont.footnote)
                    .foregroundStyle(viewModel.isOver ? Color(.danger) : Color(.textSecondary))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - Repas
    private var mealsSection: some View {
        TitledSection(title: "Repas", trailing: "\(viewModel.meals.count)") {
            if viewModel.meals.isEmpty {
                emptyRow("Aucun repas ce jour-là")
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.meals) { meal in
                        NavigationLink {
                            MealDetailView(meal: meal)
                        } label: {
                            ListRow(systemImage: "fork.knife", title: meal.type.label,
                                    subtitle: viewModel.foodNames(of: meal),
                                    value: Formatters.kcal(meal.totals.kcal))
                        }
                        if meal.id != viewModel.meals.last?.id {
                            Divider().overlay(Color(.divider))
                        }
                    }
                }
                .buttonStyle(.plain)
                .listCardStyle()
            }
        }
    }

    // MARK: - Activités
    private var activitiesSection: some View {
        TitledSection(title: "Activités", trailing: "\(viewModel.activities.count)") {
            if viewModel.activities.isEmpty {
                emptyRow("Aucune activité ce jour-là")
            } else {
                VStack(spacing: 0) {
                    ForEach(viewModel.activities) { activity in
                        NavigationLink {
                            ActivityDetailView(activity: activity, types: viewModel.types)
                        } label: {
                            ListRow(systemImage: "figure.run", title: activity.type.name,
                                    subtitle: viewModel.subtitle(for: activity),
                                    value: viewModel.caloriesText(for: activity))
                        }
                        if activity.id != viewModel.activities.last?.id {
                            Divider().overlay(Color(.divider))
                        }
                    }
                }
                .buttonStyle(.plain)
                .listCardStyle()
            }
        }
    }

    private func emptyRow(_ text: String) -> some View {
        Text(text)
            .font(AppFont.subheadline)
            .foregroundStyle(Color(.textSecondary))
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
    }
}

#Preview {
    NavigationStack {
        HistoryDayView(day: .now)
    }
}
