//
//  MainTabView.swift
//  ZakFit
//
//  Created by Aesmond on 04/12/2026.
//

import SwiftUI

struct MainTabView: View {
    let user: User
    
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Accueil", systemImage: "house", value: AppTab.home) {
                DashboardView(selectedTab: $selectedTab)
            }
            Tab("Repas", systemImage: "fork.knife", value: AppTab.meals) {
                ComingSoonView(title: "Repas", systemImage: "fork.knife")
            }
            Tab("Activités", systemImage: "figure.run", value: AppTab.activities) {
                ComingSoonView(title: "Activités", systemImage: "figure.run")
            }
            Tab("Historique", systemImage: "calendar", value: AppTab.history) {
                ComingSoonView(title: "Historique", systemImage: "calendar")
            }
            Tab("Profil", systemImage: "person", value: AppTab.profile) {
                HomePlaceholderView(user: user)
            }
        }
        .tint(Color(.ink))
    }
}

#Preview {
    MainTabView(
        user: User(id: UUID(), firstName: "Ambre", lastName: "Brisson", email: "ambre@email.fr",
                   birthDate: nil, sex: .female, heightCm: 169, weightKg: 62,
                   healthGoal: .gainMuscle, dietaryPreferences: [])
    )
    .environment(SessionStore())
}
