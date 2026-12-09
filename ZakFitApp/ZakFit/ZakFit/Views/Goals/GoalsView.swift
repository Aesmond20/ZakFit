//
//  GoalsView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct GoalsView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = GoalsViewModel()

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
                    nutritionSection
                    activitySection
                }
            }
            .padding(AppToken.screenPadding)
        }
        .screenBackground()
        .navigationTitle("Mes objectifs")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .onAppear { Task { await viewModel.load() } }
    }

    private var nutritionSection: some View {
        TitledSection(title: "Nutrition") {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: AppToken.cardContentSpacing) {
                    if let goal = viewModel.goal {
                        VStack(alignment: .leading, spacing: AppToken.Primitive.spacing2) {
                            DisplayValue(value: Formatters.number(goal.dailyCalories), unit: "kcal / jour")
                            Text(viewModel.calorieModeText)
                                .font(AppFont.footnote)
                                .foregroundStyle(Color(.textSecondary))
                        }
                        Divider().overlay(Color(.divider))
                        HStack(alignment: .top) {
                            ForEach(viewModel.macros) { stat in
                                if stat.id != viewModel.macros.first?.id { Spacer() }
                                VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                                    Text(stat.value)
                                        .font(AppFont.headline)
                                        .foregroundStyle(Color(.ink))
                                    Text(stat.id)
                                        .font(AppFont.footnote)
                                        .foregroundStyle(Color(.textSecondary))
                                }
                            }
                        }
                    } else {
                        Text("Aucun objectif pour l'instant")
                            .font(AppFont.headline)
                            .foregroundStyle(Color(.ink))
                        Text("Définis ton objectif calorique pour suivre tes repas au quotidien.")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.textSecondary))
                    }
                }
                .padding(.vertical, AppToken.cardPadding)

                if let user = session.user {
                    Divider().overlay(Color(.divider))
                    NavigationLink {
                        CalorieGoalView(goal: viewModel.goal, user: user)
                    } label: {
                        CardActionRow(
                            title: viewModel.goal == nil ? "Définir mon objectif calorique" : "Modifier mon objectif calorique",
                            systemImage: viewModel.goal == nil ? "plus" : "pencil"
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .actionCardStyle()
        }
    }

    private var activitySection: some View {
        TitledSection(title: "Activité", trailing: "7 derniers jours") {
            if let goal = viewModel.goal {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(spacing: AppToken.cardPadding) {
                        ForEach(viewModel.activityProgress) { item in
                            VStack(spacing: AppToken.Primitive.spacing2) {
                                HStack {
                                    Text(item.id)
                                        .font(AppFont.body)
                                        .foregroundStyle(Color(.ink))
                                    Spacer()
                                    Text(item.value)
                                        .font(AppFont.subheadline)
                                        .foregroundStyle(Color(.textSecondary))
                                }
                                ProgressBar(progress: item.progress, status: item.progress >= 1 ? .reached : .inProgress)
                            }
                        }
                    }
                    .padding(.vertical, AppToken.cardPadding)

                    Divider().overlay(Color(.divider))
                    NavigationLink {
                        ActivityGoalView(goal: goal)
                    } label: {
                        CardActionRow(title: "Modifier mes objectifs d'activité", systemImage: "pencil")
                    }
                    .buttonStyle(.plain)
                }
                .actionCardStyle()
            } else {
                // Le PUT a besoin de la partie calories : on la définit d'abord.
                ListRow(title: "Objectifs d'activité", subtitle: "Définis d'abord ton objectif calorique",
                        showsChevron: false)
                    .listCardStyle()
                    .opacity(AppToken.disabledOpacity)
            }
        }
    }
}

#Preview {
    NavigationStack {
        GoalsView()
    }
    .environment(SessionStore())
}
