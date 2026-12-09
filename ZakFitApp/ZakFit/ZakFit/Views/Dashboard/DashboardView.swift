//
//  DashboardView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct DashboardView: View {
    @Environment(SessionStore.self) private var session
    @Binding var selectedTab: AppTab
    @State private var viewModel = DashboardViewModel()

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
                    } else if viewModel.day != nil {
                        content
                    }
                }
                .padding(AppToken.screenPadding)
            }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .refreshable { await viewModel.load() }
            .onAppear { Task { await viewModel.load() } }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                Text(Formatters.longDay(.now))
                    .font(AppFont.subheadline)
                    .foregroundStyle(Color(.textSecondary))
                Text("Bonjour \(session.user?.firstName ?? "")")
                    .font(AppFont.largeTitle)
                    .foregroundStyle(Color(.ink))
                    .lineLimit(1)
            }
            Spacer()
            Image(.monogram)
                .resizable()
                .frame(width: AppToken.iconTileSize, height: AppToken.iconTileSize)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.messages.isEmpty {
            // Les messages se suivent de près : ils forment un seul bloc au-dessus de la carte.
            VStack(spacing: AppToken.messageSpacing) {
                ForEach(viewModel.messages, id: \.self) { message in
                    MessageBanner(kind: message.kind.bannerKind, text: message.text)
                }
            }
        }

        CalorieRingCard(
            value: viewModel.ringValue,
            caption: viewModel.ringCaption,
            progress: viewModel.ringProgress,
            isOver: viewModel.isOverTarget,
            consumed: viewModel.consumedKcal,
            target: viewModel.targetKcal,
            burned: viewModel.burnedKcal
        )

        HStack(spacing: AppToken.cardPadding) {
            QuickActionCard(title: "Ajouter\nun repas", systemImage: "fork.knife") {
                selectedTab = .meals
            }
            QuickActionCard(title: "Ajouter\nune activité", systemImage: "figure.run") {
                selectedTab = .activities
            }
        }

        TitledSection(title: "Aujourd'hui") {
            VStack(spacing: 0) {
                Button {
                    selectedTab = .meals
                } label: {
                    ListRow(systemImage: "fork.knife", title: "Repas", subtitle: viewModel.mealsSubtitle,
                            value: "\(Formatters.number(viewModel.consumedKcal)) kcal")
                }
                Divider().overlay(Color(.divider))
                Button {
                    selectedTab = .activities
                } label: {
                    ListRow(systemImage: "figure.run", title: "Activités", subtitle: viewModel.activitySubtitle,
                            value: "\(Formatters.number(viewModel.burnedKcal)) kcal")
                }
            }
            .buttonStyle(.plain)
            .listCardStyle()
        }

        TitledSection(title: "Cette semaine") {
            Button {
                selectedTab = .history
            } label: {
                WeekChartCard(bars: viewModel.weekBars, averageKcal: viewModel.averageKcal,
                              targetKcal: viewModel.weekTargetKcal)
            }
            .buttonStyle(.plain)
        }

        TitledSection(title: "Objectifs") {
            NavigationLink {
                GoalsView()
            } label: {
                VStack(alignment: .leading, spacing: AppToken.cardContentSpacing) {
                    ListRow(title: viewModel.sessionsTitle, subtitle: viewModel.sessionsSubtitle, verticalPadding: 0)
                    if let progress = viewModel.sessionsProgress {
                        ProgressBar(progress: progress, status: progress >= 1 ? .reached : .inProgress)
                    }
                }
                .cardStyle()
            }
            .buttonStyle(.plain)
        }
    }
}

private extension MessageKind {
    var bannerKind: MessageBanner.Kind {
        switch self {
        case .reminder: .alert
        case .motivation: .motivation
        case .encouragement: .success
        }
    }
}

#Preview {
    DashboardView(selectedTab: .constant(.home))
        .environment(SessionStore())
}
