//
//  ActivitiesView.swift
//  ZakFit
//
//  Created by Aesmond on 07/12/2026.
//

import SwiftUI

struct ActivitiesView: View {
    @State private var viewModel = ActivitiesViewModel()
    @State private var isFiltering = false
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
                    header

                    if let message = viewModel.errorMessage {
                        MessageBanner(kind: .error, text: message)
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color(.brand))
                            .frame(maxWidth: .infinity)
                    } else {
                        weekCard
                        if viewModel.activities.isEmpty {
                            emptyState
                        } else {
                            list
                        }
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                BottomActionButton(title: "Ajouter une activité", systemImage: "plus") {
                    isAdding = true
                }
                .padding(.bottom, AppToken.stackSpacing)
            }
            .refreshable { await viewModel.load() }
            .onAppear { Task { await viewModel.load() } }
            .sheet(isPresented: $isFiltering) {
                ActivityFiltersView(filters: viewModel.filters, types: viewModel.types) { filters in
                    Task { await viewModel.apply(filters) }
                }
            }
            .sheet(isPresented: $isAdding, onDismiss: { Task { await viewModel.load() } }) {
                ActivityFormView(types: viewModel.types)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Activités")
                .font(AppFont.largeTitle)
                .foregroundStyle(Color(.ink))
            Spacer()
            Button {
                isFiltering = true
            } label: {
                Label(viewModel.filterLabel, systemImage: "slider.horizontal.3")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.ink))
                    .padding(.horizontal, AppToken.chipHorizontalPadding)
                    .frame(height: AppToken.chipHeight)
                    .background(Color(.card), in: .rect(cornerRadius: AppToken.chipCornerRadius, style: .continuous))
                    .frame(minHeight: AppToken.minimumTapSize)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: AppToken.stackSpacing) {
            HStack(alignment: .firstTextBaseline, spacing: AppToken.Primitive.spacing2) {
                Text(viewModel.sessionsTitle)
                    .font(AppFont.number)
                    .foregroundStyle(Color(.ink))
                Text(viewModel.sessionsSubtitle)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
            }
            if let progress = viewModel.sessionsProgress {
                ProgressBar(progress: progress, status: progress >= 1 ? .reached : .inProgress)
            }
            Text(viewModel.weekDetail)
                .font(AppFont.footnote)
                .foregroundStyle(Color(.textSecondary))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var list: some View {
        ForEach(viewModel.sections) { section in
            TitledSection(title: section.title) {
                VStack(spacing: 0) {
                    ForEach(section.activities) { activity in
                        NavigationLink {
                            ActivityDetailView(activity: activity, types: viewModel.types)
                        } label: {
                            ListRow(systemImage: "figure.run", title: activity.type.name,
                                    subtitle: viewModel.subtitle(for: activity),
                                    value: viewModel.caloriesText(for: activity))
                        }
                        if activity.id != section.activities.last?.id {
                            Divider().overlay(Color(.divider))
                        }
                    }
                }
                .buttonStyle(.plain)
                .listCardStyle()
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.hasFilters {
            EmptyState(systemImage: "figure.run", title: "Aucune activité trouvée",
                       message: "Aucune séance ne correspond à tes filtres. Essaie une autre période ou un autre type.")
            Button("Réinitialiser les filtres") {
                Task { await viewModel.resetFilters() }
            }
            .buttonStyle(SecondaryButtonStyle())
        } else {
            EmptyState(systemImage: "figure.run", title: "Aucune activité",
                       message: "Ajoute ta première séance pour suivre tes efforts de la semaine.")
        }
    }
}

#Preview {
    ActivitiesView()
}
