//
//  ProfileView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct ProfileView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = ProfileViewModel()
    @State private var isEditing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if let user = session.user {
                    content(for: user)
                        .padding(AppToken.screenPadding)
                }
            }
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .onAppear { Task { await viewModel.load() } }
            .sheet(isPresented: $isEditing, onDismiss: { Task { await viewModel.load() } }) {
                if let user = session.user {
                    EditProfileView(user: user)
                }
            }
        }
    }

    private func content(for user: User) -> some View {
        VStack(alignment: .leading, spacing: AppToken.sectionSpacing) {
            Text("Profil")
                .font(AppFont.largeTitle)
                .foregroundStyle(Color(.ink))

            Button {
                isEditing = true
            } label: {
                HStack(spacing: AppToken.cardPadding) {
                    Text(viewModel.initials(of: user))
                        .font(AppFont.headline)
                        .foregroundStyle(Color(.card))
                        .frame(width: AppToken.cardIconTileSize, height: AppToken.cardIconTileSize)
                        .background(Color(.ink), in: .rect(cornerRadius: AppToken.iconTileCornerRadius, style: .continuous))
                    ListRow(title: "\(user.firstName) \(user.lastName)", subtitle: user.email)
                }
                .cardStyle()
            }
            .buttonStyle(.plain)

            HStack {
                ForEach(viewModel.stats(for: user)) { stat in
                    VStack(alignment: .leading, spacing: AppToken.Primitive.spacing05) {
                        Text(stat.value)
                            .font(AppFont.headline)
                            .foregroundStyle(Color(.ink))
                        Text(stat.id)
                            .font(AppFont.footnote)
                            .foregroundStyle(Color(.textSecondary))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .cardStyle()

            TitledSection(title: "Mon programme") {
                VStack(spacing: 0) {
                    ListRow(title: "Objectif santé", value: user.healthGoal?.label ?? "—", showsChevron: false)
                    Divider().overlay(Color(.divider))
                    ListRow(title: "Préférences alimentaires", value: viewModel.preferencesText(for: user),
                            showsChevron: false)
                }
                .cardStyle()
            }

            TitledSection(title: "Réglages") {
                VStack(spacing: 0) {
                    NavigationLink {
                        ComingSoonView(title: "Mes objectifs", systemImage: "target")
                    } label: {
                        ListRow(systemImage: "target", title: "Mes objectifs", subtitle: viewModel.goalSummary)
                    }
                    Divider().overlay(Color(.divider))
                    Button {
                        isEditing = true
                    } label: {
                        ListRow(systemImage: "pencil", title: "Modifier le profil", subtitle: "Infos, email, mot de passe")
                    }
                }
                .buttonStyle(.plain)
                .cardStyle()
            }

            Button("Se déconnecter") {
                session.signOut()
            }
            .buttonStyle(.destructive)
        }
    }
}

#Preview {
    ProfileView()
        .environment(SessionStore())
}
